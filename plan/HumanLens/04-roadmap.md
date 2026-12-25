# Roadmap

## Phase 1 — prototype
Create Flutter shell, navigation, local data model, one playable case, scoring and feedback. Use the SVG concepts as visual direction.

## Phase 2 — vertical slice
Three locations, four characters, six cases, replay and clue selection, progress persistence, EN/NL localization. Test with five to ten players; observe whether feedback is understood.

## Phase 3 — MVP
Twelve reviewed cases, daily practice, spaced review, achievements, accessible settings, offline operation, audio/captions and polished art. Validate on several Android screen sizes.

## Phase 4 — expansion
Branching conversations, more locations and case packs, adaptive difficulty and optional on-device analytics. Add only after the learning loop is validated.

## Acceptance criteria
- A new player can complete a case without instructions from a developer.
- More than one plausible interpretation is accepted where appropriate.
- Progress survives app restart; airplane-mode play works.
- Every case has EN/NL content, captions and feedback.
- Text scaling and screen reader navigation work; no colour-only clues.
- Content is reviewed for bias and unsupported psychology claims.
- Android build, tests and asset validation pass in CI.

## Validation
Track completion, feedback comprehension, transfer to unseen cases and user enjoyment in voluntary playtests. Do not equate game scores with real-world ability.
