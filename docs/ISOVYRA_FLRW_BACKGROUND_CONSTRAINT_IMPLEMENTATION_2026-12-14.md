# FLRW Homogeneous Background Constraint — Implementation Note

**Date:** 2026-12-14  
**Code:** `engine/crates/seedrift-core/src/cosmology_background.rs`  
**API:** `FlrwBackgroundState::evaluate`

## Implemented scope

The core now evaluates the instantaneous Friedmann constraint for a homogeneous and isotropic FLRW background using SI quantities and provenance-bearing `PhysicalParameter` inputs:

\[
H^2 =
\frac{8\pi G}{3c^2}\epsilon
+\frac{\Lambda c^2}{3}
-\frac{Kc^2}{a^2}.
\]

Here:
- (a) is a positive dimensionless scale factor;
- (H) is the caller-supplied signed Hubble parameter in s(^{-1});
- (epsilon) is total energy density in J m(^{-3});
- (Lambda) and (K) are in m(^{-2});
- (G) is in m(^3) kg(^{-1}) s(^{-2});
- (c) is in m s(^{-1}).

The curvature convention is explicitly ( -Kc^2/a^2 ). The result exposes each right-hand-side contribution and the residual (H^2-mathrm{RHS}). Positive and negative H are both accepted, preserving expansion and contraction as distinct caller-specified branches.

All dimensional inputs must have the expected parameter identity and unit string, and retain their `PhysicalParameter` evidence metadata. The routine rejects invalid scale factors, non-finite values, negative total energy density, and non-positive (G) or (c).

## Validation

Three focused checks cover:
1. closure of a flat, zero-(Lambda) scenario when H is calculated from the density term;
2. the signs of the curvature and cosmological-constant contributions;
3. rejection of a unit mismatch and non-positive scale factor.

These checks validate this algebraic constraint implementation only. They do not validate any observational parameter posterior or a complete cosmological model.

## Explicit limitations

This is **not** a background integrator. It does not evolve (a(t)), integrate the continuity equation, derive component-specific density scaling, map time to redshift, or propagate parameter covariance. It has no radiation/matter/neutrino component registry, no dark-energy equation-of-state model, no perturbation equations, no transfer functions, no initial random field, and no N-body or hydrodynamics coupling.

The density input is a single caller-supplied total energy density. A production background model must represent independently conserved and interacting components without double counting, attach the exact pinned observational posterior and covariance, and validate against independent reference outputs such as CLASS/CAMB.

No universe is initialized by this module. It supplies one algebraic consistency primitive for a later background solver.
