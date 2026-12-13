# Classical Newtonian osculating orbital elements: implementation and validation record

**Status:** Keplerian element derivation implemented; automated validation pending on main.  
**Scope:** instantaneous two-body osculating conic under a point-mass Newtonian gravitational parameter.  
**Not claimed:** orbit determination from observations, perturbed multi-body elements, relativistic orbital dynamics, uncertainty propagation, or a full ephemeris service.

## Mathematical definition

For relative separation \(\mathbf r=\mathbf x_2-\mathbf x_1\), relative velocity \(\mathbf v=\mathbf v_2-\mathbf v_1\), and \(\mu=G(m_1+m_2)\):

\[
\epsilon=\frac{v^2}{2}-\frac{\mu}{r},\qquad
\mathbf h=\mathbf r\times\mathbf v,
\]

\[
\mathbf e=\frac{\mathbf v\times\mathbf h}{\mu}-\frac{\mathbf r}{r},
\qquad
p=\frac{h^2}{\mu}.
\]

The conic is elliptic for negative specific energy, hyperbolic for positive specific energy, and parabolic within a small floating-point energy tolerance around zero. The semi-major axis is \(a=-\mu/(2\epsilon)\) when finite; it is absent for a parabolic orbit. Periapsis is \(q=p/(1+e)\). Elliptic apoapsis is \(Q=a(1+e)\), and the elliptic period is \(T=2\pi a\sqrt{a/\mu}\).

Inclination, longitude of ascending node, argument of periapsis, and true anomaly are calculated in the declared inertial Cartesian frame. The node angle is undefined for equatorial orbits; periapsis argument and true anomaly are undefined for circular orbits. Those values are represented by absent option values rather than assigned arbitrary angles.

## Implementation

- Rust module: engine/crates/seedrift-core/src/orbital_elements.rs
- Public API: osculating_orbital_elements.
- Inputs: immutable two-body state and the existing provenance-bearing physical parameter for G.
- Outputs: conic regime, gravitational parameter, specific orbital energy, semi-major axis, eccentricity vector/magnitude, specific angular momentum, inclination, node longitude, periapsis argument, true anomaly, semi-latus rectum, periapsis, apoapsis, and elliptic period.
- Existing Newtonian force-kernel validation is reused for positive masses, G identity/unit metadata, common frame, and nonzero finite separation.
- A radial state with zero angular momentum is rejected because the conventional plane-based angular elements are degenerate.

## Verification added

Analytic test states are constructed at periapsis using the closed-form tangential speed and centre-of-mass mass weighting. The tests cover:
- an inclined eccentric ellipse with known eccentricity, semi-major axis, inclination, node, periapsis argument, periapsis/apoapsis, and period;
- a circular equatorial orbit with undefined angular elements explicitly absent;
- hyperbolic and parabolic state classification and the absence of elliptic-only apoapsis/period values;
- radial-orbit degeneracy;
- rejection of incorrect gravitational-constant metadata.

The implementation is a nominal-parameter calculation. G uncertainty is retained in provenance but is not propagated into the elements. A single instantaneous state yields osculating elements; it does not establish that the same conic remains valid under perturbations.

## Physical limits and next verification

The frame must be inertial, right-handed, and use the conventional Cartesian axes assumed by the angle definitions. A frame ID only enforces consistency; it cannot certify inertiality or axis convention. The model assumes isolated point masses and Newtonian weak-field, non-relativistic dynamics.

Next checks should compare eccentric-orbit trajectories against an independent high-accuracy two-body reference, test inbound/outbound anomalies away from periapsis, verify retrograde and equatorial eccentric conventions, and add uncertainty propagation only after covariance and angular-singularity handling are defined.

**Gate status:** this adds osculating Keplerian diagnostics. It does not implement general relativity, N-body perturbations, adaptive integration, observation fitting, or cosmological gravity. Gate 0 remains open.
