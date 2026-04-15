# Oatmeal v1 Implementation Issue Breakdown

## Document Status

- Status: Draft vertical-slice breakdown
- Parent PRD: `OATMEAL_PRD_V1.md`
- Date: 2026-04-15

## Notes

- These are proposed implementation issues, not GitHub issues yet.
- Each slice is a thin end-to-end path through desktop UX, domain objects, backend processing, and test coverage.
- The goal is to make every completed slice demoable on its own.

## Proposed Slices

### 1. Quick Note End-to-End Tracer Bullet

- Title: Quick Note End-to-End Tracer Bullet
- Type: AFK
- Blocked by: None - can start immediately
- User stories covered: 3, 4, 5, 6, 7

#### What to Build

Implement the first complete Oatmeal path: the user launches a Quick Note, starts and stops local capture, the session syncs to the backend, transcription completes, and the user sees a canonical meeting record with raw notes and an AI-enhanced note.

#### Acceptance Criteria

- The user can create a Quick Note without calendar context.
- The desktop app shows active recording state and allows explicit start and stop.
- A completed Quick Note session is uploaded or queued for upload safely.
- The backend processes the session into a transcript and AI-enhanced note.
- The user can reopen the Quick Note and view the generated note.
- The slice includes end-to-end automated coverage for the Quick Note happy path.

### 2. Calendar-Connected Meeting Shell

- Title: Calendar-Connected Meeting Shell
- Type: AFK
- Blocked by: None - can start immediately
- User stories covered: 1, 2, 9, 31

#### What to Build

Add Google Calendar onboarding, upcoming-meeting surfaces, canonical meeting creation from calendar context, and a menubar entry point for scheduled meetings.

#### Acceptance Criteria

- The user can connect Google Calendar during onboarding.
- Upcoming meetings appear in the app and menubar with title and attendee context.
- Starting a scheduled meeting creates or opens the correct canonical meeting record.
- The meeting shell stores inferred template and attendee metadata.
- The slice includes tests for onboarding, meeting hydration, and canonical meeting creation.

### 3. Supported-App Detection Prompt

- Title: Supported-App Detection Prompt
- Type: AFK
- Blocked by: 2
- User stories covered: 1, 5, 31

#### What to Build

Detect likely meeting starts for Google Meet, Zoom, and Microsoft Teams and show a contextual start prompt tied to the scheduled meeting shell when possible.

#### Acceptance Criteria

- Oatmeal detects likely meeting start context for the supported apps.
- The user sees a contextual prompt to start Oatmeal rather than silent capture.
- Accepting the prompt opens the correct meeting and starts capture.
- Detection false positives can be dismissed without leaving orphaned meeting state.
- The slice includes tests for supported-app detection state transitions and prompt behavior.

### 4. Versioned Notes and Commitment Review

- Title: Versioned Notes and Commitment Review
- Type: AFK
- Blocked by: 1
- User stories covered: 8, 10, 11, 26

#### What to Build

Introduce versioned note artifacts, explicit commitments, evidence links, and a meeting review surface where commitments can be added, edited, deleted, and regenerated deliberately.

#### Acceptance Criteria

- Each processed meeting stores versioned note and commitment artifacts.
- Commitments appear as first-class objects in the review UI.
- Every commitment can reveal evidence spans from the transcript.
- The user can add, edit, and delete commitments manually.
- Regeneration is explicit and does not silently overwrite approved downstream actions.
- The slice includes tests for versioning, evidence linkage, and commitment editing behavior.

### 5. Internal Reminder and Task Action Slice

- Title: Internal Reminder and Task Action Slice
- Type: AFK
- Blocked by: 4
- User stories covered: 12, 13, 17, 18, 19

#### What to Build

Generate typed action cards for internal reminders and in-app tasks from commitments, allow one-by-one approval, execute immediately after approval, and track lifecycle state in the action ledger.

#### Acceptance Criteria

- Eligible commitments generate reminder and task action cards.
- Actions render evidence plus interpretation and allow field edits before approval.
- Approval executes the internal action immediately and records execution state.
- Undo or edit-forward behavior is available according to the action type.
- Open tasks and reminders remain visible in the meeting and ledger views.
- The slice includes tests for action compilation, approval gating, execution, and state transitions.

### 6. Google Calendar Personal Block Execution

- Title: Google Calendar Personal Block Execution
- Type: AFK
- Blocked by: 2, 4
- User stories covered: 12, 14, 17, 18, 19

#### What to Build

Generate personal calendar block proposals from commitments, allow review and approval, create the event on the user's Google Calendar, and record provider-backed execution state plus undo where possible.

#### Acceptance Criteria

- Calendar-block action cards are generated only when required fields are sufficient.
- Approval creates a personal event on the user's calendar with no external attendees.
- The resulting event is linked back to the originating action record.
- The user can undo the created block when provider semantics permit it.
- Failed provider execution leaves the action in a clear recoverable state.
- The slice includes tests for Google Calendar adapter behavior and safety rules.

### 7. Gmail Draft Follow-Up Slice

- Title: Gmail Draft Follow-Up Slice
- Type: AFK
- Blocked by: 2, 4
- User stories covered: 12, 15, 16, 17, 18, 25

#### What to Build

Add draft follow-up email generation plus meeting follow-up proposals, request Gmail permission only on first relevant use, and create Gmail drafts without sending them.

#### Acceptance Criteria

- The user is prompted for Gmail permission only when approving a draft email action.
- Draft email cards include editable recipients, subject, and body.
- Approval creates a Gmail draft and stores execution state in the ledger.
- No action in this slice sends email automatically.
- Shared-attendee follow-up proposals remain draft-only and never create calendar events directly.
- The slice includes tests for progressive auth, draft creation, and no-send guarantees.

### 8. Desktop Daily Digest and Menubar Triage

- Title: Desktop Daily Digest and Menubar Triage
- Type: AFK
- Blocked by: 5, 6, 7
- User stories covered: 19, 31, 32

#### What to Build

Create a desktop-first digest of pending follow-through and a menubar triage surface for active meetings and unresolved actions.

#### Acceptance Criteria

- The menubar shows pending post-meeting work and active meeting state.
- The daily digest prioritizes overdue or unapproved work above new low-priority items.
- Every digest item links back to the originating meeting and related entity context.
- The user can open the full review flow from digest or menubar surfaces.
- The slice includes tests for digest prioritization and menubar state updates.

### 9. Shareable View-Only Recap Slice

- Title: Shareable View-Only Recap Slice
- Type: AFK
- Blocked by: 4
- User stories covered: 24

#### What to Build

Generate a separate share artifact from the canonical note using a share template and make it available as a view-only recap that omits private internals by default.

#### Acceptance Criteria

- The shared recap is derived from the canonical note but stored as a separate artifact.
- Private reminders, internal comments, and raw transcript are excluded by default.
- The shared artifact is view-only.
- Regenerating the internal note does not silently rewrite an already shared recap without explicit user action.
- The slice includes tests for share filtering and recap generation behavior.

### 10. Entity Memory Graph Slice

- Title: Entity Memory Graph Slice
- Type: AFK
- Blocked by: 2, 4
- User stories covered: 20, 21, 28, 30

#### What to Build

Auto-create People, Companies, and Projects records from meeting context, attach meetings and commitments to those records, resolve speakers where possible, and allow user correction and merge behavior.

#### Acceptance Criteria

- The system creates entity records from calendar and meeting context.
- Meetings can be linked and relinked to people, companies, and projects.
- Speaker labels can map to real attendees where sufficient evidence exists.
- Users can edit and merge records when entity inference is wrong.
- Transcript-derived facts enter the system as suggested facts rather than silent writes.
- The slice includes tests for entity creation, merge behavior, and suggested-fact gating.

### 11. Cross-Meeting Search and Chat Slice

- Title: Cross-Meeting Search and Chat Slice
- Type: AFK
- Blocked by: 5, 10
- User stories covered: 22, 23, 29

#### What to Build

Support full-text and structured retrieval across meetings, commitments, actions, and entity records, and expose a chat surface that can answer questions and create draft action cards without executing them.

#### Acceptance Criteria

- Users can query open commitments, prior promises, and unresolved work across meetings.
- Search supports both full-text and structured filters over typed objects.
- Chat answers are backed by linked meetings and artifacts.
- Chat can create draft action cards that enter the normal approval queue.
- Chat cannot execute actions directly.
- The slice includes tests for retrieval accuracy, action-draft creation, and execution-boundary enforcement.

### 12. Template Inference and Personal Defaults Slice

- Title: Template Inference and Personal Defaults Slice
- Type: AFK
- Blocked by: 2, 4, 10
- User stories covered: 9, 30

#### What to Build

Infer note templates from meeting context and prior usage, allow fast override, and start adapting repeated defaults at the user level.

#### Acceptance Criteria

- A likely template is inferred for scheduled meetings before processing.
- The user can override the inferred template quickly.
- Template choice affects note structure and extraction behavior.
- Repeated user overrides improve future default selection.
- The slice includes tests for template inference behavior and override learning.

### 13. Offline Capture and Recovery Hardening

- Title: Offline Capture and Recovery Hardening
- Type: AFK
- Blocked by: 1
- User stories covered: 6

#### What to Build

Harden the local session store, resumable upload, and retry behavior so Oatmeal remains trustworthy when connectivity or processing fails.

#### Acceptance Criteria

- A locally captured meeting survives app restart before sync.
- Upload resumes cleanly after connectivity interruption.
- Failed backend processing leaves a recoverable session state visible to the user.
- The system avoids duplicate canonical meetings for the same recovered session.
- The slice includes tests for crash recovery, retry behavior, and duplicate protection.

### 14. Privacy and Retention Controls Slice

- Title: Privacy and Retention Controls Slice
- Type: AFK
- Blocked by: 1, 4
- User stories covered: 27

#### What to Build

Add global transcript-retention settings, per-meeting retention override, and the product controls needed to honor the no-raw-audio-default posture consistently.

#### Acceptance Criteria

- Raw audio is deleted by default after successful processing.
- The user can configure transcript retention globally.
- A meeting can be assigned a stricter retention setting than the global default.
- Transcript and derived artifact visibility respect the selected retention mode.
- The slice includes tests for retention enforcement and per-meeting override behavior.

## Suggested Delivery Order

1. Quick Note End-to-End Tracer Bullet
2. Calendar-Connected Meeting Shell
3. Supported-App Detection Prompt
4. Versioned Notes and Commitment Review
5. Internal Reminder and Task Action Slice
6. Google Calendar Personal Block Execution
7. Gmail Draft Follow-Up Slice
8. Desktop Daily Digest and Menubar Triage
9. Shareable View-Only Recap Slice
10. Entity Memory Graph Slice
11. Cross-Meeting Search and Chat Slice
12. Template Inference and Personal Defaults Slice
13. Offline Capture and Recovery Hardening
14. Privacy and Retention Controls Slice

## Rationale

The ordering prioritizes:

- One narrow end-to-end tracer bullet early
- The core meeting-to-action loop before memory and sharing breadth
- Internal execution paths before provider-backed external drafts
- Platform trust and resilience before broader intelligence features
