# Seed Rift Gate 0 — Integrated Verification, Validation, Uncertainty, and Physical-Model Acceptance Framework

**Research date:** 2026-12-13  
**Gate:** 0 — mathematical, numerical, and evidence foundations  
**Status:** Integrated specification; not a completed validation campaign or implemented framework  
**Repository:** `RamProjector/SRGG`  
**Decision:** No universe-generation solver may be promoted to authoritative use until its applicable Gate 0 acceptance rows have evidence and are reviewed.

## 1. Purpose and scope

Seed Rift needs one common credibility framework spanning cosmology, gravitation, radiation, plasma, fluid dynamics, materials, chemistry, geophysics, and biological systems. These domains do not share one numerical method or one universal tolerance. They do share requirements for traceable inputs, explicit mathematical models, verified implementations, quantified solution error, validation against relevant referents, uncertainty propagation, and declared limits of use.

This document integrates the existing research on physical-parameter provenance, statistical mechanics, conservation, numerical error, deterministic execution, and multidimensional validity. It turns those themes into a gate-level acceptance contract.

It does **not** claim that all physics is known, that all domains have been validated, or that a complete universe model exists. It does not implement a solver, registry, benchmark runner, or uncertainty engine.

## 2. Evidence and credibility vocabulary

Use these terms precisely:

- **Conceptual model assessment:** Are the modeled system, scope, assumptions, mechanisms, and intended observables physically appropriate?
- **Mathematical model assessment:** Are governing equations, closures, initial conditions, boundary conditions, constraints, and approximations internally coherent?
- **Code verification:** Does the software correctly implement the specified mathematical model?
- **Solution verification:** How large are discretization, iteration, time-integration, roundoff, sampling, and coupling errors for this calculation?
- **Validation:** How well do model predictions agree with suitable experimental or observational referents for specified quantities and conditions?
- **Uncertainty quantification (UQ):** How do uncertainty sources affect outputs and conclusions?
- **Sensitivity analysis:** Which inputs, assumptions, and model choices materially affect outputs?
- **Credibility / fitness for use:** Is the accumulated evidence sufficient for a stated use, operating domain, and consequence of error?

A successful unit test is not physical validation. Agreement with one reference code is not proof that the model represents nature. A visually plausible output is not evidence of correctness.

NASA-STD-7009B is a useful cross-disciplinary model-and-simulation credibility framework; its public standard requires project-defined acceptance criteria and distinguishes verification, validation, uncertainty, and robustness evidence. ASME's VVUQ portfolio supplies domain-specific terminology and practices. ASME V&V 20 specifically concerns quantified accuracy at defined validation points; it does not license unexamined extrapolation across an entire domain. NIST TN 1297 supplies a standard uncertainty-propagation framework for measurement results.

## 3. Model manifest: the minimum complete scientific object

Every executable physical model must have a versioned manifest containing:

1. **Identity:** stable model ID, semantic version, owner module, date, and supersession relation.
2. **Purpose:** intended prediction, observable(s), spatial/temporal scale, and fitness-for-use statement.
3. **Governing mathematics:** equations, variable definitions, dimensional units, sign conventions, coordinate frame, time convention, and constraints.
4. **Closure:** EOS, constitutive relation, reaction network, transport law, opacity, collision operator, subgrid closure, or other closure needed to close the equations.
5. **Assumptions:** idealizations, neglected mechanisms, symmetry, equilibrium assumptions, species content, and selected physical regime.
6. **Initial/boundary conditions:** values or distributions, provenance, correlations, and uncertainty.
7. **Parameter provenance:** source, release, exact record, transformations, calibration, license, content hash, and validity domain.
8. **Numerical method:** discretization, solver, integrator, flux/limiter, tolerances, mesh/time-step policy, stochastic algorithm, and precision.
9. **Conservation/admissibility:** applicable balances, constraints, positivity bounds, and tolerances with units and normalization.
10. **Verification evidence:** analytic solutions, manufactured solutions, code tests, convergence studies, independent implementations, and benchmark versions.
11. **Validation evidence:** referent datasets, validation points, comparison metrics, uncertainty of both model and referent, and domain covered.
12. **Uncertainty:** input, parameter, covariance, model-form, numerical, stochastic, initial/boundary, and representation uncertainty.
13. **Known limitations:** unsupported regimes, failure modes, unresolved mechanisms, and extrapolation restrictions.
14. **Reproducibility:** source revision, compiler/build identity, platform, precision, deterministic scope, random stream identifiers, and run manifest hash.

Unknown fields remain explicitly unknown. A model with missing critical evidence may still be used for exploration if labeled accordingly, but cannot silently produce authoritative results.

## 4. Integrated acceptance matrix

Each applicable row must link to evidence artifacts, not merely a prose assertion.

| ID | Acceptance area | Required evidence | Failure / blocked condition |
|---|---|---|---|
| G0-01 | Purpose and conceptual scope | Intended use, target observables, scales, model boundary, conceptual review | Model purpose or represented system is ambiguous |
| G0-02 | Governing equations | Derivation/reference, dimensions, signs, coordinate/time conventions, constraint equations | Dimensional inconsistency or unexplained equation choice |
| G0-03 | Closure and regime | Closure manifest, assumptions, calibration range, regime indicators, validity-domain tests | Closure missing, unsupported regime, or silent extrapolation |
| G0-04 | Inputs and provenance | Source/version/record/hash, units, transformations, calibration, licensing | Untraceable or semantically ambiguous input |
| G0-05 | Initial/boundary conditions | Physical rationale, source, uncertainty, correlation, compatibility with constraints | Conditions inconsistent or provenance absent |
| G0-06 | Parameter uncertainty | Declared distribution/interval/covariance and justified interpretation | Unknown uncertainty represented as zero |
| G0-07 | Model-form uncertainty | Competing closures/models, discrepancy evidence, model-selection rationale | One model is treated as exact despite unresolved alternatives |
| G0-08 | Code verification | Unit/property/regression tests, analytic or manufactured solutions, independent checks where feasible | Mathematical specification not faithfully implemented |
| G0-09 | Solution verification | Mesh/time-step/tolerance refinement, iterative residuals, roundoff/sampling assessment | Numerical error unbounded or exceeds use-specific requirement |
| G0-10 | Conservation and constraints | Flux/source ledgers, constraint residuals, admissibility tests, balance tolerances | Unexplained conservation drift or invalid state |
| G0-11 | Validation | Comparison to relevant independent referents, uncertainty-aware metrics, domain map | No referent or mismatch unexplained for intended use |
| G0-12 | UQ propagation | Propagated output uncertainty, sensitivity, correlation treatment, convergence of sampling | Important uncertainty source omitted or propagation unstable |
| G0-13 | Coupling and scale transition | Interface contracts, conservation transfer, cadence/subcycling error, information-loss record | Coupled models disagree in units, state ownership, or budgets |
| G0-14 | Stochastic/reproducible execution | RNG algorithm/version, stream ownership, event ordering, replay scope, statistical tests | Untracked random streams or irreproducible semantics |
| G0-15 | Extrapolation and applicability | Explicit domain envelope, extrapolation method, uncertainty inflation/evidence, runtime refusal policy | Extrapolation presented as validated prediction |
| G0-16 | Robustness and sensitivity | Parameter/model perturbations, failure boundary, dominant drivers, robustness statement | Conclusions depend on unexamined fragile assumptions |
| G0-17 | Reproducibility and audit | Immutable run manifest, hashes, software/data versions, machine precision, output provenance | Result cannot be reconstructed to declared reproducibility level |

Rows may be marked **not applicable** only with a written physical justification. For example, a deterministic analytic calculation may not need a stochastic sampling test, but it still needs input and model uncertainty treatment where those are material.

## 5. Quantitative calculation contracts

### 5.1 Dimensional consistency

For every equation, each additive term must have identical dimensions. A derived quantity must have dimensions implied by its definition. Unit conversion must occur through typed, explicit conversion; string equality of unit labels is not a conversion system.

For a relation such as
\[
F = G\frac{m_1m_2}{r^2},
\]
the dimensions are
\[
[G] = L^3 M^{-1} T^{-2},\qquad [F]=M L T^{-2}.
\]
This is a dimensional check, not proof that Newtonian gravity is valid in a strong-field or relativistic regime.

### 5.2 Conservation residuals

For a conserved or balanced quantity with initial inventory \(Q_0\), final inventory \(Q_1\), integrated sources \(S\), and boundary flux \(B\), define the signed balance residual
\[
R_Q = Q_1-Q_0-S+B,
\]
where the sign convention for outward boundary flux is fixed in the model manifest. A normalized residual may be
\[
\epsilon_Q = \frac{|R_Q|}{Q_{\mathrm{scale}}},
\]
where \(Q_{\mathrm{scale}}\) is a documented, nonzero scale appropriate to the problem. Do not normalize by an arbitrary tiny denominator or hide cancellation error. For a closed conservative model, source and boundary terms vanish. For open systems, exchange terms must be included.

The tolerance is model- and observable-specific. It must be set before interpreting a run and justified against numerical error, physical approximation, and intended use. General relativity and expanding cosmology require the appropriate local/covariant constraints; do not impose a fictitious globally conserved Newtonian total energy where no such quantity is defined.

### 5.3 Iterative and algebraic residuals

For a discrete system \(A x=b\), report a scaled residual such as
\[
r = \frac{\|Ax-b\|}{\|A\|\|x\|+\|b\|},
\]
with the norm and zero-denominator handling documented. A small algebraic residual alone does not guarantee a small physical solution error for an ill-conditioned problem.

### 5.4 Grid/time convergence

For a quantity of interest \(Q(h)\) computed at resolution \(h\), refinement studies should use at least three systematically related resolutions when the method and cost permit. If asymptotic convergence is observed and the refinement ratio is \(r\), an observed order estimate for a scalar quantity can be formed from
\[
p_{\mathrm{obs}} =
\frac{\ln\left|\frac{Q(h)-Q(h/r)}{Q(h/r)-Q(h/r^2)}\right|}{\ln r}.
\]
This estimate is meaningful only when the solutions are in the asymptotic regime, the differences are not dominated by noise/cancellation, and the same quantity and norms are compared. Non-monotone, chaotic, discontinuous, or stochastic problems need suitable specialized convergence analysis; do not force this formula onto them.

### 5.5 Uncertainty propagation

For output vector \(y=f(\theta)\), first-order local covariance propagation is
\[
\Sigma_y \approx J_f\Sigma_\theta J_f^T,
\]
where \(J_f\) is the Jacobian at the stated expansion point. This retains parameter correlations. It is inadequate when nonlinearities, thresholds, discontinuities, multimodality, or strong tails dominate. Use Monte Carlo, ensembles, interval propagation, polynomial chaos, or another justified method as appropriate, and demonstrate sampling/numerical convergence.

Do not combine independent-looking error bars by root-sum-square unless independence and distributional assumptions are justified. Distinguish aleatory variability from epistemic uncertainty where that distinction is meaningful; record the operational definition used.

### 5.6 Validation metrics

Validation metrics must match the observable and error structure. For correlated multivariate residual vector \(d=y_{model}-y_{referent}\), a covariance-aware distance may be
\[
D^2=d^T\Sigma^{-1}d,
\]
where \(\Sigma\) must include relevant model and referent uncertainty and be nonsingular or treated with a justified regularization/reduced subspace. This statistic is not automatically a universal pass/fail threshold; interpretation depends on distributional assumptions, degrees of freedom, dependence, and validation design.

A favorable comparison at one validation point does not establish validity throughout an operating domain. Report the tested domain, gaps, and intended-use envelope separately.

## 6. Numerical and physical admissibility

Every solver must declare its admissible state set. Examples include positive density, nonnegative species concentrations, positive absolute temperature where defined, normalized fractions, compatible EOS states, valid phase fractions, charge constraints, and divergence constraints for applicable field systems.

A solver must not silently clip, clamp, renormalize, or delete an invalid state to make a run continue. If a positivity-preserving or constraint-projection method is part of the mathematical algorithm, document its effect on conservation, order, and error. Diagnostics must distinguish:
- physical source/sink;
- boundary exchange;
- numerical dissipation;
- constraint violation;
- failed nonlinear solve;
- roundoff;
- stochastic variation.

## 7. Coupled-model and multiscale acceptance

Every coupling interface must specify:

- authoritative owner of each exchanged state variable;
- units, frame, time coordinate, sign, and spatial support;
- whether exchanged values are pointwise, cell averages, particle samples, moments, or distributions;
- exchange cadence and subcycling policy;
- equal-and-opposite exchange fluxes where conservation applies;
- interpolation/reconstruction and filtering;
- uncertainty and covariance transfer;
- information discarded by coarse-graining;
- regime-transition criteria and hysteresis, if used;
- interface benchmark and accumulated coupling error.

A particle-to-continuum transition must preserve the moments required by the continuum model and account for unresolved fluctuations. A field-to-particle transition must define how particles sample the field and how their feedback is deposited. A model may not create or destroy mass, momentum, energy, charge, or elemental inventory at an interface without a modeled physical source/sink.

## 8. Epistemic status and philosophical boundaries

Scientific models must distinguish:
- empirically measured or observed;
- defined by convention;
- experimentally demonstrated mechanism;
- inferred conditional on a model;
- theoretically derived under assumptions;
- phenomenological closure;
- hypothesis with testable consequences;
- unresolved or currently untestable claim;
- philosophical interpretation.

Metaphysical questions about existence, causality, the status of laws, the nature of time, and absolute nothingness belong in a parallel philosophy-of-physics record. They can clarify concepts and expose hidden assumptions, but must not be assigned numerical parameters or promoted to physical mechanisms without a testable mathematical theory and evidence. A quantum vacuum is a state in a physical framework, not equivalent to absolute metaphysical nothingness.

## 9. Domain-specific acceptance profiles

The common matrix is a framework, not a claim that one benchmark fits every science. Each domain must add a profile:

- **Classical mechanics/orbits:** analytic two-body limits, symplectic/invariant behavior where applicable, timestep convergence, close-encounter handling, and relativistic applicability limits.
- **General relativity/cosmology:** constraint preservation, coordinate/gauge declaration, analytic background solutions, perturbation benchmarks, observational likelihoods, and no unjustified global-energy ledger.
- **Quantum mechanics:** normalization, Hermiticity/self-adjointness and boundary conditions where required, unitary evolution for closed systems, probability conservation, known spectra/scattering benchmarks, and explicit measurement/open-system model assumptions.
- **Electromagnetism/plasma:** charge continuity, Gauss constraints, compatible field updates, energy exchange between fields and particles/fluids, and regime-appropriate collisionality/kinetic closures.
- **Thermal/statistical physics:** thermodynamic consistency, equilibrium limits, fluctuation statistics, entropy/energy accounting, and correct ensemble constraints.
- **Fluids/MHD/radiation:** conservation, positivity, wave speeds, shock/transport benchmarks, divergence constraints, radiative energy exchange, and optically thick/thin regime validity.
- **Nuclear/stellar physics:** reaction-network conservation, rate-library provenance, EOS/opacity validity, energy-generation benchmarks, and stellar structure/evolution referents.
- **Chemistry/geochemistry:** elemental/charge balance, thermodynamic consistency, kinetic network verification, surface/transport assumptions, and condition-specific rate provenance.
- **Planetary/geophysical systems:** mass/energy budgets across reservoirs, constitutive validity, phase transitions, rheology, fluid-solid coupling, and observational constraints.
- **Biological/ecological models:** discrete-count and extinction behavior where relevant, conservation of matter/energy constraints, parameter transfer limits, stochastic validation, and explicit distinction between phenomenology and mechanism.

## 10. Gate 0 completion criteria

Gate 0 cannot be closed by completing this document. It is complete only when:

1. Existing foundational documents have been reconciled into one consistent vocabulary and dependency graph.
2. The Rust core has enforceable unit/dimension, provenance, validity, and run-manifest contracts adequate for the first target solvers.
3. At least one representative analytic or manufactured benchmark exists for each numerical method family Seed Rift intends to use.
4. Conservation, admissibility, convergence, and uncertainty tests are executable and have documented thresholds.
5. Correlated uncertainty and model-form alternatives have a defined representation and propagation strategy.
6. Coupling interfaces have tested balance and error contracts before coupled solvers are treated as authoritative.
7. A traceable benchmark catalog records expected results, tolerances, sources, and provenance.
8. Every downstream scientific gate can identify which Gate 0 contracts it consumes and what remains unsupported.

Until these criteria are met, Gate 0 remains **open** and all downstream solvers remain experimental or unimplemented.

## 11. Immediate implementation sequence after this specification

1. Reconcile the existing Rust `PhysicalParameter`, `ValidityDomain`, and `MultiValidityDomain` APIs with the manifest and validity semantics here.
2. Specify correlated uncertainty as a validated typed object: ordered variable identities, units, covariance dimensions, symmetry, finite entries, positive-semidefinite policy/tolerance, and source provenance.
3. Define a versioned model manifest and immutable run-manifest hash without introducing an untraceable global constants table.
4. Build a small executable benchmark harness around existing Rust core primitives before introducing cosmological equations.
5. Add a Newtonian two-body analytic/reference benchmark as the first solver-family test, clearly separated from relativistic cosmology.
6. Add cross-domain acceptance profiles incrementally, each with sourced test cases and declared tolerances.

## 12. References

- NASA, **NASA-STD-7009B**, *Standard for Models and Simulations* (2024): https://standards.nasa.gov/standard/nasa/nasa-std-7009
- NASA, **NASA-HDBK-7009B**, *NASA Handbook for Models and Simulations: An Implementation Guide for NASA-STD-7009B* (2026): https://standards.nasa.gov/standard/NASA/NASA-HDBK-7009
- ASME, **Verification, Validation and Uncertainty Quantification standards portfolio**: https://www.asme.org/codes-standards/publications-information/verification-validation-uncertainty
- ASME, **V&V 20-2009**, *Standard for Verification and Validation in Computational Fluid Dynamics and Heat Transfer*: https://www.asme.org/codes-standards/find-codes-standards/standard-for-verification-and-validation-in-computational-fluid-dynamics-and-heat-transfer
- NIST, **Technical Note 1297, Appendix A**, *Law of Propagation of Uncertainty*: https://www.nist.gov/pml/nist-technical-note-1297/nist-tn-1297-appendix-law-propagation-uncertainty
- NIST, **Technical Note 1297**, *Guidelines for Evaluating and Expressing the Uncertainty of NIST Measurement Results*: https://www.nist.gov/pml/nist-technical-note-1297

## 13. Scope and honesty statement

This is a research and specification increment. No new solver, correlated-uncertainty type, model registry, benchmark harness, or cosmological calculation has been implemented by writing this file. The equations and acceptance requirements must still be instantiated in domain-specific code and tests. Gate 0 remains open.
