---
name: gameplay-feature-implementation
description: Add or change rules, screens or saves safely. Use for: gameplay, rules, UI panel, save, balance.
---

# gameplay-feature-implementation

**Status:** validated. **Tasks:** HOR-080 to 127.

## Needs

- Tools: Godot 4.8, `tools/test.sh`, `tools/lint_else.py`
- Input: Acceptance criteria and the numbers involved

## Steps

1. Put numbers in `tools/make_data.py`, never in code.
2. Rules go in a static class in `game/core`. Return "" for success or a sentence the player can read.
3. Move money only with `Game.pay`.
4. New saved fields go in `SAVED` or `Horse.FIELDS`. Raise `VERSION` and extend `migrate` if the shape changes.
5. Screens extend `GamePanel`, override `build`, and call rules through `act`.
6. Add a test that fails without the change.
7. Run lint, tests, then look: `GNG_SHOT=ui2 GNG_H=0` with `GNG_OUT=<folder>` writes screenshots.

## Output

Rule, data, screen, test.

## Quality gates

- All tests pass
- Ledger still reconciles
- Works with keyboard only

## When it goes wrong

| Sign | Fix |
|---|---|
| `else` runs at the wrong time | GDScript binds it to an inline `if` on the line above. Run `python tools/lint_else.py --fix` |
| Wrapped text makes a window huge | Size it after layout, see `_fit` in `main.gd` |
| Tests touch the real save | `Db.sandbox()` must cover the new entry point |

## Verification

Used for 10 panels and 9 rule classes.

## History

- 2026-12-25: first version, written from the work on 0.1.0.
