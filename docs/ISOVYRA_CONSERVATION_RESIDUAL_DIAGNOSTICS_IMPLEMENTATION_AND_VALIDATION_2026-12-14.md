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

The Rust core adds conservation_diagnostics.rs with stable diagnostic and control-volume identities; signed scalar/vector values; caller-declared absolute tolerance in the conserved quantity's SI unit; frame and tick-interval validation; finite-input and overflow checks; derived WithinTolerance / ExceedsTolerance status; model provenance; and an exact-once in-memory diagnostic log.

An out-of-tolerance residual remains recorded as a finding. It is never clipped, overwritten, converted into a physical transfer, or used to mutate simulation state.

## Vector semantics and limits

Linear and angular momentum residuals require an explicit coordinate-frame ID. Vector tolerances are componentwise absolute limits in that same frame. The API does not represent cross-component covariance, transform values between frames, validate a frame transform, or establish an angular-momentum origin convention beyond caller-supplied frame and provenance.

The API currently accepts absolute tolerances only. Relative scaling, residual-per-time, cumulative cancellation, interface-local diagnostics, and subsystem decomposition remain later error-budget work. No universal threshold is introduced.

## Validation coverage

Tests cover scalar residuals within and beyond tolerance, negative signed residuals, vector componentwise tolerance, per-component exceedance, quantity/tolerance/frame mismatches, invalid tolerances, non-finite inputs, arithmetic overflow, invalid identities/time/provenance/species identity, and exact-once recording.

## Scope and non-claims

The diagnostic log is in-memory and append-only, not durable storage or a transaction spanning solver state. It does not prescribe step rejection, timestep reduction, mesh refinement, or stopping authoritative advancement. Such policies must be selected by domain and solver contracts.

It is separate from physical transfer records: transfers represent directed stock movement; a residual represents the mismatch between observed and accounted change.

## Verification status

The Rust Core workflow on commit `57ab6d4d5f35e06105e044d92aa9d4537c500d58` passed formatting, workspace tests, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and Linux artifact upload. The complete NUBASE2026 source audit, AME2026 reaction-table audit, AME2026 covariance-archive inspection, and global AME2026 covariance eigenvalue-spectrum audit also passed.

The NIST long reference comparison **failed** at reduced density `0.900`: (T^*=0.8521) (block SD 0.0048) versus reference 0.851; (U^*=-6.2324) (block SD 0.0070) versus reference -6.234; but (p^*=2.2617386479) (block SD 0.0372) versus reference 2.544. The pressure difference is about 0.2823, outside the unchanged screening tolerance 0.20. The local-(q_6) diagnostic was 0.38021 (snapshot SD 0.00306), with mean coordination 11.804 (snapshot SD 0.056); these are retained as diagnostics and are not by themselves phase classifications. The test process exited 101. GitHub reports that step's conclusion as successful because the workflow intentionally uses `continue-on-error: true`; the step's outcome remains failure, which the final guard detected. Rust Core workflow `49186173238` therefore failed overall, correctly preserving the unresolved NIST discrepancy.

The global AME2026 covariance audit passed for a 1,491-by-1,491 matrix: minimum eigenvalue (-2.2179617517\times10^{-5}\,\nu^2), floating-point tolerance (4.8489747271\,\nu^2), one negative eigenvalue within tolerance, and zero materially negative eigenvalues. This is a numerical check of the rounded source matrix, not a recovery of pre-rounding covariance estimates. No root cause is claimed for the NIST pressure difference. The comparison protocol, reference data, and tolerances were not changed as part of the conservation-diagnostic work.

## Remaining Gate 0 work

Integrate the diagnostic with selected solver outputs only after each solver declares complete accounting terms, control volume, frame, tick interval, dimensional tolerance, and provenance. Add residual decomposition and safe relative metrics only when a domain-specific scale is defensible. Keep covariance/cross-correlation, method-specific acceptance policy, and independent benchmark validation as separate dependencies.
