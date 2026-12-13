# Newtonian two-body velocity-Verlet integrator: implementation and validation record

**Status:** fixed-step propagator implemented; formatting, workspace tests, Clippy, CLI, Linux export, release, and visual review passed. The complete Rust workflow remains gated by the separate NIST Lennard–Jones benchmark.  
**Scope:** isolated two-body point-mass Newtonian dynamics in one shared inertial Cartesian frame.  
**Separate layer:** this integrator consumes the analytic force kernel in gravity.rs; it does not modify or redefine the force law.

## Governing equations and method

For body \(i\), with SI position \(\mathbf{x}_i\), velocity \(\mathbf{v}_i\), and Newtonian acceleration \(\mathbf{a}_i(\mathbf{x}_1,\mathbf{x}_2)\), one fixed step of length \(\Delta t>0\) is:

\[
\mathbf{v}_{i,n+1/2}=\mathbf{v}_{i,n}+\frac{\Delta t}{2}\mathbf{a}_{i,n},
\]

\[
\mathbf{x}_{i,n+1}=\mathbf{x}_{i,n}+\Delta t\,\mathbf{v}_{i,n+1/2},
\]

\[
\mathbf{v}_{i,n+1}=\mathbf{v}_{i,n+1/2}
+\frac{\Delta t}{2}\mathbf{a}_{i,n+1}.
\]

The gravity kernel is evaluated at the initial and updated positions. This is the second-order, time-reversible velocity-Verlet method for a separable position-dependent force. For a fixed step it is symplectic, but this property does not remove timestep error or guarantee accurate resolution of close encounters.

## Implementation

- Source: engine/crates/seedrift-core/src/gravity_integrator.rs
- Frame-tagged Position3d and Velocity3d inputs; both bodies and both velocity vectors must share the same frame.
- Positive SI masses, positions in metres, velocities in metres per second, timestep in seconds, and the provenance-bearing G parameter are explicit.
- The immutable TwoBodyGravityState records elapsed simulation time. velocity_verlet_two_body_step returns a new state and initial/final invariant snapshots.
- The invariant snapshot reports kinetic, potential, and total mechanical energy; total linear momentum; centre-of-mass angular momentum; and separation.
- Invalid timesteps, frame mismatches, invalid masses, singular endpoint states, non-finite results, and time increments below the representable clock resolution are rejected. The caller's input state is borrowed and cannot be partially mutated by a failed step.

## Verification added

The analytic circular-binary test uses masses \(10^{20}\) kg and \(2\times10^{20}\) kg at a relative separation of \(10^7\) m. Initial positions and velocities are set in the centre-of-mass frame using the analytic circular speed and period.

The test propagates three orbital periods using 64, 128, and 256 steps per orbit. It records maximum relative energy drift, centre-of-mass angular-momentum drift, and relative linear-momentum drift. A separate one-period closure comparison records relative-position error at the same three resolutions and checks that the errors decrease under timestep halving. This is a numerical refinement test against an analytic circular-orbit solution, not an independent observational validation.

Additional rejection tests cover mixed coordinate frames, zero/non-finite timesteps, and a step whose endpoint reaches the point-mass singularity. These checks do not constitute continuous collision detection.

## Validity and limits

The method assumes the force is evaluated in a shared **inertial** Cartesian frame and that Newtonian gravity is appropriate: weak gravitational fields and non-relativistic characteristic speeds. A coordinate-frame identifier protects against accidental mixing but does not prove that a frame is inertial. The caller remains responsible for regime checks and timestep selection.

This implementation is not:
- a general-relativistic or post-Newtonian integrator;
- an adaptive, error-controlled, regularized, or close-encounter solver;
- a multi-body force summation, tree, or mesh gravity algorithm;
- a collision detector with event localization;
- a cosmological gravity solver;
- an uncertainty-propagating orbital estimator.

Fixed-step Verlet can step over a rapid close encounter or a point-mass singularity if the caller chooses an unsuitable timestep. The new tests establish the intended circular-orbit convergence behaviour only; eccentric, near-radial, high mass-ratio, and long-duration orbital regimes still need dedicated benchmarks.

## Validation status

The CI run before this addition (49126471362, commit edb2687404c7404ae031c6db9ee6fdde1408a367) passed Rust formatting, workspace tests, Clippy with warnings denied, CLI smoke tests, release CLI build, Linux game export, release publication, and rendered visual review. Its separate NIST Lennard-Jones benchmark failed at reduced density 0.900 (measured pressure 2.2617 versus reference 2.544, outside the configured 0.20 screening tolerance); the NUBASE2026, AME2026 reaction-table, and AME2026 covariance audits passed. This particle benchmark issue is independent of the two-body gravity kernel and must remain an open validation item.

On commit 86b268a2d6ca589b962acf378081f7dd73408ccc, formatting, all 171 workspace tests, Clippy with warnings denied, CLI smoke tests, release CLI build, Linux game export, GitHub release publication, rendered visual review, and scientific workbench deployment passed. The NIST Lennard–Jones benchmark still failed its high-density pressure screen at rho*=0.900 (2.2617 versus 2.544; residual -0.2823 against the unchanged 0.20 tolerance). The official NUBASE2026, AME2026 reaction-table, and AME2026 covariance audits passed. This is a separate particles-model validation issue. Long-duration and time-reversal tests are added in the subsequent orbital-elements increment and remain subject to CI validation.

## References

- NIST, CODATA internationally recommended values of the fundamental physical constants: https://physics.nist.gov/cuu/Constants/
- Hairer, E., Lubich, C., and Wanner, G. (2006), Geometric Numerical Integration: Structure-Preserving Algorithms for Ordinary Differential Equations, 2nd ed., Springer. https://doi.org/10.1007/3-540-30666-8
- The analytic circular two-body solution follows from Newton's inverse-square central force with gravitational parameter \(G(m_1+m_2)\); the test derives its initial relative speed and period from that closed-form solution.

**Gate status:** this adds one fixed-step two-body propagator. It does not close Gate 0 or the gravity dependency, does not validate other orbital regimes, and does not authorize universe generation.
