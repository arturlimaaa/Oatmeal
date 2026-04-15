# Oatmeal v1 PRD

## Document Status

- Status: Draft
- Product: Oatmeal
- Date: 2026-04-15
- Input: Derived from `OATMEAL_NORTH_STAR.md`

## Problem Statement

People in meeting-heavy roles leave conversations with real obligations, but their current tooling is split across too many surfaces.

Meeting note products are good at capture and summaries, but they usually stop short of trustworthy execution. Calendar tools, reminders, email, and task systems can hold follow-through, but they are disconnected from what was actually said and agreed in the meeting. Generic AI assistants can act, but they often do not provide a safe enough review model for spoken business conversations.

From the user's perspective, the failure modes are consistent:

- They forget to start capture or they avoid products that join calls as bots
- They end a meeting with a decent summary but no clean follow-through system
- Important commitments disappear into notes, inboxes, and memory
- Tools cannot reliably answer what was promised, who owns it, and what is still open
- Existing automation feels too risky for outbound communication and shared scheduling

The user needs a private, low-friction meeting product that does more than summarize. They need a system that turns meetings into reviewable, trustworthy follow-through without taking away control.

## Solution

Oatmeal is a bot-free, Mac-first meeting copilot for individuals. It records meetings locally, lets the user keep rough notes, automatically generates structured notes after the meeting ends, extracts explicit commitments with high precision, and converts those commitments into a small set of typed action cards.

The action layer is approval-first. Safe actions that affect only the user, such as personal reminders, personal calendar blocks, and in-app tasks, can execute immediately after approval. Actions that affect other people, such as follow-up emails and shared scheduling, remain draft-only in v1.

Oatmeal keeps one canonical meeting record and builds a lightweight memory graph across meetings, people, companies, and projects. It tracks open loops over time, supports daily digest review, and allows cross-meeting search and chat. The product wins by making follow-through from meetings reliable and easy to trust.

## User Stories

1. As a founder, I want Oatmeal to detect that I joined a supported meeting and prompt me to start capture, so that I do not miss important calls through manual friction.
2. As a PM, I want to start a meeting from a calendar-linked context, so that the note already knows the meeting title, attendees, and likely template.
3. As a user, I want a Quick Note mode for ad hoc or in-person conversations, so that Oatmeal is useful even when a meeting is not on my calendar.
4. As a user, I want to write rough notes during the meeting, so that the final output preserves my framing and emphasis.
5. As a user, I want clear visible recording state while capture is active, so that I always know what the app is doing.
6. As a traveler or remote worker, I want local offline capture with deferred processing, so that bad connectivity does not break the product.
7. As a user, I want Oatmeal to automatically generate an AI-enhanced note when the meeting ends, so that I do not need to trigger another workflow.
8. As a user, I want note sections and action cards to link back to transcript evidence, so that I can verify why something was generated.
9. As a user, I want Oatmeal to infer a likely note template with a quick override, so that the note and extraction logic fit the meeting type.
10. As a user, I want explicit commitments extracted from the meeting, so that the bridge between the note and the action system is visible.
11. As a user, I want to edit, delete, or add commitments manually, so that the system stays useful even when extraction is incomplete.
12. As a user, I want typed action cards generated from explicit commitments, so that I can review likely follow-through instead of rebuilding it myself.
13. As a user, I want personal reminders created from my commitments, so that I remember to follow through.
14. As a user, I want personal calendar blocks created on my own calendar, so that my schedule reflects the work I committed to do.
15. As a user, I want draft follow-up emails generated after a meeting, so that I can send clean recaps and next steps faster.
16. As a user, I want meeting follow-up proposals for events involving other people, so that shared scheduling stays reviewable instead of automatic.
17. As a user, I want to approve actions one by one, so that each approval is deliberate and easy to trust.
18. As a user, I want immediate execution after approval plus undo where possible, so that the action loop stays simple and recoverable.
19. As a user, I want Oatmeal to track open loops until completion, so that the product helps with outcomes instead of only note generation.
20. As a user, I want visible People, Companies, and Projects records created from my meetings, so that I can build cross-meeting context over time.
21. As a user, I want to edit, merge, and correct those records, so that cross-meeting memory stays trustworthy.
22. As a user, I want to ask questions like what I promised Alex last week or what is still open with Acme, so that Oatmeal acts as a reliable work memory.
23. As a user, I want structured search across commitments, actions, people, companies, and projects, so that I can find work by meaning, not just raw text.
24. As a user, I want shareable meeting recaps that omit private internals, so that I can distribute notes without exposing my full workspace.
25. As a user, I want Gmail permissions requested only when I actually try to create a draft email, so that onboarding feels proportionate.
26. As a user, I want note, commitment, and action regeneration to be explicit and versioned, so that edits do not silently change what I am approving.
27. As a privacy-conscious user, I want transcript retention controls with stricter per-meeting overrides, so that I can handle sensitive meetings responsibly.
28. As a user, I want speaker labels mapped to real attendees where possible, so that evidence and ownership are easier to understand.
29. As a user, I want chat to turn natural-language requests into draft action cards without executing them, so that chat stays useful without weakening trust.
30. As a user, I want Oatmeal to learn my templates and defaults over time, so that repetitive setup decreases as I use the product.
31. As a user, I want a menubar quick-triage surface for active meetings and pending actions, so that Oatmeal feels ambient and easy to re-enter.
32. As a user, I want a daily digest of unreviewed or unresolved follow-through, so that skipped meetings and deferred actions do not disappear.

## Implementation Decisions

### Product Scope

- Oatmeal is individual-first in v1, not team-first.
- The product is bot-free by default and uses local recording on macOS.
- v1 is Google Workspace-first, with Google Calendar as a core integration and Gmail as progressive scope expansion.
- The product is post-meeting follow-through first, with a lightweight but capable in-meeting note surface.
- The product is approval-first and typed-action-first, not an open autonomous agent.

### Platform and Application Model

- The desktop application is Mac-first and native in Swift/SwiftUI.
- The app is resident and menubar-centered.
- The browser is not the primary capture environment.
- Offline capture is required; processing can be deferred until connectivity returns.

### Core Domain Model

The core product objects are:

- Meeting
- Evidence span
- Commitment
- Action candidate
- Execution record
- Person
- Company
- Project
- Suggested fact

The required reference chain is:

`meeting -> evidence spans -> commitments -> action candidates -> execution records`

### Meeting and Note Model

- Each meeting has one canonical note record.
- The note model has three layers: raw user notes, AI-enhanced note, and transcript-backed evidence.
- Templates influence note shape and extraction behavior, not just formatting.
- Template selection is automatic with user override.
- Transcript is retained by default; raw audio is deleted by default after processing.

### Capture and Detection

- Oatmeal supports contextual meeting detection for Google Meet, Zoom, and Microsoft Teams in v1.
- The app prompts the user to start capture; it does not silently begin recording.
- Quick Note is a first-class path and uses the same post-meeting pipeline as scheduled meetings.

### Processing Pipeline

The backend is event-driven, with discrete, observable, retryable stages:

1. Session ingestion
2. Transcription and segmentation
3. AI note enhancement
4. Commitment extraction
5. Action candidate generation
6. Validation and deduplication
7. Memory suggestion generation
8. Indexing and digest update

- Stages should be independently retryable.
- Regeneration is explicit and versioned.
- Editing a note must not silently mutate downstream action proposals.

### Model and Validation Strategy

- Use a strong general LLM initially for note enhancement, commitment extraction, and action drafting.
- All outputs must land in strict schemas before they become product objects.
- Deterministic validators own permissions, required fields, normalization, and execution gating.
- Silent mutation is allowed only for safe deterministic normalization.
- If critical fields are missing or ambiguous, the system should reject, downgrade to suggestion, or require user edit.

### Commitment Strategy

- Commitments are first-class and user-editable.
- Extraction prioritizes high precision over high recall.
- Ambiguity is represented directly in the schema rather than hidden.
- Commitment objects support owner, possible owner, due date, approximate date, missing date, evidence, and status.

### Action Strategy

The v1 action set is:

1. Personal reminder
2. Personal calendar block
3. Draft follow-up email
4. In-app task item
5. Meeting follow-up proposal

- Executable actions must come from explicit commitments.
- Lower-confidence inferred next steps belong in a separate suggestions lane.
- Review happens one card at a time.
- Approval triggers immediate execution.
- Undo should exist where provider semantics allow it.

### Provider and Execution Decisions

- Google Calendar personal blocks are executable after approval.
- Actions that affect other people remain draft-only in v1.
- Gmail is used for draft creation only; sending is out of scope for v1.
- In-app tasks are the primary task primitive in v1.
- Personal reminders are owned by Oatmeal in v1 and are surfaced through the in-app ledger plus desktop notification behavior.

### Memory, Search, and Chat

- Oatmeal builds visible, editable records for People, Companies, and Projects.
- Hard metadata can write automatically.
- Transcript-derived facts must be suggested, evidence-backed, and reviewable.
- Search must support both full text and structured retrieval.
- Chat can read and transform across meetings and memory.
- Chat can create draft action cards, but it cannot execute actions directly.

### Sharing

- Shared notes are private by default and view-only in v1.
- Shared recaps are generated from a separate share template derived from the canonical note.
- Raw transcript is not shown by default in the shared artifact.

### Personalization

- Personal learning is a first-class product capability.
- Adaptation should happen primarily at the per-user level.
- Template inference, repeated entity linking, naming conventions, and approval defaults should become more accurate over time.

### Metrics and Evaluation

The primary product metric is:

- Weekly active users who approve or execute at least one meeting-derived action

Supporting metrics include:

- Meetings captured
- Meeting processing success rate
- Action approval rate
- Action execution success rate
- Time from meeting end to first approved action
- Open-loop completion rate
- Daily digest revisit rate
- Manual correction rates for commitments and actions

### Proposed Major Modules

The product should be decomposed into deep modules with stable interfaces:

- Desktop meeting runtime: meeting detection, menubar state, capture lifecycle
- Local session store and sync manager: durable capture state, offline queue, upload lifecycle
- Meeting ingestion orchestrator: session intake and staged pipeline execution
- Note generation service: AI note enhancement and versioned note artifacts
- Commitment service: extraction, evidence linking, manual editing, versioning
- Action compiler: typed action generation from commitments plus confidence-state assignment
- Action execution adapters: internal reminders/tasks, Google Calendar, Gmail drafts
- Memory graph service: entity creation, merge/edit behavior, suggested fact workflow
- Retrieval layer: full-text and structured search over meetings, commitments, actions, and entities
- Share service: recap derivation and access control for shared artifacts
- Digest service: pending work prioritization and desktop surfacing

## Testing Decisions

### Testing Philosophy

Good tests should validate external behavior and product contracts, not implementation details. For Oatmeal, the key contracts are:

- Meeting state transitions are correct
- Processing stages create the expected user-visible artifacts
- Evidence links are preserved through the pipeline
- Approval and execution boundaries are enforced
- External provider adapters behave safely under success and failure conditions

### Modules to Test

- Desktop meeting runtime
- Local session store and sync manager
- Meeting ingestion orchestrator
- Note generation service
- Commitment service
- Action compiler
- Action execution adapters
- Memory graph service
- Retrieval layer
- Share service
- Digest service

### Test Types

- Behavior-focused unit tests for validators, schemas, state machines, and prioritization logic
- Fixture-driven pipeline tests that start from meeting inputs and assert on note, commitment, action, and memory outputs
- Contract tests for provider adapters using fakes/stubs around Google Calendar and Gmail behavior
- Desktop integration tests for capture lifecycle, meeting prompts, and menubar state transitions
- End-to-end acceptance tests for key user journeys such as Quick Note, scheduled meeting review, calendar-block approval, and email draft creation

### What Makes a Good Test Here

- It starts from user-visible input or a stable domain event
- It asserts on durable product behavior
- It avoids coupling to prompt wording that is not user-contractual
- It covers failure and retry paths for every provider-backed execution flow
- It verifies no unsafe action escapes the approval boundary

### Prior Art

This workspace does not yet contain an established test suite. The first tests should establish the product's acceptance style rather than follow local precedent.

## Out of Scope

- Meeting bots that join calls in v1
- Automatic outbound email sending
- Automatic scheduling with external attendees
- Full team co-editing and collaborative note ownership
- Deep CRM, ATS, or enterprise system writes
- Windows parity as a launch requirement
- Android or mobile-first capture
- Broad multilingual action fidelity at launch
- Numeric confidence scores in the UI
- Arbitrary chat-driven execution
- Regulated/high-risk market support as an initial target
