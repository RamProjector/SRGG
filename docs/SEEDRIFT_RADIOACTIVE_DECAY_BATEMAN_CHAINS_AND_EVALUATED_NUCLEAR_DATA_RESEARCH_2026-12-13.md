# Seed Rift Research — Radioactive Decay, Decay Chains, and Evaluated Nuclear Data

**Date:** 2026-12-13  
**Status:** Research and verification specification. This document does not claim a complete decay-network solver or a validated nuclear-data importer.

## 1. Scope

Radioactive decay is the first nuclear time-evolution process that can be validated analytically without a stellar or cosmological environment model. It provides a controlled test of time integration, branching, conservation bookkeeping, uncertainty propagation, and data provenance.

This foundation must precede reaction-network integration. A decay half-life alone does not specify a complete decay scheme: daughter states, branching fractions, delayed particle emission, isomeric transitions, and emitted radiation may all matter.

## 2. Single-state decay law

For a population of identical nuclei in one state with constant decay probability per unit time,

\[
\frac{dN}{dt}=-\lambda N,
\qquad
N(t)=N_0e^{-\lambda t}.
\]

The half-life \(T_{1/2}\) is defined by \(N(T_{1/2})=N_0/2\), giving

\[
\lambda=\frac{\ln 2}{T_{1/2}},
\qquad
N(t)=N_0 2^{-t/T_{1/2}}.
\]

The mean lifetime is \(\tau=1/\lambda=T_{1/2}/\ln2\). Half-life and mean lifetime are not interchangeable. The expected remaining population can be non-integer because this is an ensemble expectation; a finite sample's actual decay events are stochastic.

For very small elapsed times, computing the decayed fraction as \(1-e^{-x}\) can lose floating-point precision through cancellation. A numerically stable implementation uses \(-\operatorname{expm1}(-x)\). The exponent argument should be formed from a dimensionless elapsed-time/half-life ratio. Zero elapsed time must return exactly zero decay; non-finite or negative input parameters must be rejected.

## 3. Statistical interpretation

The deterministic exponential law describes the expected population under independent, memoryless decay with constant hazard rate. For an individual nucleus, the decay time is random and exponentially distributed:

\[
p(t)=\lambda e^{-\lambda t},\quad t\ge0.
\]

For an initial fixed population \(N_0\), the number remaining after a fixed interval follows a binomial distribution with survival probability \(p_s=e^{-\lambda t}\), under independent identical decay assumptions. A deterministic expected-population calculation must not be mislabeled as a stochastic event simulation.

If a stochastic engine samples decay events, reproducibility requires a specified random algorithm, stream ownership, event-order semantics, and checkpoint/replay contract. The deterministic expectation and stochastic realization should be validated separately.

## 4. Two-member decay chain

For parent \(P\) decaying to daughter \(D\), with decay constants \(\lambda_P\) and \(\lambda_D\), unit branching and no initial daughter production other than the parent chain,

\[
\frac{dN_P}{dt}=-\lambda_P N_P,
\qquad
\frac{dN_D}{dt}=\lambda_P N_P-\lambda_DN_D.
\]

For \(\lambda_D\ne\lambda_P\),

\[
N_P(t)=N_{P,0}e^{-\lambda_Pt},
\]

\[
N_D(t)=N_{D,0}e^{-\lambda_Dt}
+\frac{\lambda_PN_{P,0}}{\lambda_D-\lambda_P}
\left(e^{-\lambda_Pt}-e^{-\lambda_Dt}\right).
\]

For equal decay constants, the limiting expression is

\[
N_D(t)=e^{-\lambda t}(N_{D,0}+\lambda N_{P,0}t).
\]

A branching fraction \(b\) multiplies the parent source term into this daughter channel; the remaining branches must be represented explicitly or recorded as untracked sinks. Numerical implementations must handle the equal-rate limit without division by a near-zero difference. Larger networks require a coupled linear system for fixed rates, and potentially nonlinear coupling when rates depend on evolving thermodynamic state.

## 5. Conservation and decay products

Nuclide identity changes according to the decay mode. Beta-minus decay converts a neutron to a proton while emitting an electron and an electron antineutrino; beta-plus decay converts a proton to a neutron while emitting a positron and electron neutrino; electron capture consumes an atomic electron and emits a neutrino; alpha decay emits a helium-4 nucleus. Gamma emission changes nuclear excitation state but not proton or neutron number.

Consequently, the nuclide-only strong/electromagnetic reaction contract must not be reused as a complete weak-decay validator. Weak processes require explicit leptons, lepton-number accounting, and, for electron capture, the atomic-electron environment. Atomic and nuclear mass conventions must remain distinct when computing Q-values.

A complete decay event/branch record should include parent state, daughter state, decay mode, branching probability, emitted particle species, Q-value, level energies, and uncertainty/provenance.

## 6. Evaluated data sources and caveats

- **ENSDF / NNDC:** critically evaluated nuclear structure and decay datasets include level properties, half-lives, decay modes, gamma data, and radiation information. Evaluations are updated on an ongoing basis; a data snapshot and evaluation citation must be pinned.
- **IAEA LiveChart:** exposes nuclide structure and decay properties, with much of the accessible content derived from ENSDF. Its API can expose half-life, decay mode, Q-value, daughter identity, and radiation data.
- **NuDat 3:** an NNDC interface to nuclear structure and decay data. Its guide documents multiple upstream datasets and cautions that a chart's single displayed decay mode can oversimplify nuclides with multiple branches or states.
- **AME / NUBASE:** evaluated atomic masses, mass excesses, isomeric-state properties, half-lives and decay modes are distinct data products. Their release/version and mass convention must be retained.
- **ENDF decay sublibraries:** useful for applications that need evaluated decay data in a transport/reaction-data format, but their source evaluations and release vintage must be tracked.

A data record should retain at least: source database, release/snapshot or evaluation publication, nuclide and state identifier, original value and unit, uncertainty and uncertainty convention, extraction timestamp, source record locator, and content hash. Missing uncertainty must remain unknown rather than silently becoming zero.

## 7. Verification and validation ladder

### Analytic single-decay tests
1. At \(t=0\), remaining fraction is exactly 1 and decayed fraction exactly 0.
2. At one half-life, remaining fraction is 0.5 within a stated floating-point tolerance.
3. At integer multiples of half-life, compare against \(2^{-n}\).
4. Remaining fraction is monotonic non-increasing and bounded in [0,1].
5. Decayed fraction is monotonic non-decreasing and bounded in [0,1].
6. Small-time behavior is tested to expose cancellation.
7. Large elapsed-time/short half-life behavior tends to complete decay without NaN.
8. Invalid negative, zero, NaN, and infinite half-life inputs are rejected.
9. Semigroup consistency: evolving by \(t_1\) then \(t_2\) agrees with evolving by \(t_1+t_2\) within numerical tolerance.

### Decay-chain tests
1. Compare parent and daughter populations against the analytic Bateman expressions.
2. Test equal and nearly equal decay constants.
3. Test zero branching, unit branching, and multiple branches whose probabilities sum to one.
4. Check non-negativity and atom accounting when all daughters and sinks are represented.
5. Compare numerical solutions against analytic results under time-step refinement.

### Data and uncertainty tests
1. Preserve evaluated half-life uncertainty and asymmetric/limit forms if present.
2. Distinguish stable, effectively stable, unknown, and missing half-life values.
3. Preserve ground and isomeric states as distinct identities.
4. Detect stale/duplicate/conflicting records rather than silently choosing one.
5. Validate branch sums with an explicit tolerance and preserve unobserved/unplaced intensity.
6. Propagate uncertainty in half-life and branch fractions into predicted populations and emitted energy.

## 8. Implementation sequence

1. Implement a validated positive half-life value in seconds and deterministic expected-population decay.
2. Verify the analytic tests above, including small-time stability.
3. Implement a two-member Bateman solver with an equal-rate stable limit.
4. Add explicit branch records and multi-daughter decay networks.
5. Add evaluated-data ingestion with pinned ENSDF/IAEA/AME/NUBASE provenance.
6. Add uncertainty propagation and compare evaluated decay benchmarks.
7. Only then couple decay networks to nuclear reaction networks, stellar energy generation, radioactive heating, or BBN where physically relevant.

## 9. References

1. NNDC, *Evaluated Nuclear Structure Data File (ENSDF)*: https://www.nndc.bnl.gov/ensdfarchivals/
2. IAEA Nuclear Data Section, *Evaluated Nuclear Structure Data File*: https://nucleus.iaea.org/Pages/evaluated-nuclear-structure-data-file.aspx
3. NNDC, *NuDat 3 User Guide*: https://www.nndc.bnl.gov/nudat3/guide/
4. IAEA, *LiveChart of Nuclides*: https://nds.iaea.org/relnsd/vcharthtml/VChartHTML.html
5. IAEA, *LiveChart API notebook*: https://iaea-nds.github.io/lc_api_notebook/
6. NNDC, *ENDF/B-VII.1 Decay Sublibrary*: https://www.nndc.bnl.gov/endf-b7.1/decay.html
7. IAEA Nuclear Data Section, *Global overview of nuclear data services* (2024): https://www-nds.iaea.org/indc/docs/presentations/INDC-2024-Global-overview.pdf

## Scope statement

The exponential decay law is a well-established model for isolated unstable states under constant decay conditions. Real nuclide data and decay chains require evaluated level-specific records and explicit branches. This study does not supply a universal decay table, does not implement a decay-chain solver, and does not establish a complete stellar or cosmological nuclear network.
