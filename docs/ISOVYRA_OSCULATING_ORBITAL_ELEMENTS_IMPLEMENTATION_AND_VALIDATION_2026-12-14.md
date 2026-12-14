# ISOVYRA classical osculating orbital elements: implementation and validation

**Status:** instantaneous Keplerian element derivation implemented; analytic unit tests pass in the current Rust workspace.  
**Scope:** an isolated Newtonian two-body state reduced to its relative conic.  
**Not claimed:** orbit fitting from observations, perturbed N-body elements, relativistic dynamics, long-term ephemerides, or uncertainty propagation.

## Definitions

For relative position \(\mathbf r=\mathbf x_2-\mathbf x_1\), relative velocity \(\mathbf v=\mathbf v_2-\mathbf v_1\), and gravitational parameter \(\mu=G(m_1+m_2)\):

\[
\epsilon=\frac{v^2}{2}-\frac{\mu}{r},\qquad
\mathbf h=\mathbf r\times\mathbf v,
\]

\[
\mathbf e=\frac{\mathbf v\times\mathbf h}{\mu}-\frac{\mathbf r}{r},
\qquad
p=\frac{h^2}{\mu}.
\]

The implementation classifies negative specific energy as elliptic, positive specific energy as hyperbolic, and values within a small floating-point tolerance of zero as parabolic. For non-parabolic conics, (a=-\mu/(2\epsilon)). Periapsis is (q=p/(1+e)). Elliptic apoapsis is (Q=a(1+e)), and elliptic period is (T=2\pi\sqrt{a^3/\mu}).

## Returned quantities

`osculating_orbital_elements` returns:
- nominal gravitational parameter and specific orbital energy;
- elliptic/parabolic/hyperbolic regime;
- semi-major axis where defined;
- eccentricity vector and magnitude;
- specific angular momentum;
- inclination, ascending-node longitude, argument of periapsis, and true anomaly where geometrically defined;
- semi-latus rectum, periapsis, elliptic apoapsis, and elliptic period.

Angles are referenced to the caller's conventional inertial Cartesian axes. Undefined angular elements in circular/equatorial degeneracies are represented as absent values, not arbitrary zeroes. A purely radial state is rejected because its orbital plane and classical angular elements are degenerate.

The force kernel is reused to validate positive masses, the provenance-bearing (G) identity/unit, common frame, finite nonzero separation, and finite interaction results. The nominal (G) value is used; its uncertainty is not propagated.

## Verification

Analytic states constructed at periapsis test:
- an inclined eccentric ellipse with known eccentricity, semi-major axis, inclination, node, periapsis argument, periapsis/apoapsis, and period;
- a circular equatorial orbit, including absent undefined angular elements;
- hyperbolic and parabolic classification and absence of elliptic-only quantities;
- rejection of a radial orbit;
- rejection of incorrect gravitational-constant metadata.

These are internal analytic checks. They do not validate observational orbit determination, perturbation theory, or long-term propagation.

## Physical limits and next checks

The model assumes isolated point masses and Newtonian weak-field, non-relativistic dynamics. A frame ID ensures that vectors share a frame; it cannot certify inertiality, handedness, or the conventional axis orientation required for angular elements.

Next work should test inbound and outbound true anomaly away from periapsis, retrograde and equatorial eccentric cases, compare propagated eccentric trajectories against an independent high-accuracy reference, and define uncertainty propagation without hiding angular singularities.

**Gate status:** this is a narrow classical orbital-diagnostics implementation. It does not implement general relativity, N-body perturbations, observation fitting, or cosmological gravity. Gate 0 remains open.

## Source

- `engine/crates/seedrift-core/src/orbital_elements.rs`
- Public API: `OsculatingOrbitalElements`, `osculating_orbital_elements`.
- Propagated state: `TwoBodyGravityState`.
