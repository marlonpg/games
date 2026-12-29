# Horse Ranch & Racing — Development Backlog

**Backlog version:** 0.3  
**Derived from:** Horse Ranch & Racing Simulator PRD v0.1  
**Status:** Ready for discovery and prototyping; implementation tasks are intentionally unstarted. Agent Skills are mandatory project infrastructure for repeatable workflows.  
**Initial target:** Single-player PC game  
**Visual direction:** Colorful isometric pixel art, with a dedicated race presentation that must be prototyped before its camera/view is locked.

> **Important:** This backlog expands the PRD into agent-sized tasks. It does not silently resolve decisions that the PRD left open. Tasks tagged **[RESEARCH]** must produce a short research note, source links, a recommendation, and the decision that needs approval before dependent production work proceeds.

---

## 0. How to use this backlog

### Priority

- **P0 — Foundation / vertical slice:** required to prove the core experience and establish the production pipeline.
- **P1 — MVP:** required for the first coherent playable release after the vertical slice.
- **P2 — Post-MVP:** deeper simulation, content expansion, and polish.

### Task labels

- **[RESEARCH]** Investigate first. Do not invent factual horse/racing details.
- **[DESIGN]** Define and document a system or experience.
- **[CODE]** Implement gameplay, tools, or infrastructure.
- **[ART]** Create Aseprite source art and exported assets.
- **[AUDIO]** Create or integrate audio.
- **[UI]** Design or implement screens, HUD, navigation, and interaction feedback.
- **[QA]** Verify quality against explicit acceptance criteria.

Every new task added to this backlog must also include `**Skills:**` naming the required skill(s), the skill to create/update, or `None — one-off workflow` with a short justification.

### Mandatory Agent Skills policy (applies to every agent and every task)

**Skills are reusable project capabilities, not optional documentation.** Agents MUST build and maintain project skills for workflows that will be repeated. This applies to art, Aseprite/MCP operations, horse/breed generation, animation, equipment, environment assets, code, testing, research, audio, and content production.

#### Skill-first rule

Before beginning a task, the agent MUST:
1. Read the project skill index and inspect relevant existing skills.
2. Reuse the best matching skill instead of recreating a workflow from memory or writing a one-off prompt.
3. If no suitable skill exists and the workflow is expected to happen more than once, create a skill on the first representative implementation or before the second repetition. Do not wait until dozens of assets/features have been produced.
4. If a suitable skill exists but is incomplete, update it rather than creating a near-duplicate.
5. For large batch production, prove the workflow on a small representative sample, review it, update the skill, and only then scale up.

A skill is required when a workflow has repeated steps, specialist knowledge, quality rules, tool configuration, naming conventions, or a high risk of inconsistent output. Do not create skills for trivial one-off actions. Record the reason when a task is explicitly marked as having no skill requirement.

#### Canonical location and format

- Store canonical project skills in `.agents/skills/<skill-name>/SKILL.md`.
- Maintain `.agents/skills/INDEX.md` as the searchable registry, including purpose, trigger phrases/task ranges, owner/status, and links to supporting files.
- Put reusable scripts, templates, reference notes, checklists, and examples beside the skill (`scripts/`, `references/`, `templates/`, `examples/`) rather than embedding large payloads in `SKILL.md`.
- Use a concise, agent-readable `SKILL.md` with: name and description/trigger, when to use, prerequisites/tools, inputs, step-by-step procedure, output contract, quality gates, common failure modes/recovery, and verification steps.
- If the chosen agent runtime expects a different discovery path, keep `.agents/skills/` as the single source of truth and add a documented adapter, symlink, or generated mirror. Do not maintain divergent copies by hand.

#### Skill quality and maintenance

- Skills must describe a repeatable process with concrete outputs and checks; vague advice such as “make it look good” is not sufficient.
- Include deterministic settings, prompts/commands, Aseprite layer/tag conventions, asset naming, dimensions, pivots, frame rules, and export rules wherever relevant.
- State which decisions require specialist research or human approval. A skill must never turn an unresolved research question into an invented fact.
- Validate each new skill on at least two representative instances where practical (for example, two breeds or two equipment combinations). For a one-instance workflow, document why a second test is not meaningful.
- When an agent receives review feedback or finds a repeatable fix, update the skill and add a short entry to its change history before doing the next similar item.
- Prefer improving one canonical skill over creating many overlapping skills. Skills may call or reference other skills; avoid copy-pasting their procedures.
- Keep reference sources, licenses, and provenance attached to research-derived skills. Do not package unlicensed reference artwork as production assets.
- Skills guide agents; task acceptance criteria and safety/welfare constraints remain authoritative if there is a conflict.

#### Required task reporting

Every task implementation summary / pull request MUST include:
- **Skills used:** skill names and versions/commit state.
- **Skills created or updated:** paths and the reason for the change, or “none” with a brief reason.
- **Validation:** examples/assets/tests used to verify the skill-driven workflow.
- **Reusable learning:** any issue or correction incorporated into the skill.

Agents MUST NOT claim that an asset batch or repeated implementation is complete if the applicable skill is missing, was not followed, or its quality checks were skipped.

### Definition of Ready

A task can start when:

1. Its dependencies are complete or explicitly waived.
2. Its required research is attached or the task is itself a research task.
3. Its output location and naming convention are known.
4. The agent understands whether it may make a decision or must return a recommendation for approval.
5. The agent has checked `.agents/skills/INDEX.md`, identified the skill(s) to use, and confirmed that any missing reusable workflow has a skill-creation task before repeated production begins.

### Definition of Done

Unless a task specifies otherwise:

- Source files are committed, not just screenshots or flattened exports.
- New game-facing assets are exported in the agreed format and registered in the asset manifest.
- The result is previewed at native resolution and enlarged with nearest-neighbor scaling.
- No temporary files, debug assets, or unlicensed reference art are included in the release build.
- Acceptance criteria are demonstrated with a screenshot, test, or short capture.
- Any assumptions or remaining research questions are recorded.
- The task report lists skills used, created, or updated; reusable workflow fixes are incorporated into the canonical skill before similar work continues.

### Recommended task execution order

1. Create HOR-000 research-synthesis and HOR-017 Agent Skills foundations alongside the E00 research spikes.
2. Complete E01 art-tooling setup, then validate the Aseprite and export/validation skills.
3. Prototype one horse in the intended race view and one in the ranch view.
4. Validate the horse-breed skill before the full breed pack and the locomotion skill before the full gait set.
5. Validate the jockey/tack and isometric-environment skills before producing their respective asset batches.
6. Create the gameplay implementation skill before the main race, care, economy, breeding, and persistence code systems.
7. Expand the game in dependency order, creating/updating skills whenever workflows repeat.

---

# E00 — Product decisions and specialist research

## HOR-000 — Create the reusable specialist research and decision-synthesis skill

**Priority:** P0  
**Labels:** [RESEARCH] [DESIGN] [QA]  
**Depends on:** None  
**Skills:** None — this task creates the project's research skill.

**Goal:** Make every research task traceable, reproducible, and clear about what is factual, inferred, uncertain, or awaiting approval.

**Work:**
- Create `.agents/skills/specialist-research-and-decision-synthesis/SKILL.md`.
- Define a repeatable research workflow: clarify the exact question → identify authoritative sources → compare evidence and publication/update dates → record the date checked → separate facts from design assumptions → identify conflicts/gaps → produce a recommendation and open decisions.
- Provide a research-note template with question, scope, sources, source authority, dates, supported claims, uncertainty, recommendation, risks, and approval required.
- Require primary/official sources for rules, standards, veterinary/equine claims, and software documentation when available; use secondary sources to cross-check and explain context.
- Define source provenance and permitted-use handling for visual references, documents, and other research artifacts.
- Include a rule that agents must not invent details to fill gaps; unresolved questions must become explicit follow-up research tasks.

**Acceptance criteria:**
- The skill is tested on one horse/equine topic and one technical/tooling topic.
- Both sample research notes distinguish source-supported facts, game-design assumptions, and unresolved questions.
- Every later `[RESEARCH]` task uses this skill and links its research note from the task output.

## HOR-001 — Decide how the game presents ranch exploration and horse racing

**Priority:** P0  
**Labels:** [RESEARCH] [DESIGN]  
**Depends on:** HOR-017, HOR-000
**Skills:** `specialist-research-and-decision-synthesis`.

**Goal:** Resolve the most important presentation question before creating production art: the ranch is isometric, but the race view may need a different camera to make the horse's movement readable.

**Work:**
- Prototype at least two race presentations: side-on/side-scrolling and isometric or 3/4 view.
- Test the horse and jockey silhouette at the intended gameplay scale.
- Check whether the player can read leg movement, track position, stamina, and finish-line distance.
- Decide whether races are directly controlled, tactically controlled, or a hybrid. The PRD currently favors active arcade-style control but has not locked the details.
- Decide which camera directions are needed for ranch horses (4-way or 8-way movement, or mostly stationary horses in paddocks).

**Acceptance criteria:**
- A short comparison document includes images or playable prototypes of both race views.
- The selected race camera and ranch movement directions are documented.
- The decision explains how the horse's gait animation remains visible and readable.
- No full breed production begins before the view and base sprite scale are approved.

## HOR-002 — Select the game engine and technical architecture

**Priority:** P0  
**Labels:** [RESEARCH] [DESIGN]  
**Depends on:** HOR-001, HOR-017, HOR-000
**Skills:** `specialist-research-and-decision-synthesis`.

**Goal:** Choose an engine and project structure that support pixel-art animation, isometric maps, UI-heavy management gameplay, save data, and reliable sprite-sheet import.

**Work:**
- Compare suitable 2D-capable engines against the project's requirements.
- Evaluate animation import, tilemaps/isometric grids, UI, input remapping, save/load, desktop export, and automated tests.
- Check how the engine imports Aseprite tags, layers, and JSON metadata.
- Recommend one engine and a folder/module structure.

**Acceptance criteria:**
- Research note includes a decision matrix and a recommendation.
- The recommendation documents risks, build tooling, and the asset-import workflow.
- The engine choice is approved before game implementation starts.

## HOR-003 — Create an equine locomotion research pack

**Priority:** P0  
**Labels:** [RESEARCH] [DESIGN]  
**Depends on:** HOR-017, HOR-000
**Skills:** `specialist-research-and-decision-synthesis`.

**Goal:** Build a reliable reference for horse movement. This is a critical quality gate: horse enthusiasts notice incorrect gait, leg sequence, balance, and rider motion.

**Work:**
- Research walk, trot, canter, and gallop as distinct gaits.
- Document footfall order for all four legs, support phases, swing phases, suspension phases, and common lead variations.
- Document the difference between a canter and a gallop; do not treat “running” as a separate technical gait without defining what the game means by it.
- Collect side-view slow-motion references for each gait, with left and right leads where applicable.
- Study body flexion, head/neck movement, back movement, tail and mane response, hoof contact, and stride timing.
- Research how a racehorse's posture changes under a jockey, especially the racing crouch and rider balance.
- Note the difference between an ordinary trot and a racing/extended trot, and whether trot will be used for race gameplay or only ranch/handling animations.
- Use the uploaded Muybridge image `The-Horse-in-Motion-1878-Edward-Muybridge.webp` as a historical motion-sequence reference, not as the sole anatomical source.

**Acceptance criteria:**
- A locomotion bible contains a labelled footfall chart and key poses for every required gait.
- Each gait has a reference video/image list with source attribution and notes on what to observe.
- Left/right lead and transition requirements are explicit.
- A knowledgeable equestrian reviewer or suitable specialist reviews the document before final sprite production.
- Any disagreements between sources are documented rather than silently guessed.

**Research starting points:** UC Davis Center for Equine Health, IFCE horse-gait guide, Montana State University locomotion notes, and the University of Calgary equine gait material. See References at the end.

## HOR-004 — Research the initial horse breed roster and racing disciplines

**Priority:** P0  
**Labels:** [RESEARCH] [DESIGN]  
**Depends on:** HOR-001, HOR-017, HOR-000
**Skills:** `specialist-research-and-decision-synthesis`.

**Goal:** Pick breeds that make sense visually and mechanically. Do not imply every breed is naturally suited to the same racing discipline.

**Work:**
- Research breed conformation, typical size/build, coat colors, head shape, mane/tail traits, and common discipline.
- Evaluate a starter roster such as Thoroughbred, Quarter Horse, Arabian, Appaloosa, American Paint Horse, and one general-purpose/sport-horse type.
- Determine whether Standardbred belongs in a later harness-racing mode rather than ordinary jockey-mounted flat racing.
- Decide whether ponies, draft breeds, and non-racing breeds are playable, decorative, or later content.
- Separate gameplay traits from real breed stereotypes: breed may influence a probability or visual profile, but must not hard-lock a horse into one role.

**Acceptance criteria:**
- Approved initial roster lists each breed, visual identifiers, likely discipline, and MVP/post-MVP status.
- The document distinguishes documented breed traits from fictional game balancing.
- The art team has enough references to draw distinct silhouettes rather than recoloring one generic horse.

## HOR-005 — Research horse racing equipment and race-day procedures

**Priority:** P1  
**Labels:** [RESEARCH] [DESIGN]  
**Depends on:** HOR-004, HOR-017, HOR-000
**Skills:** `specialist-research-and-decision-synthesis`.

**Goal:** Build an authentic, bounded equipment and race-day asset list.

**Work:**
- Research flat-racing tack, jockey clothing, protective equipment, horse identification, and pre-race preparation.
- Identify which items are standard, optional, discipline-specific, jurisdiction-specific, or restricted by race rules.
- Research race-day locations and workflow: weighing area, saddling area/paddock, mounting area, starting stalls, track, finish/photo finish, winner area.
- Review the use and rules around riding crops/whips, blinkers, tongue ties, boots/bandages, and other optional equipment before representing them as gameplay items.
- Separate decorative customization from equipment that has gameplay effects.

**Acceptance criteria:**
- An item catalogue records item name, category, purpose, whether it is visible on the sprite, and whether it affects gameplay.
- Rule-dependent items are marked “verify for chosen fictional setting” rather than represented as universally legal.
- Each proposed race-day location is included in a simple flow diagram.

## HOR-006 — Research horse care, stable operations, and welfare boundaries

**Priority:** P1  
**Labels:** [RESEARCH] [DESIGN]  
**Depends on:** HOR-004, HOR-017, HOR-000
**Skills:** `specialist-research-and-decision-synthesis`.

**Goal:** Make care systems recognizable and avoid designing harmful or misleading horse-care mechanics.

**Work:**
- Research daily stable care, feeding, water, turnout/paddock access, grooming, hoof care, veterinary checks, rest, and recovery.
- Research roles and responsibilities of stable hands/grooms, trainers, veterinarians, and farriers.
- Define safe abstractions for game mechanics; do not present the game as veterinary instruction.
- Determine which tasks can be automated by employees and which decisions should remain player-facing.

**Acceptance criteria:**
- Care loop and staff responsibility matrix are documented.
- Care mechanics reward appropriate rest and welfare; neglect has understandable consequences without encouraging dangerous real-world behavior.
- All clinical or farriery representations receive specialist review if they are shown in detail.

## HOR-007 — Research genetic inheritance and breeding scope

**Priority:** P1  
**Labels:** [RESEARCH] [DESIGN]  
**Depends on:** HOR-004, HOR-017, HOR-000
**Skills:** `specialist-research-and-decision-synthesis`.

**Goal:** Decide how much of breeding is scientifically inspired versus simplified game simulation.

**Work:**
- Research basic inheritance concepts relevant to coat color and markings.
- Research pedigree concepts, inbreeding/coefficient concepts, and responsible breeding considerations at a high level.
- Decide which gameplay traits are inherited, which are randomized, and which are purely fictional balancing variables.
- Avoid promising that performance traits such as speed/stamina are predicted by a simplistic real-genetics model.

**Acceptance criteria:**
- A breeding design note separates real biological concepts from game abstractions.
- Coat-color logic and performance inheritance are defined separately.
- The design includes safeguards against unlimited stat stacking and degenerate breeding loops.

## HOR-008 — Define economy pacing and time scale

**Priority:** P1  
**Labels:** [RESEARCH] [DESIGN]  
**Depends on:** HOR-001, HOR-017, HOR-000
**Skills:** `specialist-research-and-decision-synthesis`.

**Goal:** Set initial assumptions for income, expenses, horse age, race availability, breeding, construction, and employee pay.

**Work:**
- Create a spreadsheet or simulation for a starter player with one horse.
- Model race entry fees, prize money, horse care costs, training, buying/selling, wages, land, and buildings.
- Define the in-game day/week/month and the relationship between game time and player session time.
- Model a bad-luck scenario and identify recovery paths.

**Acceptance criteria:**
- A first-pass economy model documents assumptions and expected progression time.
- The player cannot be trapped in an unrecoverable state through one ordinary loss.
- Values remain tunable in data rather than hard-coded across systems.

## HOR-008A — Define the initial horse data model and stat schema

**Priority:** P0  
**Labels:** [DESIGN] [CODE]  
**Depends on:** HOR-004, HOR-017
**Skills:** Check `.agents/skills/INDEX.md`; create or update a reusable skill when this workflow is expected to recur.

**Goal:** Define the minimum data needed for horse acquisition, profiles, racing prototypes, breeding records, and persistence without prematurely locking the final balancing formula.

**Work:**
- Define stable horse identity fields: ID, name, breed, sex, age, coat/markings, owner, and current location.
- Define initial performance/condition fields: speed, acceleration, stamina, recovery, agility, temperament, health, fatigue, and potential.
- Separate base attributes, hidden/estimated information, current condition, and derived race modifiers.
- Define units/scales, valid ranges, defaults, and serialization requirements.

**Acceptance criteria:**
- A sample horse can be serialized and loaded with all required fields.
- Hidden attributes can be stored without exposing them to pre-purchase UI.
- The schema supports later breeding/pedigree without changing the horse's identity model.
- All values are data-driven and versionable.

## HOR-009 — Record asset reference provenance and usage rules

**Priority:** P0  
**Labels:** [RESEARCH] [DESIGN] [QA]  
**Depends on:** HOR-017, HOR-000
**Skills:** `specialist-research-and-decision-synthesis`.

**Goal:** Avoid accidental copying of protected art and retain useful reference provenance.

**Work:**
- Create a reference library with source URL, creator, date, license/usage status, and what the team is studying from it.
- Add the uploaded Muybridge image as a motion study reference and verify the source/reproduction status before redistributing it with the project.
- Store original artwork separately from reference images.

**Acceptance criteria:**
- Every external reference has a provenance record.
- Unclear licensing is marked “reference only — do not ship.”
- Production art is original and not a traced copy of a modern artist's sprite or photograph.

---

# E01 — Aseprite, MCP, and pixel-art production pipeline

## HOR-010 — Establish the art asset folder structure and naming conventions

**Priority:** P0  
**Labels:** [DESIGN] [CODE]  
**Depends on:** HOR-002, HOR-017
**Skills:** `aseprite-pixel-art-production` (pilot/creation workflow); `specialist-research-and-decision-synthesis` when the task contains research.

**Suggested structure:**

```text
assets/
  art/
    aseprite/
      horses/
        breeds/
        locomotion/
        ranch/
      jockeys/
      tack/
      ranch/
        buildings/
        props/
        tilesets/
      racecourse/
      ui/
    exports/
      spritesheets/
      individual/
      metadata/
    palettes/
    references/       # reference-only; never shipped by default
    manifests/
```

**Acceptance criteria:**
- Folder structure is created in the repository.
- Naming convention covers breed, coat, view, animation, equipment variant, and revision.
- Source `.aseprite` files are distinct from generated exports.

## HOR-011 — Evaluate and configure the Aseprite MCP server

**Priority:** P0  
**Labels:** [RESEARCH] [CODE] [QA]  
**Depends on:** HOR-010, HOR-017, HOR-000
**Skills:** `aseprite-pixel-art-production` (pilot/creation workflow); `specialist-research-and-decision-synthesis` when the task contains research.

**Preferred candidate:** `shin2344234/aseprite-mcp` — currently documents 73 tools, batch and live backends, a live Aseprite bridge, undo/redo support, preview rendering, Lua access, and sprite-sheet export. It documents Node.js 20+ and Aseprite 1.3 (tested against 1.3.18.6).

**User's Aseprite executable:**

```text
C:/dev/aseprite/build/bin/aseprite.exe
```

**Suggested MCP client configuration (adjust the work directory to the actual game repository):**

```json
{
  "mcpServers": {
    "aseprite": {
      "command": "npx",
      "args": ["-y", "aseprite-mcp"],
      "env": {
        "ASEPRITE_PATH": "C:/dev/aseprite/build/bin/aseprite.exe",
        "ASEPRITE_MCP_WORKDIR": "C:/dev/<GAME_PROJECT>/assets/art/aseprite"
      }
    }
  }
}
```

**Work:**
- Check the repository, npm package identity, license, recent activity, issue history, and dependencies before installation.
- Install/configure the MCP in the actual agent client.
- Confirm the executable path is found.
- Test `status`, create/open/save, layer/frame operations, `run_lua`, preview, export, and undo in a disposable test project.
- Test live mode and batch mode; use live mode for visual iteration and batch mode for repeatable export automation.
- Restrict the MCP work directory to the project's art workspace and avoid running scripts against unrelated directories.
- Pin the tested package version or lock the dependency once validated; do not rely indefinitely on an unreviewed `latest` install.

**Acceptance criteria:**
- Agent can create and save a test `.aseprite` file through MCP.
- Agent can preview the result, edit it, undo a change, and export a PNG/sprite sheet.
- A short setup note records client configuration, versions, known limitations, and recovery steps.
- If the preferred MCP fails validation, compare the smaller Lua-first `mattt/aseprite-mcp` alternative before choosing another server.

## HOR-012 — Create Aseprite project templates

**Priority:** P0  
**Labels:** [ART] [CODE]  
**Depends on:** HOR-010, HOR-011, HOR-017
**Skills:** `aseprite-pixel-art-production` (pilot/creation workflow); `specialist-research-and-decision-synthesis` when the task contains research.

**Work:**
- Create templates for single-frame props, animated characters, multi-layer character assets, and tilemaps.
- Define standard layers such as `shadow`, `body`, `mane_tail`, `tack`, `rider`, and `effects` where relevant.
- Define animation tags for each clip (for example `idle`, `walk`, `trot`, `canter_left`, `canter_right`, `gallop_left`, `gallop_right`).

**Acceptance criteria:**
- New art tasks can start from a consistent template.
- Layer and tag naming is documented and validated by an example file.

## HOR-013 — Create the pixel-art style guide and master palette

**Priority:** P0  
**Labels:** [ART] [DESIGN]  
**Depends on:** HOR-001, HOR-012, HOR-017
**Skills:** `aseprite-pixel-art-production` (pilot/creation workflow); `specialist-research-and-decision-synthesis` when the task contains research.

**Work:**
- Establish target pixel scale, sprite scale, outline policy, shading clusters, highlight rules, transparency rules, and allowed color counts.
- Create palettes for horse coats, skin, leather, metal, wood, grass, soil, track surfaces, buildings, and UI.
- Define how shadows are drawn in isometric and race views.
- Decide whether the game uses outlines, selective outlines, or no outlines.

**Acceptance criteria:**
- A style guide includes example sprites and palette swatches.
- Ranch and race assets look like the same game even when their camera views differ.
- No automatic smoothing or anti-aliasing is introduced in pixel-art exports.

## HOR-014 — Build deterministic Aseprite export pipeline

**Priority:** P0  
**Labels:** [CODE] [ART] [QA]  
**Depends on:** HOR-011, HOR-012, HOR-017
**Skills:** `aseprite-pixel-art-production`; `sprite-export-and-validation` (pilot/creation workflow).

**Work:**
- Export `.aseprite` source art to PNG sprite sheets and JSON metadata.
- Preserve animation tags and frame durations.
- Support per-layer or per-tag exports when needed.
- Produce stable filenames and fail the build when an expected export is missing.
- Keep source files editable; never replace the source with a flattened export.

**Acceptance criteria:**
- One documented command/export job produces the expected PNG and JSON outputs.
- Re-running without source changes produces equivalent output.
- Engine importer can map tags to animation clips.

## HOR-015 — Add sprite asset validation checks

**Priority:** P1  
**Labels:** [CODE] [QA]  
**Depends on:** HOR-014, HOR-017
**Skills:** `aseprite-pixel-art-production`; `sprite-export-and-validation` (pilot/creation workflow).

**Work:**
- Validate canvas size, transparent background, frame count, naming, required tags, missing cels, and metadata presence.
- Detect accidental non-integer scaling or unexpected image smoothing where technically possible.
- Produce a validation report for CI or local builds.

**Acceptance criteria:**
- Invalid assets fail validation with actionable messages.
- A sample valid and invalid asset demonstrate the check.

## HOR-016 — Bootstrap the game project and asset-import integration

**Priority:** P0  
**Labels:** [CODE] [QA]  
**Depends on:** HOR-002, HOR-014, HOR-017
**Skills:** `aseprite-pixel-art-production`; `sprite-export-and-validation`; `gameplay-feature-implementation` for engine integration/testing.

**Work:**
- Create the engine project using the approved engine/version.
- Add the agreed source, asset, export, and save-data directories.
- Import one Aseprite-generated sprite sheet and JSON file into a test scene.
- Add a minimal automated build/validation command if supported by the selected engine.

**Acceptance criteria:**
- A clean checkout can open and run the starter project.
- One exported Aseprite animation plays in-engine using its tag/frame metadata.
- Setup instructions list all required software and versions.

## HOR-017 — Establish the project Agent Skills system and registry

**Priority:** P0  
**Labels:** [DESIGN] [CODE] [QA]  
**Depends on:** HOR-000
**Skills:** None — creates the Agent Skills system and registry.

**Goal:** Make reusable agent workflows discoverable, enforceable, versionable, and easy to improve across the entire project.

**Work:**
- Create `.agents/skills/` and `.agents/skills/INDEX.md` as the canonical skill location.
- Create a reusable `SKILL.md` template with name, description/triggers, when-to-use guidance, prerequisites, tools, inputs, procedure, outputs, quality gates, failure recovery, validation, and change history.
- Document the mandatory Skill-first policy in the repository's agent instructions (for example, `AGENTS.md` or the equivalent supported by the selected agent runtime).
- Define how the project agent runtime discovers skills; if necessary, add a generated mirror or adapter while keeping one canonical source.
- Add a skill review checklist that rejects vague instructions, duplicated skills, missing validation, and undocumented tool assumptions.
- Add an index convention for status (`draft`, `validated`, `deprecated`), task coverage, and latest validation examples.

**Acceptance criteria:**
- A new agent can find the skill instructions from the repository root without relying on chat history.
- The skill template and registry are committed and documented.
- At least one sample skill passes the review checklist.
- Project agent instructions explicitly require agents to check and use skills before work and to update skills after repeatable corrections.

## HOR-018 — Create the reusable Aseprite and MCP production skill

**Priority:** P0  
**Labels:** [ART] [CODE] [QA]  
**Depends on:** HOR-011, HOR-012, HOR-013, HOR-017
**Skills:** `aseprite-pixel-art-production` (creates and validates this skill).

**Goal:** Turn repetitive Aseprite work into a safe, repeatable workflow that agents can run through the validated MCP and the user's local Aseprite installation.

**Work:**
- Create `.agents/skills/aseprite-pixel-art-production/SKILL.md`.
- Document MCP connection checks, live versus batch mode selection, safe workspace boundaries, open/create/save, layers, cels, frames, tags, Lua operations, previews, undo/recovery, and export handoff.
- Use the configured Aseprite executable path `C:/dev/aseprite/build/bin/aseprite.exe`; keep machine-specific paths configurable rather than hard-coded into reusable scripts.
- Add reusable templates or scripts for common sprite setup and repetitive layer/tag operations.
- Include rules for nearest-neighbor previews, integer scaling, transparency, palette discipline, backups, and source-file preservation.
- Include recovery guidance for MCP disconnects, stale live sessions, failed exports, and accidental edits.

**Acceptance criteria:**
- An agent can follow the skill to create, edit, preview, save, undo, and export a disposable sample asset.
- The workflow is tested in both live and batch modes where supported.
- At least two different asset types use the skill successfully.
- The skill records the tested MCP/package version and known limitations; unverified capabilities are clearly marked.

## HOR-019 — Create the reusable sprite export and validation skill

**Priority:** P0  
**Labels:** [CODE] [ART] [QA]  
**Depends on:** HOR-014, HOR-015, HOR-017
**Skills:** `sprite-export-and-validation` (creates and validates this skill); `aseprite-pixel-art-production`.

**Goal:** Ensure repeated sprite production always follows the same export, manifest, and quality-validation process.

**Work:**
- Create `.agents/skills/sprite-export-and-validation/SKILL.md`.
- Document deterministic Aseprite CLI/MCP export, JSON/tag metadata handling, output naming, manifest registration, and engine import checks.
- Add or reference scripts for validating canvas dimensions, transparency, frame count, tag names, frame durations, pivots/origins, missing cels, and duplicate/missing exports.
- Define how to make review contact sheets and native-size/enlarged previews.
- Make the workflow fail with actionable errors instead of silently producing incomplete assets.

**Acceptance criteria:**
- One command or documented repeatable sequence exports and validates a representative animated asset and a static asset.
- Valid and intentionally invalid samples demonstrate the validation output.
- The skill is used by every repeated sprite-sheet delivery and is linked from the skill index.


---

# E02 — Horse character art and breed variations

## HOR-020 — Create the master horse anatomy sprite

**Priority:** P0  
**Labels:** [ART] [QA]  
**Depends on:** HOR-001, HOR-003, HOR-013, HOR-017
**Skills:** `aseprite-pixel-art-production`; `specialist-research-and-decision-synthesis`; outputs become inputs to `horse-breed-sprite-production`.

**Work:**
- Draw one high-quality adult horse base in the chosen race view and one ranch-view prototype.
- Establish accurate proportions for head, neck, shoulder, barrel, hindquarters, joints, lower legs, hooves, mane, and tail.
- Draw a clean silhouette at native game resolution before adding detailed shading.
- Create a neutral standing pose and a side-by-side silhouette review sheet.

**Acceptance criteria:**
- Anatomy is readable at native resolution and at gameplay zoom.
- The horse does not read as a dog/deer/pony due to incorrect proportions.
- The base is approved by the art lead and, where possible, an equestrian reviewer.

## HOR-021 — Create breed silhouette and conformation reference sheets

**Priority:** P0  
**Labels:** [RESEARCH] [ART]  
**Depends on:** HOR-004, HOR-020, HOR-017, HOR-000
**Skills:** `aseprite-pixel-art-production`; `specialist-research-and-decision-synthesis`; outputs become inputs to `horse-breed-sprite-production`.

**Work:**
- Create one reference sheet per approved initial breed.
- Compare body height, frame, chest, hindquarters, neck, head profile, leg proportions, mane/tail, and typical coat patterns.
- Record which differences need unique pixels and which can be handled by modular variations.

**Acceptance criteria:**
- Each approved breed has visible distinguishing characteristics.
- No breed is represented by color swap alone unless research confirms the visual silhouette is sufficiently similar for this game's scale.

## HOR-022 — Create the initial playable breed sprite pack

**Priority:** P0  
**Labels:** [ART]  
**Depends on:** HOR-020, HOR-021, HOR-027, HOR-017
**Skills:** `horse-breed-sprite-production`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Initial candidates pending HOR-004 approval:**
- Thoroughbred — primary flat-racing horse.
- Quarter Horse — compact, powerful sprint-oriented type.
- Arabian — distinctive head/neck and endurance-oriented identity.
- Appaloosa or American Paint Horse — strong coat-pattern variety and stock-horse silhouette.

**Work:**
- Create a distinct base silhouette for each selected breed where required.
- Create neutral standing and basic movement poses.
- Keep sprite dimensions, pivot points, ground contact, lighting direction, and scale consistent.

**Acceptance criteria:**
- At least four approved breed profiles exist for the first content milestone.
- Each breed can be identified from silhouette/shape cues, not only its coat color.
- Art files remain modular and editable in Aseprite.

## HOR-023 — Build modular coat colors and markings

**Priority:** P1  
**Labels:** [ART] [CODE] [RESEARCH]  
**Depends on:** HOR-021, HOR-022, HOR-017, HOR-000
**Skills:** `horse-breed-sprite-production`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Work:**
- Create supported coat palettes such as bay, chestnut, black, gray, and other research-approved colors.
- Create white face markings, socks/stockings, blazes, stars, snips, and breed-specific patterns where supported.
- Treat Appaloosa and Paint patterns as pattern systems rather than a simple single-color tint.
- Define how the game combines coat, mane, tail, skin, and markings without creating visually muddy sprites.

**Acceptance criteria:**
- Variants can be produced without redrawing every frame manually where practical.
- Markings remain consistent across every animation frame.
- The system does not create impossible or visually broken combinations.

## HOR-024 — Create mane, tail, forelock, and equipment attachment variants

**Priority:** P1  
**Labels:** [ART]  
**Depends on:** HOR-022, HOR-023, HOR-017
**Skills:** `horse-breed-sprite-production`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Work:**
- Produce mane/tail silhouettes that remain readable during animation.
- Create attachment points/layers for bridle, reins, saddle, saddlecloth, blinkers, boots, and other approved equipment.
- Verify that attachments follow the body without floating or clipping.

**Acceptance criteria:**
- At least two mane/tail variations are available where breed-appropriate.
- Tack can be enabled/disabled independently from the base horse.
- Equipment alignment remains consistent across all frames of the same clip.

## HOR-025 — Create foal and young-horse visual variants

**Priority:** P2  
**Labels:** [ART]  
**Depends on:** HOR-022, HOR-017
**Skills:** `horse-breed-sprite-production`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Work:**
- Create a foal body proportion rather than simply scaling down an adult sprite.
- Add age-appropriate head/body proportions and leg-length differences.
- Create idle, walk, nursing/feeding-adjacent, and playful animations only if those interactions are in scope.

**Acceptance criteria:**
- Foals are immediately distinguishable from adult horses.
- Animation feels age-appropriate and does not reuse adult motion unchanged.

## HOR-026 — Create expanded breed and NPC horse collection

**Priority:** P2  
**Labels:** [RESEARCH] [ART]  
**Depends on:** HOR-021, HOR-022, HOR-017, HOR-000
**Skills:** `horse-breed-sprite-production`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Candidate research list:** Warmblood, Morgan, Mustang, Friesian, Andalusian, Icelandic, Shetland Pony, Clydesdale, and Standardbred. Decide whether each appears as a raceable horse, breeding/market horse, ranch NPC, decorative animal, or future discipline content.

**Acceptance criteria:**
- Every added breed has a reference sheet and a defined game role.
- Harness-racing breeds are not incorrectly shown in jockey-mounted flat races without an explicit fictional explanation.

## HOR-027 — Build the reusable horse breed and coat sprite-generation skill

**Priority:** P0  
**Labels:** [ART] [RESEARCH] [QA]  
**Depends on:** HOR-018, HOR-019, HOR-020, HOR-021, HOR-017, HOR-000
**Skills:** `aseprite-pixel-art-production`; `sprite-export-and-validation`; `specialist-research-and-decision-synthesis` (creates and validates `horse-breed-sprite-production`).

**Goal:** Establish the repeatable horse-art workflow before producing the full breed pack. The skill must prevent the common failure mode of creating many recolors of one generic horse instead of distinct breed silhouettes.

**Work:**
- Create `.agents/skills/horse-breed-sprite-production/SKILL.md`.
- Define the intake format for each breed: approved reference images, conformation notes, intended discipline/role, silhouette differences, coat/marking constraints, and source provenance.
- Define the production sequence: reference sheet → silhouette blockout → anatomy review → approved base sprite → modular coat/marking layers → mane/tail variants → preview across required views/poses → export and manifest.
- Document which breed traits require research and which visual/gameplay variations are fictional design choices.
- Define shared anchors, canvas size, pivot, scale, lighting, palette, layer names, and consistency checks across all animation frames.
- Produce small proof assets for at least two visually distinct breeds and one coat/marking variant as part of this skill task; do not create the complete production pack here.
- Include an agent checklist for preventing visual drift between breeds and for keeping markings consistent when recoloring or generating variants.

**Acceptance criteria:**
- The skill is validated on at least two visually distinct approved breed proof assets and one coat/marking variant.
- A second agent can follow the skill and reproduce the same folder/layer/export structure without relying on the original creator's chat context.
- HOR-022–026 and all future breed additions/cosmetic batches use this skill.
- Any repeatable review correction is added to the skill before expanding the breed roster.

---

# E03 — Horse locomotion and animation quality (critical path)

> **Non-negotiable quality rule:** The horse must not slide, float, snap, or use an incorrect hoof sequence. A loop that looks attractive but is biomechanically wrong is not accepted. The supplied Muybridge image is a useful frame-sequence reference, but each gait must be researched separately and checked against modern slow-motion material.

## HOR-029 — Create the reusable equine locomotion animation skill

**Priority:** P0  
**Labels:** [ART] [RESEARCH] [QA]  
**Depends on:** HOR-003, HOR-013, HOR-018, HOR-020, HOR-017, HOR-000
**Skills:** `aseprite-pixel-art-production`; `sprite-export-and-validation`; `specialist-research-and-decision-synthesis` (creates and validates `equine-locomotion-animation`).

**Goal:** Establish a repeatable, specialist-aware process for creating every horse gait and transition. This is one of the highest-priority project skills because horse movement will be produced and revised many times across breeds, views, speeds, and rider/equipment combinations.

**Work:**
- Create `.agents/skills/equine-locomotion-animation/SKILL.md`.
- Define the required inputs: locomotion-bible references, chosen view, sprite scale, horse base, gait name, lead, target speed, and whether a rider/tack is present.
- Define the production workflow: source verification → footfall/support chart → key-pose sheet → contact-sheet review → frame animation → ground-contact/weight review → loop and transition review → in-engine preview → specialist sign-off.
- Document separate workflows/checklists for walk, trot, canter, gallop, transitions, starts/stops, turns, and ranch-view movement.
- Include frame annotation conventions for hoof contact, lift/swing, suspension, center of mass, shoulder/hip movement, head/neck balance, tail/mane response, and rider posture.
- Add repeatable Aseprite templates/scripts where useful, but keep biological timing decisions driven by research rather than generated guesses.
- Include a defect taxonomy: footfall error, incorrect lead, hoof sliding, floating, weightless suspension, body pop, loop seam, rider desynchronization, tack clipping, and silhouette loss.

**Acceptance criteria:**
- The skill produces a reviewable key-pose/timing sheet and one approved prototype cycle before bulk animation starts.
- It is tested on at least two distinct gait cycles and records how lead-specific variants are handled.
- Every new gait or major gait revision uses the skill and HOR-140's specialist checklist.
- The skill explicitly blocks bulk generation when the footfall sequence or anatomy reference is unresolved.
## HOR-030 — Convert the locomotion bible into animation timing sheets

**Priority:** P0  
**Labels:** [DESIGN] [ART] [QA]  
**Depends on:** HOR-003, HOR-020, HOR-029, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Translate each gait's footfall chart into frame-by-frame contact, lift, swing, and suspension annotations.
- Mark the body center of mass, shoulder/hip rotation, head-neck motion, and rider position for key frames.
- Set an initial prototype budget of approximately 8–12 unique frames per full stride cycle, then revise based on visual and specialist review.
- Define target animation playback rate and frame durations after the engine and race-view prototype are available.

**Acceptance criteria:**
- Each animation timing sheet maps every frame to the gait phase.
- Frame count and timing are justified rather than guessed.
- Left/right leads are clearly distinguished for asymmetrical gaits.

## HOR-031 — Create and review a Muybridge-inspired motion-study contact sheet

**Priority:** P0  
**Labels:** [ART] [QA]  
**Depends on:** HOR-003, HOR-030, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Produce a contact sheet showing the key poses of walk, trot, canter, and gallop.
- Use the uploaded image as a composition/timing-study inspiration only.
- Add footfall labels and frame numbers outside the production sprite area.
- Review the silhouette at the actual in-game pixel scale.

**Acceptance criteria:**
- All four gaits are shown in a clear sequence.
- Contact sheet demonstrates correct support/suspension timing.
- The image is approved as the motion target before full animation production.

## HOR-032 — Animate the horse walk cycle

**Priority:** P0  
**Labels:** [ART] [QA]  
**Depends on:** HOR-030, HOR-031, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Animate a complete seamless walk stride.
- Preserve the four-beat footfall order and continuous ground support.
- Animate head/neck, torso, tail, and mane subtly; avoid mechanical body bobbing.
- Include at least one neutral and one relaxed walk variant only if needed by gameplay.

**Acceptance criteria:**
- Hoof contacts follow the approved sequence.
- Feet do not visibly slide during stance.
- Loop has no pop at the cycle boundary.
- Animation remains readable at native pixel size.

## HOR-033 — Animate the horse trot cycle

**Priority:** P0  
**Labels:** [ART] [QA]  
**Depends on:** HOR-030, HOR-031, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Animate diagonal limb pairing with correct suspension timing.
- Research whether the specific animation is an ordinary trot, collected trot, or extended trot and label it accordingly.
- Avoid confusing a trot with a pace (lateral pairs).

**Acceptance criteria:**
- Diagonal pairs are clear and synchronized to the approved reference.
- The suspension phase is represented accurately for the chosen trot style.
- No accidental lateral-pair pacing occurs.

## HOR-034 — Animate canter with both leads

**Priority:** P1  
**Labels:** [ART] [QA]  
**Depends on:** HOR-030, HOR-031, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Create left-lead and right-lead canter loops.
- Represent the three-beat sequence and any relevant footfall dissociation identified by research.
- Ensure the leading foreleg is visually clear.

**Acceptance criteria:**
- Both lead variants are correct and visually distinguishable.
- A direction/turning rule selects the appropriate lead or transitions between leads.
- Loop is seamless and has correct foot contact.

## HOR-035 — Animate the gallop/racing stride with both leads

**Priority:** P0  
**Labels:** [ART] [QA]  
**Depends on:** HOR-030, HOR-031, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Create the principal race gallop animation.
- Create left-lead and right-lead variants.
- Represent the four-beat sequence, extension, suspension, and recovery phases.
- Make the stride powerful without making the torso stretch or contract unnaturally.
- Keep hoof trajectories and ground contact consistent with the approved timing sheet.

**Acceptance criteria:**
- Gallop is not a faster copy of canter or trot.
- All four legs have correct sequence and timing according to the selected gallop reference.
- No hoof pops through the ground, foot skating, or torso teleportation.
- Animation reads as a racehorse under a jockey at native size and in motion.
- Equestrian reviewer signs off or records required corrections.

## HOR-036 — Create gait transitions and speed states

**Priority:** P1  
**Labels:** [ART] [CODE] [QA]  
**Depends on:** HOR-032, HOR-033, HOR-034, HOR-035, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Create transitions for stand → walk → trot → canter → gallop and reverse transitions.
- Define acceleration and deceleration blending so the horse does not instantly change stride.
- Support lead changes where required by race direction/turns.
- Decide how the horse enters and exits a sprint burst.

**Acceptance criteria:**
- No one-frame pose jumps when changing gait.
- Speed, animation cadence, and ground travel remain synchronized.
- Lead changes do not create a visibly impossible limb crossing.

## HOR-037 — Create stable idle and horse behavior animations

**Priority:** P1  
**Labels:** [ART]  
**Depends on:** HOR-020, HOR-022, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Create idle weight shifts, ear movement, head turns, tail swishes, grazing/eating, drinking, and resting where these interactions are used.
- Add personality variants through timing/gesture rather than exaggerated cartoon movement.

**Acceptance criteria:**
- Idle loops are subtle and do not look robotic.
- Animation variants do not clip through props or stable walls.

## HOR-038 — Create start, stop, turn, and cornering animation states

**Priority:** P1  
**Labels:** [ART] [CODE] [QA]  
**Depends on:** HOR-036, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Create controlled halt, acceleration start, braking, and turn states.
- Research and model appropriate body balance on turns.
- Ensure the jockey moves with the horse rather than remaining rigid.

**Acceptance criteria:**
- Transitions have no sudden pose pops.
- Turning does not look like the horse is rotating around its center without shifting weight.
- Stopping does not use an unsafe or visually impossible pose.

## HOR-039 — Animate the jockey in sync with every race gait

**Priority:** P0  
**Labels:** [ART] [RESEARCH] [QA]  
**Depends on:** HOR-003, HOR-035, HOR-050, HOR-017, HOR-000
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Research flat-racing jockey posture and the relationship between rider and horse movement.
- Create the racing crouch, rein position, stirrup/leg position, and torso movement.
- Sync jockey animation to horse gait without making the rider appear weightless or detached.
- Create matching rider animation variants for walk, trot, canter, and gallop where used.

**Acceptance criteria:**
- Hands remain connected to reins and feet remain correctly placed in stirrups.
- Rider's center and posture follow the horse's movement plausibly.
- No visible clipping through the horse, saddle, or equipment.
- Specialist review is completed before race animation is approved.

## HOR-040 — Create ranch-view horse locomotion

**Priority:** P1  
**Labels:** [ART] [QA]  
**Depends on:** HOR-001, HOR-032, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Produce ranch-view idle and walk animation in the approved 4-way or 8-way direction set.
- Preserve horse volume and apparent scale as it moves through the isometric world.
- Define whether diagonal directions use dedicated frames or a controlled reuse strategy.

**Acceptance criteria:**
- Horse feet stay aligned to the isometric ground plane.
- Sprite scale and shadow placement remain consistent across directions.
- Direction changes do not cause the horse to flip in a visually confusing way.

## HOR-041 — Create animation review and regression sheet

**Priority:** P0  
**Labels:** [QA] [ART]  
**Depends on:** HOR-032, HOR-033, HOR-034, HOR-035, HOR-039, HOR-017
**Skills:** `equine-locomotion-animation`; `aseprite-pixel-art-production`; `sprite-export-and-validation`; specialist review via HOR-140.

**Work:**
- Export every animation as a numbered contact sheet and animated preview.
- Review at native resolution, enlarged nearest-neighbor, and actual in-engine speed.
- Check footfall order, hoof contact, body rhythm, rider synchronization, silhouette readability, and loop seam.
- Keep a correction log by frame number.

**Acceptance criteria:**
- Every gait has a signed-off contact sheet and preview.
- All failed checks are fixed before the animation is marked done.
- A future edit to a gait triggers the same regression review.

---

# E04 — Jockey, tack, racing apparel, and equipment art

## HOR-049 — Create the reusable jockey, tack, and racing-equipment art skill

**Priority:** P0  
**Labels:** [ART] [RESEARCH] [QA]  
**Depends on:** HOR-018, HOR-019, HOR-020, HOR-024, HOR-029, HOR-005, HOR-017, HOR-000
**Skills:** `aseprite-pixel-art-production`; `sprite-export-and-validation`; `specialist-research-and-decision-synthesis` (creates and validates `jockey-tack-equipment-art`).

**Goal:** Standardize production of jockey sprites, racing apparel, horse tack, equipment icons, attachment points, and equipment combinations.

**Work:**
- Create `.agents/skills/jockey-tack-equipment-art/SKILL.md`.
- Define item research intake and labels: standard, optional, discipline-specific, jurisdiction-dependent, visual-only, or gameplay-affecting.
- Document modular sprite layers and attachment anchors for rider, helmet, silks, breeches, boots, gloves, saddle, pad/number cloth, bridle, reins, bit, noseband, girth, stirrups, blinkers, and approved accessories.
- Define compositing order, occlusion rules, rider/horse scale, race-view readability, and checks for clipping/floating.
- Include a repeatable workflow for equipment catalogue entries and matching inventory icons.
- Include preview matrices for multiple horse breeds, jockey silk designs, and tack combinations.

**Acceptance criteria:**
- Skill is validated on at least three materially different horse/tack/jockey combinations.
- Reins, rider position, saddle placement, stirrups, and equipment layer order pass visual review across the approved race animation.
- Every new race equipment asset or modular combination uses the skill.
- Unverified legal or discipline-specific details remain flagged for research instead of being treated as universal facts.

## HOR-050 — Create the jockey character base and riding poses

**Priority:** P0  
**Labels:** [ART] [RESEARCH]  
**Depends on:** HOR-001, HOR-003, HOR-013, HOR-049, HOR-017, HOR-000
**Skills:** `jockey-tack-equipment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Work:**
- Draw a jockey silhouette that fits the chosen horse scale and view.
- Create mounted racing crouch, upright mounted position, dismount/standing pose, and basic stable-yard pose if needed.
- Establish clear attachment points for helmet, goggles, silks, breeches, boots, gloves, body protector, reins, and stirrups.

**Acceptance criteria:**
- Jockey silhouette reads clearly at native scale.
- Rider proportions and riding posture receive specialist review.
- Body parts/equipment can be recolored or swapped without redrawing the entire rider.

## HOR-051 — Create modular jockey silks and team colors

**Priority:** P1  
**Labels:** [ART] [CODE]  
**Depends on:** HOR-050, HOR-049, HOR-017
**Skills:** `jockey-tack-equipment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Work:**
- Create modular racing jerseys/silks with contrasting body, sleeve, cap/helmet-cover colors, stripes, hoops, stars, checks, and simple geometric patterns.
- Define a palette-safe customization system.
- Keep player and rival color schemes distinguishable during a crowded race.

**Acceptance criteria:**
- At least 8 readable silk designs are available for initial content.
- Colors remain identifiable on the race background and do not collide with UI/track colors.
- Silks can be assigned to jockeys without changing body animation.

## HOR-052 — Create jockey protective clothing and accessories

**Priority:** P1  
**Labels:** [ART] [RESEARCH]  
**Depends on:** HOR-005, HOR-050, HOR-049, HOR-017, HOR-000
**Skills:** `jockey-tack-equipment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Items to research and represent as appropriate:**
- Riding helmet and helmet cover.
- Goggles.
- Racing silks/jersey.
- Breeches/white riding pants.
- Riding boots.
- Gloves.
- Body protector.
- Optional/regulated riding crop or whip.

**Acceptance criteria:**
- Every item is labelled as standard, optional, or rule-dependent in the item catalogue.
- Equipment is drawn as modular layers or accessories where practical.
- No item is given a gameplay effect until the design explicitly approves it.

## HOR-053 — Create racehorse tack and horse-worn equipment

**Priority:** P1  
**Labels:** [ART] [RESEARCH]  
**Depends on:** HOR-005, HOR-024, HOR-049, HOR-017, HOR-000
**Skills:** `jockey-tack-equipment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Items to research and represent as appropriate:**
- Racing saddle.
- Saddle pad/number cloth.
- Bridle.
- Reins.
- Bit.
- Noseband.
- Girth/cinch.
- Stirrups and stirrup leathers.
- Blinkers/hood.
- Horse boots or bandages where appropriate.
- Horseshoes (visual abstraction may be subtle at pixel scale).
- Optional race-day/exercise sheet.

**Acceptance criteria:**
- Equipment dimensions and attachment points are plausible.
- Saddle and rider sit in the right area of the horse's back.
- Reins connect rider hands to bridle without unexplained gaps.
- Horse equipment is separated from coat/markings so the horse can be sold or re-equipped.

## HOR-054 — Implement modular rider-and-tack sprite composition

**Priority:** P1  
**Labels:** [ART] [CODE] [QA]  
**Depends on:** HOR-039, HOR-051, HOR-052, HOR-053, HOR-049, HOR-017
**Skills:** `jockey-tack-equipment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Work:**
- Define layer order and attachment points for horse, tack, rider, silks, and effects.
- Support equipment combinations without creating incorrect overlaps.
- Provide a preview tool or test scene for checking combinations.

**Acceptance criteria:**
- At least three horse/tack/jockey combinations render correctly across the approved race gait.
- No equipment floats, disappears behind the wrong layer, or changes position between frames.

## HOR-055 — Create pre-race and race-day props

**Priority:** P1  
**Labels:** [ART] [RESEARCH]  
**Depends on:** HOR-005, HOR-049, HOR-017, HOR-000
**Skills:** `jockey-tack-equipment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Candidate props:**
- Weighing scale/area.
- Saddle-up rack and tack stand.
- Bridle hooks and saddle racks.
- Race number cloths.
- Jockey room lockers/benches.
- Mounting yard/paddock railings.
- Starting stalls/gates.
- Racecourse rails and markers.
- Finish line and photo-finish camera.
- Race clock, scoreboard, winner board, and trophy.
- Winner enclosure / presentation area.

**Acceptance criteria:**
- Race-day flow is represented spatially in a concept map.
- Each prop has a gameplay purpose or is explicitly marked as decorative.
- Props are drawn in the correct scale for jockeys and horses.

## HOR-056 — Create equipment item icons and catalogue data

**Priority:** P1  
**Labels:** [ART] [CODE]  
**Depends on:** HOR-052, HOR-053, HOR-049, HOR-017
**Skills:** `jockey-tack-equipment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Work:**
- Create inventory/UI icons for all approved jockey, tack, care, and stable items.
- Define item ID, name, category, description, stackability, durability/maintenance if applicable, purchase price, and equip slot.
- Distinguish visual-only items from items with game effects.

**Acceptance criteria:**
- Every item in the initial catalogue has an icon and data entry.
- UI icon style is consistent and readable at its display size.
- Data IDs remain stable if display names are localized later.

## HOR-057 — Implement inventory, equipment slots, and item ownership

**Priority:** P1  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-056, HOR-054, HOR-049, HOR-017
**Skills:** `jockey-tack-equipment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Work:**
- Track player-owned supplies, tack, jockey equipment, and consumables.
- Define equipment slots and compatibility rules for horse and jockey.
- Implement buy, sell, equip, unequip, consume, and transfer actions as appropriate.
- Separate cosmetic ownership from items that modify gameplay.

**Acceptance criteria:**
- Items cannot be equipped to an incompatible slot.
- Ownership and equipped state persist after save/load.
- Transactions update the financial ledger exactly once.

---

# E05 — Ranch environment, buildings, and everyday props

## HOR-059 — Create the reusable isometric environment and prop art skill

**Priority:** P0  
**Labels:** [ART] [DESIGN] [QA]  
**Depends on:** HOR-018, HOR-019, HOR-013, HOR-001, HOR-017
**Skills:** `aseprite-pixel-art-production`; `sprite-export-and-validation` (creates and validates `isometric-environment-art`).

**Goal:** Make repeated production of isometric tiles, buildings, fences, furniture, care props, market props, and NPC environment assets consistent and grid-correct.

**Work:**
- Create `.agents/skills/isometric-environment-art/SKILL.md`.
- Document the chosen projection, tile dimensions, grid coordinates, footprints, pivot/anchor conventions, height/occlusion rules, shadow direction, collision/walkability metadata, and palette constraints.
- Define workflows for ground tiles and transitions, buildings, placeable props, interactive objects, and decorative assets.
- Include Aseprite templates and preview scenes/contact sheets for testing seams, overlaps, scale beside horse/jockey sprites, and interaction readability.
- Define asset metadata fields for footprint, rotation support, interaction point, walkability, collision, and decorative/gameplay classification.

**Acceptance criteria:**
- The skill is validated on a ground tile set, one building, and at least two props of different footprints.
- Test-map previews show no tile seams, broken grid alignment, or incorrect occlusion.
- All new isometric environment asset groups use the skill and the export/validation skill.

## HOR-060 — Create the isometric ground tileset

**Priority:** P0  
**Labels:** [ART]  
**Depends on:** HOR-001, HOR-013, HOR-059, HOR-017
**Skills:** `isometric-environment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Work:**
- Create grass, dirt, packed earth, stable floor, gravel/path, paddock, and track surface tiles as needed.
- Define tile dimensions, isometric projection, edge rules, transitions, and collision footprint.
- Add seasonal/color variants only after the core set is approved.

**Acceptance criteria:**
- Tiles connect without seams or accidental gaps.
- Grid and projection are consistent across the environment.
- A test map demonstrates ground, path, fence, and building alignment.

## HOR-061 — Create land plot and build-placement visualization

**Priority:** P1  
**Labels:** [ART] [CODE] [QA]  
**Depends on:** HOR-060, HOR-059, HOR-017
**Skills:** `isometric-environment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Work:**
- Draw placement footprints, valid/invalid previews, rotation indicators, and selection highlights.
- Define building collision/occupancy data and walkable tiles.
- Support moving and rotating buildings after placement if included in the approved design.

**Acceptance criteria:**
- Player can tell where a building will fit before spending money.
- Buildings cannot overlap forbidden footprints or block essential paths without warning.
- Placement preview matches final visual placement.

## HOR-062 — Create ranch buildings

**Priority:** P1  
**Labels:** [ART] [DESIGN]  
**Depends on:** HOR-060, HOR-004, HOR-059, HOR-017
**Skills:** `isometric-environment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Initial building candidates:**
- Small stable with stalls.
- Paddock and fencing.
- Feed/storage shed.
- Tack room.
- Training area/track.
- Veterinary treatment area.
- Breeding/foaling stable (may be post-MVP).
- Staff room/office.

**Acceptance criteria:**
- Each building has a clean isometric silhouette and a defined footprint.
- Doors/entries align with paths and interaction points.
- Building variants/upgrades reuse a consistent visual language.

## HOR-063 — Create stable and horse-care props

**Priority:** P1  
**Labels:** [ART] [RESEARCH]  
**Depends on:** HOR-006, HOR-062, HOR-059, HOR-017, HOR-000
**Skills:** `isometric-environment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Candidate assets:**
- Stall door, partitions, bedding, hay rack, feed bucket, water bucket/trough.
- Hay bale, hay net, feed bin, storage sack, salt/mineral block.
- Grooming brushes, curry comb, body brush, mane/tail comb, hoof pick, sponge, towel, wash bucket.
- Tack rack, saddle stand, bridle hooks, tack-cleaning supplies.
- Rugs/blankets, fly mask/sheet, stable bandages, storage chest.

**Acceptance criteria:**
- Every prop has a scale reference beside a horse sprite.
- Props are grouped by function and inventory category.
- Items that are discipline- or region-specific are marked for later research.

## HOR-064 — Create paddock and outdoor ranch props

**Priority:** P1  
**Labels:** [ART]  
**Depends on:** HOR-060, HOR-062, HOR-059, HOR-017
**Skills:** `isometric-environment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Candidate assets:**
- Fences, gates, posts, rails, shelter, trees, bushes, flowers, water trough, hay feeder, shade, benches, lamps, paths, signs, wheelbarrow, manure pile.
- Arena/lunge ring elements and training obstacles if included.

**Acceptance criteria:**
- Props can be placed on the isometric grid without visual overlap problems.
- Decorative assets do not obscure horse interactions.
- Color variants preserve the same palette and light direction.

## HOR-065 — Create veterinary and farrier assets

**Priority:** P2  
**Labels:** [ART] [RESEARCH]  
**Depends on:** HOR-006, HOR-062, HOR-059, HOR-017, HOR-000
**Skills:** `isometric-environment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Candidate assets:**
- Veterinary examination area, medical cabinet, first-aid box, thermometer/medical bag, examination mat or stocks only if research deems appropriate.
- Farrier tool kit, hoof stand, rasp, nippers, shoe rack, anvil/portable forge if included.

**Acceptance criteria:**
- Props support the in-game care workflow without presenting detailed real-world medical instructions.
- Specialist review is completed for any detailed treatment or farriery scene.

## HOR-066 — Create transport and market-location assets

**Priority:** P2  
**Labels:** [ART] [RESEARCH]  
**Depends on:** HOR-005, HOR-062, HOR-059, HOR-017, HOR-000
**Skills:** `isometric-environment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Candidate assets:**
- Horse trailer/transport vehicle.
- Auction yard, auction ring, viewing stalls, seller stands, auctioneer podium, sale board.
- Stable signage, loading ramp, transport crates/equipment only where appropriate.

**Acceptance criteria:**
- Transport and market locations have clear gameplay interactions.
- Horse loading/unloading animation is planned before any scene that implies loading.

## HOR-067 — Create ranch NPC roles and character sprites

**Priority:** P2  
**Labels:** [ART] [DESIGN]  
**Depends on:** HOR-006, HOR-050, HOR-059, HOR-017
**Skills:** `isometric-environment-art`; `aseprite-pixel-art-production`; `sprite-export-and-validation`.

**Roles:** stable hand/groom, trainer, veterinarian, farrier, breeder, ranch manager, auctioneer, race steward, vendor, and rival horse owner.

**Acceptance criteria:**
- NPC roles can be recognized through clothing, props, and interaction context.
- Character art follows the same pixel scale and palette as the ranch environment.

---

# E06 — Racing gameplay and racecourse simulation

## HOR-078 — Create the reusable gameplay feature implementation and test skill

**Priority:** P0  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-002, HOR-016, HOR-017
**Skills:** `specialist-research-and-decision-synthesis` for unresolved technical choices; creates and validates `gameplay-feature-implementation`.

**Goal:** Standardize repeated gameplay implementation so agents produce maintainable, data-driven features with tests, save compatibility, and clear failure handling.

**Work:**
- Create `.agents/skills/gameplay-feature-implementation/SKILL.md`.
- Document the feature workflow: requirement clarification → state/data model → system boundaries → implementation plan → tests → UI/integration → save/load compatibility → debug/telemetry hooks → review.
- Define project conventions for naming, modules, data-driven balancing, deterministic random generation, event handling, economy transactions, and avoiding duplicated business rules.
- Include testing guidance for unit, integration, simulation/property, and regression tests as supported by the chosen engine.
- Require edge-case coverage for money changes, horse ownership, breeding links, time progression, and save-version migration whenever relevant.
- Add patterns for keeping formulas/configuration tunable rather than scattering constants through gameplay code.

**Acceptance criteria:**
- The skill is tested on at least two different gameplay features or one feature plus a meaningful automated test harness.
- A clean agent session can implement a small feature from the skill without relying on previous chat context.
- Code tasks in E06–E10 reference this skill whenever they involve gameplay implementation or tests.
- Any recurring code review finding is incorporated before similar systems are implemented.

## HOR-080 — Define the race rules and event model

**Priority:** P0  
**Labels:** [DESIGN] [RESEARCH]  
**Depends on:** HOR-001, HOR-004, HOR-005, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Define race distance classes, field size, entry requirements, entry fees, prize distribution, and disqualification/withdrawal handling at a game-appropriate level.
- Determine which rules are authentic references and which are simplified for gameplay.
- Define race day sequence: registration, horse selection, equipment check, pre-race, start, race, photo finish/result, recovery.

**Acceptance criteria:**
- One complete race flow is documented from entry to payout.
- Every rule that affects player decisions is visible before entry.
- The design clearly distinguishes fictional rules from real-world racing regulations.

## HOR-081 — Build the first playable race prototype

**Priority:** P0  
**Labels:** [CODE] [ART] [QA]  
**Depends on:** HOR-001, HOR-008A, HOR-020, HOR-035, HOR-039, HOR-080, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Create one race track, one player horse, a small field of AI rivals, start/finish states, and a result screen.
- Implement the approved input model for acceleration, pace/stamina control, and lane/position changes if the selected camera supports them.
- Keep the first prototype focused on feel, readability, and feedback rather than content volume.

**Acceptance criteria:**
- Player can complete a race from start to finish.
- Horse animation speed is synchronized to movement speed.
- Player understands when the horse is tired, accelerating, or recovering.
- Race result is deterministic enough to test and tune.

## HOR-082 — Define horse attributes and race-performance mapping

**Priority:** P1  
**Labels:** [DESIGN] [CODE]  
**Depends on:** HOR-081, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Define how speed, acceleration, stamina, recovery, agility, temperament, health, fatigue, and training influence performance.
- Keep attributes data-driven and tunable.
- Avoid a single dominant attribute that makes all other traits irrelevant.

**Acceptance criteria:**
- Attribute effects are documented and testable.
- Two horses with different strengths can win under different race conditions.
- Player can understand why a horse performed as it did.

## HOR-083 — Implement stamina, pace, and recovery during a race

**Priority:** P1  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-082, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Implement stamina drain and recovery rules.
- Connect sprint bursts to an explicit cost and recovery window.
- Ensure horse condition before the race affects the starting state.

**Acceptance criteria:**
- Spamming acceleration/sprint is not always optimal.
- Different stamina profiles create different race strategies.
- HUD communicates stamina state clearly.

## HOR-084 — Implement rival horse AI and race positioning

**Priority:** P1  
**Labels:** [CODE] [QA]  
**Depends on:** HOR-081, HOR-082, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Implement rival pacing, lane choice, overtaking, drafting or pack behavior only if supported by the selected race view.
- Create distinct rival skill profiles.
- Prevent AI from visibly clipping through horses or track boundaries.

**Acceptance criteria:**
- Race outcomes are not purely random.
- Rivals exhibit distinguishable strategies.
- AI does not cheat in a way the player can visibly detect.

## HOR-085 — Create racecourse environment and surfaces

**Priority:** P1  
**Labels:** [ART] [DESIGN]  
**Depends on:** HOR-001, HOR-055, HOR-081, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Create start/finish line, track rail, track surface, distance markers, stands, spectator background, scoreboard, and race-day decorations.
- Determine whether track surface and weather affect performance in MVP or are visual-only.

**Acceptance criteria:**
- A complete race scene is readable and visually distinct from the ranch.
- Track geometry supports the selected camera and gameplay lanes.
- Visual-only features are not accidentally treated as gameplay modifiers.

## HOR-086 — Implement race betting with in-game currency

**Priority:** P1  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-080, HOR-084, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Allow the player to bet on non-player races or other competitors.
- Show odds, potential payout, wager amount, and risk before confirmation.
- Use fictional in-game currency only; no real-money wagering, cash-out, or external payment mechanics.
- Ensure odds are generated from simulated form/attributes and are not a guaranteed prediction.

**Acceptance criteria:**
- Player sees the wager and possible return before confirming.
- Payout calculation is test-covered.
- Betting cannot create negative balance or bypass game economy constraints.

## HOR-087 — Implement race results, earnings, and horse history

**Priority:** P1  
**Labels:** [CODE] [UI] [QA]  
**Depends on:** HOR-081, HOR-080, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Record finishing place, time, prize, entry fee, horse condition changes, and race metadata.
- Update horse profile and financial ledger.
- Show a clear result/reward presentation.

**Acceptance criteria:**
- Every race is recorded exactly once.
- Money and horse history update consistently after a race.
- Player can inspect past results.

## HOR-088 — Implement race entry, registration, and horse eligibility

**Priority:** P1  
**Labels:** [CODE] [UI] [DESIGN] [QA]  
**Depends on:** HOR-080, HOR-090, HOR-087, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Display available races, entry deadline, distance, class, fee, field size, and prize information.
- Validate horse age, health/condition, race class, and any required equipment.
- Register the chosen horse, deduct the fee at the agreed point, and show confirmation.
- Allow withdrawal with clearly defined financial consequences.

**Acceptance criteria:**
- Ineligible horses cannot be entered and receive a clear reason.
- A horse cannot be entered into overlapping events.
- Registration and fee handling persist correctly across save/load.

## HOR-089 — Implement reputation, race tiers, and championship progression

**Priority:** P2  
**Labels:** [CODE] [DESIGN] [UI]  
**Depends on:** HOR-087, HOR-111, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Define player and ranch reputation separately if both are retained from the PRD.
- Unlock regional, national, and elite events through reputation and racing achievements.
- Add championship events with entry requirements and unique rewards.

**Acceptance criteria:**
- Every unlock condition is visible to the player.
- Reputation is earned from clearly defined achievements rather than arbitrary time played.
- The progression system can be tuned in data.

---

# E07 — Horse care, training, and staff simulation

## HOR-090 — Implement horse condition model

**Priority:** P1  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-006, HOR-082, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Define health, energy, fatigue, hunger, hydration, cleanliness, and stress as separate or combined variables only where necessary.
- Set thresholds and recovery behavior.
- Make the UI explain which condition is affecting racing or training.

**Acceptance criteria:**
- Condition changes are predictable and testable.
- Poor condition has understandable consequences.
- The system does not require repetitive micro-management every few minutes.

## HOR-091 — Implement feeding, water, grooming, and stable supplies

**Priority:** P1  
**Labels:** [CODE] [DESIGN]  
**Depends on:** HOR-063, HOR-090, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Add feed and water actions, grooming actions, supply inventory, and recurring supply costs.
- Keep nutrition simulation game-oriented; do not present it as a real feeding plan.
- Support employee automation after staff hiring is implemented.

**Acceptance criteria:**
- Player can care for a horse using a small number of understandable actions.
- Supplies are consumed consistently and can be restocked.
- Care actions produce visible feedback and update horse condition.

## HOR-092 — Implement horse training and training plans

**Priority:** P1  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-082, HOR-090, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Allow training focus on speed, stamina, acceleration, agility, or recovery as approved.
- Model training benefit, fatigue, recovery, and potential caps.
- Add trainer skill modifiers after employees are implemented.

**Acceptance criteria:**
- Training provides visible but gradual improvement.
- Overtraining has a predictable downside and is never the best strategy.
- Potential limits are respected.

## HOR-093 — Implement veterinary care, injury, and recovery abstraction

**Priority:** P2  
**Labels:** [RESEARCH] [CODE] [QA]  
**Depends on:** HOR-006, HOR-065, HOR-090, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Define a small set of game injuries/illness states without presenting diagnosis/treatment instructions.
- Define rest, treatment cost, recovery time, and return-to-racing clearance.
- Avoid graphic or distressing depictions.

**Acceptance criteria:**
- Injuries are understandable and recoverable.
- A horse cannot be raced when the game marks it unfit.
- All medical details remain abstract and receive appropriate review.

## HOR-094 — Implement farrier and hoof-care schedule abstraction

**Priority:** P2  
**Labels:** [RESEARCH] [CODE]  
**Depends on:** HOR-006, HOR-065, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Add periodic hoof-care requirement as a manageable schedule item.
- Define costs, warnings, and the farrier's role.
- Do not model hoof trimming or shoeing as a how-to simulation.

**Acceptance criteria:**
- Player can schedule/pay for hoof care.
- The effect is understandable and does not require technical real-world knowledge.

## HOR-095 — Implement employee hiring, wages, and task automation

**Priority:** P1  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-006, HOR-090, HOR-091, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Roles:** stable hand/groom, trainer; later veterinarian, farrier, breeding specialist, and ranch manager.

**Work:**
- Implement contracts, salaries, skill levels, work assignments, capacity, and recurring payments.
- Automate routine tasks only when the player has hired the appropriate role.
- Make employee efficiency visible in the UI.

**Acceptance criteria:**
- Hiring reduces manual workload but increases expenses.
- Player can inspect salary and responsibilities before hiring.
- Payroll is recorded in the financial ledger.

---

# E08 — Breeding, genetics, foals, and pedigree

## HOR-100 — Design the game's genetics and inheritance model

**Priority:** P1  
**Labels:** [RESEARCH] [DESIGN]  
**Depends on:** HOR-007, HOR-022, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Separate inherited visual traits (coat, markings, mane/tail) from gameplay traits (speed, stamina, temperament, health, potential).
- Define parent contribution, variance, recessive/rare outcomes if supported by research, and limits on selective-breeding exploits.
- Define how hidden genetic potential is revealed over time.

**Acceptance criteria:**
- Model is specified with examples and test cases.
- Player can understand the broad logic without seeing every hidden value.
- Genetics is clearly presented as a game simulation, not a scientific breeding tool.

## HOR-101 — Implement horse breeding workflow

**Priority:** P1  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-100, HOR-062, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Validate breeding eligibility and facility requirements.
- Select sire and dam, calculate cost/time, create breeding record, and resolve success/offspring generation.
- Define cooldowns and limit repeated breeding.
- Create clear results and foal acquisition flow.

**Acceptance criteria:**
- Breeding consumes appropriate resources and time.
- Offspring are linked to both parents and receive generated identity/attributes.
- The result is randomized but bounded by the approved model.

## HOR-102 — Implement coat color and marking inheritance

**Priority:** P2  
**Labels:** [RESEARCH] [CODE] [ART]  
**Depends on:** HOR-023, HOR-100, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Implement the approved visual inheritance rules.
- Ensure rendered coat patterns are compatible with the art variants.
- Add tests for common and rare combinations.

**Acceptance criteria:**
- Child appearance is derived from parent data and approved variation rules.
- No missing or unsupported coat sprite is generated.
- Rare outcomes are possible but not guaranteed.

## HOR-103 — Implement foal growth and development

**Priority:** P2  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-025, HOR-101, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Define foal/young/adult age stages and elapsed game time.
- Gate training, racing, and breeding by age stage.
- Reveal potential gradually through development and observation.

**Acceptance criteria:**
- Age progression is consistent across save/load.
- An underage horse cannot be entered into an adult race.
- Growth creates meaningful milestones without excessive wait time.

## HOR-104 — Implement pedigree and bloodline views

**Priority:** P1  
**Labels:** [CODE] [UI] [QA]  
**Depends on:** HOR-101, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Store parent/offspring relationships and race history.
- Display a readable family tree and key inherited traits.
- Support multi-generation navigation.

**Acceptance criteria:**
- Pedigree remains correct after horses are sold or retired.
- Parentage cannot be overwritten accidentally.
- UI remains usable with several generations.

## HOR-105 — Define retirement and later-life horse management

**Priority:** P2  
**Labels:** [RESEARCH] [DESIGN] [CODE]  
**Depends on:** HOR-007, HOR-103, HOR-104, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Resolve the open life-cycle decision for racing retirement, breeding eligibility, continued ranch life, and end-of-life handling.
- Ensure the design is respectful and does not turn animal death into a punitive or sensational mechanic.
- Preserve a retired horse's profile, pedigree, and achievements.

**Acceptance criteria:**
- A documented retirement flow exists.
- Retired horses remain represented in stable history and pedigree.
- No horse is removed from the player's history when it leaves active racing.

---

# E09 — Horse market, auctions, inventory, and economy

## HOR-110 — Implement hidden-stat horse acquisition and reveal

**Priority:** P0  
**Labels:** [CODE] [DESIGN] [UI] [QA]  
**Depends on:** HOR-008A, HOR-020, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Define information visible before purchase versus after ownership.
- Generate horse attributes from data-driven templates with bounded randomness.
- Reveal the full profile when ownership transfers to the player.
- Consider paid inspection hints only after the basic loop is validated.

**Acceptance criteria:**
- Player cannot inspect hidden stats before the reveal unless a specific approved mechanic permits it.
- Horse generation is reproducible in tests.
- The acquisition moment communicates the reveal clearly and fairly.

## HOR-111 — Implement horse buying, selling, and valuation

**Priority:** P1  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-110, HOR-104, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Calculate value from age, attributes, potential, pedigree, health, racing record, and appearance/rarity where relevant.
- Support direct purchase and sale.
- Require confirmation for high-value transactions and show current maintenance costs.

**Acceptance criteria:**
- Price calculation is data-driven and test-covered.
- A poor racer may still have breeding value.
- Horse ownership, capacity, money, and transaction ledger update atomically.

## HOR-112 — Implement auction listings and bidding

**Priority:** P2  
**Labels:** [CODE] [DESIGN] [QA]  
**Depends on:** HOR-111, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Create NPC seller/listing data, opening bids, bid increments, auction timers, and simulated bidders.
- Decide whether the player can list their own horses in MVP or a later update.
- Provide enough visible information for informed but uncertain decisions.

**Acceptance criteria:**
- Auction outcome and transfer are deterministic in tests.
- Player cannot bid beyond available funds.
- Expired auctions resolve exactly once.

## HOR-113 — Implement the financial ledger and dashboard

**Priority:** P1  
**Labels:** [CODE] [UI] [QA]  
**Depends on:** HOR-087, HOR-091, HOR-095, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Record all income and expenses by category.
- Display current balance, period income, period expenses, upcoming recurring payments, and major horse/facility costs.
- Provide transaction detail/history.

**Acceptance criteria:**
- Every financial action creates exactly one ledger entry.
- Dashboard totals reconcile to transaction history.
- Player can identify the biggest recurring costs.

## HOR-114 — Balance the economy and create recovery paths

**Priority:** P1  
**Labels:** [RESEARCH] [DESIGN] [CODE] [QA]  
**Depends on:** HOR-008, HOR-113, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Run simulated player journeys and economy scenarios.
- Test losing streaks, overbuying, underperforming horses, payroll, injury, and expensive breeding.
- Add recovery options such as selling horses, reducing staff, entering lower-cost races, and pausing optional spending.

**Acceptance criteria:**
- No ordinary sequence of losses makes the save unwinnable without warning.
- The player receives clear warnings before predictable financial trouble.
- Economy can be tuned without code changes.

---

# E10 — UI, onboarding, time, and persistence

## HOR-120 — Create UI visual system and navigation

**Priority:** P0  
**Labels:** [DESIGN] [ART]  
**Depends on:** HOR-002, HOR-013, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Define typography, panel style, buttons, icons, selection states, tooltips, notifications, and color contrast.
- Design main navigation for Ranch, Horses, Racing, Market, Breeding, Finance, Staff, and Calendar.
- Keep the world visible where possible; avoid covering the horse/ranch with oversized panels.

**Acceptance criteria:**
- UI kit includes all common states.
- Navigation is usable at target resolution and scalable to common PC resolutions.

## HOR-121 — Build horse profile screen

**Priority:** P1  
**Labels:** [UI] [CODE] [QA]  
**Depends on:** HOR-082, HOR-090, HOR-104, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Display identity, breed, age, gender, coat, personality, performance stats, potential, condition, training, equipment, racing history, and pedigree tabs.
- Clearly distinguish current attributes from hidden/estimated potential.

**Acceptance criteria:**
- Player can answer “what is this horse good at?” without navigating several unrelated screens.
- Stats use consistent scales and descriptions.
- Profile remains readable on smaller supported windows.

## HOR-122 — Build inventory and equipment management UI

**Priority:** P1  
**Labels:** [UI] [CODE]  
**Depends on:** HOR-056, HOR-057, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Organize equipment and supplies by category.
- Show stock, equipped state, condition/durability if used, and purchase cost.
- Support equipping approved tack and jockey items.

**Acceptance criteria:**
- The player can identify which equipment is owned, equipped, or missing.
- Invalid equipment combinations are blocked with a clear explanation.

## HOR-123 — Implement game calendar and time controls

**Priority:** P1  
**Labels:** [CODE] [DESIGN] [UI]  
**Depends on:** HOR-008, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Implement pause, normal speed, and faster simulation speed if approved.
- Track days/weeks/months and schedule race entries, payroll, training, recovery, breeding, and construction.
- Define what pauses time and what continues during time acceleration.

**Acceptance criteria:**
- Time progression is predictable and saved.
- Scheduled events fire exactly once.
- Player can pause before important financial or care events.

## HOR-124 — Implement contextual notifications and reminders

**Priority:** P1  
**Labels:** [CODE] [UI] [QA]  
**Depends on:** HOR-090, HOR-113, HOR-123, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Notify about hunger/condition, completed training, race registration, auction endings, breeding/foal milestones, payroll, and construction.
- Prioritize warnings and allow low-priority notices to be reviewed later.

**Acceptance criteria:**
- Notifications do not repeatedly interrupt for the same unresolved event.
- Important deadlines cannot be missed because of silent background events.
- Player can open the relevant horse, screen, or action from a notification.

## HOR-125 — Build first-session onboarding and starting-horse reveal

**Priority:** P0  
**Labels:** [DESIGN] [UI] [CODE] [QA]  
**Depends on:** HOR-110, HOR-120, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Create opening selection with several horses showing limited information.
- Let the player choose one starting horse.
- Reveal its true attributes after acquisition.
- Teach the player to inspect the profile, enter a beginner race, and review costs without a long tutorial.

**Acceptance criteria:**
- New player reaches first horse ownership quickly.
- The reveal feels exciting but not deceptive.
- Player understands the next useful action.

## HOR-126 — Implement save/load and data versioning

**Priority:** P0  
**Labels:** [CODE] [QA]  
**Depends on:** HOR-002, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Define save schema for horses, pedigree, money, staff, ranch layout, items, calendar, races, and settings.
- Add versioning/migration strategy.
- Handle interrupted saves safely.

**Acceptance criteria:**
- Save/load round-trip preserves the complete current game state.
- Invalid/corrupt save produces a recoverable error and does not silently overwrite the only save.
- A schema version is stored.

## HOR-127 — Add settings, controls, and accessibility options

**Priority:** P1  
**Labels:** [DESIGN] [CODE] [QA]  
**Depends on:** HOR-002, HOR-120, HOR-078, HOR-017, HOR-000
**Skills:** `gameplay-feature-implementation`. `specialist-research-and-decision-synthesis` for `[RESEARCH]` tasks.

**Work:**
- Support remappable controls, volume controls, window/fullscreen options, text scaling where feasible, and color/contrast checks.
- Ensure race inputs are usable with keyboard and supported controllers if selected.
- Provide reduced motion/visual effects options if needed.

**Acceptance criteria:**
- Controls are discoverable and remappable.
- UI remains readable at supported resolutions.
- Accessibility limitations are documented rather than hidden.

---

# E11 — Audio and atmosphere

## HOR-129 — Create the reusable audio asset integration skill

**Priority:** P1  
**Labels:** [AUDIO] [CODE] [QA]  
**Depends on:** HOR-017, HOR-002
**Skills:** `specialist-research-and-decision-synthesis` for audio research; creates and validates `audio-asset-integration`.

**Goal:** Standardize repeated audio creation, import, naming, looping, mixing, and animation/gameplay synchronization.

**Work:**
- Create `.agents/skills/audio-asset-integration/SKILL.md`.
- Document file formats, sample-rate/channel expectations, naming, loop points, loudness targets, bus/routing conventions, and engine import settings after the engine is selected.
- Define separate workflows for ambience, UI feedback, hoofbeats by gait/surface, tack sounds, race announcements, and music.
- Include rules for licensing/provenance and for avoiding repetitive or excessively loud loops.
- Define how synchronized sound events are tested against gait timing and game speed.

**Acceptance criteria:**
- Skill is validated on one ambience asset and one event/synchronized asset.
- Sound files are traceable to their source/license and use consistent import settings.
- Future audio batches use the skill and include an in-engine playback check.

## HOR-130 — Research and define the horse/ranch/race sound palette

**Priority:** P1  
**Labels:** [RESEARCH] [AUDIO] [DESIGN]  
**Depends on:** HOR-003, HOR-005, HOR-129, HOR-017, HOR-000
**Skills:** `audio-asset-integration`; `specialist-research-and-decision-synthesis`.

**Work:**
- Research/reference hoof sounds for walk, trot, canter, and gallop on different surfaces.
- Identify horse vocalizations, breathing, snorts, tack jingles, stable ambience, crowd ambience, starting bell/call, announcer, and finish-line sounds.
- Decide which sounds must be original/commissioned or sourced with a clear license.

**Acceptance criteria:**
- Sound list is grouped by gameplay event and environment.
- Hoof cadence matches the gait and surface.
- Every external audio asset has a valid license record.

## HOR-131 — Implement gait-synchronized hoof and tack audio

**Priority:** P2  
**Labels:** [AUDIO] [CODE] [QA]  
**Depends on:** HOR-032, HOR-033, HOR-034, HOR-035, HOR-130, HOR-129, HOR-017
**Skills:** `audio-asset-integration`.

**Work:**
- Trigger hoofbeats based on gait cycle/footfall timing rather than a generic looping sound.
- Add surface variation and restrained tack sounds.
- Ensure sound does not become repetitive or excessively loud.

**Acceptance criteria:**
- Audible footfall rhythm matches the visual gait.
- Audio transitions cleanly between gaits and surfaces.
- Settings can mute or reduce effects.

## HOR-132 — Add ranch and race ambience/music

**Priority:** P2  
**Labels:** [AUDIO] [CODE]  
**Depends on:** HOR-130, HOR-129, HOR-017
**Skills:** `audio-asset-integration`.

**Work:**
- Create or source ranch ambience, racecourse crowd ambience, UI feedback, and music themes.
- Keep ranch mood relaxing and race mood energetic without forcing constant music.

**Acceptance criteria:**
- Sound layers can be controlled independently.
- No unlicensed music or sound is included.

---

# E12 — Quality, playtesting, and release gates

## HOR-140 — Create a horse-animation specialist review checklist

**Priority:** P0  
**Labels:** [QA] [RESEARCH]  
**Depends on:** HOR-003, HOR-017, HOR-000
**Skills:** `equine-locomotion-animation`; `specialist-research-and-decision-synthesis`.

**Checklist must cover:** hoof sequence, support/suspension timing, joint articulation, stride length, head/neck balance, body rotation, tail/mane behavior, lead, rider balance, tack attachment, ground contact, loop seam, and animation readability at actual game scale.

**Acceptance criteria:**
- Checklist is used for every new gait and major horse animation revision.
- Reviewer feedback is logged by frame/issue.
- Critical anatomical/locomotion errors block release of the asset.

## HOR-141 — Create game-wide pixel-art quality checks

**Priority:** P1  
**Labels:** [QA] [ART]  
**Depends on:** HOR-013, HOR-014, HOR-017
**Skills:** `sprite-export-and-validation`; `aseprite-pixel-art-production`; `isometric-environment-art` where relevant.

**Work:**
- Check pixel cluster consistency, outline consistency, palette usage, light direction, sprite pivots, frame alignment, transparency, scaling, and asset naming.
- Check how sprites read at native size on different backgrounds.

**Acceptance criteria:**
- Art review checklist exists and is applied to all shipped asset groups.
- Broken/blurred exports are detected before release.

## HOR-142 — Run vertical-slice playtests

**Priority:** P0  
**Labels:** [QA] [DESIGN]  
**Depends on:** HOR-081, HOR-110, HOR-125, HOR-017
**Skills:** `gameplay-feature-implementation`; `equine-locomotion-animation`; `specialist-research-and-decision-synthesis` for playtest synthesis.

**Work:**
- Test whether a new player understands horse acquisition, stat reveal, race controls, stamina, rewards, and next progression goal.
- Ask players whether the race feels responsive and whether horse movement looks convincing.
- Include at least one participant with equestrian/racing familiarity if possible.

**Acceptance criteria:**
- Findings are recorded and prioritized.
- At least one iteration is made based on observed confusion or gameplay problems.
- No feature is marked successful based only on developer opinion.

## HOR-143 — Run save, economy, animation, and performance regression tests

**Priority:** P1  
**Labels:** [QA] [CODE]  
**Depends on:** HOR-015, HOR-114, HOR-126, HOR-141, HOR-017
**Skills:** `gameplay-feature-implementation`; `sprite-export-and-validation`; applicable domain skills for each regression.

**Work:**
- Test save/load, money reconciliation, horse generation, breeding relationships, race results, animation import, and asset export.
- Profile scene rendering and animation performance with multiple horses on screen.

**Acceptance criteria:**
- Critical systems have repeatable tests.
- No critical data corruption or financial duplication bug remains.
- Performance target is documented and met on the agreed minimum PC specification.

## HOR-144 — Prepare the first playable build

**Priority:** P1  
**Labels:** [CODE] [QA] [DESIGN]  
**Depends on:** P0 vertical slice and MVP tasks, HOR-017
**Skills:** `gameplay-feature-implementation`; `sprite-export-and-validation`; applicable build/release skills.

**Work:**
- Create a build process, version number, input/settings defaults, credits, and known-issues list.
- Confirm all asset licenses and source files are accounted for.
- Create a short gameplay capture and release notes.

**Acceptance criteria:**
- A fresh installation can start and complete the core loop.
- No developer-only tools or test data are exposed unintentionally.
- Build and asset pipeline are documented.

---

# Mandatory skill coverage matrix

The following skills are planned as canonical reusable workflows. The listed task ranges MUST use them after the skill is validated. If an agent discovers another repeated workflow, it must create or extend a skill under HOR-017's policy rather than waiting for a backlog revision.

| Skill | Created by | Required for | Typical reusable outputs |
|---|---|---|---|
| Project skill system / registry | HOR-017 | Every task and every agent session | Skill index, templates, review checklist |
| `specialist-research-and-decision-synthesis` | HOR-000 | HOR-001–009, every `[RESEARCH]` task, and any future external fact-finding | Evidence notes, source logs, decision records, uncertainty register |
| `aseprite-pixel-art-production` | HOR-018 | HOR-012–016, HOR-020–026, HOR-030–041, HOR-050–056, HOR-060–067, and future Aseprite work | `.aseprite` sources, layer/tag structures, previews, reusable scripts |
| `sprite-export-and-validation` | HOR-019 | Every repeated sprite or sprite-sheet delivery | PNGs, JSON metadata, manifests, validation reports |
| `horse-breed-sprite-production` | HOR-027 | HOR-022–026 and every future breed/coat/marking/horse cosmetic batch (HOR-020–021 provide approved base/reference inputs) | Breed reference sheets, base sprites, coat variants, consistency sheets |
| `equine-locomotion-animation` | HOR-029 | HOR-030–041, HOR-039–040, HOR-131 when hoof audio is synced to gait | Footfall charts, timing sheets, cycles, transitions, review sheets |
| `jockey-tack-equipment-art` | HOR-049 | HOR-050–057 and future jockey/tack/equipment content | Modular layers, equipment catalogue, combination previews |
| `isometric-environment-art` | HOR-059 | HOR-060–067 and future ranch/racecourse environment content | Tiles, buildings, props, footprints, placement previews |
| `gameplay-feature-implementation` | HOR-078 | Gameplay/code/test tasks in HOR-080–127 and future gameplay systems | Data models, implementation plans, tests, migration notes |
| `audio-asset-integration` | HOR-129 | HOR-130–132 and future audio batches | Audio assets, import settings, loop/sync test reports |

**Skill lifecycle gate:** A skill is `draft` while its steps are being formed, `validated` only after the acceptance examples pass, and `deprecated` only when the index points to its replacement. Agents must not silently bypass a draft skill: they should use its proven steps, mark uncertainty, and help complete its validation.

# Initial vertical-slice scope

The first demonstrable build should be intentionally small. It should prove the emotional and mechanical core before the project grows into a broad management simulator.

**Required:**

- One small ranch scene (even if the first ranch is rented/shared rather than player-owned).
- One playable horse with a visible profile and hidden-stat reveal moment.
- One complete race track and a small set of rival horses.
- A convincing race gallop with a synchronized jockey.
- At least one other gait (walk) for ranch presentation.
- Basic controls, stamina, race result, prize money, and entry fee.
- A simple care/rest state that influences race readiness.
- Persistent save/load.

**Vertical-slice success test:** A new player selects an unknown horse, discovers its profile, prepares it, races it, understands the result, receives or loses money, and wants to try again.

# Initial MVP scope after vertical slice

- Horse buying and selling.
- More than one initial breed and a meaningful set of coat/marking variations.
- Walk, trot, canter, and gallop animation sets, including the correct leads where applicable.
- Basic race-day tack and jockey equipment.
- Small player-owned ranch, stable, paddock, and building placement.
- Feeding, grooming, rest, training, and basic health/condition.
- Race entry fees, prize money, in-game betting, and financial dashboard.
- Stable hand and trainer hiring.
- Basic breeding with randomized inheritance; advanced genetics can remain post-MVP.
- Horse profile, race history, pedigree starter view, calendar, notifications, and save/load.

# Explicit open decisions — do not guess

1. **Race camera:** side-on versus isometric/3-4 race presentation.
2. **Race interaction:** direct jockey controls versus tactical commands versus hybrid.
3. **Horse direction set in ranch:** 4-way or 8-way movement.
4. **Engine:** not selected in the PRD.
5. **Target pixel scale/resolution:** not selected.
6. **Initial breed roster:** candidate list requires research and approval.
7. **Disciplines:** initial focus appears to be jockey-mounted flat racing; harness racing is not assumed for MVP.
8. **Game-time pacing:** real-time simulation versus discrete time advancement.
9. **Horse life cycle:** retirement, breeding-only use, and end-of-life handling need a respectful design decision.
10. **Breeding realism:** decide how much is scientifically inspired and how much is game abstraction.
11. **Equipment gameplay effects:** visual-only versus stat modifiers; keep visual-only until approved.
12. **Betting scope:** fictional currency only; no real-money gambling or cash-out.
13. **Multiplayer:** excluded from initial plan unless explicitly added later.
14. **Business model:** premium game is provisional, not locked.

# Reference links for research tasks

## Aseprite and MCP

- Aseprite official CLI documentation: https://aseprite.org/docs/cli/ — command-line automation, sprite-sheet export, and JSON metadata.
- Preferred MCP candidate: https://github.com/shin2344234/aseprite-mcp — documents 73 tools, live and batch modes, preview, undo, and `ASEPRITE_PATH` configuration.
- Alternative Lua-first MCP: https://github.com/mattt/aseprite-mcp — exposes Lua execution and PNG inspection with a smaller tool surface.
- Alternative broad-tool MCP candidate: https://github.com/letsagents/aseprite-mcp — documents 76 tools; validate project activity and reliability before adoption.

## Horse movement and breeds

- UC Davis Center for Equine Health, *Move Like A Horse*: https://ceh.vetmed.ucdavis.edu/sites/g/files/dgvnsk4536/files/inline-files/Move%20Like%20A%20Horse.pdf
- IFCE, *The horse's gaits: definitions and figures*: https://equipedia.ifce.fr/en/equipedia-the-universe-of-the-horse-ifce/equestrian-instruction-and-teaching/didactics-and-equestrian-techniques/interdisciplinary-principles/the-horses-gaits-definitions-and-figures
- Montana State University Extension, *Horse Locomotion*: https://animalrangeextension.montana.edu/equine/locomotion.html
- University of Calgary, *Equine*: https://vet.ucalgary.ca/summercamps/animal-interactions/tuesday/equine
- University of Georgia Extension, *Evaluating Common Equine Performance Classes*: https://fieldreport.caes.uga.edu/publications/B1401/evaluating-common-equine-performance-classes/

## Research quality rule

The sources above are starting points, not a replacement for specialist review. For gait animation, use multiple slow-motion recordings and compare them against footfall diagrams. For tack, racing rules, breed characteristics, breeding, and care, research the specific discipline and jurisdiction chosen by the game. Record the date checked and do not generalize a rule from one racing authority to every country.
