# Keepsake — Flutter mobile app (frontend only)

Turn the Figma designs into a polished Flutter app that matches them closely. **Figma is the source of truth for every visual decision.**

## Session start (keep this cheap)
1. Read `mobile/docs/STATUS.md`. It holds current phase, what is done, what is next and known issues.
2. Read the files the current task needs, and nothing more. Do not scan the whole codebase or re-read files you have already read.
3. Look up design data in `mobile/design/` (the cached Figma specs) **before** calling Figma.
4. At the end of a work block, update `STATUS.md`: a few lines, no narrative.

## Scope and boundaries
- Folders: `mobile/` (Flutter app), `openapi/` (API contract), `backend/` (server, once the framework is chosen), plus repo-level config (`CLAUDE.md`, `.claude/`).
- **Contract first.** Every endpoint goes into `openapi/` before any server or app code, derived from a repository interface in `mobile/lib/data/repositories/` (`x-repository`). Run `python3 -I openapi/check.py` after each spec change. See `openapi/README.md`.
- The app keeps its mock repositories for tests, goldens and offline work. Real ones implement the same interfaces against the contract.
- **Backend: Laravel Go (beta 0.x)** in `backend/`: the mobile JSON API (`openapi/`) plus a server-rendered admin CMS (Inertia). Its docs are newer than the model's training data, so never write framework code from memory. Look the API up in `reference/laravel-go/` (grep, then read only that section) and cite the page in the commit or PR.
- Do not implement screens until `STATUS.md` says the current phase allows it.

## Architecture (details and rationale in `mobile/docs/ARCHITECTURE.md`)
```
mobile/lib/
  main.dart, app.dart          # entry point; MaterialApp.router + theme
  core/
    theme/                     # design tokens: app_colors, app_typography, app_spacing,
                               # app_radii, app_shadows, app_theme (ThemeData + ThemeExtensions)
    router/                    # go_router config, route names, custom transitions
    widgets/                   # shared design-system components (buttons, inputs, cards, sheets…)
    utils/                     # extensions (context.colors, context.text…), formatters
  data/
    models/                    # immutable plain-Dart models
    repositories/              # abstract repo + Mock*Repository implementations
  features/<feature>/
    <name>_screen.dart         # screen widget: layout and composition only
    <name>_view_model.dart     # ChangeNotifier; UI state and commands
    widgets/                   # widgets used only by this feature
```
- **State:** the MVVM approach in Flutter's official architecture guide. A `ChangeNotifier` view model per screen, read with `ListenableBuilder`/`context.watch`. Use `provider` only for DI. Keep ephemeral UI state (an animation, a text field) in `StatefulWidget`.
- **Navigation:** `go_router` with named routes. Use `StatefulShellRoute` for bottom-nav tabs. Transitions are defined once in `core/router/transitions.dart`.
- Introduce a component into `core/widgets/` once it appears in **2+ screens** or is a Figma component. Otherwise keep it local to its feature.

## Design-system rules (non-negotiable)
- No raw literals in UI code: no `Color(0x…)`, `TextStyle(fontSize:…)` or magic padding numbers. Use the tokens in `core/theme/`. If a value is missing, add a token named after the Figma variable or style.
- Do not use Material defaults (default `ElevatedButton`, `AppBar`, ripple colours…) where Figma specifies something else.
- Bundle fonts as assets. Don't fetch them at runtime (no `google_fonts`), because goldens and offline use need them local.
- Icons: export from Figma as SVG and render with `flutter_svg`. Do not substitute Material Icons unless the design uses them.
- Assets go in `mobile/assets/{images,icons,illustrations,fonts}/`. Name them in snake_case after their Figma layer names. Raster images need 1x/2x/3x variants, or a single SVG.
- Match Figma sizes in logical pixels. Make layouts responsive with `LayoutBuilder`, `Flexible`/`Expanded` and constraints, not hard-coded screen widths. Respect `SafeArea`. Never let content overflow on a 320 px wide screen or a 1.3× text scale.
- Animations come from Figma prototype settings (duration, easing). Store them as tokens in `app_motion.dart`, and use implicit animations first.

## Figma workflow (use the `figma-to-flutter` skill)
- The Figma MCP may have a **monthly call quota** (Starter plan or View seat: about 6 calls a month). Never call it speculatively. Fetch each frame **once**, then cache it in `mobile/design/` (spec `.md`, `screens/<screen>.png` reference, and assets).
- `get_design_context` returns React + Tailwind. Treat it as a spec to translate, not code to port.
- If the design is ambiguous, check other frames for the established pattern and make the consistent choice. Log it in `mobile/docs/DECISIONS.md`. **Ask the user** when the choice materially changes the product: flows, content, behaviour, or a new component.

## Quality gate (a screen is done only when all of these pass)
1. `dart format --set-exit-if-changed .` and `flutter analyze` are clean, with zero warnings.
2. The widget tests for the new components and screen states pass.
3. A golden at the Figma frame size has been compared with the Figma reference using the `visual-validate` skill, and any discrepancies are fixed or logged.
4. It has no overflow at 320×568 or 430×932, or at a 1.3× text scale.
5. `STATUS.md` is updated.
Commands run from `mobile/`: `flutter analyze`, `flutter test`, `flutter test --update-goldens test/golden`.

## Conventions
- Files `snake_case.dart`. Widgets are `PascalCase`. Prefix shared components with `App` (`AppButton`, `AppTextField`).
- Use `const` constructors wherever possible. Mark private widgets with a leading underscore, in the same file. Keep each file under about 300 lines; split it when it grows past that.
- Give interactive and test-targeted widgets `Key('feature.element')`. Add `Semantics` labels on icon-only buttons.
- Use null safety properly: no `!` without a guarantee, and prefer `required` named params.
- Write only short comments, and only where something is non-obvious.

## Packages
Approved: `material_ui`, `go_router`, `provider`, `flutter_svg`, `flutter_lints` (dev). Flutter 3.50 deprecates `package:flutter/material.dart`, so import `package:material_ui/material_ui.dart` instead. Check that the Flutter SDK can't already do something before reaching for a package, and record any new package with its reason in `DECISIONS.md` **before** adding it. Ask the user first for anything heavy (state frameworks, codegen, animation runtimes like Rive or Lottie).

## Git
Make small commits per component or screen, written as `feat(screen): …`, `fix(ui): …` or `chore: …`. Don't commit generated `build/` or `.dart_tool/`. Commit only when the user asks.

## Agents
Main session: architecture, implementation and all edits to `lib/`. `figma-analyst` (read-only + Figma) writes the cached specs. `ui-reviewer` (read-only) runs the visual QA pass. Never run two agents that write the same files.
