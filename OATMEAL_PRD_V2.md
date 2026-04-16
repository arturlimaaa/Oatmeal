# Oatmeal v2 PRD — Open-Source Meeting Copilot

## Document Status

- Status: Active
- Product: Oatmeal
- Date: 2026-04-15
- Supersedes: `OATMEAL_PRD_V1.md` (closed-source architecture)
- Plan: `.claude/plans/humming-brewing-panda.md`

## What Changed from v1

This PRD inherits the full product vision from `OATMEAL_NORTH_STAR.md` and all user stories from `OATMEAL_PRD_V1.md`. What changed is the delivery model:

- **Open source (MIT)** — code, prompts, and architecture are public
- **BYOK (Bring Your Own Key)** — no hosted AI backend; users provide their own LLM API keys
- **Local-first** — all data stays on the user's Mac in SQLite; no cloud sync in v1
- **No backend server** — the Swift app handles the full pipeline locally
- **Community-extensible** — templates, action types, LLM providers, and integrations are extension points

The product thesis, user stories, domain model, and UX principles are unchanged. Re-read `OATMEAL_NORTH_STAR.md` for the full vision — this document covers architecture and implementation.

## Problem Statement

People in meeting-heavy roles leave conversations with real obligations, but their current tooling is split across too many surfaces. Existing meeting products either stop at summaries (Granola, Jamie) or require invasive bots (Otter, Fathom). None reliably bridge the gap between what was said and what needs to happen next.

The open-source landscape has no viable alternative. Users who care about privacy, data ownership, or customization have no option that matches the polish of commercial meeting copilots.

Oatmeal is a bot-free, Mac-native, open-source meeting copilot that turns meetings into trustworthy follow-through — locally, with the user's own AI provider.

## Architecture

### Application Model

Single native macOS app. No backend server, no cloud, no web app. Everything runs on the user's Mac.

```
Oatmeal.app
├── Audio capture (ScreenCaptureKit + AVAudioEngine)
├── Local session storage (GRDB/SQLite)
├── Post-meeting pipeline (local orchestration)
├── AI calls (BYOK: OpenAI / Anthropic / Ollama / local)
├── Integration adapters (Google Calendar, Gmail)
├── Menubar + main window (SwiftUI)
└── Sparkle auto-update
```

### Package Structure

The app is decomposed into local Swift packages with compiler-enforced module boundaries:

| Package | Responsibility |
|---------|---------------|
| `OatmealCore` | Domain types, state machines, schemas, validation rules. The constitution — every other package depends on it. |
| `OatmealCapture` | Audio capture, device monitoring, meeting detection, capture health. |
| `OatmealPipeline` | Post-meeting processing orchestration. Stage sequencing, retry, versioning. |
| `OatmealAI` | LLM abstraction, provider adapters, prompt registry, local NLP fallback. |
| `OatmealPersistence` | GRDB/SQLite schema, migrations, `OatmealService` protocol. |
| `OatmealActions` | Action compiler, typed action payloads, execution adapters, action ledger. |
| `OatmealMemory` | People/Company/Project graph, suggested facts, entity resolution. |
| `OatmealUI` | Design system — tokens, shared components, empty states, note renderer. |
| `OatmealIntegrations` | Google Calendar, Gmail adapters. Progressive OAuth. |
| `OatmealSearch` | Full-text + structured retrieval over meetings, commitments, actions, entities. |

### Why Local Packages

- **Compiler-enforced boundaries** — a contributor touching `OatmealActions` can't accidentally break `OatmealCapture`
- **Independent testability** — each package has its own test target
- **Clear ownership** — `CODEOWNERS` maps to packages
- **Parallel development** — different contributors can work on different packages simultaneously

## AI Strategy

### BYOK Provider Model

Users configure their own API keys. The app ships with adapters for:

| Provider | Type | Notes |
|----------|------|-------|
| OpenAI | Remote | GPT-4o, GPT-4o-mini |
| Anthropic | Remote | Claude Sonnet, Claude Haiku |
| Ollama | Local | Any Ollama-hosted model |
| Local NLP | Built-in | Always available, no key needed |

The `LLMProvider` protocol in `OatmealCore` defines the contract:

```swift
protocol LLMProvider {
    var capabilities: ProviderCapabilities { get }
    func complete(_ request: CompletionRequest) async throws -> CompletionResponse
}
```

`ProviderCapabilities` describes what the provider supports (JSON mode, tool use, structured output, max context) so the prompt registry can adapt.

### Prompt Architecture

Prompts are the AI quality lever. They ship openly in the repo — quality comes from structure, not secrecy.

**Prompt templates** are versioned, typed Swift structs:

```
Packages/OatmealAI/Sources/Prompts/
├── NoteEnhancement/
│   ├── NoteEnhancementV1.swift
│   └── NoteEnhancementV2.swift
├── CommitmentExtraction/
│   ├── CommitmentExtractionV1.swift
│   └── fixtures/
│       ├── standup_input.json
│       ├── standup_expected.json
│       ├── 1on1_input.json
│       └── 1on1_expected.json
└── ActionDrafting/
    └── ActionDraftingV1.swift
```

Each prompt template:
- Defines `systemPrompt()` and `userPrompt(context:)` 
- Implements `parseResponse(_:) -> TypedDomainObject` — if the LLM returns garbage, it rejects
- Ships with fixture pairs (input transcript + expected output) for regression testing
- Adapts to provider capabilities (JSON mode vs tool_use vs plain text with parsing)

**To improve a prompt**: submit the fixture that demonstrates the failure + the new prompt version that fixes it without regressing existing fixtures.

### Local NLP Fallback (No API Key Required)

Always-available extraction using Apple frameworks:

| Capability | Framework | Output |
|------------|-----------|--------|
| Date/time extraction | `NSDataDetector` | Structured dates from transcript |
| Person/org names | `NLTagger` | Named entity spans |
| Commitment phrases | Regex patterns | "I will", "let's schedule", "by Friday" |
| Topic segmentation | `NLTagger` + heuristics | Paragraph-level topic breaks |

This produces a basic structured note (sections, timestamps, names, dates) without any API key. It's not as good as LLM output, but it's functional and honest about its limitations.

### Quality Gates

Every LLM output passes through deterministic validators before becoming a product object:

1. **Schema validation** — does the response parse into the expected Codable struct?
2. **Referential integrity** — do evidence span IDs exist in the transcript?
3. **Required fields** — are non-optional fields present?
4. **Safety rules** — draft emails never marked as auto-executable
5. **Confidence gating** — below threshold → "suggestion" not "commitment"
6. **Count ceiling** — max commitments/actions per meeting prevents noise
7. **Deduplication** — semantic dedup across commitments and actions

## Core Domain Model

Unchanged from v1 North Star. The reference chain:

```
Meeting → EvidenceSpan → Commitment → ActionCandidate → ExecutionRecord
                                    ↗
         Person / Company / Project
                    ↑
              SuggestedFact
```

### Key Types (in OatmealCore)

**Meeting**: One canonical record per meeting. Contains raw notes, AI-enhanced note (versioned), transcript (versioned), template, attendees, linked entities, share artifact.

**EvidenceSpan**: Pointer into transcript. Start/end offsets, speaker label, linked commitment or note section.

**Commitment**: Extracted promise. Text, owner (or possible owner), due date (or approximate), status, evidence spans, source meeting. Ambiguity is first-class.

**ActionCandidate**: Typed proposal from a commitment. One of 5 types: personal reminder, personal calendar block, draft follow-up email, in-app task, meeting follow-up proposal. Each type has its own payload schema.

**ExecutionRecord**: What happened when an action was approved. Provider, request summary, result state, undo capability, timestamps.

**Person / Company / Project**: Cross-meeting entities. Hard metadata auto-created; transcript-derived facts are suggestions requiring user review.

## Persistence

### SQLite via GRDB

All data in a single SQLite database at `~/Library/Application Support/Oatmeal/oatmeal.db`.

- `OatmealService` protocol abstracts persistence — ViewModels don't know they're talking to SQLite
- GRDB migrations versioned in `OatmealPersistence`
- Full-text search via SQLite FTS5
- WAL mode for concurrent reads during pipeline processing

### Keychain

- BYOK API keys stored in macOS Keychain via `Security.framework`
- Google OAuth tokens stored in Keychain
- Never written to SQLite or disk

## UX Quality Requirements

These are non-negotiable for matching commercial competitor polish. Each has a corresponding GitHub issue.

### Audio Capture (Issue #1)

- Capture health monitor validates signal continuously during recording
- Device changes (Bluetooth, external monitors) handled without dropping audio
- Permission flows are guided, not error dialogs
- Recording indicator always reflects actual state

### First-Run Without API Key (Issue #2)

- Local NLP produces a basic structured note on first Quick Note
- Honest communication: "enhanced notes available with API key"
- Onboarding guides API key setup with visual instructions per provider
- Adding a key feels like an upgrade, not a mode switch

### State Transitions (Issue #3)

- Meeting lifecycle is one continuous UI surface that morphs between states
- Processing shows progressive stages, not a spinner
- Note skeleton pre-rendered; content fills in progressively
- Error states are inline, not modal alerts

### Commitment Extraction Quality (Issue #4)

- >95% precision target at launch — hallucinated commitments are near-zero
- Every commitment links to verifiable evidence
- Below-threshold extractions appear as suggestions, not commitments
- Max ~8 commitments per meeting; quality over quantity
- False-positive dismissal rate tracked from day 1

### Empty States (Issue #5)

- Shared `EmptyStateView` component in OatmealUI
- Every empty screen teaches the product concept with illustration + CTA
- Example/preview content (ghost cards) where helpful

### Note Rendering (Issue #6)

- Native macOS text rendering, not a web view
- SF Pro typography with proper line height and reading-width constraints
- Evidence links expand inline on hover/tap
- User notes visually distinct from AI-generated content
- Structured document with typed sections, not a rich-text blob

## Processing Pipeline

Runs locally on the user's Mac after meeting ends. Event-driven, staged, independently retryable.

```
Session End
  → 1. Audio Upload to Local Store
  → 2. Transcription (BYOK: Whisper API / Deepgram / local whisper.cpp)
  → 3. Speaker Resolution (calendar attendees + history)
  → 4. AI Note Enhancement (BYOK LLM or local NLP fallback)
  → 5. Commitment Extraction (BYOK LLM or local NLP fallback)
  → 6. Action Candidate Generation (BYOK LLM, skipped if no key)
  → 7. Validation & Deduplication (deterministic)
  → 8. Memory Suggestion Generation (BYOK LLM, skipped if no key)
  → 9. Indexing (FTS5 update)
```

Each stage:
- Takes typed input, produces typed output
- Is independently retryable without re-running prior stages
- Writes intermediate results to SQLite (crash recovery)
- Reports progress to UI via `PipelineObserver` protocol

### Transcription Strategy

Transcription is the other BYOK dependency. Adapters for:

| Provider | Type | Notes |
|----------|------|-------|
| OpenAI Whisper API | Remote BYOK | Best quality-to-cost ratio |
| Deepgram | Remote BYOK | Real-time capable, separate API key |
| whisper.cpp | Local | Bundled, runs on Apple Silicon, no key needed |

`whisper.cpp` as the local fallback means transcription always works without any API key, matching the local NLP story.

## Extension Points

### What the community can extend

| Extension | Mechanism | Example |
|-----------|-----------|---------|
| Note templates | JSON/YAML files in `~/.oatmeal/templates/` | "Sales Call", "Sprint Retro", "Board Meeting" |
| Action types | New `ActionPayload` + `ActionExecutor` conformance | "Create Linear ticket", "Add Notion page" |
| LLM providers | New `LLMProvider` conformance | Google Gemini, Mistral, local models |
| Transcription providers | New `TranscriptionService` conformance | AssemblyAI, Rev.ai |
| Integration adapters | New `CalendarProvider` / `EmailProvider` | Outlook, Fastmail |
| Prompt versions | New `PromptTemplate` conformance + fixtures | Better commitment extraction |
| Search backends | New `SearchIndex` conformance | Tantivy, Meilisearch |

### What stays tightly controlled

- Domain model schemas (`OatmealCore` types) — maintainer review required
- Action safety boundaries (approval-first model)
- Pipeline stage ordering
- Execution safety rules (no auto-send email)
- Data retention/deletion logic
- Keychain access patterns

## Distribution

| Channel | Details |
|---------|---------|
| GitHub Releases | Signed, notarized `.dmg`. Primary distribution. |
| Homebrew Cask | `brew install --cask oatmeal` |
| Sparkle | In-app auto-update from GitHub Releases |
| **Not** Mac App Store | Sandbox conflicts with ScreenCaptureKit, accessibility APIs, background menubar |

### CI/CD

GitHub Actions on macOS runner:
1. `swift build` all packages
2. `swift test` all package test targets
3. Build `.app` bundle
4. Code sign + notarize
5. Generate Sparkle appcast
6. Upload to GitHub Release

## Implementation Slices

Inherited from `OATMEAL_IMPLEMENTATION_ISSUES.md` with a new Phase 0 prepended:

### Phase 0: Scaffold
Create the project structure that everything builds on:
- Xcode project with SPM local packages
- `OatmealCore` domain types and state machines
- `OatmealUI` design tokens and shared components (including `EmptyStateView`)
- `OatmealAI` provider protocol and local NLP fallback
- `OatmealPersistence` GRDB schema and migrations
- `OatmealCapture` audio capture foundation
- Basic menubar app shell

### Phase 1: Tracer Bullet (Slices 1-2)
Quick Note end-to-end + Calendar Shell. First real prompt, first fixtures, full vertical stack.

### Phase 2: Core Value Loop (Slices 3-7)
Detection, commitments, actions, calendar blocks, email drafts.

### Phase 3: Breadth (Slices 8-14)
Digest, sharing, memory, search, templates, offline hardening, privacy controls.

## Metrics

### North-Star Metric
Weekly active users who approve or execute at least one meeting-derived action.

### Supporting Metrics
- Meetings captured per active user
- Meeting processing success rate
- Action approval rate
- Action execution success rate
- Commitment false-positive dismissal rate
- Time from meeting end to first approved action
- Open-loop completion rate
- Local NLP vs BYOK LLM usage ratio

All metrics are local-only (stored in SQLite). No telemetry sent without explicit opt-in.

## Licensing

**MIT License**. Maximizes adoption and contribution. BYOK means no proprietary model access to protect. Prompts ship openly as the mechanism for community improvement. "Oatmeal" name and logo reserved as trademark separately.

## Out of Scope for v1

Unchanged from North Star:
- Meeting bots
- Automatic email sending
- Automatic scheduling with external attendees
- Team co-editing
- Windows/Android parity
- Deep CRM/ATS writes
- Arbitrary chat-driven execution
- Cloud sync / hosted backend
- Telemetry without opt-in
