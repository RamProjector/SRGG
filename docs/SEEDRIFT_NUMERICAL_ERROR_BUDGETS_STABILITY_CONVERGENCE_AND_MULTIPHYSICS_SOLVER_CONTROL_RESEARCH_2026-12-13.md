# Seedrift Research: Numerical Error Budgets, Stability, Convergence, and Multiphysics Solver Control

**Date:** 2026-12-13  
**Target:** Existing draft PR #97, \`feature/biome-ground-cover-instancing\`  
**Gate:** Gate 0 — scientific modeling and numerical foundations  
**Status:** Source-backed research synthesis and specification proposal. No new solver is implemented or validated by this document.

## Executive result

The previous Gate 0 increment defined how physical quantities cross subsystem boundaries. This document defines how Seedrift should decide whether the numerical approximation of those exchanges and state changes is trustworthy.

The central result is that **numerical correctness is not one scalar tolerance**. A credible simulation must separately control and report:

1. **Model-form error:** omitted or simplified physics, wrong constitutive closure, or invalid regime assumptions.
2. **Input/parameter uncertainty:** uncertain initial conditions, material properties, reaction rates, boundary forcing, and calibration data.
3. **Spatial discretization error:** finite mesh, particle spacing, basis, or reduced representation.
4. **Temporal discretization error:** finite timestep and time-integration order.
5. **Nonlinear/linear solve error:** incomplete convergence of implicit stages, constraints, or coupled algebraic systems.
6. **Coupling/splitting error:** lag, interpolation, subcycling, and sequential update error between solvers.
7. **Stochastic sampling error:** finite ensembles or finite event samples.
8. **Floating-point and reproducibility error:** roundoff, reduction order, compiler/platform differences, and chaotic amplification.
9. **Conservation/admissibility residuals:** mass/energy/charge drift, negative inventories, invalid pressure/density, or violated constraints.

These errors have different meanings and cannot be merged into one confidence score. A tiny timestep does not fix a wrong equation of state. A conservative scheme can still be inaccurate. A stable scheme can converge to the wrong physical model. A visually smooth result is not evidence of numerical convergence.

## 1. Cross-review of existing Seedrift architecture

The current repository already contains relevant requirements:

- \`SEEDRIFT_INTEGRATED_REAL_WORLD_SIMULATION_ARCHITECTURE_FIDELITY_AND_ENGINEERING_BUDGETS_RESEARCH_2026-12-02.md\` requires every subsystem to declare time scale, integration method, tolerances, stability limits, conservation, uncertainty, and deterministic event ordering. It also says fidelity should be reduced before authoritative rules or simulation time are silently dropped.
- \`SEEDRIFT_PLANETARY_GEOPHYSICAL_DATA_ASSIMILATION_COUPLED_DIGITAL_TWINS_UNCERTAINTY_AND_REPRODUCIBLE_MULTIPHYSICS_RESEARCH_2026-12-02.md\` distinguishes observation, parameter, model, representativeness, and structural discrepancy; it requires uncertainty/provenance across coupled domain boundaries and warns that sequential coupling can create lag and feedback error.
- \`SEEDRIFT_STATISTICAL_MECHANICS_NON_EQUILIBRIUM_THERMODYNAMICS_AND_MULTISCALE_PHYSICS_RESEARCH_2026-12-13.md\` establishes that microscopic, kinetic, and continuum representations have distinct validity assumptions and that conservation alone does not ensure accuracy, stability, positivity, or validation.
- \`SEEDRIFT_HAMILTONIAN_MECHANICS_NOETHER_SYMMETRIES_FIELD_MOMENTUM_AND_CONSERVATION_CONTRACTS_RESEARCH_2026-12-13.md\` defines the cross-domain exchange record and separates physical fluxes from numerical residuals.

### Integration gaps found

1. The architecture names tolerances but does not yet define a common error taxonomy or how tolerances relate to physical observables.
2. Spatial, temporal, coupling, nonlinear-solver, and stochastic errors are not yet separated in a common budget.
3. The scheduler has bounded work budgets, but it must not treat a work-budget limit as permission to skip an authoritative physical interval.
4. The design requires deterministic reconstruction but has not yet specified the reproducibility scope or how adaptive stepping and parallel reductions affect replay.
5. Adaptive fidelity needs an error envelope and invariant-preservation rule when state changes representation.
6. No global acceptance rule yet states when a solver must reject a step, reduce timestep, refine a mesh, switch method, reduce fidelity, or mark a result scientifically unresolved.

## 2. Error taxonomy and what each error means

Let the exact solution of the chosen mathematical model be \(u\), and a computed result be \(u_{h,\Delta t,\tau}\), where \(h\) denotes spatial resolution, \(\Delta t\) timestep, and \(\tau\) solver tolerances. The error relative to the mathematical model can be conceptually decomposed as

\[
e_{num}=e_{space}+e_{time}+e_{iteration}+e_{coupling}+e_{roundoff},
\]

but this is not generally an exact additive identity: error components interact, may be correlated, and can amplify through nonlinear dynamics.

The difference between nature and the chosen model additionally includes model discrepancy and uncertain inputs. A useful conceptual separation is

\[
e_{total}\sim e_{model}+e_{input}+e_{num}+e_{sampling},
\]

where the symbol \(\sim\) emphasizes a bookkeeping decomposition, not an assumption of independent Gaussian errors or simple scalar addition.

| Error class | Typical cause | Appropriate investigation |
|---|---|---|
| Model-form | Missing physics, invalid closure, wrong regime | Alternative models, validation, sensitivity to assumptions |
| Input/parameter | Uncertain initial/boundary data or material property | Calibration, uncertainty propagation, experiments |
| Spatial | Mesh/particle/basis too coarse | Grid/particle refinement, convergence study |
| Temporal | Step too large or method order insufficient | Timestep refinement, embedded error estimator |
| Algebraic | Nonlinear/linear solver stopped too early | Residual and iteration convergence |
| Coupling | Lagged boundary data, splitting, interpolation | Coupling refinement, iteration, conservation checks |
| Stochastic | Too few trajectories or rare events | Ensemble size, confidence intervals, variance reduction |
| Roundoff | Finite precision, ill-conditioning, summation order | Precision study, stable algorithms, reproducibility tests |
| Admissibility | Negative density/species, invalid thermodynamic state | Invariant-domain/positivity checks, reject or repair by justified method |
| Conservation | Numerical imbalance across closed ledger | Flux accounting, residual tracking, refinement |

A solver's local error estimator measures only the error quantity for which it was designed. It does not automatically estimate model error, spatial error, coupling error, or the uncertainty of the physical inputs.

## 3. Consistency, stability, and convergence

These are distinct numerical-analysis concepts.

- **Consistency:** the discrete method approximates the governing differential/integral equations as resolution is refined.
- **Stability:** perturbations and numerical errors remain controlled under the method's assumptions and timestep/mesh restrictions.
- **Convergence:** the discrete solution approaches the solution of the mathematical problem as discretization is refined.

For a well-posed linear initial-value problem, the Lax equivalence theorem connects consistency and stability to convergence under its hypotheses. Do not generalize this result to arbitrary nonlinear multiphysics solvers without checking the assumptions.

A method can be:
- consistent but unstable at a chosen timestep;
- stable but too diffusive or inaccurate at coarse resolution;
- conservative but non-positive;
- high-order in smooth regions but degraded near shocks or discontinuities;
- convergent to the wrong solution if the physical model or boundary conditions are wrong.

Seedrift must record which mathematical result or empirical benchmark supports each method's claimed properties.

## 4. Temporal error control for ODEs and DAEs

For an initial-value problem

\[
\dot y=f(t,y), \qquad y(t_0)=y_0,
\]

a time integrator approximates the state at discrete times \(t_n\). Embedded Runge–Kutta methods can compute two approximations of different order from shared stages; their difference estimates local error. Multistep methods estimate error using their history and method-specific formulas.

### 4.1 Local versus global error

- **Local truncation error (LTE):** error introduced by one step assuming the starting state is exact.
- **Global error:** accumulated difference between the computed and exact solution at a given time.
- **Algebraic error:** error from solving implicit nonlinear/linear systems only approximately.

A local error test passing does not mean global error is equal to the local tolerance. Error accumulates and can be amplified by the dynamics. Global validation still requires independent refinement and benchmark comparisons.

### 4.2 Component-scaled tolerances

For state component \(y_i\), a common scale is

\[
w_i^{-1}=ATOL_i+RTOL\,|y_i|.
\]

The weighted error norm can be expressed as

\[
E=\left(\frac{1}{N}\sum_{i=1}^{N}
\left(\frac{e_i}{ATOL_i+RTOL\,|y_i|}\right)^2\right)^{1/2}.
\]

A solver may accept a step when its estimated normalized error meets the method's acceptance rule, often \(E\leq 1\). The exact norm and controller are method-specific.

**Seedrift requirement:** absolute tolerances must be dimensional and variable-specific. A universal absolute tolerance is meaningless when one state component is meters, another kilograms, another kelvin, and another number of molecules. Relative tolerance alone is inadequate near zero. Tolerances must be tied to required observables and downstream sensitivity, not selected only for convenience.

For example, an absolute temperature tolerance, trace-species concentration tolerance, orbital-position tolerance, and conserved-energy residual tolerance must not share one raw numeric value.

### 4.3 Adaptive step control

A generic proportional controller for a method with error order \(p\) has the form

\[
\Delta t_{new}
=\Delta t_{old}\,\mathrm{clamp}
\left(f_{min},f_{max},
\eta E^{-1/(p+1)}\right),
\]

where \(\eta\) is a safety factor and the clamp limits growth/shrinkage. Real solvers may use PI/PID controllers, method-specific exponents, history, rejection limits, and stability restrictions.

A proposed step is accepted only if all relevant conditions pass:
- temporal error estimate;
- nonlinear/linear solve convergence;
- physical admissibility;
- event/collision resolution;
- method stability restrictions;
- coupling constraints;
- conservation residual acceptance, where a discrete conservation property is expected.

If a step fails, reject it without committing partial authoritative state, reduce the step or change method, and retry from the prior accepted state. A failed attempt must not duplicate exchange events or random draws.

### 4.4 Stiffness

A system is stiff when stability requirements force an explicit method to take steps much smaller than the accuracy requirements alone would demand. Chemical reaction networks, radiative relaxation, diffusion, reaction-diffusion systems, and some strongly coupled thermal processes can be stiff.

Candidate methods:
- explicit Runge–Kutta for suitable nonstiff dynamics;
- implicit BDF or implicit Runge–Kutta for stiff systems;
- IMEX methods when stiff and nonstiff terms can be split consistently;
- exponential or stabilized methods for particular operator structures;
- DAEs and constraint-aware methods where algebraic constraints are intrinsic.

“Unconditionally stable” for a particular linear stability analysis does not mean arbitrarily large steps are accurate, positivity-preserving, nonlinear-convergent, or physically meaningful.

## 5. CFL and PDE stability constraints

For hyperbolic transport, a representative Courant number is

\[
C=\frac{a\,\Delta t}{\Delta x},
\]

where \(a\) is an appropriate signal/wave speed. Explicit finite-volume methods generally require a method- and system-specific CFL bound. In multiple dimensions and on unstructured meshes, the bound depends on cell geometry, face fluxes, wave speeds, and numerical flux.

For diffusion, explicit methods often face a stronger parabolic restriction with timestep scaling approximately as \(\Delta x^2/\kappa\), where \(\kappa\) is diffusivity, with constants depending on the discretization and dimension.

Important limitations:
- CFL compliance is not a proof of accuracy.
- A CFL number appropriate for one flux or equation system cannot be reused blindly for another.
- Source terms, stiff reactions, gravity, magnetic waves, mesh motion, and coupled boundaries can impose additional restrictions.
- Implicit methods can relax some linear stability restrictions but still require temporal accuracy, nonlinear convergence, positivity, and coupling stability.

Seedrift should calculate stability limits from the active method and current physical state, not use one global fixed timestep for every domain.

## 6. Spatial convergence and mesh/particle refinement

A spatial discretization replaces a continuous field with finite degrees of freedom: cells, vertices, particles, basis coefficients, or reduced variables. Its error depends on mesh size, shape quality, reconstruction order, regularity of the solution, and boundary treatment.

### 6.1 Refinement study

For a selected quantity of interest \(Q\), run the same physical problem on systematically refined meshes, with all other sources of error controlled sufficiently. A common three-grid refinement study estimates observed order and Richardson extrapolation when the results are in the asymptotic convergence regime.

If \(Q_h\) is the computed quantity at characteristic spacing \(h\), then for a method behaving as

\[
Q_h=Q_0+C h^p+\mathcal O(h^{p+1}),
\]

\(p\) is the observed order in the refinement regime. Richardson extrapolation estimates \(Q_0\) from multiple resolutions. Grid Convergence Index (GCI) is one standardized way to report a conservative discretization uncertainty estimate.

Do not use a three-grid formula blindly:
- grids must be systematically related;
- the solution must be in an asymptotic regime;
- the monitored quantity must be well-defined and comparable;
- oscillatory/non-monotone convergence needs special treatment;
- shock motion, bifurcations, chaotic trajectories, and topology changes can invalidate simple scalar extrapolation.

### 6.2 Separate spatial and temporal refinement

If both mesh spacing and timestep are changed together, the observed difference cannot be attributed cleanly to either. Use a refinement matrix:
- temporal refinement at fixed sufficiently fine spatial resolution;
- spatial refinement at fixed sufficiently small timestep;
- combined refinement for interaction effects.

For multiphysics, also refine coupling interval and nonlinear tolerances separately where practical.

### 6.3 Quantity-of-interest error

Pointwise field error is not always the metric that matters. Seedrift should define quantities of interest (QoIs) such as:
- orbital period, eccentricity, collision outcome;
- planetary heat flux, core cooling rate, volatile escape;
- atmospheric circulation, integrated precipitation, ocean heat transport;
- species yield, reaction flux, redox power;
- ecosystem persistence, population growth, extinction probability.

Goal-oriented error estimation can prioritize computation based on the uncertainty in a selected QoI. However, a low estimated error in one QoI does not establish accuracy for all other outputs.

## 7. Stability, entropy, positivity, and invariant domains

Physical admissibility is a separate requirement from error size.

Examples:
- mass density must not become negative;
- pressure and temperature must remain in the model's valid thermodynamic domain;
- species inventories must be nonnegative and respect elemental/charge constraints;
- mass fractions must satisfy their sum constraint;
- probability distributions must remain normalized and nonnegative;
- magnetic divergence constraints must remain within declared tolerance;
- energy states must remain compatible with the equation of state.

For hyperbolic conservation laws, entropy-stable and invariant-domain/positivity-preserving schemes are important. Numerical entropy is a mathematical admissibility condition and should not be confused with thermodynamic entropy production without a carefully defined connection.

Do not repair a negative density by arbitrary clipping and then call the scheme conservative. A correction must be mathematically justified, preserve required invariants, be included in the ledger, and have a measured effect on accuracy. Prefer a method whose admissible-state property is built into its flux, limiter, reconstruction, and timestep restrictions.

## 8. Conservation residuals and numerical error budgets

The cross-domain exchange contract defines a physical balance. A numerical implementation must additionally measure its discrete residual.

For a quantity \(Q\),

\[
R_Q =
Q_{final}-Q_{initial}
-Q_{in}+Q_{out}
-Q_{sources}+Q_{sinks}.
\]

The exact sign convention must be fixed in code and tests. For a closed system with no physical sources/sinks, expected residual is bounded by the declared method-specific numerical tolerance.

Track at least:
- absolute residual;
- relative residual using a safe scale near zero;
- residual per unit time;
- residual per interface and per subsystem;
- cumulative residual and local cancellation;
- residual normalized by expected physical transfer magnitude;
- whether the residual arises from solver, coupling, boundary, representation transition, or precision.

A small global residual can hide large local errors that cancel. A global total alone is insufficient: track local balances and interface transfers as well.

### 8.1 Error budget allocation

Each subsystem must define an error budget by output and operating regime. A conceptual budget is

\[
B_{QoI} \geq
B_{space}+B_{time}+B_{coupling}+B_{solve}+B_{roundoff},
\]

where the allocation is based on sensitivity and correlation. If components are independent and statistical assumptions are justified, root-sum-square aggregation may be suitable; otherwise use conservative bounds or explicit ensembles. Never assume independence merely to obtain a smaller total.

Model-form and input uncertainty are reported separately from this numerical budget. The total scientific uncertainty must account for all material sources relevant to the decision or observable.

## 9. Multiphysics coupling error and stability

The physical subsystems operate on different characteristic timescales. Coupling strategy is a numerical method in its own right.

### 9.1 Partitioned/sequential coupling

Each solver advances using data from another solver, often held fixed or interpolated over a coupling interval. This is efficient when feedback is weak or timescales are separated. It introduces lag and splitting error.

### 9.2 Iterative coupling

Solvers exchange updates repeatedly until interface variables/fluxes converge. This can improve consistency but adds nonlinear iteration cost and can fail to converge for strong feedback or poor relaxation.

### 9.3 Monolithic coupling

A coupled algebraic system is solved together. This can handle strong coupling but increases implementation, Jacobian, memory, and solver complexity. It is not automatically more accurate or cheaper.

### 9.4 Operator splitting

For \(u_t=(A+B)u\), a sequential split such as \(e^{\Delta t A}e^{\Delta t B}\) generally introduces splitting error. Lie splitting is first order; symmetric Strang splitting can be second order under sufficient regularity and smoothness, but discontinuities, nonlinear operators, noncommutation, positivity, and conservation must be checked.

### 9.5 Interface acceptance

A coupled step should report:
- exchange-window start/end;
- source-state timestamps and interpolation method;
- flux mismatch/residual;
- iteration count and convergence metric;
- splitting/subcycling policy;
- lag estimate or coupling refinement evidence;
- physical conservation residual;
- uncertainty propagated from upstream domains.

A domain must not consume a stale field as though it were current. Every forcing input has an epoch and validity window.

## 10. Multirate stepping and simulation-time integrity

Different processes may need different timesteps:
- orbital dynamics: long intervals except close encounters;
- fluid waves: shorter stability-limited intervals;
- thermal diffusion: often stiff or implicit;
- chemistry: stiff reaction timescales;
- mantle evolution: geological timescales;
- biological populations: generation/ecological intervals;
- radiation transport: method- and regime-dependent propagation/interaction scales.

Use multirate integration only with explicit synchronization and error control. A fast subsystem may subcycle while a slow subsystem holds or interpolates forcing, but the coupling approximation must be justified.

**Critical Seedrift rule:** a scheduler work budget may defer computation, but it may not silently discard physical elapsed time or pretend that a deferred solver advanced accurately. If the system cannot catch up:
1. preserve simulation debt;
2. reduce non-authoritative rendering/visual work first;
3. use a validated reduced-order or coarser representation with a declared error envelope;
4. slow or pause authoritative simulation if no valid approximation exists;
5. record the degraded mode and its uncertainty.

This aligns with the existing architecture principle that adaptive quality must not silently change authoritative rules or drop simulation time.

## 11. Chaotic systems, floating point, and reproducibility

In chaotic systems, nearby initial states can diverge exponentially over time. Two correct numerical runs can therefore produce different long-term trajectories after tiny floating-point or timestep differences, even when short-time statistics and conserved quantities remain comparable.

Seedrift must distinguish:
- **bitwise reproducibility:** identical bits under a tightly specified execution environment;
- **numerical reproducibility:** differences remain within stated numerical tolerances;
- **statistical reproducibility:** ensemble statistics/distributions agree within uncertainty;
- **scientific reproducibility:** the result can be regenerated and audited from model/data/code/provenance.

Potential sources of divergence:
- non-associative floating-point addition;
- parallel reduction order;
- fused multiply-add and compiler transformations;
- platform math libraries and extended precision;
- adaptive-step acceptance/rejection differences;
- event ordering at simultaneous collisions or threshold crossings;
- random stream consumption order;
- nondeterministic task scheduling.

Use stable summation where needed, explicit tie-breaking and event ordering, versioned RNG streams, controlled reduction trees for strict replay, and recorded execution metadata. Do not promise bitwise cross-platform determinism without testing the complete target toolchain and hardware matrix.

For chaotic orbital, turbulent, or ecological systems, compare appropriate observables and ensemble distributions in addition to exact trajectories. Exact long-term trajectory matching may be the wrong scientific criterion.

## 12. Solver selection and failure policy

| Mathematical/physical structure | Candidate family | Required checks |
|---|---|---|
| Smooth nonstiff ODE | Embedded explicit Runge–Kutta | LTE, stability, event resolution |
| Stiff ODE/chemical kinetics | BDF or implicit Runge–Kutta | Nonlinear convergence, positivity, conservation |
| Mixed stiff/nonstiff | IMEX/additive RK | Split validity, coupling stability, order |
| Long-term conservative Hamiltonian | Symplectic methods | Phase-space structure, timestep refinement, bounded energy error |
| Close encounters/discontinuous events | Adaptive/regularized/event-aware methods | Event localization, collision resolution, invariant residuals |
| Hyperbolic conservation laws | Conservative finite volume/DG | CFL, entropy, positivity, shock convergence |
| Diffusion/thermal conduction | Implicit or stabilized parabolic methods | Linear/nonlinear convergence, energy balance |
| Electromagnetic fields | Compatible Maxwell discretization | Charge continuity, divergence constraints, energy flux |
| MHD | Conservative MHD with divergence control | Positivity, magnetic constraint, wave speeds, energy balance |
| Coupled domains | Partitioned, iterative, or monolithic | Coupling error, flux conservation, stability |
| Low-copy stochastic process | Exact SSA or validated tau-leaping | Distributional tests, propensity validity, sampling error |

No solver is selected by domain name alone. The governing equations, stiffness, regularity, geometry, constitutive model, boundary conditions, conservation laws, QoIs, and resource envelope determine the choice.

### Failure policy

A solver must return a structured outcome rather than a plausible-looking state:
- accepted;
- accepted with declared degraded fidelity/error envelope;
- rejected timestep;
- nonlinear/linear convergence failure;
- physical admissibility violation;
- conservation failure;
- invalid model regime;
- missing/expired input;
- resource budget exhausted before a valid update;
- unresolved uncertainty or out-of-domain extrapolation.

A failed attempt must not mutate authoritative state or commit external transfers. Retry must use the same physical interval and exactly-once event semantics.

## 13. Verification and validation programme

### A. ODE temporal verification
- Exponential decay and growth with known solution.
- Harmonic oscillator period/phase and long-run energy behavior.
- Stiff Robertson kinetics or another canonical stiff reaction system.
- Manufactured solution with known derivatives and forcing.
- Step rejection/retry does not duplicate state changes or random events.

### B. PDE spatial/temporal verification
- Linear advection with known smooth solution.
- Shock tube for compressible Euler equations.
- Diffusion equation with analytic decay.
- Manufactured solutions for elliptic/parabolic/hyperbolic operators.
- Separate mesh and timestep refinement; report observed order.
- Positivity and entropy tests under shock and strong-gradient conditions.

### C. Multiphysics coupling
- Two-reservoir exchange with exact equal-and-opposite flux.
- Heat transfer between solids/fluid with closed total energy.
- Reaction–diffusion with elemental conservation and positivity.
- Radiation–matter exchange with energy/momentum balance.
- Fluid–structure interface with action/reaction and work consistency.
- Gravity–orbit–tide case with non-duplicated energy ownership.

### D. Uncertainty and QoI
- Synthetic recovery with known parameter truth.
- Sensitivity to uncertain initial and boundary conditions.
- Ensemble convergence and confidence-interval coverage.
- Structural-model alternatives for important outputs.
- Goal-oriented error estimate compared against refined reference solution.

### E. Reproducibility
- Same seed/model/configuration repeated under strict replay environment.
- Parallel versus serial reductions with declared tolerances.
- Save/restore and retry produce no duplicated events.
- Cross-platform numerical/statistical comparisons.
- Provenance records identify code, solver, parameters, data, compiler, hardware, RNG, and execution settings.

## 14. Proposed Seedrift solver contract

Each numerical subsystem should publish a versioned descriptor with:

1. Mathematical model and state variables.
2. Units, coordinate frame, time scale, and reference epoch.
3. Spatial representation and mesh/particle/basis resolution.
4. Time integrator, order, stability restrictions, and adaptive policy.
5. Absolute/relative tolerances by state variable and QoI.
6. Nonlinear/linear solver method and convergence criteria.
7. Conservation and admissibility invariants with residual tolerances.
8. Coupling method, exchange cadence, interpolation, and flux residual.
9. Stochastic semantics and RNG stream ownership if applicable.
10. Validity range, assumptions, constitutive closure, and model provenance.
11. Error estimates, refinement evidence, uncertainty, and failure codes.
12. CPU/memory/storage/update budget and overflow/degraded-mode behavior.

The coordinator should compare contracts before connecting solvers. Incompatible units, frames, epochs, or validity ranges are hard errors, not warnings that can be ignored.

## 15. Suggested Rust implementation sequence (not implemented)

The current Rust core is foundational infrastructure. Do not add a general-purpose solver framework before these contracts are designed.

1. Add typed solver outcome/error categories and immutable attempt metadata.
2. Add dimensional absolute/relative tolerance descriptors.
3. Add a step transaction: propose → evaluate → validate → accept/commit or reject/rollback.
4. Add numerical residual tracking to the existing conservation/exchange vocabulary.
5. Add deterministic retry semantics and exactly-once event IDs.
6. Prototype one analytic ODE with embedded error control and convergence tests.
7. Prototype a two-body orbit with timestep refinement and long-term invariant monitoring.
8. Prototype a small conservative finite-volume transport problem with positivity tests.
9. Prototype two coupled reservoirs with subcycling and measurable splitting error.
10. Add VVUQ metadata and reproducible benchmark manifests before broad domain solvers.

The first implementation should not introduce dependencies or solver abstractions beyond what a selected benchmark justifies. A standard-library toy integrator is useful for contract testing, but must not be mistaken for a validated production solver.

## 16. Gate 0 completion implications

This research closes the **conceptual numerical error taxonomy and solver-control specification** at research level. It does not close Gate 0.

Still open:
- deterministic/stochastic event semantics and platform reproducibility scope;
- constitutive model registry, property provenance, validity ranges, and calibration;
- cross-review of all domain closures and reference data;
- integrated benchmark matrix and acceptance thresholds;
- prototype and scientific validation of selected solver contracts.

The research gate can be considered integrated only when numerical error, conservation residuals, uncertainty, solver validity, deterministic execution, and performance budgets share one coherent contract. Implementation and validation remain separate later states.

## References

1. SUNDIALS ARKODE documentation, “Mathematical Considerations,” current online documentation. Covers ODE/DAE forms, stiffness, explicit/implicit/IMEX and multirate methods, local error estimation, weighted error norms, and adaptive timestep control. https://sundials.readthedocs.io/en/latest/arkode/Mathematics_link.html
2. SUNDIALS CVODE/CVODES documentation, “Mathematical Considerations.” Covers Adams methods for nonstiff systems, BDF for stiff systems, nonlinear solves, and component-scaled error weights. https://sundials.readthedocs.io/en/latest/cvodes/Mathematics_link.html
3. Yeo, D. (2020), *A Summary of Industrial Verification, Validation and Uncertainty Quantification Procedures in Computational Fluid Dynamics*, NISTIR 8298. Covers sources of inaccuracy, V&V, numerical error uncertainty, input uncertainty, and experimental uncertainty. https://doi.org/10.6028/NIST.IR.8298
4. NASA Glenn Research Center, “Examining Spatial (Grid) Convergence.” Describes systematic mesh refinement, temporal refinement, and Richardson extrapolation for CFD numerical uncertainty. https://www.grc.nasa.gov/www/wind/valid/tutorial/spatconv.html
5. Barth, T., Herbin, R., and Ohlberger, M. (2017), “Finite Volume Methods: Foundation and Analysis.” Covers local balance-law conservation, stability, entropy, maximum principles, positivity, and convergence. https://doi.org/10.1002/9781119176817.ecm2010
6. Bouchut, F. (2004), *Nonlinear Stability of Finite Volume Methods for Hyperbolic Conservation Laws*. Covers invariant domains, discrete entropy inequalities, and CFL restrictions. https://link.springer.com/book/10.1007/b93802
7. Zerkak, O., Kozlowski, T., and Gajev, I. (2015), “Review of multi-physics temporal coupling methods for analysis of nuclear reactors,” *Annals of Nuclear Energy*. Reviews temporal coupling, operator splitting, and truncation error in coupled physics. https://doi.org/10.1016/j.anucene.2015.01.019
8. Endtmayer, B., Langer, U., Richter, T., Schafelner, A., and Wick, T. (2024), “A posteriori single- and multi-goal error control and adaptivity for partial differential equations.” Reviews goal-oriented error control for coupled field problems. https://doi.org/10.1016/bs.aams.2024.08.003
9. “A study of symplectic integrators for planetary system problems: error analysis and comparisons” (2017), *Monthly Notices of the Royal Astronomical Society*. Discusses the geometric error behavior and limitations of symplectic integration for planetary systems. https://academic.oup.com/mnras/article/468/3/2614/3061366
10. Söderlind, G. (2006), “Time-step selection algorithms: Adaptivity, control, and signal processing,” *Applied Numerical Mathematics*. https://doi.org/10.1016/j.apnum.2005.04.026
11. Constantinescu, E. M. and Sandu, A. (2009), “Extrapolated Implicit-Explicit Time Stepping,” *SIAM Journal on Scientific Computing*. https://doi.org/10.1137/080732833
12. Gallice, G., Chan, A., Loubère, R., and Maire, R. (2022), “Entropy stable and positivity preserving Godunov-type schemes for multidimensional hyperbolic systems on unstructured grid,” *Journal of Computational Physics*. https://doi.org/10.1016/j.jcp.2022.111493

---
**Research conclusion:** Seedrift needs error-controlled, method-specific simulation, not a universal timestep or global tolerance. Numerical acceptance must combine accuracy estimates, stability restrictions, admissibility, conservation, coupling error, and declared uncertainty. A solver that cannot satisfy its contract must reject, degrade transparently within a validated envelope, or pause authoritative advancement rather than fabricate a trustworthy-looking state.
