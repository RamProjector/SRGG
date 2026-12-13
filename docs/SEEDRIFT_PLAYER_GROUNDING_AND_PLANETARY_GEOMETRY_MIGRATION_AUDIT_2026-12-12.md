# Player Grounding and Planetary Geometry Migration Audit — 2026-12-12

## Scope

This audit records the current runtime coordinate contract before any attempt to replace the planar clipmap with radial planetary geometry. It is based on the current `feature/biome-ground-cover-instancing` branch source. It is an architecture gate, not a claim that spherical movement or geometry is implemented.

## Verified runtime behavior

### Player controller

- `scripts/player/player_controller.gd` is a `CharacterBody3D`-style world-up controller.
- Gravity is applied to `velocity.y`; jumping writes `velocity.y`.
- Horizontal input is transformed through the player's basis with the vertical component fixed at zero.
- Horizontal acceleration writes `velocity.x` and `velocity.z`.
- `move_and_slide()` performs the movement/collision step.
- Floor state is consumed through `is_on_floor()`; landing impact uses the absolute Y velocity.
- A fall below global Y = -8 triggers respawn.
- Traversal distance uses Euclidean distance unless `PlanetaryWorld.wrapped_distance` is available.
- Footstep and material sampling use the current global position.

This is a planar, fixed-up locomotion contract. It has no radial up-vector, tangent-plane movement basis, curvature-aware capsule orientation, or radial gravity.

### Planetary world

- `scripts/world/planetary_world.gd` wraps player X and Z independently in `_process`.
- `wrapped_delta` adjusts X/Z deltas across those rectangular wrap boundaries.
- `world_to_planetary` clamps X and Z into longitude and latitude ranges.
- `planetary_to_world` maps longitude/latitude back to planar X/Z and preserves height as Y.
- Biome sampling uses these angular coordinates, but the gameplay transform remains planar.

### Visible terrain and collision

- `scripts/world/planetary_clipmap.gd` centers concentric rings around player X/Z.
- Ring vertices are emitted as `Vector3(world_x, sampled_height - 0.12, world_z)`.
- Vertex normals are currently assigned `Vector3.UP`.
- Collision is created from the same generated mesh via `create_trimesh_shape()`.
- Ring rebuilds are scheduled by planar X/Z focus cells; a full rebuild replaces all rings synchronously.
- Water/shoreline and path-like overlays also construct planar X/Z vertices with Y height.

### Implicit radial field

- `scripts/world/implicit_planet_field.gd` evaluates radial distance minus sampled surface radius.
- Its direction is derived from the normalized 3D position.
- This field is not currently the authority for clipmap vertices, collision, player grounding, or player gravity.
- Its scalar is not guaranteed to be a Euclidean signed-distance field.

## Migration blockers

1. **Movement frame:** fixed world-up gravity and X/Z acceleration must become a stable local tangent frame before a player can traverse a sphere.
2. **Grounding:** floor detection and landing impact must use local radial up and a defined contact-normal policy; Y=-8 respawn is not meaningful on a sphere.
3. **Capsule orientation:** the character collision capsule, camera rig, animation orientation, and interaction rays must follow the local frame without abrupt pole flips.
4. **World wrap:** rectangular X/Z wrap is not equivalent to spherical topology. Longitude can wrap; latitude must not wrap north-to-south. The current sampler mapping's Z wrap crosses a discontinuity and must be replaced by a pole-aware domain.
5. **Terrain geometry:** radial positions require `p = direction * (planet_radius + elevation * elevation_scale)`; normals require the full surface gradient, not `Vector3.UP`.
6. **Collision parity:** render and collision must be derived from the same immutable surface revision and use compatible local frames. No frame may expose new visuals with stale collision or vice versa.
7. **World systems:** biome lookup, liquid overlays, path geometry, region keys, traversal distance, respawn, props, creatures, camera, and save/restore all currently consume planar positions or world-up assumptions and require explicit conversion contracts.
8. **Performance:** radial patch generation, gradient evaluation, collision cooking, and tangent-frame updates need measured low-end budgets before replacing the current clipmap.

## Required staged migration

1. Define a canonical spherical coordinate and topology contract, including pole handling and longitude seam behavior.
2. Add pure conversion helpers and property tests for round trips, unit directions, seam continuity, pole stability, and finite inputs.
3. Add a radial surface normal evaluator using analytic or bounded numerical terrain gradients; validate against independent finite differences.
4. Add a standalone radial patch prototype that does not replace live terrain.
5. Add a tangent-frame locomotion prototype with radial gravity, camera alignment, capsule orientation, landing tests, and respawn tests.
6. Add independent radial collision generation and verify render/collision agreement, seam closure, and no player-crossable holes.
7. Migrate overlays, biomes, regions, props, creatures, persistence, and traversal one subsystem at a time.
8. Profile on low-end physical hardware; do not treat headless hosted-runner timings as hardware proof.

## Explicit non-goals at this gate

- Do not change the live clipmap geometry or collision.
- Do not replace the current player controller with radial movement.
- Do not reinterpret the existing radial residual as a metric SDF.
- Do not connect CARVE or other stored-but-inert topology operations to live rendering.
- Do not claim spherical-world support from the presence of the implicit field or coordinate Jacobian.

## Verification context

The coordinate-Jacobian and radial metric regression suite passed on PR head `0413a14cba7e2b5d36eb1d3eadff0fdf15e5d485` together with the Art Pipeline Validation and Build and Release workflows. These checks validate the current adapter and tests only; they do not validate a radial player controller or radial clipmap.
