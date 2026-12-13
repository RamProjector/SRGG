# Newtonian point-mass gravity: implementation and validation record

**Status:** initial analytic kernel implemented; CI validation pending.  
**Scope:** isolated two-body Newtonian point-mass interaction in one explicit Cartesian frame.  
**Not claimed:** general relativity, cosmological gravity, N-body integration, orbital propagation, relativistic corrections, gravitational radiation, or universe-scale structure formation.

## Governing equations

For point masses $m_1,m_2>0$ separated by $r=|\mathbf{x}_2-\mathbf{x}_1|$:

\[
\mathbf{F}_{1\leftarrow2}=Gm_1m_2\frac{\mathbf{x}_2-\mathbf{x}_1}{r^3},
\qquad
\mathbf{F}_{2\leftarrow1}=-\mathbf{F}_{1\leftarrow2}.
\]

\[
\mathbf{a}_1=Gm_2\frac{\mathbf{r}}{r^3},
\qquad
\mathbf{a}_2=-Gm_1\frac{\mathbf{r}}{r^3},
\qquad
U(r)=-\frac{Gm_1m_2}{r}.
\]

The implementation evaluates the direction and inverse-square magnitude separately rather than constructing an explicit $r^3$ denominator. All inputs and outputs use SI units.

The supplied gravitational constant is a provenance-bearing `PhysicalParameter`, required to use identity `G` and unit `m^3 kg^-1 s^-2`. The test fixture uses the CODATA 2022 value $G=6.67430(15)\times10^{-11}\,\mathrm{m^3\,kg^{-1}\,s^{-2}}$ and retains its standard uncertainty as metadata. It does not yet propagate that uncertainty into force, acceleration, or potential-energy results.

## Implementation

- Source: `engine/crates/seedrift-core/src/gravity.rs`
- Public API: `newtonian_two_body_interaction`
- Typed inputs: `Mass`, frame-tagged `Position3d`, and provenance-bearing `PhysicalParameter`.
- Outputs: both accelerations, force on the first body, pair potential energy, and separation.
- Rejects non-positive masses, invalid or mismatched G metadata, coordinate-frame mismatch, coincident positions, and non-finite results.

## Analytic and invariant tests added

1. Two-body force, acceleration, and potential energy against direct analytic values.
2. Argument reversal verifies equal-and-opposite pair force and exchanged accelerations.
3. Coordinate-frame mismatch is rejected.
4. Coincident point masses are rejected rather than regularized silently.
5. Zero mass and wrong gravitational-constant identity are rejected.
6. Overflowing results are rejected.

These are code-level unit tests. They are not independent experimental validation and do not establish accuracy of a time integrator.

## Physical validity and limitations

Newtonian gravity is an approximation appropriate when gravitational fields are weak and characteristic speeds are small compared with the speed of light. The present kernel does not automatically test those regime conditions. The caller must not use it as a strong-field model, near compact-object horizons, for relativistic systems, or as a substitute for a cosmological perturbation treatment.

The point-mass approximation also omits finite-size multipoles, tides, rotation-dependent structure, mass loss, radiation, and extended-body effects. Coincident points are undefined in this model; no softening length is introduced.

This is a force/energy kernel only. It does not yet provide:
- a symplectic or adaptive time integrator;
- a multi-body force summation or tree/mesh method;
- a conserved-energy or angular-momentum time-series audit;
- post-Newtonian or Einstein-field equations;
- coupling to the exchange ledger;
- uncertainty propagation or parameter-domain checks for a dynamical state.

## Next validation steps

1. Run the full Rust formatting, test, Clippy, CLI and release pipeline.
2. Add dimensional-consistency tests and scale-invariance checks.
3. Add an analytic circular two-body orbit benchmark once a validated integrator exists; verify period, energy and angular-momentum drift under timestep refinement.
4. Compare a future orbital propagator against an independent high-accuracy reference, not only against itself.
5. Connect pairwise momentum exchange to the conservation ledger without double-counting internal forces.
6. Add a separate relativistic-gravity research/implementation track; do not stretch this Newtonian kernel beyond its validity domain.

## References

- NIST, CODATA internationally recommended values of the fundamental physical constants: https://physics.nist.gov/cuu/Constants/
- Newtonian two-body equations are standard consequences of Newton's law of universal gravitation and Newton's second law. The equations above are recorded explicitly so the code's sign convention and outputs are auditable.

**Gate status:** this is one implemented classical-gravity primitive. It does not close the gravity dependency, Gate 0, or authorize universe generation.
