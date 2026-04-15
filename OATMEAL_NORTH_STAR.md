# Oatmeal North Star Product Spec

## Document Status

- Status: Draft north-star spec
- Product: Oatmeal
- Date: 2026-04-15
- Scope: Product direction and v1 requirements based on decisions made so far

## Product Thesis

Oatmeal is a bot-free, Mac-first meeting copilot that turns meetings into trustworthy follow-through.

The product is not primarily a transcription tool, a meeting bot, or a generic AI agent. It is a personal system for:

1. Capturing meetings with low social friction
2. Producing high-quality structured notes
3. Extracting explicit commitments with high precision
4. Turning those commitments into typed, reviewable actions
5. Executing approved actions safely inside the user's workflow
6. Tracking open loops across meetings, people, companies, and projects

The core promise is:

`capture -> structure -> extract commitments -> propose actions -> user approves -> execute -> track outcomes`

## Product Positioning

Oatmeal sits between two existing product models:

- The operational meeting assistant model: strong recording, scheduling context, reminders, and integrations
- The personal AI notepad model: strong UX, low-friction capture, and user-authored notes

Oatmeal should combine:

- The bot-free, user-note-first feel of the best AI notepad products
- The workflow plumbing of mature meeting assistants
- A new action layer that converts meetings into trustworthy follow-through

Oatmeal should win on meeting-to-action reliability, not on summaries alone.

## Target User and Launch ICP

### Primary User

An individual professional who owns their own calendar and spends large parts of the week in meetings.

### Launch ICP

- Founders
- Product managers
- Agency and client-service leads

These users are the best fit for the initial action set:

- Personal reminders
- Personal calendar blocks
- Draft follow-up emails
- In-app tasks
- Meeting follow-up proposals

### Users Explicitly Not Targeted in v1

- Regulated/high-risk environments such as healthcare, therapy, privileged legal work, or similarly sensitive workflows
- Team-wide deployment as the primary use case
- Users who need deep CRM/ATS/system-of-record writes from day one

## Product Principles

1. Bot-free by default
2. User-note-first, transcript-grounded
3. Approval-first for actions
4. High precision over high recall
5. One canonical meeting record
6. Explicit trust boundaries
7. Personal-first, team-capable later
8. Native desktop quality over cross-platform breadth
9. Typed actions over open-ended agents
10. Privacy posture centered on no raw audio retention by default

## Goals

### Primary Goal

Make it normal for a user to leave a meeting and approve one or more useful, correct follow-through actions within minutes.

### Success Conditions for v1

- The user completes a real meeting in Oatmeal
- Oatmeal automatically generates a strong note and a compact set of high-confidence action cards
- The user approves at least one action
- A real effect appears in the user's workflow, such as a reminder or personal calendar block
- The user returns because Oatmeal helps them manage open loops from meetings over time

## Non-Goals for v1

- General-purpose autonomous agent behavior
- Full team collaboration and co-editing
- Full outbound communication automation
- Bot-based meeting attendance
- Windows and web capture parity
- Enterprise admin breadth as a launch requirement
- Multilingual full-fidelity actioning as a launch promise

## Core Product Experience

### Core Loop

1. Oatmeal detects that the user likely joined a supported meeting
2. Oatmeal prompts the user to start capture
3. The user records the meeting and optionally takes rough notes
4. When the meeting ends, Oatmeal automatically generates:
   - AI-enhanced notes
   - Explicit commitments
   - Typed action candidates
   - Memory suggestions where applicable
5. The user reviews the meeting note
6. The user approves or edits actions one by one
7. Oatmeal executes safe actions immediately after approval
8. Oatmeal tracks those actions and unresolved commitments over time

### North-Star Activation Moment

Within the first 24 hours, a user should:

1. Record a real meeting
2. Receive a useful note plus 2-4 grounded actions
3. Approve at least one action
4. See a real result in Google Calendar or the in-app task system

## Platform Strategy

### Desktop

- Mac-first native desktop app
- Built in Swift/SwiftUI
- Resident app with strong menubar presence
- Native handling for audio capture, permissions, notifications, shortcuts, and meeting detection

### Web

- Lightweight viewing and sharing surface later
- Not the primary capture surface

### Mobile

- Not a launch requirement

## Capture Model

### Recording Posture

- Bot-free local recording by default
- No meeting bot joins in v1
- Oatmeal should feel like a private meeting notepad, not a surveillance participant

### Meeting Detection

Oatmeal should detect likely meeting starts using:

- Supported conferencing app context
- Meeting URLs and meeting metadata where available
- Window titles and foreground app context
- Microphone and system-audio signals as supporting context
- Google Calendar context to improve meeting labeling and reduce false positives

### Supported Detection Scope in v1

- Google Meet
- Zoom
- Microsoft Teams

### Prompting Model

- Real-time contextual prompt when a likely meeting starts
- The prompt should resemble: start Oatmeal for this meeting?
- Recording still requires explicit user action

### Ad Hoc Capture

- Quick Note is a first-class entry point
- Quick Note supports ad hoc meetings, spontaneous calls, and in-person conversations
- Quick Note runs through the same post-meeting note and action pipeline if enough context is available

### Offline Support

- Local capture must work offline
- Upload and cloud processing can be deferred until connectivity resumes
- Local session data must be durable until successful sync and processing complete

## Privacy and Consent

### Consent Posture

- Recording state must always be clearly visible
- The UI should show active meeting name, elapsed time, and capture state
- The user must be able to stop capture at any time
- The app should offer a one-click consent aid, such as copyable or shareable consent text

### Data Retention

- Raw audio is deleted by default after processing
- Full transcript text is retained by default
- Transcript retention should be configurable globally
- Per-meeting override should exist for sensitive meetings

### Data Artifact Stack

Long-term artifacts for a meeting are:

- Canonical AI note
- Commitments
- Action candidates and execution history
- Full transcript
- No raw audio by default

## Note Model

### Note Philosophy

The product is user-note-first with transcript grounding.

The note model has three layers:

1. Raw user notes
2. AI-enhanced note
3. Transcript-backed evidence

The transcript is not the main surface. It exists to support trust, verification, regeneration, and search.

### Canonical Record

- Each meeting has one canonical note record
- Different outputs are views or derivatives of that canonical record
- There should not be multiple competing canonical notes per meeting

### Templates

Templates are part of the intelligence layer, not just formatting.

Templates should influence:

- Note structure
- Commitment extraction
- Action generation
- Shareable recap shape

Template selection should be:

- Automatically inferred where possible
- User-overridable
- Influenced by meeting title, attendees, series history, and prior user choices

## Post-Meeting Processing Pipeline

Oatmeal should automatically start processing after the meeting ends.

The processing pipeline should be staged and versioned:

1. Transcription and segmentation
2. AI note enhancement
3. Commitment extraction
4. Action candidate generation
5. Validation and deduplication
6. Memory suggestion generation
7. Indexing and digest updates

### Pipeline Requirements

- Stages should be discrete, observable, and retryable
- The architecture should be event-driven, not a monolithic job
- Regeneration should be explicit and versioned
- Editing a note must not silently mutate action proposals in the background

### Model Strategy

- Use a strong general LLM initially for interpretation-heavy stages
- Wrap outputs in strict schemas and deterministic validators
- Use rules for permissions, type safety, evidence requirements, and execution boundaries
- Allow only safe deterministic normalization silently
- Reject or require edit when critical fields are missing or ambiguous

## Commitments

### Role in the Product

Commitments are first-class objects and the semantic bridge between notes and actions.

### Commitment UX

Users must be able to:

- Review extracted commitments
- Edit them directly
- Delete them
- Add commitments manually
- Promote them into one or more actions

### Commitment Schema

Commitments must support ambiguity honestly, including:

- Owner
- Possible owner
- Due date
- Approximate date
- Missing date
- Status
- Confidence/state
- Linked evidence

### Precision Policy

- Optimize for high precision over high recall
- Favor omission over hallucinated commitments

## Actions

### Action Philosophy

Oatmeal should not expose a general arbitrary-acting agent in v1.

Instead, it should compile meeting evidence into a small set of typed, reviewable operations with strict schemas.

### v1 Action Types

1. Personal reminder
2. Personal calendar block
3. Draft follow-up email
4. In-app task item
5. Meeting follow-up proposal for events involving other people

### Execution Model

- Approval-first
- One card at a time
- Approval triggers execution immediately
- Undo where supported
- Edit-forward when undo is not possible

### Action Safety Boundary

Actions that affect only the user's own workflow can execute after approval:

- Personal reminder
- Personal calendar block
- In-app task item

Actions that affect other people should remain draft/proposal artifacts in v1:

- Draft follow-up email
- Meeting proposal involving external attendees

### Explicit vs Inferred

- Executable actions should come from explicit commitments only
- Lower-confidence or inferred next steps should appear in a separate suggestions section
- Suggestions are non-executable until converted by the user

### Review UX

The review system should use:

- A shared action framework
- Type-specific fields and validators
- Evidence plus interpretation for every action card

Action confidence should appear as product states, not raw scores:

- Ready to approve
- Needs review
- Suggestion

### Missing Fields

Action schemas must support incomplete drafts, such as:

- Missing due date
- Missing recipient
- Ambiguous owner

Users should resolve those fields during review before approval.

## Email Behavior

### Gmail Integration

- Google Calendar is part of primary onboarding
- Gmail permissions are requested only at first relevant use

### Email Drafting Rules

- Follow-up emails are draft-only in v1
- Outbound email should not be sent automatically
- Default tone should be generic professional
- Optional tone presets can exist, such as brief, warm, or direct
- Style learning from past email is out of scope for v1

## Calendar and Reminder Behavior

### Calendar Scope

- Google Workspace-first in v1
- Google Calendar is the primary calendar system

### Scheduling Boundary

- Oatmeal can create events unilaterally only on the user's own calendar with no external attendees
- If other people are involved, Oatmeal should prepare a proposal or draft instead

### Relative Commitments

- Explicit dates and times can generate executable actions
- Relative or ambiguous commitments should become suggestions or editable drafts until clarified

## In-App Task System

### Why It Exists

Oatmeal needs its own action ledger and task primitive to preserve:

- Provenance
- Approval state
- Execution state
- Open-loop tracking
- Links back to meeting evidence

### v1 Behavior

- In-app tasks are a primary action type
- External task-system integrations are not required in v1
- Sync to external systems can come later

## Action Ledger and Lifecycle

Oatmeal must be the internal system of record for commitments and action state.

### Object Chain

`meeting -> evidence spans -> commitments -> action candidates -> execution records`

### Action States

Suggested minimum states:

- Proposed
- Needs review
- Approved
- Executed
- Rejected
- Failed
- Scheduled
- Created
- Done
- Stale

### Completion Model

- Track open loops until completion
- Support manual completion
- Infer narrow, objective state changes from artifacts Oatmeal created where possible

## Cross-Meeting Memory

### Memory Strategy

Oatmeal should build lightweight, visible memory across meetings.

### Core Record Types

- People
- Companies
- Projects

### Memory Behavior

- Records should be auto-created from calendar, email, meeting, and transcript context where possible
- Users must be able to edit, merge, and correct records
- Memory should be visible, not hidden entirely inside retrieval

### Automatic vs Suggested Memory Updates

Automatic updates are acceptable for hard metadata:

- Name
- Email
- Domain
- Meeting attendance
- Recurring meeting membership

Transcript-derived facts should be suggestions, not silent writes:

- Responsibilities
- Preferences
- Risks
- Timelines
- Open issues

Each suggested fact should include:

- Evidence
- Confidence/state
- Edit and merge controls

## Chat and Querying

### Chat Scope

Oatmeal should support chat with:

- Meetings
- Notes
- Commitments
- Actions
- People
- Companies
- Projects

### Chat Boundaries

- Chat is a read and draft surface
- Chat should not execute actions directly
- Chat can create draft action cards that enter the normal approval system

### Key Query Capabilities

The system should answer questions such as:

- What commitments are still open with Acme?
- What did I promise Alex last week?
- Which follow-ups have I not approved yet?
- Where did pricing concerns come up this month?

### Search

Search must support:

- Full-text search across notes and transcripts
- Structured search across commitments, actions, people, companies, and projects

## Sharing

### Shareable Notes

Oatmeal should support shareable meeting recaps in v1.

### Sharing Model

- Private by default
- View-only in v1
- Share AI-enhanced notes and curated next steps
- Do not expose raw transcript by default

### Share Artifact Design

The shareable recap should be a separate derivative of the canonical note using a dedicated share template.

It should be able to omit:

- Private reminders
- Internal notes
- Sensitive evidence
- User-only action details

## Menubar and Desktop UX

### Menubar Role

The menubar should act as a control tower for:

- Upcoming or active meeting detection
- Recording status
- Post-meeting pending reviews
- Quick access to current or recent meetings
- Daily digest entry point

### Quick Triage

Menubar quick triage should exist for:

- Seeing pending actions
- Jumping into the full meeting note
- Approving only the simplest safe actions if the UX is strong enough

## Daily Digest

### Purpose

The digest is a safety net and catch-up mechanism, not the primary review surface.

### Primary Review Surface

- Each meeting note is the primary location for action review
- Actions are best understood next to meeting context and evidence

### Digest Organization

The digest should prioritize:

1. Overdue or unapproved items
2. New commitments from recent meetings
3. Lower-priority suggestions

Grouping context should still show:

- Originating meeting
- Linked people
- Linked company
- Linked project

### Delivery

- Desktop-first in v1
- Optional email digest can come later

## Onboarding

### Onboarding Model

- Single onboarding flow
- Lightweight personalization via defaults, not hard segmentation

### Required Core Step

- Connect Google Calendar

### Optional Escape Hatch

- Quick Note mode without calendar connection, with degraded context quality

### Personalization

- Allow one lightweight role/use-case prompt if helpful
- Prefer inferred defaults over heavy upfront segmentation

## Personalization and Learning

### Product-Level Learning

Oatmeal should adapt primarily at the personal user level.

Examples:

- Preferred templates
- Repeated meeting naming patterns
- Default reminder style
- Common projects and people links
- Approval habits

### Aggregate Learning

- Aggregate model-quality learning can exist behind the scenes
- The user-facing product should feel personally adaptive, not globally shaped by other users in opaque ways

## Speaker Resolution

### Goal

Map transcript speakers to real attendees where possible.

### Inputs

- Calendar attendees
- Meeting history
- User corrections
- Recurring series context

### UX

- Allow uncertainty
- Keep mappings editable
- Avoid pretending false certainty

## Notification Strategy

### Immediate Post-Meeting

- Automatic generation runs in the background after the meeting ends
- The user should be notified that notes and actions are ready

### Digest

- Daily digest exists as a secondary catch-up surface
- The digest should prioritize attention, not archival completeness

## Metrics

### North-Star Product Metric

Weekly active users who approve or execute at least one meeting-derived action.

### Supporting Metrics

- Meetings recorded per active user
- Meetings successfully processed
- Action approval rate
- Action execution success rate
- Open-loop completion rate
- Time from meeting end to first approved action
- Digest revisit rate
- Regeneration rate
- Manual edit rate on commitments and actions

## Technical Architecture

### High-Level Split

Desktop app responsibilities:

- Meeting detection
- Audio capture
- Local preprocessing
- Local session storage
- Menubar UX
- Notification handling

Backend responsibilities:

- Ingestion pipeline
- Transcription orchestration
- Note generation
- Commitment extraction
- Action generation
- Validation
- Memory suggestion generation
- Indexing
- Querying
- Digest computation
- Integration execution and sync

### Integration Philosophy

- Start Google-first
- Use progressive OAuth scope expansion
- Treat integrations as product primitives, not an integrations gallery

## Suggested Core Domain Model

### Meeting

- Canonical note
- Raw notes
- Transcript
- Template
- Attendees
- Linked people/companies/projects
- Share artifact

### Commitment

- Text
- Owner or possible owner
- Due date or approximate date
- Status
- Evidence spans
- Source meeting

### ActionCandidate

- Type
- Structured fields
- Linked commitment
- Approval state
- Execution state
- Evidence plus interpretation

### ExecutionRecord

- Provider
- Request payload summary
- Result state
- Undo capability
- Timestamps

### Entity Records

- Person
- Company
- Project

### SuggestedFact

- Entity target
- Fact type
- Value
- Evidence
- Review state

## User Stories

1. As a founder, I want Oatmeal to detect that I joined a meeting and prompt me to start capture, so that I do not miss important meetings through manual friction.
2. As a PM, I want to take rough notes during a meeting, so that Oatmeal can preserve my own framing instead of replacing it.
3. As an agency lead, I want Oatmeal to automatically generate a structured note when the meeting ends, so that I do not need to summarize from scratch.
4. As a user, I want commitments extracted with high precision, so that I can trust the review queue.
5. As a user, I want each action proposal to show evidence and a short interpretation, so that I understand why it was proposed.
6. As a user, I want to approve actions one by one, so that I stay in control.
7. As a user, I want safe actions to execute immediately after approval, so that follow-through happens while context is fresh.
8. As a user, I want external communications to stay draft-only, so that Oatmeal does not send something incorrect on my behalf.
9. As a user, I want to edit action cards before approval, so that I can resolve missing or ambiguous details.
10. As a user, I want to add commitments or actions manually, so that Oatmeal remains useful when extraction is incomplete.
11. As a user, I want reminders and personal calendar blocks created from meetings, so that my own commitments enter my workflow immediately.
12. As a user, I want shared meeting recaps that omit internal details, so that I can distribute clear summaries without exposing my private workspace.
13. As a user, I want a Quick Note path for ad hoc conversations, so that the product is useful beyond calendar meetings.
14. As a user, I want offline capture, so that Oatmeal remains dependable in poor connectivity conditions.
15. As a user, I want to search not just notes, but also open commitments and actions, so that Oatmeal becomes a reliable memory system.
16. As a user, I want to ask what I promised a person or company, so that I can prepare for follow-up meetings quickly.
17. As a user, I want People, Companies, and Projects to be visible and editable, so that cross-meeting memory stays accurate.
18. As a user, I want transcript speaker labels mapped to real attendees when possible, so that ownership and evidence are easier to understand.
19. As a user, I want transcript retention controls, so that I can apply stricter privacy to sensitive meetings.
20. As a user, I want the menubar to show pending reviews and active recording state, so that Oatmeal stays ambient and easy to re-enter.
21. As a user, I want a daily digest of unresolved meeting follow-through, so that nothing falls through the cracks if I skip immediate review.
22. As a user, I want Oatmeal to track open loops until they are complete, so that it helps with outcomes, not just note generation.
23. As a user, I want chat to draft actions without executing them, so that I can use natural language without weakening the approval boundary.
24. As a user, I want regeneration of commitments and actions to be explicit and versioned, so that edits do not silently change what the product is asking me to approve.
25. As a user, I want the product to learn my templates and defaults over time, so that setup effort declines as trust grows.

## Launch Scope Summary

### In Scope for v1

- Mac-first Swift/SwiftUI desktop app
- Bot-free local capture
- Meeting detection for Google Meet, Zoom, and Teams
- Google Calendar-first onboarding
- Quick Note
- Automatic post-meeting note generation
- First-class commitments
- Typed action review and approval
- Personal reminders
- Personal calendar blocks
- Draft follow-up emails
- In-app tasks
- Follow-up proposals for shared scheduling
- Cross-meeting memory records
- Chat over meetings and memory
- Shareable view-only recaps
- Menubar quick triage
- Desktop daily digest
- Offline capture with deferred sync

### Explicitly Out of Scope for v1

- Bot attendance in meetings
- Full team co-editing
- Automatic email sending
- Actions executed directly from chat
- Windows-first parity
- Android support
- Enterprise-heavy admin controls as a launch blocker
- CRM writes as a core launch capability
- Broad multilingual actioning
- Numeric confidence UI
- Arbitrary autonomous agents

## Open Questions Deferred

The following areas were intentionally not finalized in this document and can be resolved later:

- Whether certain meetings can be marked as note-only or no-action mode
- Exact packaging of free vs paid feature access
- Detailed share permissions beyond view-only recaps
- Timing and surface for external task-system sync
- Enterprise controls and audit posture beyond core privacy requirements

## Summary

Oatmeal should launch as a personal, bot-free meeting workspace that is judged primarily on one thing:

Can it turn real meetings into correct, useful follow-through that the user trusts enough to approve repeatedly?

If the answer is yes, note quality, memory, chat, and sharing all compound into a strong product. If the answer is no, the product collapses into another meeting notes app.
