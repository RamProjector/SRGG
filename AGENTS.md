# Instructions for Future Seedrift Agents

Read this file first, then read [`docs/SEEDRIFT_MASTER_PLAN.md`](docs/SEEDRIFT_MASTER_PLAN.md), before editing the project.

## Mission

Continue the Seedrift Godot 4.3 game as a stable spherical-planet exploration slice. Prioritize a trustworthy playable loop over new content. Work through one focused defect or feature at a time.

## Required starting checklist

1. Confirm the active workspace is `/home/ubuntu/SRGG-remote`.
2. Read `docs/SEEDRIFT_MASTER_PLAN.md`.
3. Inspect the latest manual audit run with GitHub CLI before choosing work:

   ```bash
   gh run list --repo RamProjector/SRGG --workflow debug-audit.yml --limit 3 --json databaseId,status,conclusion,headSha
   ```

4. Download the newest completed artifact and identify the **first real failure**. Do not work from an old summary if a newer artifact exists.
5. Inspect the relevant script, scene node path, and test assertion before editing.
6. Make the smallest coherent change that addresses that failure.

## One-change rule

Do not combine unrelated fixes. A valid iteration is:

1. diagnose one failure;
2. edit the minimum necessary files;
3. run static checks;
4. publish one commit through `/home/ubuntu/publish_pipeline.py`;
5. run the manual `debug-audit.yml` workflow;
6. record the commit, run ID, result, and next priority.

The audit workflow is intentionally manual-only. Do not reintroduce push, pull-request, or scheduled test triggers unless the user explicitly requests that policy change.

## Architecture contracts

- `planet_sampler.gd` is the shared deterministic source of terrain and biome signals.
- `planetary_world.gd` owns wraparound and shared planetary coordinate conversions.
- `planetary_clipmap.gd` owns local playable terrain and must always expose an inner ring with `Collision/CollisionShape3D`.
- `hud.gd` must use the shared coordinate API for globe markers; do not duplicate projection math.
- Player and creature visual scripts are presentation only. Preserve gameplay bodies, collision shapes, scan targets, and node names.
- Scannable targets use physics layer 4. Expedition raycasts must use the dedicated scan mask so body collision cannot hide a target.
- Save/load data must be normalized before assignment to typed GDScript fields.
- Keep the protected player spawn area and fall-recovery safeguard.

## Publishing safely

The local workspace may not contain `.git` after a sandbox reset. That is not a game error. The repository’s scripted publisher is the accepted update path:

```bash
cd /home/ubuntu/SRGG-remote
python3 -m py_compile /home/ubuntu/publish_pipeline.py
find scripts tests -name '*.gd' -print0 | while IFS= read -r -d '' f; do
  expand -t 4 "$f" > "$f.tmp" && mv "$f.tmp" "$f"
done
mkdir -p /home/ubuntu/upload
gh auth token > /home/ubuntu/upload/keys.txt
chmod 600 /home/ubuntu/upload/keys.txt
python3 /home/ubuntu/publish_pipeline.py
rm -f /home/ubuntu/upload/keys.txt
```

Never print, store permanently, or commit the token. Do not use an old token file if it exists; create it only for the publish command and remove it afterward.

## Audit triage

Download artifacts with:

```bash
rm -rf /tmp/seedrift-audit-RUN_ID
mkdir -p /tmp/seedrift-audit-RUN_ID
gh run download RUN_ID --repo RamProjector/SRGG --dir /tmp/seedrift-audit-RUN_ID
rg -n -i 'SCRIPT ERROR|Parse Error|ERROR: FAIL|FAIL:|Invalid|not enough arguments|Trying to assign' /tmp/seedrift-audit-RUN_ID
```

Fix in this order:

1. parser/import/resource errors;
2. scene-load and null-node errors;
3. player spawn/floor/collision;
4. movement, jump, sprint, camera, and seam behavior;
5. scan and sample flow;
6. save/load and progression;
7. HUD/map presentation;
8. performance and polish.

Do not weaken an assertion just because it fails. Change the implementation unless the test expectation is demonstrably stale; if it is stale, document the reason.

## Response/reporting contract

At the end of each iteration, report:

- what was changed;
- published commit SHA;
- validation performed;
- manual audit run ID and status;
- remaining failures;
- exactly one recommended next action.

Do not claim that procedural meshes are authored or animated character assets. Describe them accurately as assembled procedural 3D visuals unless real rigs and animation resources are present.
