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
- After removing centre-of-mass drift, the two-dimensional kinetic temperature uses (2N-2) degrees of freedom: (T=K/(N-1)). The finite-N ideal-gas pressure reference is also corrected for the removed centre-of-mass degrees of freedom.
- Initial velocities now use a recorded 32-bit LCG seed selected in the UI; repeated initialization with the same seed reproduces the same starting velocities.
- The page now applies a 1,000-step deterministic velocity-rescaling warm-up before recording its NVE energy baseline. This is a defined warm-up, not evidence that the state has reached equilibrium.
- The “equivalent argon temperature” is only a scale conversion using the stated (epsilon/k=120,K). It does not make this two-dimensional model a physical argon sample.
- The temperature and pressure readouts are exponentially smoothed. The page should distinguish instantaneous values from running averages.

### Hydrogen panel

The panel evaluates analytic one-electron hydrogenic bound-state wavefunctions using radial Laguerre polynomials and associated Legendre functions. This is a useful exact quantum-mechanics demonstration within its stated scope.

- It is a single-electron Coulomb solution, not a many-electron atom or a molecular chemistry solver.
- The selector is now labelled `|m|` (magnetic quantum number), not orientation. The page also identifies its canvas as a two-dimensional slice of the three-dimensional probability density, not a projected probability distribution.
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
6. **NIST evidence:** the original uploaded test used 12,000 production steps (60 t*). It was extended to 20,000 steps (100 t*) with three deterministic seeds and 2 t* block summaries. It remains `#[ignore]` in ordinary fast workspace tests, but the Rust CI workflow executes it explicitly in release mode. The first extended run failed the pressure screening tolerance at density 0.900; the solver is not validated.
7. **Validation wording:** the crate-level documentation calls this the “first validated solver,” which is stronger than the evidence currently encoded in default CI. Until the reference run is executed and its statistical protocol and uncertainty are documented, describe it as a candidate or prototype solver.

The existing unit tests are valuable. The extended CI benchmark adds multi-seed, block-based evidence, but the broad regression tolerances do not establish formal statistical equivalence or validate the solver outside the tested states.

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
| Scale-ladder HTML | Deployed experimental page; Node syntax/startup and same-seed reproducibility smoke checks passed |
| 2D molecular panel | Educational 2D model; finite-N estimator, seeded initialization and 1,000-step warm-up added; still not NIST-comparable |
| Hydrogen panel | Analytic single-electron prototype; normalization tests absent |
| Orbital panel | Newtonian fixed-primary prototype; not general N-body |
| 3D browser MD page | Prototype; independent JavaScript implementation |
| Rust LJ crate | Candidate 3D solver; numerical input guards added; 100 t* multi-seed NIST comparison exposed an unresolved high-density pressure deviation |
| Unified Rust CLI | Implemented for `labs` and `md run`; deterministic JSON output and Linux CI artifact available; quantum/orbit commands remain unimplemented |
| Cross-scale coupling | Not specified sufficiently for implementation |
| Universe-generation gate | Remains closed |

No universe-generation step should consume these prototypes as validated constitutive physics.


## Implementation update

- The experimental Scale Ladder page is published at `/labs/scale-ladder/`; the separate 3D molecular-dynamics page is published at `/labs/molecular-dynamics/`.
- The Rust CLI is available as `isovyra labs` and `isovyra md run`. Its default command is a raw NVE trajectory from an FCC lattice with seeded Maxwellian velocities; it does not perform equilibration and must not be treated as an equilibrium-property or NIST run.
- CI passed formatting, workspace tests, Clippy with warnings denied, CLI smoke execution, and release CLI compilation. The first extended NIST run completed in 295.86 seconds. At ρ*=0.900, p*=2.3052 versus NIST 2.544, Δp*=-0.2388, outside the ±0.20 screening tolerance. The comparison is not a validation pass.
- The browser panels and Rust solver are still independent implementations. Cross-scale coupling and universe generation remain gated.


## First extended NIST comparison result

CI run: [49112500520](https://github.com/RamProjector/SRGG/actions/runs/49112500520). The benchmark used three deterministic seeds, 100 t* production per seed and density, and 2 t* block means. The values below are means; the parenthesized values are the standard deviation of the pooled block means, not NIST confidence limits.

| ρ* | T* mean (block SD) | U* mean (block SD) | p* mean (block SD) | NIST p* | Δp* |
|---:|---:|---:|---:|---:|---:|
| 0.776 | 0.8415 (0.0059) | -5.5173 (0.0065) | -0.0347 (0.0422) | 0.030(6) | -0.0647 |
| 0.840 | 0.8448 (0.0123) | -5.9196 (0.0135) | 0.8501 (0.0762) | 0.910(6) | -0.0599 |
| 0.900 | 0.8584 (0.0184) | -6.2247 (0.0237) | 2.3052 (0.1338) | 2.544(6) | -0.2388 |

The temperature and potential-energy means remain within the project's coarse regression tolerances. Pressure is systematically low in this run and exceeds the screening tolerance at ρ*=0.900. The cause is unresolved; do not widen the tolerance merely to turn this result green. Next diagnostics should inspect radial distribution, phase/structural equilibration, and independent virial-pressure calculations before changing the physical model.
