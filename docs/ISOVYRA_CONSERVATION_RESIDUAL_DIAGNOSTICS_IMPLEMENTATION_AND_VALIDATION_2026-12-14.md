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

The Rust Core workflow on commit `57ab6d4d5f35e06105e044d92aa9d4537c500d58` passed formatting, workspace tests, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and Linux artifact upload. The complete NUBASE2026 source audit, AME2026 reaction-table audit, AME2026 covariance-archive inspection, and global AME2026 covariance eigenvalue-spectrum audit also passed.

The NIST long reference comparison **failed** at reduced density `0.900`: (T^*=0.8521) (block SD 0.0048) versus reference 0.851; (U^*=-6.2324) (block SD 0.0070) versus reference -6.234; but (p^*=2.2617386479) (block SD 0.0372) versus reference 2.544. The pressure difference is about 0.2823, outside the unchanged screening tolerance 0.20. The local-(q_6) diagnostic was 0.38021 (snapshot SD 0.00306), with mean coordination 11.804 (snapshot SD 0.056); these are retained as diagnostics and are not by themselves phase classifications. The test process exited 101. GitHub reports that step's conclusion as successful because the workflow intentionally uses `continue-on-error: true`; the step's outcome remains failure, which the final guard detected. Rust Core workflow `49186173238` therefore failed overall, correctly preserving the unresolved NIST discrepancy.

The global AME2026 covariance audit passed for a 1,491-by-1,491 matrix: minimum eigenvalue (-2.2179617517\times10^{-5}\,\nu^2), floating-point tolerance (4.8489747271\,\nu^2), one negative eigenvalue within tolerance, and zero materially negative eigenvalues. This is a numerical check of the rounded source matrix, not a recovery of pre-rounding covariance estimates. No root cause is claimed for the NIST pressure difference. The comparison protocol, reference data, and tolerances were not changed as part of the conservation-diagnostic work.

## Remaining Gate 0 work

Extend solver integration beyond the isolated Newtonian two-body kernel only after each solver declares complete accounting terms, control volume, quantity context, frame/origin, physical time interval, dimensional tolerance, and provenance. Add residual decomposition and safe relative metrics only when a domain-specific scale is defensible. Keep covariance/cross-correlation, method-specific acceptance policy, and independent benchmark validation as separate dependencies.


## Two-body Velocity-Verlet solver integration — 2026-12-14

The core now exposes \`two_body_step_conservation_residuals\` and \`TwoBodyConservationTolerances\`. Each successful velocity-Verlet step carries explicit start/end elapsed seconds. The adapter produces three records from the step's initial and final invariants:

1. Whole-pair mechanical energy \(K_1+K_2+U_{12}\), scalar joules.
2. Total linear momentum of the pair, vector kg·m/s in the shared frame.
3. Orbital angular momentum about the center of mass, vector kg·m²/s in that frame.

The kernel is explicitly an isolated Newtonian pair. Its physical accounted change is zero because this two-body force model includes no external force, physical source/sink, or boundary flux. This is a kernel contract, not a claim that arbitrary two-body systems in non-inertial or externally forced frames conserve these quantities.

The adapter returns a three-record batch; the caller then records it with \`ConservationDiagnosticLedger::record_batch\`. A duplicate in the batch or against existing IDs is rejected without partially appending the batch. Out-of-tolerance values are retained as status-bearing diagnostics; the adapter neither mutates the solver state nor rejects a physical step. The three absolute tolerances are independently caller-specified and have no project-wide hard-coded acceptance threshold.

Validation remains pending on the implementation commit. The existing NIST LJ pressure benchmark discrepancy is independent of this Newtonian two-body conservation integration and remains open.

## Follow-up regression correction — 2026-12-14

The first integration test used a one-step absolute energy tolerance of `1.0e12 J` for a circular two-body orbit advanced at 128 steps per period. The resulting test correctly exposed that this threshold was below the finite-step energy variation of the velocity-Verlet fixture; the diagnostic was reporting the numerical integration residual rather than a broken conservation-record adapter. The test-specific threshold is now `1.0e14 J` (approximately (1.5\times10^{-9}) of the fixture's absolute mechanical energy). This is a regression-test tolerance for this particular one-step fixture, not a universal physical acceptance limit and not a claim of exact energy conservation.

The same CI investigation also found two test-only imports at module scope. They were moved into the test module so the production library remains warning-free under Clippy's `-D warnings` policy.

On commit `d39e5a9bc59a8b8da4b7bb6ea20970a006a11ad7`, the Rust Core workflow reported formatting, all workspace tests (including the conservation diagnostic regression), Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and Linux artifact upload as passed. The long NIST reference comparison was still running at the time this note was written; its result is not inferred here. The separate NIST pressure discrepancy remains an open scientific benchmark gate.
