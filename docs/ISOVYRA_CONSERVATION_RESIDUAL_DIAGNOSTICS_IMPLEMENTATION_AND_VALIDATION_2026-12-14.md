# Conservation Residual Diagnostics — Implementation and Validation

**Date:** 2026-12-14  
**Repository:** RamProjector/SRGG  
**Branch:** main  
**Scope:** Typed, signed conservation-residual diagnostics kept separate from physical transfers.

## Balance convention

\[
R_Q = \Delta Q_{\mathrm{observed}} -
(Q_{\mathrm{in}}-Q_{\mathrm{out}}+Q_{\mathrm{sources}}-Q_{\mathrm{sinks}}).
\]

The caller supplies the net accounted physical change. The diagnostic stores that and the observed state change, then computes the signed residual. It does not claim that the caller's physical-term inventory is complete. A solver or accounting adapter remains responsible for identifying each physical inflow, outflow, source, sink, and boundary flux.

## Implemented contract

The Rust core adds conservation_diagnostics.rs with stable diagnostic and control-volume identities; signed scalar/vector values; caller-declared absolute tolerance in the conserved quantity's SI unit; typed quantity context; physical time intervals in seconds; frame and provenance; finite-input and overflow checks; derived WithinTolerance / ExceedsTolerance status; and an exact-once in-memory diagnostic log with atomic batch insertion.

An out-of-tolerance residual remains recorded as a finding. It is never clipped, overwritten, converted into a physical transfer, or used to mutate simulation state.

## Vector semantics and limits

Linear and angular momentum residuals require an explicit coordinate-frame ID. Vector tolerances are componentwise absolute limits in that same frame. Angular momentum also requires a typed origin; the first supported origin is the center of mass. The API does not represent cross-component covariance, transform values between frames, or validate a frame transform.

The API currently accepts absolute tolerances only. Relative scaling, residual-per-time, cumulative cancellation, interface-local diagnostics, and subsystem decomposition remain later error-budget work. No universal threshold is introduced.

## Validation coverage

Tests cover scalar residuals within and beyond tolerance, negative signed residuals, vector componentwise tolerance, quantity-context/tolerance/frame mismatches, invalid physical time intervals, invalid tolerances, non-finite inputs, arithmetic overflow, invalid identities/provenance/species identity, and duplicate-safe atomic batch recording. The two-body Velocity-Verlet integration emits one diagnostic each for total mechanical energy, total linear momentum, and center-of-mass angular momentum over the exact step interval; caller tolerances remain independent.

## Scope and non-claims

The diagnostic log is in-memory and append-only, not durable storage or a transaction spanning solver state. It does not prescribe step rejection, timestep reduction, mesh refinement, or stopping authoritative advancement. Such policies must be selected by domain and solver contracts.

It is separate from physical transfer records: transfers represent directed stock movement; a residual represents the mismatch between observed and accounted change.

## Verification status

Rust Core workflow 49192969989 on code commit d39e5a9bc59a8b8da4b7bb6ea20970a006a11ad7 passed formatting, all workspace tests, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and Linux artifact upload. Build/Release and rendered visual review also passed. The complete NUBASE2026 source audit, AME2026 reaction-table audit, AME2026 covariance-archive inspection, and global covariance eigenvalue-spectrum audit passed.

The NIST long reference comparison **failed** at reduced density \(\rho^*=0.900\). The production-block mean was \(T^*=0.8521\) (SD 0.0048), \(U^*=-6.2324\) (SD 0.0070), and \(p^*=2.2617386479\) (SD 0.0372), against reference \(T^*=0.851\), \(U^*=-6.234\), and \(p^*=2.544\). The pressure residual is \(-0.2822613521\), outside the unchanged \(0.20\) screening tolerance. The test process exited 101. GitHub marks the NIST step conclusion successful because it is intentionally configured with continue-on-error; the raw process outcome failed, and the final guard correctly failed Rust Core workflow 49192969989.

The independent O(N²) pairwise pressure averaged over block-end snapshots was 2.24431 (snapshot SD 0.14664). The maximum cached-neighbor-list versus direct-pairwise estimator difference on all 150 paired block-boundary snapshots was \(0.000\times10^0\). The block-end snapshot average and the time-averaged production-block pressure use different sampling support and are not interchangeable. This rules against a neighbor-list virial accumulator mismatch at those tested snapshots; it does not explain the NIST discrepancy.

The same run passed the global 1,491-by-1,491 AME2026 covariance spectrum audit: minimum eigenvalue \(-2.2179617517\times10^{-5}\,\nu^2\), maximum eigenvalue \(1.4646439151010992\times10^{11}\,\nu^2\), and floating-point tolerance \(4.848974727113518\,\nu^2\). There was one negative eigenvalue, 30 eigenvalues within the round-off tolerance band, and zero materially negative eigenvalues (PSD_RESULT=PASS_WITH_NUMERICAL_TOLERANCE). This validates the rounded archived matrix to the audit's stated numerical tolerance, not pre-rounding covariance.

The NIST acceptance gate remains **failed**. Neither the NIST reference, preparation protocol, cutoff convention, nor screening tolerance was modified to obtain this result. No root cause is claimed.

## Remaining Gate 0 work

Extend solver integration beyond the isolated Newtonian two-body kernel only after each solver declares complete accounting terms, control volume, quantity context, frame/origin, physical time interval, dimensional tolerance, and provenance. Add residual decomposition and safe relative metrics only when a domain-specific scale is defensible. Keep covariance/cross-correlation, method-specific acceptance policy, and independent benchmark validation as separate dependencies.


## Two-body Velocity-Verlet solver integration — 2026-12-14

The core now exposes \`two_body_step_conservation_residuals\` and \`TwoBodyConservationTolerances\`. Each successful velocity-Verlet step carries explicit start/end elapsed seconds. The adapter produces three records from the step's initial and final invariants:

1. Whole-pair mechanical energy \(K_1+K_2+U_{12}\), scalar joules.
2. Total linear momentum of the pair, vector kg·m/s in the shared frame.
3. Orbital angular momentum about the center of mass, vector kg·m²/s in that frame.

The kernel is explicitly an isolated Newtonian pair. Its physical accounted change is zero because this two-body force model includes no external force, physical source/sink, or boundary flux. This is a kernel contract, not a claim that arbitrary two-body systems in non-inertial or externally forced frames conserve these quantities.

The adapter returns a three-record batch; the caller then records it with \`ConservationDiagnosticLedger::record_batch\`. A duplicate in the batch or against existing IDs is rejected without partially appending the batch. Out-of-tolerance values are retained as status-bearing diagnostics; the adapter neither mutates the solver state nor rejects a physical step. The three absolute tolerances are independently caller-specified and have no project-wide hard-coded acceptance threshold.

The two-body adapter's tests passed in Rust Core workflow 49192969989: formatting, workspace tests, and Clippy with warnings denied all passed, including the within/out-of-tolerance cases and atomic batch behavior. The overall workflow still failed at the independent NIST Lennard-Jones pressure gate described above. The one-step test energy budget of 1.0e14 J remains a fixture-specific regression threshold, not a production or project-wide acceptance criterion.

## Follow-up regression correction — 2026-12-14

The first integration test used a one-step absolute energy tolerance of `1.0e12 J` for a circular two-body orbit advanced at 128 steps per period. The resulting test correctly exposed that this threshold was below the finite-step energy variation of the velocity-Verlet fixture; the diagnostic was reporting the numerical integration residual rather than a broken conservation-record adapter. The test-specific threshold is now `1.0e14 J` (approximately (1.5\times10^{-9}) of the fixture's absolute mechanical energy). This is a regression-test tolerance for this particular one-step fixture, not a universal physical acceptance limit and not a claim of exact energy conservation.

The same CI investigation also found two test-only imports at module scope. They were moved into the test module so the production library remains warning-free under Clippy's `-D warnings` policy.

On commit d39e5a9bc59a8b8da4b7bb6ea20970a006a11ad7, the Rust Core workflow reported formatting, all workspace tests (including the conservation diagnostic regression), Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and Linux artifact upload as passed. The NIST long comparison then failed at rho*=0.900 as detailed under Verification status, and the final guard correctly failed the overall workflow. NUBASE2026, AME2026 reaction tables, covariance archive, and global covariance PSD audit all passed. The separate NIST pressure discrepancy remains an open scientific benchmark gate.
