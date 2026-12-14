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

A deterministic one-parent/one-daughter beta-minus fixture compares the propagated populations with the analytic exponential solution. The daughter-population discrepancy is checked against the solver's reported truncation bound plus a small floating-point allowance.

**Rust Core workflow 49282373177 — 2026-12-14:**
- Formatting passed.
- Workspace tests passed: 227 passed, 0 failed; one pre-existing ignored test remained ignored.
- Clippy with warnings denied passed.
- Scientific CLI smoke checks and release CLI build passed.
- Linux CLI artifact staging and upload passed (artifact ID 16750045140).
- Official NUBASE2026 whole-file audit passed using the AMDC mirror after the Argonne endpoint returned HTTP 403. Source SHA-256: `59844e2a4b4f4e54e467912fb76ad6d589b4866b5e4aad537b12ecdea8305c4b`; 6,151 records parsed.
- AME2026 reaction-table audits, covariance archive inspection, and the rounded 1,491 × 1,491 covariance spectrum audit passed. The spectrum result remains `PASS_WITH_NUMERICAL_TOLERANCE`, not exact positive-semidefinite certification of the unrounded fitted covariance.
- The overall Rust Core workflow failed at the independent Lennard–Jones/NIST pressure acceptance gate. The long reference comparison still failed its unchanged high-density pressure threshold; this is not a decay-propagator failure and the threshold was not changed.

This confirms the propagator passed the Rust workspace's fast validation chain. It does not validate the entire scientific model or close Gate 0.

## Limitations and next dependencies

- Constant decay rates only; no time-dependent or environment-coupled rates.
- Expected populations only; no stochastic event sampling.
- No general reaction-network kinetics, particle transport, energy deposition, or neutrino transport.
- The existing branch quantum-number validator covers only its explicitly modeled bookkeeping; it does not establish complete weak-interaction or atomic-environment physics.
- The propagator does not independently establish completeness or correctness of evaluated decay schemes.
- Uncertainty propagation through decay constants, branch fractions, and correlated nuclear data is not implemented here.
- No automatic coupling to the solver-attempt transaction, transfer ledger, or conservation-diagnostic ledger is claimed.

This is a first constant-rate population propagator, not a complete radioactive-decay simulation system.


## Evaluated half-life to decay-constant bridge — 2026-12-14

`NubaseHalfLife::decay_constant` now converts an explicitly stable or finite SI-normalized NUBASE half-life into a nominal decay constant using

\[
\lambda=\frac{\ln 2}{t_{1/2}}.
\]

For finite half-lives, a reported absolute half-life uncertainty magnitude is propagated locally using

\[
\delta\lambda\approx\left|\frac{d\lambda}{dt}\right|\delta t
=\frac{\ln 2}{t_{1/2}^{2}}\delta t.
\]

The returned `NubaseDecayConstant` preserves estimated/approximate qualifiers and keeps uncertainty optional. It deliberately does not label the uncertainty as a Gaussian standard deviation or infer a confidence level. Explicitly stable entries map to zero decay constant; unparsed/limit-valued entries do not produce a numeric rate. This is a conversion bridge only: the current `DecayNetworkNode` still accepts a nominal rate, and the network does not yet propagate the returned uncertainty or bind the rate to a provenance-bearing parameter record.

CI for this addition is pending on Rust Core workflow `49284604483`; do not treat the conversion as validated until that run reports its fast checks. The existing constant-rate propagator validation and the separate failed NIST pressure gate remain as recorded above.
