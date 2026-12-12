# Spherical Coordinate Topology Gate — 2026-12-12

## Purpose

Record a concrete topology failure in the compatibility coordinate adapter before any radial terrain or spherical locomotion work is attempted. This is a test-backed migration constraint, not a runtime conversion.

## Current mapping

The live compatibility adapter wraps both planar coordinates into the interval `[-E, E)`, then maps:

- longitude: `λ = πx/E`
- latitude: `φ = πz/(2E)`
- unit direction: `d = (cosφ cosλ, sinφ, cosφ sinλ)`

Wrapping X is compatible with longitude periodicity: `λ=-π` and `λ=+π` identify the same meridian. The provider's X seam parity test protects this existing behavior.

Wrapping Z is not compatible with spherical latitude. Latitude is bounded by the two poles; it is not periodic. As z approaches `+E`, the direction approaches the north pole. At the wrapped endpoint `z=+E`, the current `fposmod` mapping returns `-E`, which maps to the south pole. The direction therefore jumps approximately two unit-sphere radii at this boundary. The rectangular gameplay wrap remains a toroidal planar-world behavior and must not be reinterpreted as spherical adjacency.

At either exact pole, longitude is geometrically degenerate: all longitude values represent the same direction. The current trigonometric map naturally collapses those directions up to floating-point error, but this does not repair the north-to-south Z seam or make the rectangular domain a valid sphere parameterization.

## Regression coverage added

The provider regression now explicitly verifies both facts:

1. A sample just below the positive Z extent and the wrapped positive endpoint remain nearly antipodal (distance greater than 1.99 on the unit sphere). This locks down the known discontinuity rather than accidentally implying continuity.
2. Different longitudes at the wrapped south-pole endpoint collapse to the same unit direction within a small numerical tolerance.

Existing sampler parity and X seam tests remain unchanged. No sampler output, world wrapping, terrain mesh, collision, player movement, save data, or runtime topology was changed.

## Required replacement contract

Before spherical geometry or radial locomotion can use a canonical coordinate domain:

1. Define a sphere topology independent of the current rectangular gameplay wrap.
2. Make longitude periodic and latitude bounded; never wrap north to south.
3. Choose and document a pole-safe representation (for example, unit directions as the canonical key, with a projection used only for local patch coordinates).
4. Define neighborhood traversal across patch edges and around both poles without duplicate or missing adjacency.
5. Define stable tangent frames near poles and a deterministic fallback axis where a longitude-derived tangent becomes singular.
6. Test round trips, unit length, pole equivalence, longitude seam continuity, patch-neighbor reciprocity, area distortion, and finite-input rejection.
7. Keep the current planar clipmap and player controller unchanged until the replacement domain has standalone geometry, collision, movement, and performance evidence.

## Explicit non-goals

- No live coordinate remapping or gameplay wrap change.
- No claim that the current adapter is a valid spherical parameterization.
- No radial clipmap, collision, player controller, or save-schema migration.
- No changes to the implicit radial residual or terrain edit semantics.

## Verification boundary

The two new checks exercise the existing provider mapping and assert its known topological limitation. They do not prove a future spherical topology implementation. Full CI on the resulting commit is required before this test addition is considered validated.
