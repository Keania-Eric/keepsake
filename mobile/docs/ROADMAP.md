# Implementation roadmap

Each phase ends with a gate. Don't start the next phase while open issues from the current one would affect it.

## Phase 0 — Environment ✅ (Claude config) / ⏳ (toolchain, Figma access)
Gate: `flutter doctor` passes for the chosen targets, Figma MCP `whoami` works, file URL known.

## Phase 1 — Project scaffold ✅
- `flutter create --org <org> --project-name keepsake --platforms android,ios .` inside `mobile/`.
- Add approved packages. Set up the `analysis_options.yaml` lints.
- Create the folder skeleton from ARCHITECTURE.md, `app.dart`, an empty router and a placeholder theme.
- Golden harness: `test/flutter_test_config.dart` loads bundled fonts, plus a `pumpGolden(widget, size)` helper.
Gate: `flutter analyze` is clean, `flutter test` passes, and the app builds for web (preview) and Android if the SDK is present.

## Phase 2 — Design inspection (`figma-analyst`, budget-aware)
- One `get_metadata` on the file, which yields `design/INDEX.md`: pages, frames, screen list, flows and the component inventory.
- One `get_variable_defs`, which yields `design/tokens.md`.
- Export fonts, icons and illustrations into `assets/`.
- Decide which components are shared and which are feature-local, and group the screens into features.
- Revisit ARCHITECTURE.md (state and navigation) against the real flows.
Gate: the user reviews INDEX.md, the screen grouping and the open design questions.

## Phase 3 — Design system
- Tokens: colours, typography, spacing, radii, shadows, motion. Then `AppTheme`.
- Shared components in priority order (most used first): buttons, inputs, app bar/header, cards, list items, bottom nav, sheets/modals, loading/empty/error.
- Each component gets a widget test, a golden for every variant, and a gallery route (`/dev/gallery`, debug-only) for side-by-side review.
Gate: `ui-reviewer` passes every component against Figma.

## Phase 4 — Screens (incremental, by feature)
Per feature: cache the spec, then mock repo and models, view model, screen, states, transitions, tests and goldens, then visual validation. Order: app shell and nav → onboarding/entry → the primary flow → secondary flows → settings and profile.
Gate per screen: the quality gate in CLAUDE.md.

## Phase 5 — Polish
Motion pass against prototypes, accessibility (semantics, contrast, text scale), performance (`--profile`, no jank on lists and transitions), small-screen and large-screen sweep, asset optimisation.

## Later (out of current scope)
Real repositories (API), auth, persistence, analytics, release config.
