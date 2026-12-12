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
            math.rs
            runtime.rs
            time.rs
            units.rs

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
