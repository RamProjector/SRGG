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

The Rust Core workflow for commit `57ab6d4d5f35e06105e044d92aa9d4537c500d58` passed formatting, workspace tests, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and Linux artifact upload. Its NIST reference-comparison step passed. The official NUBASE2026 source audit, AME2026 reaction-table audit, and AME2026 covariance-archive inspection also passed. The global AME2026 covariance eigenvalue-spectrum audit was still in progress in workflow `49186173238` when this record was updated; do not treat the full scientific workflow as completed until the final audit and guard finish.

A prior NIST pressure-screen discrepancy was observed in an earlier workflow. The current benchmark pass does not by itself explain that earlier result; no root cause is claimed here. The comparison protocol, reference data, and tolerances were not changed as part of the conservation-diagnostic work.

## Remaining Gate 0 work

Integrate the diagnostic with selected solver outputs only after each solver declares complete accounting terms, control volume, frame, tick interval, dimensional tolerance, and provenance. Add residual decomposition and safe relative metrics only when a domain-specific scale is defensible. Keep covariance/cross-correlation, method-specific acceptance policy, and independent benchmark validation as separate dependencies.
