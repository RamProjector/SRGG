# ISOVYRA scale-ladder and molecular-dynamics review

**Review date:** 2026-12-13  
**Reviewed inputs:** `Scale ladder_ three real solvers.html`, `seedrift-md-lab.patch`, and `seedrift-particles (1).patch`  
**Repository baseline:** `main` at `f67f9010016e5cc9183dab117fbcf0dff28211c8`

## Executive result

The uploads contain three useful but distinct layers of work:

1. A browser scale-ladder prototype with a two-dimensional Lennard-Jones demonstration, analytic hydrogen orbitals, and a Sun-centred Newtonian orbit.
2. A separate three-dimensional browser Lennard-Jones laboratory.
3. A Rust three-dimensional Lennard-Jones solver with periodic boundaries, a Verlet neighbour list, velocity-Verlet integration, virial pressure, tail corrections, and an ignored NIST comparison test.

These are not yet one solver stack. The browser implementations do not call the Rust crate, and the scale-ladder panels do not exchange physical state. The Rust particle crate and both website patches are not part of the reviewed `main` baseline.

**Decision:** retain the scale ladder as an experimental teaching/inspection interface, but do not label the full stack validated or use its cross-scale values as inputs to universe evolution yet.

## 1. Scale-ladder prototype

### Molecular panel

The panel is a two-dimensional, 144-particle Lennard-Jones model in reduced units. It uses velocity Verlet, periodic boundaries, a potential-shifted cutoff, and a two-dimensional virial pressure expression.

Important limitations:

- It is not the same physical model as the three-dimensional Rust solver or the three-dimensional NIST fluid reference. Its results must not be presented as direct NIST validation.
- After removing centre-of-mass drift, the two-dimensional kinetic temperature should use (2N-2) degrees of freedom: (T=K/(N-1)). The current display uses (K/N), creating a small systematic bias.
- Initial velocities use `Math.random()`; runs are not reproducible from a recorded seed.
- The lattice is initialized and measurements begin immediately. There is no documented equilibration interval before the displayed temperature, pressure, and compressibility factor.
- The “equivalent argon temperature” is only a scale conversion using the stated (epsilon/k=120,K). It does not make this two-dimensional model a physical argon sample.
- The temperature and pressure readouts are exponentially smoothed. The page should distinguish instantaneous values from running averages.

### Hydrogen panel

The panel evaluates analytic one-electron hydrogenic bound-state wavefunctions using radial Laguerre polynomials and associated Legendre functions. This is a useful exact quantum-mechanics demonstration within its stated scope.

- It is a single-electron Coulomb solution, not a many-electron atom or a molecular chemistry solver.
- The `|m|` selector represents the magnitude of the magnetic quantum number. Calling it “orientation” is misleading for the complex spherical-harmonic eigenstates used here, whose probability density is azimuthally symmetric.
- The canvas is a two-dimensional slice through a three-dimensional probability density, not a projection or a normalized probability map over the canvas.
- Numerical normalization and orthogonality checks are not included in this prototype.

### Orbital panel

The panel compares kick-drift-kick leapfrog with explicit Euler for a Newtonian orbit in a fixed-Sun approximation. It reports energy and angular-momentum drift and measures the orbital period.

- The fixed-Sun approximation is appropriate as a first Sun–planet demonstration, but it is not a full barycentric two-body solver.
- The comparison is educational evidence about integrator behaviour, not validation of a general N-body or cosmological gravity engine.
- The current implementation is separate JavaScript, not the Rust engine.

### Cross-scale coupling

The page correctly states that its panels do not yet exchange data. The proposed next coupling needs more scientific work before implementation:

- A two-dimensional Lennard-Jones equation of state cannot be inserted directly into a three-dimensional macroscopic model. Dimensionality, state variables, density regime, finite-size effects, and the target constitutive closure must match.
- Hydrogen wavefunctions alone do not provide chemical reaction rates or opacity tables. Those require appropriate multi-electron/molecular models, transition energies, matrix elements or cross sections, line broadening, collisional processes, and uncertainty/provenance handling.

The three panels should remain independent experiments until those transfer contracts are specified and validated.

## 2. Separate browser molecular-dynamics laboratory

The submitted page is a three-dimensional, 256-particle JavaScript Lennard-Jones demonstration. It uses a projected canvas view, FCC initialization, periodic boundaries, velocity Verlet, virial pressure, and long-range tail corrections.

The page explicitly distinguishes its JavaScript run from the 500-particle Rust run represented in the comparison table. That distinction must remain visible. The browser simulation uses unseeded random velocities and shorter thermostat stages; it is not a reproduction of the Rust reference run.

The page is a useful prototype, but it should not describe the browser simulation as the Rust solver. Its status should remain “prototype” until the two interfaces consume the same solver or a shared, versioned solver output.

## 3. Rust Lennard-Jones crate review

The proposed crate is a materially stronger scientific foundation than the browser-only models. Positive features include:

- Three-dimensional periodic cubic geometry and minimum-image distances.
- FCC initialization and deterministic seeded Maxwellian velocities.
- Velocity-Verlet integration.
- A Verlet neighbour list with a brute-force comparison test.
- Force-versus-energy-gradient, net-force, momentum, deterministic replay, and NVE energy-drift tests.
- Virial pressure and conventional long-range corrections.
- A separate shifted-potential energy diagnostic for NVE drift.

Correctness and validation work still required before calling it a validated solver:

1. **Pair singularity:** `pair_energy` and `pair_terms` divide by (r^2). `from_state` checks finite coordinates but does not reject coincident particles, so an overlapping initial state can produce infinities or NaNs.
2. **Time-step validation:** `step(dt)` accepts zero, negative, NaN, and infinite time steps.
3. **Temperature rescaling:** `rescale_temperature` silently does nothing for invalid targets and cannot raise a zero-kinetic-energy state to a positive temperature. It should return an explicit error for invalid or undefined operations.
4. **State/error contract:** force evaluation and integration should expose numerical failure rather than allowing non-finite forces or state to propagate silently.
5. **Neighbour-list displacement:** the rebuild test uses minimum-image displacement from the reference positions. A sufficiently large single-step displacement can wrap and alias; the integration contract should prevent that case or track unwrapped displacement.
6. **NIST evidence:** the reference test is marked `#[ignore]`, so ordinary workspace tests do not execute it. Its production section is 12,000 steps at (Delta t^*=0.005), i.e. (60,t^*). The test tolerances are deliberately much wider than the stated reference uncertainties, and a single seed does not provide sampling uncertainty.
7. **Validation wording:** the crate-level documentation calls this the “first validated solver,” which is stronger than the evidence currently encoded in default CI. Until the reference run is executed and its statistical protocol and uncertainty are documented, describe it as a candidate or prototype solver.

The existing unit tests are valuable, but they do not replace the ignored reference benchmark or a multi-seed uncertainty analysis.

## 4. Smoke checks performed on the scale-ladder file

- Extracted the inline JavaScript and ran Node.js syntax validation successfully.
- Executed initialization and one animation-frame pass with a minimal DOM/canvas stub. The three panels initialized and produced finite initial readouts.
- This is a script/startup smoke check only. It is not a browser compatibility test, a convergence study, or scientific validation.

## 5. Recommended implementation order

1. Harden the Rust Lennard-Jones API: reject singular initial states, validate time steps and temperature-rescaling requests, and surface non-finite numerical results.
2. Add a deterministic command-line entry point around the Rust solver. Record model version, units, seed, parameters, integration steps, and diagnostics in machine-readable output.
3. Run the NIST comparison explicitly in a controlled release benchmark; record actual output, multiple seeds, block means, uncertainty estimates, and the exact protocol. Keep it separate from ordinary fast unit tests if runtime requires.
4. Connect the molecular-dynamics website page to Rust-produced results or a shared solver interface. Do not keep two independent implementations while implying they are identical.
5. Publish the scale ladder as an explicitly experimental multi-domain page after correcting the 2D temperature estimator and labels, adding deterministic seeding, and separating equilibration from measurement.
6. Implement hydrogen and orbital solvers in Rust with independent analytic/reference tests before exposing them through the same CLI.
7. Define dimensional and uncertainty-aware transfer contracts before any cross-scale coupling or universe-generation work.

## Status

| Component | Review status |
|---|---|
| Scale-ladder HTML | Prototype; startup smoke check passed |
| 2D molecular panel | Educational model; not NIST-comparable |
| Hydrogen panel | Analytic single-electron prototype; normalization tests absent |
| Orbital panel | Newtonian fixed-primary prototype; not general N-body |
| 3D browser MD page | Prototype; independent JavaScript implementation |
| Rust LJ crate patch | Candidate solver; correctness hardening and benchmark evidence required |
| Unified Rust CLI | Not yet implemented |
| Cross-scale coupling | Not specified sufficiently for implementation |
| Universe-generation gate | Remains closed |

No universe-generation step should consume these prototypes as validated constitutive physics.
