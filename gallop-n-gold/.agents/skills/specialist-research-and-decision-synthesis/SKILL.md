---
name: specialist-research-and-decision-synthesis
description: Turn an outside question into sourced facts, labelled assumptions and a decision or a recommendation. Use for: research, breed facts, locomotion facts, welfare, licences.
---

# specialist-research-and-decision-synthesis

**Status:** validated. **Tasks:** HOR-001 to 009, any [RESEARCH] task.

## Needs

- Tools: Web search, `docs/research/`
- Input: The question, who decides, what it blocks

## Steps

1. Write the question and the decision it feeds in one line each.
2. Prefer primary sources: papers, universities, registries, official docs. Open the page; a search snippet is not a source.
3. Record under Facts with a link per claim, under Decisions what the game does, under Unresolved what no source settled.
4. If the backlog lists the choice as open, recommend one option and ask. Record who decided in `docs/design/decisions.md`.
5. Add any image or audio studied to `docs/art/provenance.md`.

## Output

One page in `docs/research/` with Facts, Decisions, Unresolved.

## Quality gates

- Every factual claim has a link
- No unresolved point is worded as fact
- No medical how-to

## When it goes wrong

| Sign | Fix |
|---|---|
| Sources disagree | State the range and choose a value inside it, marked as tuned |
| Only marketing pages found | Leave it unresolved |

## Verification

Follow each link once. Used for locomotion and genetics.

## History

- 2026-12-25: first version, written from the work on 0.1.0.
