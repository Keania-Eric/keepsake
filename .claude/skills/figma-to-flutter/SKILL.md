---
name: figma-to-flutter
description: Use when inspecting Figma frames, caching design specs, or implementing a Flutter component or screen from a Figma design in this project. Covers the quota-aware Figma fetch, spec caching, token mapping and the implementation checklist.
---

# Figma → Flutter

## 1. Get the spec (cache first)
1. Check whether `mobile/design/specs/<screen>.md` and `mobile/design/screens/<screen>.png` exist. If they do, use them and **skip Figma**.
2. If they don't, delegate to the `figma-analyst` agent with the node-id or frame name from `design/INDEX.md`. The large React/Tailwind payload then stays out of the main context.
3. Never call Figma just to "double-check". Re-fetch only when the user says the design changed.

## 2. Translate the spec
- Tailwind to Flutter: `px-4` → 16 lp. `gap-*` → `SizedBox`/`spacing:` on `Row`/`Column`. `rounded-*` → `AppRadii`. `shadow-*` → `AppShadows`. Map hex colours to the **named token** in `tokens.md`, never to a literal.
- Auto Layout to Flutter: Auto Layout becomes `Row`/`Column` (with `spacing:`). Padding stays `Padding`. Fill-container becomes `Expanded`/`double.infinity`. Hug becomes intrinsic size. Fixed stays `SizedBox`. Absolute positioning becomes `Stack` + `Positioned`, but only if the design truly overlaps.
- Text: font family, weight, size and line height (`height = lineHeightPx / fontSize`) all come from `AppTypography`, along with letter spacing (Figma `%` × fontSize / 100).
- Constraints: Figma "left & right" means stretch. "Center" means `Align`. Check how a frame should behave on 320 px and 430 px widths.
- Prototype interactions: trigger, animation type, duration and easing map to `AppMotion` tokens and an implicit animation or route transition.

## 3. Implement
1. List the reusable parts. Use or extend `core/widgets/` before creating anything new, and promote a widget when it's used a second time.
2. Add any missing tokens first, named after the Figma variable or style.
3. Build the screen from components. Keep it under ~300 lines and split out private widgets as needed.
4. Implement every state the design shows (default, loading, empty, error, disabled, pressed, focused). If a state isn't designed, follow the pattern of the nearest designed screen and log an **[ASSUMPTION]** in `DECISIONS.md`.
5. Add keys, semantics, `const`.

## 4. Done means
The CLAUDE.md quality gate passes, including the `visual-validate` skill. Update `STATUS.md` (component or screen line) when you finish.
