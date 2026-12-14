# ISOVYRA two-body velocity-Verlet integrator: implementation and validation

**Status:** fixed-step Newtonian two-body propagator implemented; automated tests passed on the current main line.  
**Scope:** isolated, non-relativistic, weak-field point-mass dynamics in one caller-selected inertial Cartesian frame.  
**Not claimed:** general relativity, N-body propagation, adaptive integration, collision regularization, orbit determination, or uncertainty propagation.

## State and governing model

The state stores two positive SI masses, two frame-tagged positions in metres, two frame-tagged velocities in metres per second, and elapsed simulation time in seconds. The state constructor rejects invalid masses and mismatched frame identifiers. A frame identifier only enforces consistency; it does not prove that the frame is inertial or right-handed.

The acceleration is supplied by the provenance-aware Newtonian two-body force kernel using the physical parameter for (G). The integrator therefore inherits the kernel's checks for parameter identity and units, positive masses, nonzero separation, and finite results.

## Velocity-Verlet step

For each body, with acceleration evaluated at the initial and final positions:

\[
\mathbf v_{n+1/2}=\mathbf v_n+\frac{\Delta t}{2}\mathbf a(\mathbf x_n),
\qquad
\mathbf x_{n+1}=\mathbf x_n+\Delta t\,\mathbf v_{n+1/2},
\]

\[
\mathbf v_{n+1}=\mathbf v_{n+1/2}
+\frac{\Delta t}{2}\mathbf a(\mathbf x_{n+1}).
\]

The public function `velocity_verlet_two_body_step` borrows an immutable state and returns a new state only after all calculations and endpoint diagnostics succeed. Invalid/non-positive/non-finite timesteps, elapsed-time clock-resolution loss, frame mismatches, invalid masses, singular separations, and non-finite intermediate/final states are rejected. There is no partially returned state after an error.

## Diagnostics

`two_body_gravity_invariants` and each successful step report:
- kinetic energy;
- Newtonian pair potential energy;
- total mechanical energy;
- total linear momentum;
- centre-of-mass angular momentum;
- pair separation.

These diagnostics are computed from the nominal supplied value of (G). Its provenance and uncertainty metadata are retained, but uncertainty is not propagated into the trajectory or invariant values.

## Automated verification

The Rust tests cover:
- analytic circular binary initial conditions with centre-of-mass weighting;
- timestep refinement at 64, 128, and 256 steps per orbit;
- maximum relative energy drift over three orbits;
- angular-momentum and linear-momentum drift;
- orbit closure error over one analytic period;
- time reversibility under velocity reversal;
- invalid timestep and frame/state rejection.

A longer circular-binary regression also checks bounded energy and angular momentum over 100 orbits. The latest observed Rust Core run reported 191 core tests passing, including the long-orbit test. These are numerical verification tests for the stated Newtonian problem, not independent physical validation or evidence that a selected timestep is suitable for arbitrary trajectories.

## Validity boundary and next work

The caller must choose a timestep that resolves the shortest dynamical timescale and close approaches. This implementation does not adapt the timestep, detect periapsis events, regularize collisions, model extended bodies, include perturbing bodies, or apply post-Newtonian corrections. It must not be used for strong-field or relativistic systems.

Next validation should compare eccentric inbound/outbound trajectories against an independent high-accuracy two-body reference, add a systematic timestep study across eccentricities, and propagate parameter uncertainty only after the relevant covariance and state-uncertainty contracts are defined.

**Gate status:** this is a validated implementation increment for one narrow Newtonian two-body model. It does not close the gravitation dependency, Gate 0, or authorize universe generation.

## Source

- `engine/crates/seedrift-core/src/gravity_integrator.rs`
- Public API: `TwoBodyGravityState`, `velocity_verlet_two_body_step`, `two_body_gravity_invariants`.
- Governing force kernel: `engine/crates/seedrift-core/src/gravity.rs`.
