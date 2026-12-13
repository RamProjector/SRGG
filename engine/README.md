# ISOVYRA Engine

ISOVYRA Engine is an independent Rust scientific engine initiative developed alongside the existing Godot game. The current game remains on Godot 4.7.2; this workspace does not replace it or alter its runtime.

## Current milestone: engine core

The initial workspace contains seedrift-core, a standard-library-only Rust crate providing:

- Explicit SI quantity types with finite/range validation.
- Double-precision Vec3d math for authoritative world-space calculations.
- Strongly typed stable world and entity identifiers.
- A bounded fixed-step clock that retains simulation debt instead of silently dropping elapsed simulation time.
- A minimal runtime tick coordinator and unit tests.
- A compact, versioned 36-byte procedural world-definition header (world ID, seed and generator version) with strict decoding tests.

## Build and test

From this directory, run:

    cargo test --workspace
    cargo fmt --all -- --check
    cargo clippy --workspace --all-targets -- -D warnings

Pull requests that modify `engine/` run the `Seedrift Rust Core` workflow, which installs the stable Rust toolchain and enforces all three checks above. A green workflow is the validation evidence for its exact commit; do not infer validation from this README alone.

## Architecture boundaries

- The Rust core is platform-independent and has no third-party crate dependencies.
- OS, windowing, filesystem, and graphics hardware access will be isolated behind later platform interfaces. The engine does not attempt to replace operating-system services, compilers, or GPU drivers.
- Rendering, physics, planetary simulation, biological simulation, full save containers/delta journals, and editor tooling are not implemented in this milestone.
- The existing Godot project remains the playable game and reference implementation while the Rust core matures.
- No Godot dependency is introduced into the Rust crate.

## Design constraints

- Fixed-step simulation is independent of rendering cadence.
- Catch-up work is bounded per advance, but unprocessed time remains visible as simulation debt.
- Physical quantities use explicit SI units at API boundaries.
- Authoritative spatial math uses f64; later rendering adapters may convert local camera-relative values to f32.
- Identifiers are stable value types; allocation and save identity policy will be designed with world persistence.

## Research review

The first cross-document engine review is recorded in `docs/SEEDRIFT_RESEARCH_REVIEW_2026-12-12.md`. It reviews the integrated simulation, portability, player-centered residency, planetary gravity, Rust core architecture and master-plan baseline. It is a staged engineering consistency review, not a claim that every domain study or scientific reference has been independently verified.


## Scientific CLI

The workspace includes the `isovyra` command-line application. It runs the Rust molecular-dynamics candidate solver and emits machine-readable JSON:

```sh
cargo run -p isovyra-cli -- labs
cargo run -p isovyra-cli -- md run --cells 5 --density 0.84 --temperature 0.851 --cutoff 3 --dt 0.005 --steps 10000 --seed 2026
```

The output records the Lennard-Jones reduced-unit convention, solver version, SplitMix64 algorithm version, seed, initial parameters, final temperature, tail-corrected potential energy and pressure, shifted total energy, relative energy drift, and total momentum. Repeating the same command with the same software and floating-point environment is deterministic.

This is a candidate solver, not a claim that the full molecular-dynamics model has passed the NIST reference benchmark. The reference comparison is ignored by ordinary fast tests but is explicitly executed in release mode by the Rust CI workflow, with three deterministic seeds and 2 t* block summaries.
