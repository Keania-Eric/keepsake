# Figma design cache

Holds local copies of what Figma returned, so each frame is fetched **once**. Read from here first.

```
design/
  INDEX.md          # file key, pages, frames (name → node-id → screen/feature), flows, component inventory
  tokens.md         # variables/styles → token names (colour, type, spacing, radius, shadow, motion)
  specs/<screen>.md # per-frame spec: layout tree, sizes, spacing, styles, states, interactions, open questions
  screens/<screen>.png  # Figma reference screenshot at 1x frame size (+ @2x/@3x when needed)
  components/<component>.md + .png
```

Rules
- Record the Figma node-id and the fetch date at the top of every spec.
- If the design changes, re-fetch only the affected node and update its spec.
- Keep specs factual: values and structure, not React code. Translate Tailwind classes into numbers.

## Keeping up with Figma changes (`tool/figma_diff.py`)
Run from `mobile/`:
1. `python3 -I tool/figma_diff.py --check`: one light API call. It says whether Figma has a newer version than `raw/file.json`.
2. `python3 -I tool/figma_diff.py --fetch`: downloads the file into `raw/file.new.json` (only if it changed), then writes `review/figma_diff.md`. The report covers:
   - **Tokens to update:** a changed colour or text style that one of our tokens uses, with the screens it touches.
   - **Screens / Components:** each changed node, as property old → new. Added and removed subtrees appear once, at their top node.
   - New or removed screens.
3. Update tokens and widgets. Re-render the changed screens (delete their PNGs, then `tool/figma_fetch.py --step screens`). Regenerate the goldens and re-check them with `tool/visual_diff.py`.
4. `python3 -I tool/figma_diff.py --accept`: the new JSON becomes the cache. The old one is kept as `raw/file.prev.json`.

Offline: `python3 -I tool/figma_diff.py OLD.json NEW.json`. Tests: `python3 -I -m unittest discover -s tool -p 'test_*.py'`.
Archived "Screen (old)" boards and handoff/guide notes are left out of the report and only counted. Spacing and position changes are reported per node, not mapped to `AppSpacing`, because a number alone is too ambiguous to map.
