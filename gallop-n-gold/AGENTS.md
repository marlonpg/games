# Agent instructions

1. Read `.agents/skills/INDEX.md` before any task, and use the matching skill.
2. If a workflow will repeat and has no skill, write one from `.agents/skills/_template/SKILL.md` before the second repetition. Extend an existing skill rather than adding a near copy.
3. Fold every reusable correction back into the skill, with a line in its change history.
4. Task criteria and welfare limits in the backlog win over a skill.
5. Every task report lists: skills used, skills created or changed, validation, reusable learning.

Fixed rules: tack is visual only. Betting uses game money only. No veterinary instructions. No reference image ships or is traced. Unresolved research stays marked unresolved.

Before calling work done: `sh tools/test.sh` passes, `python tools/lint_else.py` prints 0, `pipeline.py validate` prints VALID, and you have looked at the result on screen.
