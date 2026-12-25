# Architecture

## Proposed stack
Flutter/Dart UI; Riverpod for state; go_router for navigation; Drift/SQLite for local progress; Flutter localization (ARB); Flame only if animated scene interactions justify it. Use ordinary Flutter widgets for menus and dialogue. Rive or pre-rendered video are optional, subject to licensing and performance checks.

## Modules
- presentation: screens, accessible controls, scene player
- domain: Case, Scene, Clue, Choice, Rubric, Attempt, Skill, ReviewSchedule
- application: case runner, scoring, progression, review scheduler
- data: bundled JSON content, Drift progress repository, asset manifest
- assets: scenes, characters, audio, captions, UI

## Data flow
Bundled case → case runner → observation selection → interpretation → response → rubric → feedback → local attempt → progress and review schedule.

## State machine
idle → briefing → observing → selectingClues → interpreting → responding → feedback → complete. Replay returns to observing without losing selections; persist at case boundaries. Guard against duplicate submissions.

## Storage
Tables: attempts(id, caseId, contentVersion, completedAt, score); skill_progress(skillId, evidenceCount, mastery, updatedAt); reviews(caseId, dueAt, interval); settings(key, value). Use migrations and transactional writes. Store no personal photos or recordings.

## Scoring
Use deterministic authored rubric; normalize each dimension to its weight. A clue must be observed, not inferred. Accept multiple interpretations; never use a generative model as sole judge. Calculate mastery from recent unseen cases; keep rubric version with attempts.

## Content delivery
Bundle versioned JSON and assets in the app. Validate IDs, references, translations and missing assets in CI. Optional later: signed content packs, explicit opt-in telemetry, no raw personal data. No backend needed for MVP.

## Testing
Unit-test scoring, state transitions and review dates; widget-test accessibility and localization; integration-test offline case completion and restart. Profile on a mid-range Android device, with compressed media and bounded memory.
