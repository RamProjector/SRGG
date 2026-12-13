# Seed Rift Research — Quantum Mechanics, Quantum Field Theory, Effective Theories, and the Boundary to Metaphysics

**Date:** 2026-12-13  
**Status:** Research synthesis and solver requirements; not a quantum-gravity theory and not a runtime implementation.

## 1. Purpose and dependency

This document closes a missing connection between the existing quantum-cosmology research and the downstream physics stack. It distinguishes:

1. non-relativistic quantum mechanics;
2. relativistic quantum fields and the Standard Model;
3. effective field theory and renormalization;
4. quantum statistical mechanics and open systems;
5. quantum gravity and quantum cosmology;
6. metaphysical questions that are not presently empirical physical models.

These are related but not interchangeable. A universe model cannot jump directly from a phrase such as "quantum fluctuations" to a simulated cosmos. It must declare a state, dynamics, observables, approximations, and a regime of validity.

## 2. Quantum mechanics: the minimum mathematical contract

A quantum system is represented by a state in a Hilbert space. For a pure state, use a normalized vector \(|\psi\rangle\); for mixed states, use a density operator \(\rho\).

\[
\langle\psi|\psi\rangle=1,\qquad
\rho\geq 0,\qquad \mathrm{Tr}(\rho)=1.
\]

For a closed system, unitary evolution is

\[
i\hbar\frac{d}{dt}|\psi(t)\rangle=\hat H|\psi(t)\rangle,
\qquad
|\psi(t)\rangle=\hat U(t,t_0)|\psi(t_0)\rangle.
\]

For a time-independent Hamiltonian, \(\hat U=\exp[-i\hat H(t-t_0)/\hbar]\). Mixed states evolve as \(\rho(t)=\hat U\rho(t_0)\hat U^\dagger\).

An observable is represented by a self-adjoint operator. Its expectation value is

\[
\langle A\rangle=\langle\psi|\hat A|\psi\rangle
=\mathrm{Tr}(\rho\hat A).
\]

The variance is \((\Delta A)^2=\langle A^2\rangle-\langle A\rangle^2\). For two observables, the Robertson uncertainty relation is

\[
\Delta A\,\Delta B\geq
\frac12\left|\langle[\hat A,\hat B]\rangle\right|.
\]

For canonical position and momentum, \([\hat x,\hat p]=i\hbar\), giving \(\Delta x\Delta p\geq\hbar/2\). This is not a statement about poor instruments; it is a structural constraint on quantum states.

### 2.1 Position-space Schrödinger equation

For a particle of mass \(m\) in a potential \(V(\mathbf{x},t)\),

\[
i\hbar\frac{\partial\psi}{\partial t}
=\left[-\frac{\hbar^2}{2m}\nabla^2+V(\mathbf{x},t)\right]\psi.
\]

The probability density is \(|\psi|^2\), and the probability current is

\[
\mathbf{j}=\frac{\hbar}{2mi}
(\psi^*\nabla\psi-\psi\nabla\psi^*).
\]

For real, sufficiently regular potentials, these obey the continuity equation

\[
\frac{\partial |\psi|^2}{\partial t}+\nabla\cdot\mathbf j=0.
\]

This provides an immediate numerical invariant for a future quantum laboratory: probability must be conserved up to explicitly budgeted discretization and boundary-flux error.

### 2.2 Example: one-dimensional infinite square well

For \(0<x<L\), with infinite potential outside, stationary eigenfunctions and energies are

\[
\psi_n(x)=\sqrt{\frac{2}{L}}\sin\left(\frac{n\pi x}{L}\right),
\qquad
E_n=\frac{n^2\pi^2\hbar^2}{2mL^2},
\quad n=1,2,\ldots
\]

Acceptance checks:
- normalization integral equals one;
- boundary values vanish at \(0\) and \(L\);
- numerical eigenvalues converge to the analytic spectrum with grid refinement;
- orthogonality and completeness are tested within the truncated basis;
- time evolution preserves norm and reproduces stationary-state phase evolution.

This is a controlled verification problem, not a model of cosmic creation.

### 2.3 Example: harmonic oscillator

\[
\hat H=\frac{\hat p^2}{2m}+\frac12m\omega^2\hat x^2,
\qquad
E_n=\hbar\omega\left(n+\frac12\right).
\]

The ground-state energy is nonzero. It does not mean that a universe can emerge from absolute nothingness. It is the ground-state energy of a specified Hamiltonian and physical system.

## 3. From quantum mechanics to quantum field theory

Relativistic quantum theories require fields rather than a fixed finite collection of non-relativistic particles. In quantum field theory, field degrees of freedom are quantized; particle descriptions arise as excitations in appropriate regimes.

A scalar field's classical action in flat spacetime can be written

\[
S=\int d^4x\,\mathcal L,
\qquad
\mathcal L=\frac12\partial_\mu\phi\,\partial^\mu\phi
-\frac12m^2\phi^2-\frac{\lambda}{4!}\phi^4.
\]

Here natural units \(\hbar=c=1\) are used. The action is dimensionless in these units. The Euler–Lagrange equation gives

\[
(\Box+m^2)\phi+\frac{\lambda}{3!}\phi^3=0.
\]

Quantization replaces the classical field with an operator-valued distribution and imposes commutation relations. Interacting fields generally require perturbative or non-perturbative methods; a classical field solver is not automatically a quantum field solver.

### 3.1 Standard Model structure

The Standard Model is a gauge quantum field theory based on the gauge symmetry

\[
SU(3)_C\times SU(2)_L\times U(1)_Y.
\]

Its sectors describe:
- quantum chromodynamics for strong interactions;
- electroweak gauge interactions;
- fermion fields and their interactions;
- the Higgs field and spontaneous electroweak symmetry breaking.

The Standard Model has been extraordinarily successful within its tested domain. It does not include a complete quantum description of gravity and does not by itself explain dark matter, the observed matter-antimatter asymmetry, or the full cosmological initial condition. The Standard Model should not be described as a complete ontology of all physical reality.

Reference lecture notes deriving the Standard Model from Poincaré symmetry, gauge invariance and spontaneous symmetry breaking: Illana and Jiménez Cano, arXiv:2211.14636.

## 4. Renormalization and effective field theory: why one model cannot cover every scale

An effective field theory (EFT) is a controlled description for a specified energy range. Its Lagrangian contains operators consistent with the relevant symmetries:

\[
\mathcal L_{\mathrm{EFT}}
=\mathcal L_{\mathrm{leading}}
+\sum_i\frac{c_i}{\Lambda^{d_i-4}}\mathcal O_i.
\]

Here \(\Lambda\) is the cutoff or heavy scale, \(d_i\) is the operator mass dimension, and the coefficients \(c_i\) must be defined in a stated convention and matched or constrained by data. At energies sufficiently below \(\Lambda\), higher-dimension contributions are commonly suppressed by powers of energy over the heavy scale, subject to the EFT's assumptions.

Renormalization describes how effective parameters depend on the chosen scale. A running coupling obeys a renormalization-group equation of the form

\[
\mu\frac{d g}{d\mu}=\beta(g).
\]

A Seed Rift model must therefore record:
- the EFT and operator basis/version;
- the energy or momentum regime;
- the renormalization scheme and scale;
- the coupling values and their covariance;
- matching conditions between adjacent theories;
- truncation order and estimated omitted-operator error;
- evidence supporting the regime and coefficients.

Changing scale is not just changing a visual detail. It may require matching to a different effective description. A solver must not extrapolate an EFT beyond its declared regime as if its predictions remained authoritative.

The Standard Model EFT review by Isidori, Wilsch and Wyler (arXiv:2303.16922) discusses SMEFT construction, matching, renormalization-group evolution and phenomenological constraints.

## 5. Quantum statistical mechanics and open systems

A subsystem interacting with an environment is generally not described by a pure state evolving unitarily on its own. The reduced state is obtained by tracing over environmental degrees of freedom:

\[
\rho_S=\mathrm{Tr}_E(\rho_{SE}).
\]

Under suitable assumptions, Markovian open-system evolution can be represented by a Lindblad master equation:

\[
\frac{d\rho}{dt}
=-\frac{i}{\hbar}[H,\rho]
+\sum_k\left(
L_k\rho L_k^\dagger
-\frac12\{L_k^\dagger L_k,\rho\}
\right).
\]

This equation is not universal: Markovianity, weak coupling, coarse graining and other assumptions must be justified. Non-Markovian environments, strong coupling, memory effects and initial correlations may require different treatments.

Decoherence describes suppression of interference in a reduced subsystem through entanglement with environmental degrees of freedom. It helps explain the emergence of stable classical-looking records in many contexts, but it does not by itself settle every interpretive question about measurement or derive a unique outcome in every interpretation.

For a universe treated as a closed quantum system, there is no external environment in the ordinary global sense. Any subsystem/environment split must be specified internally, and cosmological decoherence calculations depend on that split and on the chosen state and dynamics.

## 6. Quantum cosmology and the gravity boundary

General relativity is a classical dynamical theory of spacetime. Quantum field theory is normally formulated on a fixed or prescribed spacetime background. Combining both becomes essential when spacetime curvature and quantum effects are simultaneously important.

Canonical quantum gravity leads, in simplified settings, to a Hamiltonian constraint and the Wheeler–DeWitt equation schematically written

\[
\hat{\mathcal H}\,\Psi[h_{ij},\varphi]=0.
\]

Here \(h_{ij}\) denotes spatial geometry variables and \(\varphi\) matter degrees of freedom. This schematic equation suppresses difficult issues: operator ordering, regularization, constraints, inner product, choice of variables, and the interpretation of time. Minisuperspace truncations reduce the degrees of freedom, but they are approximations and cannot establish the full theory.

### 6.1 Competing initial-state proposals

- **No-boundary proposal:** uses regular geometries and a gravitational path-integral/wave-function prescription to define candidate quantum initial conditions.
- **Tunneling proposal:** uses a different boundary condition or semiclassical branch prescription for the cosmological wave function.
- **Loop quantum cosmology and bounce scenarios:** in selected models, quantum-geometric corrections can replace a classical singularity with a bounce.
- **Other early-universe scenarios:** cyclic, ekpyrotic, emergent and string-inspired proposals use different degrees of freedom and assumptions.

These are research programs, not equivalent formulations and not established observations. Their probability prescriptions, integration contours, perturbative stability, measure issues and observational consequences require careful comparison.

Lehners' 2023 review of the no-boundary wave function (arXiv:2303.08802) provides a detailed survey of canonical and path-integral formulations, minisuperspace, perturbations, classicality and Picard–Lefschetz methods. It is a review of a proposal, not evidence that the proposal is the actual history.

### 6.2 What a quantum-cosmology calculation must expose

A reproducible calculation must declare:
- gravitational and matter action;
- metric ansatz and symmetry reduction;
- lapse/time parametrization and gauge choices;
- boundary condition or path-integral contour;
- factor ordering and regularization;
- wave-function normalization and probability interpretation;
- perturbation variables and their initial state;
- semiclassical approximation and validity conditions;
- parameter priors and observational likelihoods;
- numerical convergence and independent benchmark comparisons.

A result from minisuperspace must never be silently promoted to a complete quantum theory of spacetime.

## 7. Metaphysics: questions that must not be mislabeled as physical calculations

Metaphysics can examine what it means for something to exist, whether laws are contingent or necessary, what counts as an explanation, and whether causal language applies to the origin of time. These are legitimate philosophical questions, but they do not become empirical physics merely by assigning mathematical symbols to them.

Seed Rift should maintain three distinct records:

| Layer | Question type | What counts as progress |
|---|---|---|
| Empirical physics | What measurable states and processes occur? | Equations, data, predictions, uncertainty and falsifiable tests |
| Mathematical foundations | What structures and consistency conditions define a model? | Proofs, well-posedness, invariants, equivalence and counterexamples |
| Metaphysics / philosophy of physics | What do existence, law, causality, time and explanation mean? | Explicit arguments, conceptual distinctions, logical consistency and engagement with competing positions |

Examples of distinct claims:
- "A quantum vacuum is a state of a physical theory" is a statement about the formal physical framework.
- "Why is there a physical framework at all?" is a metaphysical question unless a specific empirical model and discriminating predictions are supplied.
- "The universe emerged from absolute nothing" is not an established consequence of the Schrödinger equation, quantum field theory, vacuum fluctuations, or the no-boundary proposal.

No metaphysical premise should be smuggled into the initial conditions of a physical simulation. Conversely, an unresolved philosophical question should not be reported as if physics had disproved every possible answer.

## 8. Numerical and software requirements for a future quantum laboratory

The first quantum module should be a small verification laboratory, not a universe generator.

### Stage A — finite-dimensional state mechanics
- normalized complex state vectors and density matrices;
- Hermiticity, positivity and trace-one validation;
- unitary evolution with explicit Hamiltonian convention;
- expectation values, variances and commutators;
- analytic two-level and harmonic-oscillator benchmarks.

### Stage B — one-dimensional wave mechanics
- Schrödinger eigenvalue problems;
- infinite well and harmonic oscillator analytic references;
- finite-difference or spectral discretization with documented boundary conditions;
- norm conservation and probability-current checks;
- grid refinement and eigenvalue convergence.

### Stage C — open quantum systems
- density-matrix evolution;
- trace, Hermiticity and positivity checks;
- Lindblad test cases with known solutions;
- explicit separation of physical dissipation from numerical loss;
- non-Markovian methods only when their assumptions and validation are available.

### Stage D — field-theory foundations
- scalar free-field modes and canonical normalization;
- dimensional analysis and action variation;
- perturbation expansion with stated truncation;
- regulator and renormalization-scheme metadata;
- EFT matching and validity-domain tests.

### Stage E — cosmological perturbations
- only after a validated background solver and well-defined perturbation equations;
- benchmark transfer functions and primordial spectra against trusted independent solvers;
- quantum initial-state assumptions explicitly versioned;
- no unsupported quantum-gravity extrapolation.

### Acceptance rules

Every solver must pass:
1. analytic or manufactured solutions;
2. dimensional and symmetry checks;
3. conservation/constraint checks appropriate to the formulation;
4. convergence under discretization refinement;
5. independent reference comparisons;
6. uncertainty and parameter-sensitivity analysis;
7. declared validity limits and failure behavior.

## 9. Research conclusions and unresolved problems

The quantum hierarchy is not one universal calculation. Non-relativistic quantum mechanics is a useful low-energy approximation; relativistic quantum field theory handles particle interactions in its tested regimes; EFT organizes scale-dependent approximations; quantum gravity remains an unresolved boundary; quantum cosmology studies candidate quantum descriptions of the universe as a whole.

The research does not establish:
- a complete quantum theory of gravity;
- an empirically selected no-boundary, tunneling or bounce initial condition;
- a physical transition from absolute metaphysical nothingness;
- a unique interpretation of quantum measurement;
- a universal solver valid at all energy and curvature scales.

The next implementation dependency is to complete Gate 0 mathematical contracts and create a small, independently benchmarked quantum mechanics laboratory. Cosmological generation remains blocked until its background, perturbation, initial-state and validation requirements are separately met.

## 10. References

1. J. I. Illana and A. Jiménez Cano, *Quantum field theory and the structure of the Standard Model*, arXiv:2211.14636 (2022): https://arxiv.org/abs/2211.14636
2. G. Isidori, F. Wilsch and D. Wyler, *The Standard Model effective field theory at work*, arXiv:2303.16922 (2023): https://arxiv.org/abs/2303.16922
3. J.-L. Lehners, *Review of the No-Boundary Wave Function*, Physics Reports 1022 (2023), arXiv:2303.08802: https://arxiv.org/abs/2303.08802
4. Stanford Encyclopedia of Philosophy, *Quantum Field Theory*: https://plato.stanford.edu/entries/quantum-field-theory/
5. S. Weinberg, *The Quantum Theory of Fields*, Volumes I–III, Cambridge University Press.
6. M. Schlosshauer, *Decoherence and the Quantum-to-Classical Transition*, Springer (2007).

## Scope and evidence statement

This is a research synthesis and implementation specification. Equations are standard textbook/review-level forms with assumptions stated locally; no numerical solver, benchmark suite, or new physical theory is implemented by this document. Internal research notes must remain distinguishable from peer-reviewed external literature in the Seed Rift website library.
