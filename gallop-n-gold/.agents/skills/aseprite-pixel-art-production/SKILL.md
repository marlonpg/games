---
name: aseprite-pixel-art-production
description: Create or edit layered Aseprite sources with the project tags, palette and origins. Use for: aseprite, sprite source, layers, tags.
---

# aseprite-pixel-art-production

**Status:** validated. **Tasks:** HOR-012 to 016, 020 to 026, 030 to 041, 050 to 056, 060 to 067.

## Needs

- Tools: Aseprite with CLI (`ASEPRITE_PATH`), `tools/art/pack.lua`, optional Aseprite MCP for hand edits
- Input: Rendered PNG strips in `tools/art/build`, or an existing `.aseprite`

## Steps

1. Bake the strips with the matching generator (see the horse, tack or environment skill).
2. Run `python tools/art/pipeline.py pack <filter>`. It builds one file per sheet, one layer per part, one tag per clip.
3. For hand edits work in the `.aseprite`, never in the export. Keep layer and tag names.
4. Hand edits are lost by the next bake. Put lasting changes in the generator.

## Output

A file under `assets/art/aseprite/` with named layers and tags.

## Quality gates

- Layers `body`, `tack`, `rider`, `shadow`, `emission` only
- Tags match clip names in the manifest
- No reference image on any layer

## When it goes wrong

| Sign | Fix |
|---|---|
| Pack fails on a missing PNG | A renamed asset left metadata behind; rebake that group |
| Colours look wrong in Aseprite | Horse sheets hold data, not colour. Judge them in the game or with `preview.py` |

## Verification

Open one file and compare tags with `sprites.json`. Used on 34 sheets.

## History

- 2026-12-25: first version, written from the work on 0.1.0.
