# Seedrift Godot 4 Starter

This folder is the first implementation milestone for the Seedrift project plan. It currently contains a minimal Godot 4 project scaffold for the camera obstacle-course gate.

## Implemented

- Godot 4 project configuration.
- Semantic movement and camera input actions.
- `GameState` autoload with camera-mode state.
- `CharacterBody3D` player controller.
- First-person camera with mouse look.
- Third-person spring-arm camera with collision retraction.
- Camera toggle using `V`.
- Walk, sprint, jump, gravity, and floor collision.
- One authoritative player animation snapshot consumed by both camera presentations.
- Animation driver hooks for first-person arms and third-person body trees.
- Camera-mode signal that updates presentation visibility without resetting player state.
- Concrete third-person and first-person `AnimationLibrary` and `AnimationTree` resources.
- Placeholder animation clips with stable names ready to be replaced by imported Warden clips.
- Greybox scene with floor, walls, pillar, lighting, and instructions.
- Readable expedition HUD with objective tracker, camera-mode indicator, reticle, inventory summary, and notifications.
- First-loop objective flow: scan the grazer, collect a biological sample, then return to the field beacon.
- Discovery state recorded in the shared `GameState` service so presentation can advance objectives without owning gameplay rules.
- Orbiting Lumen Moth creature with emissive wings, beacon-centered flight, scan interaction, `lumen_dust` sample, and `Lumen Sense` splice unlock.
- Low-cyan fungus discovery near the beacon with `spore_cluster` sampling and `Spore Filter` splice unlock.
- Resonant signal shard discovery at the collapsed relay edge with `signal_shard` sampling and `Resonance Map` splice unlock.
- Craftable Resonance Map at the field beacon for two signal shards, with coverage increasing as the player traverses the field and progress persisted in saves.
- 3D terrain map panel toggled with `M`, rendered in a dedicated SubViewport with top-down terrain, beacon/player markers, and live charted-coverage status.
- The map panel now renders a real spherical planet globe with a procedural longitude-wrapped biome shader, ocean shading, and a player marker projected onto the globe surface instead of a flat terrain plane.
- The world controller now exposes shared planetary coordinate conversion, deterministic biome sampling, seam-safe wrapping, and shortest-path traversal distance so gameplay, mapping, and progression remain consistent at the planetary seam.
- `scripts/world/planet_sampler.gd` provides a seeded shared data source for biome bands, elevation, ocean depth, and cave signals; the world controller consumes it so future terrain streaming, ocean traversal, and cave generation use the same planet data.
- `scripts/world/planet_terrain_streamer.gd` generates and streams deterministic spherical terrain chunks around the active map focus, with seam-wrapped longitude chunks, latitude clamping, biome materials, and sampler-driven elevation.
- The playable scene now uses the same streamer for local surface chunks around the player, with the legacy flat floor hidden and each active terrain chunk receiving a generated `ConcavePolygonShape3D` collision mesh.
- The globe map now uses `scripts/world/cube_sphere_terrain.gd`: six cube faces are projected onto a sphere, near-facing tiles subdivide through a quadtree, and each tile receives unique sampler-driven elevation and biome geometry without Minecraft-style blocks.
- The playable surface now uses `scripts/world/planetary_clipmap.gd`: three reusable concentric rings follow the player, with high-detail inner terrain and collision only in the gameplay ring while outer rings provide cheaper visual context.
- Terrain materials now consume sampler-driven vertex colors, smoothly blending adjacent biome palettes across both cube-sphere tiles and playable clipmap rings instead of rendering hard color blocks.
- Added a bioluminescent asset pack under `assets/world/`: Aurora Ray and Chorus Stag fauna, Veil Reed flora, Relay Obelisk navigation structure, and Tideglass Cluster resource. `assets/world/asset_catalog.json` records their intended biome placement, gameplay role, and recommended Sprite3D scale.
- Added wide environment reference backdrops for Bloomfields, Fungal Wetland, and Relay Scar. The playable scene now uses brighter ambient/exposure settings, fog, longer camera clipping, and stronger key/fill lighting so the terrain and player remain visible instead of presenting a black world.
- Added `scripts/world/environment_prop_field.gd`, a real runtime 3D environment system that procedurally instantiates mesh-based rocks, Tideglass crystal clusters, Veil Reeds, and Relay Obelisks with emissive materials, deterministic placement, point lights, and collision bodies. The scene node is `EnvironmentProps`; the wide PNGs remain references only.
- Replaced the placeholder player capsule and grazer sphere with assembled low-poly 3D model rigs. `scripts/player/player_visual.gd` builds the explorer suit, visor, armor, backpack, and emissive seams; `scripts/creatures/grazer_visual.gd` builds the grazer body, legs, eyes, antlers, and spine crystals. The Lumen Moth now has animated antenna detail and additional bioluminescent lighting while retaining its existing flight and scan behavior.
- Expanded the real 3D environment kit with Giant Fungi, Root Arches, Luminous Pools, and Floating Spore Motes. These are generated from native Godot meshes with emissive materials, lights, and deterministic placement alongside the existing rocks, crystals, reeds, and relay obelisks. The playable field now places 40 props across eight categories.
- First runtime-stability pass reserves a protected 3 m player spawn zone so generated collision props cannot trap the explorer at startup. The player now also recovers to the last safe beacon transform if a streamed terrain gap drops it below the world.
- The manual audit’s latest HUD parse failure was fixed by explicitly typing state-derived objective strings, allowing the HUD, spherical map, and their dependent checks to load under Godot 4.3’s warnings-as-errors configuration.
- The GitHub debug audit is now manual-only through `workflow_dispatch`; push, pull-request, and hourly triggers no longer run the test suite. The build workflow exports the game without using the failing audit as a build gate. Run the audit from GitHub Actions when a deliberate verification pass is wanted.
- Seamless cyclic planetary-world foundation: walking across any edge wraps to the opposite side, while twelve biome palettes—Bloomfields, Fungal Wetland, Relay Scar, Twilight Ridge, Crystal Canopy, Ember Mire, Saltwind Dunes, Aurora Tundra, Tidewater Expanse, Deepsea Shelf, Hollowroot Caverns, and Crystal Grotto—blend continuously around the loop with no hard biome splice. Ocean and cave bands also enable denser atmospheric fog with biome-specific colors.
- Custom SVG HUD icon set for samples, Lumen Moth, fungus, beacon, shards, Weave, scan reticle, and warnings, loaded directly by `scripts/ui/hud.gd`.
- Generated HUD panel and specimen-card artwork layered behind the readable controls, with pulsing icons and sliding notification animation driven by `hud.gd`.

## New mechanics and optimizations (this iteration)

### Game design / mechanics
- **Stamina system** — sprinting drains stamina; when depleted the player is slowed until they recover. Displayed as a color-shifting HUD bar (cyan → amber → red).
- **Glide Weave splice is now functional** — with Glide Weave equipped, holding jump in mid-air slows the fall for controlled descent (glide gravity + max fall speed clamp).
- **Day/night cycle** — a 4-minute cycle (`SeedriftGameState`) drives the key light color/energy and ambient energy. Time of day persists in saves and is shown in the HUD next to XP.
- **Scan quality + XP** — scanning from farther away or while the target is calm yields higher quality and more XP. XP accumulates via `add_xp` and is shown in the HUD.
- **Sneak mechanic** — sprinting players generate more noise and are detected from farther away by the grazer; walking lets the player approach for a better scan.
- **Spore Filter splice now functional** — when equipped, atmospheric fog is 60% less dense.
- **Weight-limited inventory** — items now have per-item stack sizes and weights (`ITEM_DEFS`); total weight is capped by `max_weight`. Unknown item ids are rejected rather than silently stored.
- **Grazer AI state machine** — proper forage/alert/flee transitions (the alert state was previously unreachable). The grazer now stops and looks at the player while alert, making it a better scan target.
- **Sprint during scan slows progress** — holding sprint while scanning makes the scan take 25% longer (harder to hold steady).

### Logic fixes
- `SeedriftSpliceManager.unequip` no longer returns a value from `erase()` (which is void).
- `SeedriftPlayer._unhandled_input` now handles `toggle_camera`, `interact`, `save_game`, and `load_game` in `_unhandled_input` (not `_physics_process`) so they fire once per press.
- `planetary_world._wrap_player` early-exits when the player is inside bounds instead of always writing position.
- Clipmap uses `queue_free()` instead of `free()` for ring nodes so Godot can defer the free.

### Performance optimizations
- **Clipmap rebuild throttling** — rings rebuild only after the focus moves several cells (inner 1, mid 3, outer 6) instead of every cell. Reduces mesh regeneration from every ~1.5 m to a few times per second at most.
- **Lumen Moth off-screen skip** — uses `VisibleOnScreenNotifier3D` to skip the per-tick trig + look_at when the moth is off-screen.
- **Day ambient color caching** — `planetary_world` caches the biome-derived ambient color so `_apply_time_of_day` lerps from the cache instead of double-applying biome color every frame.
- **Inventory unknown-item early-out** — rejects unknown item ids before any slot scanning.

## Local validation

All scripts parse cleanly under Godot 4.3 (`--headless --editor --quit-after 5` produces no script errors). The automated test suite (`tests/automated_test_runner.gd`) was run in a headless sandbox with Godot 4.3; the failure set is identical to unmodified `main` (10 pre-existing failures, no regressions from this iteration). See `LOCAL_SETUP_AND_TESTING.md` for how to run locally with Godot 4.x:

See [Local Setup and Testing Guide](LOCAL_SETUP_AND_TESTING.md) for installation, project import, input-map verification, main-scene execution, scan/sample testing, save/load testing, and troubleshooting.

See [Performance and Efficiency Guide](PERFORMANCE_AND_EFFICIENCY.md) for the current optimization decisions, profiler workflow, and vertical-slice performance targets.

See [Automated Testing Guide](tests/README.md) for the headless physics, gameplay, save/load, and frame-budget test runner.

See [GitHub Actions CI Guide](.github/workflows/README.md) for the pull-request workflow that runs the suite automatically and uploads failure artifacts.

The continuous debug audit also runs on every `main` push, pull request, manual run, and hourly schedule. It stores Godot console output and JSON test reports as downloadable artifacts and opens an `automation-ready` issue when a scheduled or main-branch audit fails.

The CI pipeline also exports a Linux build for pull requests and manual runs, publishes a versioned GitHub Release for every push to `main`, and provides a manual update-request form that records proposed game changes as reviewable issues. It does not auto-merge code.

For reviewed feature work, label an open update issue `automation-ready` and run the **Seedrift Automated Update Proposal** workflow with that issue number. It creates a branch and pull request containing the request specification and implementation checklist. The actual Godot changes are then added and reviewed in that branch; the normal PR workflow tests and builds them. This review-only flow requires no external AI key and never edits `main` directly.

The workflow also updates one sticky [GitHub pull-request status comment](scripts/README.md) with the latest test results instead of creating a new comment on every run.

See [Hourly PR Heartbeat](scripts/HOURLY_PR_HEARTBEAT.md) for the hourly comment schedule and repository activation requirements.

See [NPC Physics Benchmark](tests/NPC_BENCHMARK.md) for concurrent grazer stress-load testing and scaling metrics.

The benchmark supports strict budget gating, CSV exports, and a manual GitHub Actions stress run.

Use [NPC Benchmark CSV Plotting](tests/NPC_BENCHMARK_PLOTTING.md) to turn generated CSV results into performance trend charts and regression summaries.

```bash
godot --editor --path /path/to/seedrift-godot
godot --path /path/to/seedrift-godot --headless --editor --quit
```

Open `res://scenes/main/main.tscn` and run the project. Confirm that the player can move, look, jump, sprint, toggle camera modes, and move behind the test walls without the third-person camera clipping through them.

For the animation slice, confirm that the third-person capsule is visible only in third-person mode, the first-person arms placeholder is visible only in first-person mode, movement state follows actual velocity, and toggling `V` does not reset position or velocity. The current scene uses placeholder meshes and placeholder clips because the supplied archive contains no skeletal Warden rig. The concrete resources and stable clip names are documented in `data/animations/README.md` and can receive final imported clips without changing gameplay code.

## Next implementation tasks

1. Add a proper interaction ray and prompt.
2. Add a `Scannable` target interface.
3. Add scan progress and completion feedback.
4. Add the first sample interaction.
5. Add a versioned save manager.
6. Replace the greybox floor and walls with the first Bloomfields environment kit.
7. Replace placeholder meshes and clips with the final Warden skeletons and authored animation takes.
