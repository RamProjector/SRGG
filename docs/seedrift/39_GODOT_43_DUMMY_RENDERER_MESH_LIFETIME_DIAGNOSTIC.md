# 39. Godot 4.3 Dummy-Renderer Mesh-Lifetime Diagnostic

**Status:** Source- and artifact-backed diagnostic; no runtime workaround proposed.

**Reviewed:** 2026-11-12

**Project engine:** Godot 4.3.0, Compatibility renderer

**Affected diagnostic path:** `godot --headless` (Dummy RenderingServer)

**Related runtime paths:** `scripts/world/planetary_clipmap.gd` and `scripts/world/cube_sphere_terrain.gd`

## 1. Executive conclusion

The repeated

```text
ERROR: Parameter "m" is null.
at: mesh_get_surface_count (servers/rendering/dummy/storage/mesh_storage.h:120)
```

messages in Seedrift's headless audit match the symptom of a known Godot Dummy RenderingServer mesh-dependency bug and are likely related, but the exact emitting node and root cause in Seedrift are not proven. The upstream report documents the same message, confirms reproduction in Godot 4.3 stable, and was closed by an upstream fix that tracks mesh dependencies in the dummy renderer.

This is **not evidence that the visible Compatibility-renderer scene is losing its meshes**. The reviewed OpenGL visual run produced all three captures and contained no `mesh_get_surface_count` errors. The headless audit's gameplay assertions and performance gates also passed. The exact originating node is not proven by the dummy-renderer log because it provides no game-script stack trace. Clipmap ring retirement is one correlated operation, but the HUD's cube-sphere map also queues obsolete tile MeshInstances when its focus changes; the log cannot distinguish those paths.

**Decision:** retain the current hide-then-`queue_free()` clipmap replacement lifecycle. Do not add speculative resource-retention code, change the audit assertions, suppress engine errors, or upgrade the project engine as a warning-only fix. Revisit only when testing a Godot build containing the upstream dependency-tracking fix or when a real Compatibility-renderer failure is reproduced.

## 2. Seedrift evidence

### 2.1 Headless debug audit

The newest debug-audit artifact located during this review was:

- Workflow run: [42726088828](https://github.com/RamProjector/SRGG/actions/runs/42726088828)
- Artifact: `seedrift-debug-audit-42726088828`
- Tested commit: `eb87c4b7215d123fab87858e08b2186fe51e1d4f`
- Engine: `Godot Engine v4.3.stable.official.77dcf97d8`
- Workflow engine setup: Godot `4.3.0`

The report recorded:

| Measurement | Recorded result | Interpretation |
|---|---:|---|
| Audit failure count | 0 | All bounded assertions passed in this run |
| Average physics process | 1.760 ms | Below the 8 ms project gate |
| Worst physics process | 7.457 ms | Below the 8 ms project gate |
| Average process | 0.389 ms | Below the 16.7 ms project gate |
| Worst process | 0.512 ms | Below the 16.7 ms project gate |
| Ring builds | 6 | Three initial rings plus three replacements |
| Queued ring frees | 3 | One outgoing ring per replacement |
| Maximum ring build | 8.875 ms | About 53% of a 16.7 ms 60 FPS frame budget for that build alone |
| Total ring-build time | 27.749 ms | Aggregate time for the six builds in this audit |

The console contained 104 `mesh_get_surface_count` error entries from `servers/rendering/dummy/storage/mesh_storage.h:120`. The JSON report still had `passed: true` and `failure_count: 0`. These are engine log errors that pollute the headless output, not failed Seedrift assertions in this run. Source inspection found two plausible dynamic retirement paths: `PlanetaryClipmap._rebuild_next_ring()` hides and queues outgoing local rings, while `CubeSphereTerrain.stream_at()` queues tiles that are no longer required as the HUD map focus changes. No stack trace identifies which path emitted each entry.

**Evidence boundary:** run 42726088828 tested commit `eb87c4b`, not the current `main` head. The current main head inspected for this report was `8d3fb424d5b28c8122416d3204ab67ea0bc457fc`; its intervening commits are the lifecycle-baseline record and visual-review harness/capture work. The prescribed `gh run list` command could not be executed in this environment because the configured `/home/ubuntu/SRGG-remote` workspace and GitHub CLI are absent. Thus 42726088828 is the newest artifact found in the repository's recorded audit history, not a guarantee that no later successful manual run exists.

### 2.2 Rendered Compatibility review

Visual run [42814877444](https://github.com/RamProjector/SRGG/actions/runs/42814877444) tested commit `09d7109c01659dfd71696cd4b5e91961bec68c8b` using Godot 4.3 stable, Xvfb, OpenGL Compatibility, and Mesa llvmpipe.

Its manifest confirms successful 1280×720 captures for:

- `startup.png`
- `planetary_wrap.png`
- `movement.png`

The visual-review console contained no `mesh_get_surface_count` or `ERROR:` entries. It did contain a non-fatal Xvfb V-Sync warning. This is useful evidence that the dummy-renderer messages are not reproduced by this software OpenGL Compatibility run, but llvmpipe is not a substitute for testing a physical integrated or discrete GPU.

The screenshots still expose separate visual work: the startup HUD is crowded/clipped, and the movement view becomes sparse with a large dark field and props that appear detached from the surface. Those are real presentation questions and must not be conflated with the dummy-renderer log noise.

## 3. Upstream Godot evidence

1. [Godot issue #86806 — “Parameter `m` is null” while creating and destroying a MeshInstance3D in headless mode](https://github.com/godotengine/godot/issues/86806) records the same `mesh_get_surface_count` error. The report says it was reproduced in Godot 4.2.1 and a follow-up explicitly confirms reproduction in Godot 4.3 stable on 2024-09-02. Its original minimal reproduction specifically used a MeshInstance3D inside an instanced scene and noted that simply creating and destroying a MeshInstance3D directly did not reproduce that test case. Seedrift's clipmap rings and cube-sphere tiles are created with `MeshInstance3D.new()`, so the symptom and backend match, but the exact reproduction path is not identical. The issue was closed as completed through PR #102261.
2. [Godot PR #102261 — Track mesh dependencies in Dummy RenderingServer](https://github.com/godotengine/godot/pull/102261) was merged into Godot's master branch on 2025-02-03. Its maintainer explains that the mesh could be freed before the MeshInstance; when the instance flushed pending updates during destruction, it attempted to read the already-freed mesh. The fix uses the existing dependency-tracking system.
3. The PR was assigned to the Godot 4.4 milestone and carried a `cherrypick:4.3` consideration label. That label alone does **not** prove the fix shipped in Godot 4.3.0. Seedrift's workflow explicitly installs 4.3.0, and its audit log reports the 4.3 stable build hash above.
4. [Godot 4.3 MeshInstance3D documentation](https://docs.godotengine.org/en/4.3/classes/class_meshinstance3d.html) describes MeshInstance3D as a scene instance of a Mesh resource and recommends MultiMesh when thousands of meshes must be instanced close together. That guidance is relevant to future scale, but it does not provide an application-level fix for the Dummy RenderingServer dependency-order defect.

## 4. Why no game-code workaround is accepted

The upstream root cause is inside the Dummy RenderingServer's dependency tracking. Seedrift's clipmap does create replacement MeshInstance3D nodes and queues outgoing nodes for deletion, so the timing is correlated. However:

- The error is emitted by the dummy renderer and supplies no script-level stack trace identifying a unique node. The original upstream reproduction used a PackedScene-instanced MeshInstance3D, while Seedrift's active dynamic clipmap and cube-sphere tiles are created directly with `MeshInstance3D.new()`; this prevents attributing the exact upstream reproduction to either Seedrift path without a minimal repro.
- The current clipmap already attaches each replacement before hiding and queueing its predecessor.
- The recorded audit has zero failed assertions and a worst physics sample under the strict 8 ms gate.
- The rendered Compatibility review completed all captures without the same mesh error.
- Holding extra Resource references, nulling meshes manually, delaying deletion, or replacing the lifecycle would be speculative until reproduced against a controlled minimal case. Such changes can extend resource lifetime or add memory pressure without correcting the engine's internal dependency tracking.
- Silencing the log or weakening tests would conceal evidence rather than fix a Seedrift defect.

A custom engine fork/backport is not justified for this warning-only case, especially while the project is pinned to Godot 4.3.0 and does not maintain an engine source fork.

## 5. Reproduction and upgrade test plan

If this is revisited, use a minimal project and the same lifecycle sequence rather than changing the live clipmap first:

1. Create one MeshInstance3D with an ArrayMesh and material, attach it, replace it, then queue the old instance for deletion.
2. Repeat with a MeshInstance3D instantiated from a PackedScene, because the upstream issue's original reproduction specifically involved a scene-instanced MeshInstance3D.
3. Run the same cases with Godot 4.3.0 `--headless`, Godot 4.3.0 OpenGL Compatibility under Xvfb, and a newer supported Godot build containing the upstream fix.
4. Record exact engine hashes, error counts, resource counts, and whether the visible renderer has any missing mesh or material.
5. Only consider a Seedrift-side workaround if the minimal case demonstrates a project-owned lifetime ordering that remains wrong after separating the engine defect. Keep the gameplay audit and visual review as independent gates.

Do not move Seedrift to a new Godot minor version solely to clean up CI output. A version change requires a separate compatibility review covering project import, renderer output, GDScript parsing, save compatibility, and the Linux export workflow.

## 6. Updated project priority

The reviewed audit's worst physics sample was 7.457 ms, below the 8 ms gate. The rendered Compatibility review logged no `mesh_get_surface_count` errors, but its screenshots still show a separate sparse-ground/camera-continuity issue. Keep the current ring replacement path stable and treat the dummy-renderer attribution as probable, not proven, until a minimal repro isolates the emitting node.

The next active visual task is to diagnose **camera/terrain continuity after movement** using the existing rendered review lane. First determine whether the sparse view comes from camera orientation, terrain visibility/contrast, clipmap focus/rebuild timing, or static prop placement. Fix the measured cause without adding more assets, biomes, creatures, or simulation systems. The HUD clipping/crowding should be handled as a separate focused visual change after the terrain/camera cause is understood.

## 7. Source and artifact references

- [Seedrift master implementation plan](../SEEDRIFT_MASTER_PLAN.md)
- [Seedrift runtime codebase mapping, document 38](38_RUNTIME_CODEBASE_MAPPING_AND_MODDER_TECHNIQUE_FIT.md)
- [Godot issue #86806](https://github.com/godotengine/godot/issues/86806)
- [Godot PR #102261](https://github.com/godotengine/godot/pull/102261)
- [Godot 4.3 MeshInstance3D class reference](https://docs.godotengine.org/en/4.3/classes/class_meshinstance3d.html)

No game code, scene, project settings, save data, or workflow behavior is changed by this diagnostic.
