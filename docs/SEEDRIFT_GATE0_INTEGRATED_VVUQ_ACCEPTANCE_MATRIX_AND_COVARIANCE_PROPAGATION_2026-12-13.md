# Seed Rift Gate 0: Integrated VVUQ Acceptance Matrix and Covariance Propagation

**Date:** 2026-12-13  
**Gate:** Gate 0 — mathematical and numerical credibility  
**Status:** Acceptance specification plus a narrowly implemented first-order covariance operation. Gate 0 remains open.

## Purpose

The existing research documents define numerical error budgets, conservation contracts, stochastic execution, and physical-parameter provenance. This document joins those requirements into one auditable acceptance matrix. It also records the first implemented uncertainty calculation in the Rust core: local linear covariance propagation.

The matrix is a prerequisite contract, not a declaration that every solver or physical domain has already passed it.

## 1. Verification, validation, and uncertainty are different questions

- **Code verification:** Was the mathematical algorithm implemented as intended? Examples include unit tests, manufactured solutions, exact limiting cases, and independent implementations.
- **Solution verification:** How large are numerical errors in this particular computed solution? Examples include timestep refinement, mesh refinement, iterative residuals, conservation residuals, and solver tolerance studies.
- **Validation:** Does the mathematical model represent the physical system adequately for the intended use, when compared with independent experiments or observations?
- **Uncertainty quantification:** How do input, parameter, data, numerical, stochastic, and model-form uncertainties affect the outputs and the decision being made?

A small residual or a converged numerical solution does not prove that the physical model is valid. Agreement with calibration data alone does not constitute independent validation.

## 2. Integrated acceptance matrix

| Contract | Required evidence | Minimum executable check | Failure response |
|---|---|---|---|
| Governing equations | Declared equations, variables, sign conventions, frames, assumptions and derivation | Dimensional consistency; analytic limiting cases | Reject model manifest |
| Constitutive closure | Versioned EOS, opacity, transport, reaction or other closure; supported regime | Closure-specific reference points and boundary tests | Mark unsupported regime; no silent substitution |
| Parameter provenance | Stable IDs, units, evidence class, source/version/record and content identity | Required-field and immutable-version tests | Reject incomplete authoritative input |
| Calibration | Dataset, likelihood/objective, priors, fitting procedure and calibration range | Reproduce calibration summary; sensitivity and identifiability diagnostics | Preserve ambiguity; do not claim unique parameter values |
| Validity domain | Independent variables, units, boundaries, categorical regimes and known failure modes | Interior, boundary, missing, duplicate and exterior queries | Fail closed or explicitly label exploratory extrapolation |
| Uncertainty | Marginal uncertainty, covariance, systematics, posterior/interval semantics | Analytic propagation cases; covariance shape/symmetry/PSD tests | Reject malformed uncertainty; never assume independence silently |
| Code verification | Algorithm specification and implementation identity | Unit, property, manufactured-solution and exact-solution tests | Block release of affected solver |
| Solution verification | Discretization and solver settings; error estimator/refinement record | Timestep/mesh/order refinement and residual checks | Report unresolved numerical error |
| Physical validation | Independent experimental or observational evidence and observation operator | Held-out benchmark comparison with uncertainty-aware residuals | Restrict intended use; revise or reject model |
| Conservation/admissibility | Conserved quantities, source/sink ledger, positivity and constraints | Per-step and cumulative balance residuals; invariant tests | Reject invalid state or stop run |
| Scale/regime transition | Mapping between kinetic, continuum, relativistic, radiative, chemical or aggregate descriptions | Matched-limit and overlap-region comparison | Do not transition where overlap is unverified |
| Stochastic semantics | Probability law, event identity, random stream and retry semantics | Distributional tests, ensemble convergence and replay tests | Do not treat one seed as statistical validation |
| Model-form uncertainty | Alternative closures/models and discrepancy evidence | Multi-model or discrepancy sensitivity study | Preserve ensemble/spread; no false single-model certainty |
| Reproducibility | Code, model, data, configuration, initial state and RNG identities | Deterministic replay within declared reproducibility scope | Mark run non-reproducible and preserve diagnostic metadata |
| Intended-use decision | Explicit use, accuracy requirement, risk and acceptance threshold | Gate report links every threshold to evidence | No authoritative downstream use until passed |

## 3. Uncertainty decomposition

Keep at least these contributions distinct:

1. Measurement and instrument uncertainty.
2. Calibration and shared systematic uncertainty.
3. Evaluated-data uncertainty.
4. Parameter-estimation uncertainty and covariance.
5. Initial and boundary-condition uncertainty.
6. Numerical discretization and iterative-solver error.
7. Stochastic sampling error.
8. Representation and scale-transition error.
9. Model-form discrepancy.

Do not combine terms by root-sum-square unless independence and the probability model justify it. Model-form spread is not an extra standard deviation that can automatically be merged with parameter error.

## 4. Implemented calculation: first-order covariance propagation

For an input vector with covariance matrix \(\Sigma_x\), and a differentiable transformation \(y=f(x)\), local first-order propagation is

\[
\Sigma_y \approx J_f\,\Sigma_x\,J_f^{T},
\qquad
(J_f)_{ij}=\frac{\partial f_i}{\partial x_j}.
\]

The Rust type `CorrelatedUncertainty` now exposes `propagate_linear`. It accepts a finite Jacobian with one row per output and one column per input, computes \(J\Sigma J^T\), and revalidates the resulting covariance matrix. The Jacobian's units are output-unit divided by input-unit; the output covariance entries therefore have the corresponding products of output units.

### Worked analytic check

Let

\[
\Sigma_x=
\begin{bmatrix}4&1\\1&9\end{bmatrix},
\qquad
J=
\begin{bmatrix}1&1\\1&-1\end{bmatrix}.
\]

The outputs are \(u=x+y\) and \(v=x-y\). Then

\[
\Sigma_y=J\Sigma_xJ^T
=\begin{bmatrix}15&-5\\-5&11\end{bmatrix}.
\]

This calculation explicitly preserves the input covariance. If the off-diagonal input terms were incorrectly set to zero, the propagated covariance would be different.

The Rust unit tests cover this analytic result and reject Jacobians with non-finite entries or incorrect dimensions.

### Limits of this implementation

- This is local linear propagation, not a general uncertainty engine.
- It does not infer a probability distribution from standard uncertainties.
- It does not propagate intervals, posterior samples, nonlinear discontinuities or multimodal distributions.
- It does not perform dimensional unit conversion; unit strings are declarations, and the caller must supply a dimensionally consistent Jacobian.
- It does not include model-form discrepancy, numerical error or stochastic sampling uncertainty.
- A valid covariance matrix does not establish that its source measurements or fitted parameters are scientifically valid.

For strongly nonlinear, thresholded, discontinuous, multimodal or boundary-sensitive models, use an appropriate ensemble, sampling, interval, polynomial-chaos or other justified method and validate that method for the intended problem.

## 5. Gate 0 exit criteria

Gate 0 remains open until all of the following are evidenced in code, tests, benchmark records and documentation:

- [ ] Typed dimensional quantities and explicit conversion contracts are sufficient for solver inputs.
- [ ] Parameter/model provenance and immutable version pinning are enforced at solver boundaries.
- [ ] Single- and multidimensional validity checks have documented semantics and fail-closed behavior.
- [ ] Correlated covariance validation and first-order propagation pass analytic and adversarial tests.
- [ ] Nonlinear and non-Gaussian uncertainty methods are selected and benchmarked for the domains that need them.
- [ ] Numerical error budgets connect tolerances/refinement to output uncertainty.
- [ ] Conservation and admissibility checks cover state evolution and cross-model transfers.
- [ ] Deterministic and stochastic replay contracts are implemented and tested for each selected algorithm.
- [ ] A cross-domain benchmark suite distinguishes code verification, solution verification and physical validation.
- [ ] Every intended use has explicit acceptance thresholds, independent evidence and traceable limitations.

Passing Gate 0 does not prove that every later physical model is correct. Each domain solver still needs its own VVUQ evidence and intended-use acceptance.

## 6. Dependency order after this matrix

1. Finish Gate 0 contracts and tests without expanding into speculative cosmological generation.
2. Establish a versioned mathematical and physical constants/data catalog from authoritative sources.
3. Complete fundamental interactions, relativity, quantum mechanics and nuclear physics research with equations, worked calculations and regime limits.
4. Keep metaphysics/philosophy of physics as a parallel, explicitly non-empirical inquiry.
5. Only then specify and validate a minimal cosmological-background solver against analytic solutions and independent reference calculations.

## 7. References and source families

- ASME, Verification, Validation and Uncertainty Quantification: https://www.asme.org/codes-standards/publications-information/verification-validation-uncertainty
- ASME V&V 20-2009 (R2021), CFD and heat-transfer verification and validation: https://www.asme.org/codes-standards/find-codes-standards/standard-for-verification-and-validation-in-computational-fluid-dynamics-and-heat-transfer
- NIST Thermodynamics Research Center: https://www.nist.gov/mml/acmd/trc
- Planck Collaboration, Planck 2018 results VI, cosmological parameters: https://arxiv.org/abs/1807.06209
- Seed Rift internal research: numerical error budgets; Hamiltonian mechanics and conservation contracts; deterministic/stochastic execution and replay; constitutive-model provenance and validity domains.

## Scope statement

This increment documents the integrated acceptance structure and the exact scope of the implemented linear covariance calculation. It does not close Gate 0, provide a universal uncertainty engine, populate a verified constants catalog, implement quantum mechanics or cosmology, or establish a physical mechanism for an absolute cosmic beginning.
