# Implementation plan

Turns documents 01–05 into buildable steps. The target is the vertical slice from the [implementation brief](05-codex.md): six cases, three locations, EN/NL, offline, with a debug APK. Where this document and 01–05 disagree, this one wins.

## 1. Verdict

The concept, scope limits and stack are sound. Two things block a direct build:

1. **The case data cannot be scored.** It has no wrong options, option IDs, response alternatives or weights.
2. **The placeholder scene does not show the clues.** The café drawing has no phone and no glance at the door, so a player cannot observe what the case asks about.

Both are resolved below (sections 3 and 4) and come first in the build order.

## 2. Verified toolchain

Checked with a throwaway app on the development machine: code generation, static analysis, an in-memory SQLite test and a debug APK build all succeeded.

| Item | Version |
|---|---|
| Flutter / Dart | 3.50.4 / 3.14.4 |
| Android SDK / JDK | platform 36, build-tools 36.1.0 / 25 (bundled with Android Studio) |
| flutter_riverpod | 3.5.0 |
| go_router | 18.2.1 |
| drift, drift_dev / drift_flutter | 2.36.0 / 0.3.1 |
| build_runner | 2.17.2 |
| flutter_svg | 2.6.0 |

- Material widgets come from the separate `material_ui` package in this Flutter version. Import `package:material_ui/material_ui.dart`.
- `video_player` and `just_audio` resolve and build, but are left out until real media exists. Flame and Rive are not needed.
- Not yet tested: a physical device, TalkBack itself, and CI on GitHub.

## 3. Gaps found and how to resolve them

| # | Problem | Resolution |
|---|---|---|
| 1 | Only `title` and `scene` are localizable; the other fields are plain English strings | Schema v2: every player-facing string is `{en, nl}` |
| 2 | Options have no IDs, so attempts and rubrics cannot refer to them | Stable ID per option, unique within its case |
| 3 | No distractors, one response per case, no weights | Author them for all six cases |
| 4 | All six cases share the same feedback text | Case-specific learning point plus feedback per option |
| 5 | Four scored dimensions, but only three input steps; nothing collects "context" | Add "What would help you find out?" to the interpretation screen |
| 6 | Every case lists the same three skills, while the art inventory expects five icons | Four skills, one per scored dimension; drop the fifth icon |
| 7 | Mastery uses unseen cases, but reviews are stored per case | Schedule reviews per skill, prefer an unseen case, and count only first attempts towards mastery |
| 8 | `attempts` lacks the rubric version that the scoring section requires, and any per-dimension result | Extend the table (section 5) |
| 9 | Both XP and case completion unlock cases | Case completion unlocks content; XP only drives rank. Cosmetics are deferred because no assets are planned |
| 10 | EN/NL is "day one" in the GDD but phase 2 in the roadmap | Build localization in from the first screen |
| 11 | No mockups for briefing, response, case list, progress or settings | Build them from the existing palette and components |
| 12 | Mockups use round radio marks for multi-select | Use checkboxes for multi-select and radios for single choice |
| 13 | "Tap clues" in the GDD, but a list in the mockup | The list is the accessible baseline; scene hotspots can come later |
| 14 | "Is definitely lying" is an obviously wrong option and brings in lie detection | Use realistic inferences such as "Is bored with the conversation" |
| 15 | Low contrast: button text on the dark end of the gradient is 4.11:1, Office label 4.15:1, card against background 1.21:1 | Lighten the gradient end, darken the label and outline interactive cards |

## 4. Core design

### Scene beats

Each scene is a still image plus an ordered list of short captioned beats, for example "They check their phone", "They look toward the door", "They check their phone again". Beats advance automatically or by tap, can be replayed, and are read by screen readers. With reduced motion they advance only by tap. Video can later replace the still without changing the case format.

### Case schema v2

```json
{
  "id": "case_001",
  "version": 2,
  "rubricVersion": 1,
  "location": "cafe",
  "asset": "placeholder_cafe",
  "title": { "en": "The Café Mystery", "nl": "..." },
  "briefing": { "en": "...", "nl": "..." },
  "beats": [{ "id": "b1", "text": { "en": "...", "nl": "..." } }],
  "observations": [
    { "id": "o1", "kind": "observed", "text": {}, "feedback": {} },
    { "id": "o3", "kind": "inference", "text": {}, "feedback": {} }
  ],
  "interpretations": [
    { "id": "i1", "kind": "plausible", "text": {}, "feedback": {} },
    { "id": "i4", "kind": "notEnoughInfo", "text": {}, "feedback": {} },
    { "id": "i5", "kind": "overclaim", "text": {}, "feedback": {} }
  ],
  "contextQuestions": [{ "id": "q1", "credit": 1.0, "text": {}, "feedback": {} }],
  "responses": [{ "id": "r1", "credit": 1.0, "text": {}, "feedback": {} }],
  "reveal": {},
  "learningPoint": {}
}
```

Empty objects stand for `{en, nl}` text. An observation may also have the kind `notShown`. Validation rejects duplicate or missing IDs, unknown kinds, credits other than 0, 0.5 or 1, missing translations, unknown assets, no observed clue, fewer than two plausible interpretations, and choice lists without a full-credit answer.

### Scoring, rubric version 1

| Dimension | Points | Rule |
|---|---|---|
| Observation | 40 | (observed picks − wrong picks) ÷ observed clues available, minimum 0 |
| Uncertainty | 25 | (plausible picks + "not enough information") ÷ 2, maximum 1, minus 0.5 per overclaim, minimum 0 |
| Context | 20 | credit of the chosen question |
| Response | 15 | credit of the chosen response |

Round each dimension half up, then add them. Worked example, to be used as a unit test: both café clues plus one inference = 20; "Waiting for someone" plus "Not enough information" = 25; best question = 20; half-credit response = 8; total **73**.

The debrief shows the reveal and feedback first, then points. Wording stays neutral and never says "wrong".

### Case flow

`idle → briefing → observing → selectingClues → interpreting → responding → feedback → complete`

- Replay is available from `selectingClues`, `interpreting` and `responding`. It keeps selections and returns to the step it was opened from.
- Submission happens once, on leaving `responding`. The attempt ID is created at the start of the case and is the primary key, so a double tap cannot store two attempts.
- Progress is saved at submission. Closing the app mid-case restarts that case.

## 5. Structure and storage

The Flutter app sits at the repository root and `plan/` stays as documentation.

```
lib/
  domain/        models, scoring, case state machine, review rules (pure Dart)
  data/          case loader and validator, Drift database, asset manifest
  application/   Riverpod providers and controllers
  presentation/  theme, router, shared widgets, one folder per screen
  l10n/          app_en.arb, app_nl.arb
assets/          content/cases.json, scenes/, manifest.json
test/  integration_test/  .github/workflows/
```

| Table | Columns |
|---|---|
| attempts | id, caseId, contentVersion, rubricVersion, completedAt, total, observation, uncertainty, context, response, selections (JSON), isFirstAttempt |
| skill_progress | skillId, evidenceCount, mastery, updatedAt |
| reviews | skillId, dueAt, intervalDays |
| settings | key, value |

- One transaction writes the attempt, skill progress and review together.
- Mastery is the average share of points over the last five first attempts.
- A skill below 70% is scheduled after 1 day, then 3, then 7; falling below 70% again resets it to 1. The share is that of the latest attempt, reviews fall due at the start of the local calendar day, and practising early leaves the schedule unchanged. The 70% threshold is an initial guess to tune in playtests.
- XP equals the best score per case, calculated from attempts and not stored. Ranks start at 0, 100, 200, 350 and 500 XP; these are initial values for six cases.
- One completed case in a location opens the next: café, then office, then park.

## 6. Build order

Each step ends with formatting, analysis and tests passing. Steps 1 to 7 are built; CI still has to run on GitHub for the first time.

| Step | Build | Done when |
|---|---|---|
| 1. Project setup | Flutter app, dependencies, lint rules, `.gitignore`, theme with corrected colours, EN/NL wiring | App starts on the emulator in both languages |
| 2. Content and scoring | Schema v2, validator, scoring, state machine, fully authored café case | 73-point example passes; broken content is rejected with a clear message; double submission is ignored |
| 3. First playable case | Briefing, scene beats, observation, interpretation, response and debrief screens | The Café Mystery can be played start to finish |
| 4. Saved progress | Drift tables, attempts, mastery, review dates | Progress survives a restart |
| 5. Full slice | Home, city map, case list, progress and settings; the other five cases | All six cases are playable; locations unlock through completion |
| 6. Languages and accessibility | Dutch text, text scaling to 200%, screen reader labels, reduced motion, 48 dp targets | No overflow at 200% in either language; no clue depends on colour |
| 7. Delivery | CI, integration test, asset manifest check, README, debug APK | CI is green; a case can be completed in airplane mode |

Step 3 is the first useful review point: check whether the loop is fun and clear before authoring five more cases.

The home screen's "Daily challenge" tile stays hidden until daily practice exists.

## 7. After the slice

The MVP adds six more cases, daily practice, a review screen, achievements, audio, real scene art and release signing. Set a size budget before producing the 12 video clips, and measure a release build first. Modes other than the core loop, branching conversations and the hotel, conference room and station stay in phase 4.

**Needs people, not code:** a psychology educator reviewing all cases, a Dutch speaker reviewing translations, five to ten playtesters, a check on the HumanLens name, and approval of generated art and its licences. Until reviewed, content keeps its draft status.

## 8. Risks

| Risk | Response |
|---|---|
| Captions give away the observations | Accept for the slice; test with players and reword or add visual-only cues with accessible descriptions |
| Players tick everything | Wrong picks cancel correct ones in observation; overclaims reduce uncertainty |
| "Not enough information" becomes a safe default | On its own it earns half the uncertainty points |
| Art production delays the app | The app depends only on the asset manifest, so placeholders can ship in every step |

## 9. Repository rules

- Commit messages, code and documents contain no personal details, local paths or tool attribution.
- Commits use a non-personal name and a GitHub no-reply address, set for this repository only.
- No analytics, accounts, cloud services or camera permission. The release manifest does not request internet access.

## 10. Decision needed

**Application ID.** Proposed: `com.itflyingstart.humanlens`. It cannot change after a Play Store release, so confirm it before publishing. It does not block steps 1–7.
