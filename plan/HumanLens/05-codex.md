# Codex implementation brief

Build HumanLens as an offline-first Flutter Android game using this package as the source of truth. Start with a vertical slice, not the entire roadmap.

1. Inspect the repository and installed Flutter SDK; create a clean app if absent.
2. Implement modular presentation/domain/application/data layers, Riverpod state and go_router navigation. Use Drift for progress and ARB for English/Dutch.
3. Implement home, city map, case briefing, observation, interpretation, response, feedback and progress screens. Use the SVG mockups as reference, not as production art.
4. Load and validate `content/cases.json`. Implement deterministic rubric scoring, multiple acceptable answers, replay, and local attempts. Add tests for invalid content and duplicate submissions.
5. Support accessible touch targets, captions, reduced motion, text scaling and offline use.
6. Create an asset manifest and placeholder art pipeline; integrate approved assets from Blender/ComfyUI/ArtCraft when available. Do not assume local tools are accessible; inspect environment first.
7. Run formatting, static analysis, unit/widget tests and Android build when SDK permits. Report commands, results and blockers honestly.

Deliver source, README setup instructions, content schema, test coverage, asset manifest and a working debug APK if build succeeds. Do not add analytics, accounts, cloud services or camera permissions without approval.
