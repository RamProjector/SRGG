# Instructions for Future Seedrift Agents

Read this file first, then read [`docs/SEEDRIFT_MASTER_PLAN.md`](docs/SEEDRIFT_MASTER_PLAN.md), before editing the project.

## Mission

Continue the Seedrift Godot 4.7.2 game as a stable spherical-planet exploration experience. Prioritize complete, integrated gameplay systems and a trustworthy playable loop over disconnected prototypes, placeholder features, or cosmetic progress.

Work through related unfinished work in coherent feature slices. A feature is not complete merely because its files, data structures, or public methods exist: its behavior must be integrated with the systems that own and consume it.

## Repository and workspace

1. Work on the explicitly selected existing feature branch or user-designated branch. Do not assume `main` is the working branch.
2. Read `docs/SEEDRIFT_MASTER_PLAN.md` and inspect the relevant implementation before changing code.
3. Use the available authorized repository workspace and editing tools. A particular machine path, sandbox directory, GitHub CLI installation, or external publishing script is not a prerequisite.
4. If the local workspace is unavailable, an authorized GitHub repository editing interface may be used to update files directly on the selected existing branch. Fetch the current file and its blob SHA immediately before replacing it.
5. Do not create a new branch, pull request, or merge unless the user explicitly asks. Keep related changes on the existing designated branch.

## Feature completion

- Prefer complete end-to-end implementations over partial scaffolds.
- Do not add empty stubs, fake success states, hard-coded demo data, or documentation that describes unimplemented behavior as complete.
- Trace the full lifecycle: generation/initialization, runtime updates, consumers/gameplay effects, save/restore where applicable, cleanup, and failure handling.
- Reuse existing deterministic sampling, regional scheduling, spatial indexes, persistence, and resource-management systems instead of creating competing systems.
- Keep performance and storage costs bounded. Prefer packed data, sparse exceptions, deterministic regeneration, active-region scheduling, and explicit capacity limits where appropriate.
- Preserve existing behavior and architecture contracts unless a change is necessary; document any intentional contract change.
- Update the master plan only after the corresponding implementation is actually present. Mark work as complete only when all required integration points exist.

## Implementation workflow

1. Identify the connected unfinished feature and its dependencies.
2. Inspect the relevant scripts, scenes, resources, configuration, and existing tests.
3. Design the complete implementation before editing; split work internally into ordered steps, but do not present scaffolding as a finished feature.
4. Implement the feature and its integrations on the selected branch. Keep commits focused and avoid unrelated churn.
5. Perform targeted validation appropriate to the changed behavior when the feature slice is complete or when the user requests it. Do not let broad audits or unrelated test cleanup displace unfinished feature implementation.
6. Record actual implementation and validation results in the master plan. Never invent test results, audit IDs, performance measurements, or successful runtime behavior.

## Architecture contracts

- `planet_sampler.gd` is the shared deterministic source of terrain and biome signals.
- `planetary_world.gd` owns wraparound and shared planetary coordinate conversions.
- `planetary_clipmap.gd` owns local playable terrain and must always expose an inner ring with `Collision/CollisionShape3D`.
- `hud.gd` must use the shared coordinate API for globe markers; do not duplicate projection math.
- Player and creature visual scripts are presentation only. Preserve gameplay bodies, collision shapes, scan targets, and node names.
- Scannable targets use physics layer 4. Expedition raycasts must use the dedicated scan mask so body collision cannot hide a target.
- Save/load data must be normalized before assignment to typed GDScript fields.
- Keep the protected player spawn area and fall-recovery safeguard.
- New planetary/environmental simulation systems must integrate with existing regional scheduling and deterministic world generation; avoid dense planet-wide simulation grids or per-particle simulation for scalar fields.

## Safe repository updates

- Make changes only on the user-designated existing branch.
- For repository API edits, fetch the latest target file and its current blob SHA immediately before updating it; use the exact branch name and a clear commit message.
- Never overwrite unrelated changes or use stale file content/SHA.
- Never expose credentials, tokens, secrets, or private environment values in code, logs, commits, or responses.
- Do not force-push, rewrite history, bypass branch protections, or merge without explicit user authorization.
- If the required editing capability is unavailable or a safe update cannot be made, explain the exact blocker instead of claiming that files were changed.

## Validation and reporting

- Validation claims must match commands actually run and their results.
- Do not claim a feature is complete based solely on static inspection or documentation.
- Do not run destructive operations against user data or production resources.
- Report what was implemented, which integrations are complete, what validation was actually performed, and any remaining known limitations.
- Recommend the next unfinished feature based on dependencies and user priorities; do not imply that one small iteration completes the entire project.

Do not claim that procedural meshes are authored or animated character assets. Describe them accurately as assembled procedural 3D visuals unless real rigs and animation resources are present.
