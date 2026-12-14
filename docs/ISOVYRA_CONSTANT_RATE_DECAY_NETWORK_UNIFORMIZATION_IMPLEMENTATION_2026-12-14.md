# Constant-Rate Radioactive-Decay Network Propagation

**Date:** 2026-12-14  
**Implementation:** `engine/crates/seedrift-core/src/decay_integrator.rs`  
**Public API:** `DecayNetwork::integrate`

## Scope

The existing decay-network module assembles a constant-rate linear generator using the column-vector convention

\[
\frac{d\mathbf N}{dt}=A\mathbf N,
\]

where rows represent daughter states and columns represent parent states. This implementation adds a population propagator for that generator. It advances ensemble-expected populations; it is not a stochastic single-nucleus decay sampler.

The method applies only while the network's decay constants and branch probabilities remain constant. It does not yet integrate environment-dependent rates, temperature-dependent reaction networks, coupled transport, or changing nuclear-state inventories.

## Numerical method: uniformization

Let \(q\) be the largest total decay constant and define

\[
P=I+\frac{A}{q}.
\]

For the assembled decay generator, \(P\) is required to be elementwise non-negative. The exact constant-rate solution is

\[
\mathbf N(t+\Delta t)
=e^{-q\Delta t}
\sum_{k=0}^{\infty}
\frac{(q\Delta t)^k}{k!}P^k\mathbf N(t).
\]

The interval is subdivided so each substep satisfies \(q\Delta t\leq 1\). The Poisson-weighted vector terms are generated recursively, avoiding explicit matrix powers or a dense matrix exponential.

The transition matrix may have column sums greater than one when a tracked branch creates multiple tracked nuclear products. Therefore the implementation does **not** assume that tracked nuclear population is a probability distribution or that its sum is conserved. Incomplete evaluated schemes retain unaccounted probability as an untracked sink through the existing generator construction.

## Truncation and error control

The induced matrix 1-norm bounds the growth of each non-negative term. Once the ratio bounding all subsequent term norms is below one, the remaining Poisson-series tail is bounded by a geometric series. The local truncation budget is divided across substeps and scaled by a conservative bound on amplification over the remaining interval.

The result reports:
- expected populations after the requested elapsed time;
- the requested elapsed time;
- a conservative 1-norm absolute error bound for Poisson-series truncation;
- number of substeps;
- maximum number of included Poisson terms in any substep.

The reported bound covers series truncation and its propagation between substeps. It is not a complete floating-point forward-error analysis and does not include uncertainty in half-lives, branch probabilities, nuclear masses, evaluated data, or model assumptions. Resource limits reject requests requiring too many substeps or series terms instead of silently returning a partial result.

## Validation

A deterministic one-parent/one-daughter beta-minus fixture compares the propagated populations with the analytic exponential solution. The test exercises both parent depletion and daughter production over a finite interval.

**CI status:** validation is pending for the implementation commit. Do not treat the propagator as validated until formatting, workspace tests, Clippy, and the Rust Core workflow complete successfully.

## Limitations and next dependencies

- Constant decay rates only; no time-dependent or environment-coupled rates.
- Expected populations only; no stochastic event sampling.
- No general reaction-network kinetics, particle transport, energy deposition, or neutrino transport.
- The existing branch quantum-number validator covers only its explicitly modeled bookkeeping; it does not establish complete weak-interaction or atomic-environment physics.
- The propagator does not independently establish completeness or correctness of evaluated decay schemes.
- Uncertainty propagation through decay constants, branch fractions, and correlated nuclear data is not implemented here.
- No automatic coupling to the solver-attempt transaction, transfer ledger, or conservation-diagnostic ledger is claimed.

This is a first constant-rate population propagator, not a complete radioactive-decay simulation system.
