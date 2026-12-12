# Seedrift Rust Engine Core — Architecture Baseline

**Status:** Initial implementation milestone  
**Language:** Rust, edition 2021  
**Target:** Desktop first  
**Runtime dependencies:** None (Rust standard library only)  
**Workspace:** engine/

## Purpose

Establish a small, testable, platform-independent core that can eventually host Seedrift's planetary, environmental, physical, biological, rendering, and persistence systems. The Rust engine is developed beside the existing Godot 4.7.2 game; it does not replace or disrupt the current playable project.

## Workspace layout

    engine/
      Cargo.toml
      README.md
      crates/
        seedrift-core/
          Cargo.toml
          src/
            lib.rs
            identity.rs
            coordinates.rs
            math.rs
            random.rs
            runtime.rs
            time.rs
            units.rs
            world.rs

## Core contracts

### Time

Simulation uses a fixed step independent of render cadence. Each runtime advance is bounded by a maximum catch-up step count. Excess elapsed time is retained as simulation debt and exposed to callers; it is never silently discarded. A future scheduler must decide how debt is serviced without allowing unbounded work to stall low-end devices.

### Units

Physical APIs use SI quantities: metres, kilograms, pascals, kelvin, and metres per second. Constructors reject non-finite values and negative values where the represented quantity cannot be negative. This is a foundation for dimensional correctness, not a complete compile-time dimensional-analysis system.

### Coordinates and math

The first math primitive is a double-precision 3D vector. Planetary coordinates, large-world origin management, spherical topology, and conversion to camera-relative render coordinates remain future work. Avoid treating a plain vector as a complete planetary coordinate system.

### Identity

World and entity identifiers are distinct newtypes over 128-bit values. This milestone does not define ID allocation, collision resistance, deterministic derivation, or save compatibility policy.

### Runtime

The runtime owns configuration and a monotonically increasing simulation tick index. It does not yet own an ECS, task graph, event bus, platform loop, or rendering loop.

## Dependency policy

No third-party Rust crates are included. Later platform integrations may call documented operating-system and hardware APIs through isolated adapters. Any proposed third-party dependency must be justified separately and is not implied by this architecture.

## Deliberately deferred

- ECS and system scheduler.
- Thread pool and job graph.
- Planetary gravity and orbital mechanics.
- Atmospheric, thermal, fluid, and geological solvers.
- Biological and ecological simulation.
- Physics collision/constraint solver.
- Graphics backend and asset pipeline.
- Save-file format and migration policy.
- Networking and editor.
- Godot-to-Rust integration.

## Validation plan

Run from engine/:

    cargo test --workspace
    cargo fmt --all -- --check
    cargo clippy --workspace --all-targets -- -D warnings

No Rust toolchain was available during initial repository authoring, so these checks remain pending and must be run before treating the crate as validated.


## Natural-world architecture direction

The detailed target is documented in `docs/SEEDRIFT_NATURAL_WORLD_GENERATION_CAUSAL_SIMULATION_AND_COMPACT_CONTENT_ARCHITECTURE_2026-12-12.md`.

The Rust engine must keep three concerns independent:

- **World intelligence:** domain-owned models determine authoritative physical, geological, atmospheric, hydrological, biological and ecological state.
- **World presentation:** rendering, geometry, materials, animation, particles and audio express that state but do not own physical truth.
- **World persistence:** versioned world definitions plus sparse authoritative deviations reconstruct meaningful state without saving disposable presentation products or every intermediate calculation.

Causal coupling must use domain-specific typed exchanges and conservation/stability contracts. Do not create a universal scalar graph that erases units, stocks, fluxes, uncertainty or solver-specific constraints. Retain compact causal provenance for meaningful changes, not a log of every arithmetic operation. Adaptive fidelity must preserve required identities, history, totals and uncertainty when entities move between individual, cohort, regional and unloaded representations.

Procedural content is hybrid: use deterministic reusable generation and shared assets for high-volume variation, while retaining authored assets where they provide clear perceptual value. Procedural audio/material/geometry generation must have bounded work and caches; it is not automatically cheaper than authored content. Installed size, save size, RAM, CPU, I/O and GPU budgets are measured separately.

The player should normally experience natural outcomes rather than simulation controls or telemetry. Scientific tools may expose evidence and uncertainty when the player chooses to investigate. Rendering quality may scale independently; graphics settings must not silently alter authoritative world behavior.

### Current implementation boundary

This is the architecture direction, not an implementation claim. Existing Godot systems are to be audited for reuse before parallel Rust implementations are added. The Rust core still lacks domain solvers, causal provenance, persistence, scheduler, renderer and asset pipeline. Add these only through validated milestones; do not build a universal graph executor or ECS without a demonstrated requirement.


## Implemented compact world-definition primitive

The core now includes an immutable procedural world header with:
- a stable world ID;
- a 64-bit world seed;
- an explicit nonzero generator version;
- an independent binary format version;
- a canonical 36-byte little-endian encoding.

The decoder rejects wrong lengths, magic bytes, unknown format versions, unknown flags and invalid generator versions. This is a compact identity/header primitive only. It is not yet a save container, planet-parameter schema, content manifest, delta journal, checkpoint system, checksum scheme or migration framework. The generator version must remain distinct from the encoding version so a serialization update does not silently imply a change in world-generation rules.
