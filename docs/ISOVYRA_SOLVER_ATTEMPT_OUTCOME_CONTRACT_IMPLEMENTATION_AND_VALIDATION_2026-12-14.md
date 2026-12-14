# Solver Attempt Outcome Contract — Implementation and Validation

**Date:** 2026-12-14  
**Repository:** RamProjector/SRGG  
**Branch:** main  
**Scope:** Immutable outcome/provenance records for numerical solver attempts.

## Contract

The Rust core adds solver_attempt.rs. An attempt record binds:
- simulation run ID, stable attempt ID, and caller-assigned 1-based attempt index;
- the physical model manifest's versioned identifier and captured solver identity;
- caller-owned input state revision;
- the physical start/end interval in SI seconds;
- an explicit accepted, accepted-with-declared-degradation, or rejected outcome.

Accepted and degraded outcomes must identify an output state revision strictly newer than the input revision. A rejected outcome carries a typed failure and has no output revision. Degraded acceptance additionally requires a non-empty fidelity-declaration ID and reason. The ID references a separately defined fidelity declaration; it does not prove that the envelope is scientifically validated.

## Typed failure categories

The initial category set covers timestep rejection, linear and nonlinear convergence failure, physical admissibility violation, conservation failure, invalid model regime, missing input, expired input, resource-budget exhaustion, and unresolved uncertainty. Each failure carries a stable code, a non-empty explanation, and optional unique evidence locators. Detailed numerical residuals, error norms, resource metrics, and conservation records remain in their own typed diagnostic structures rather than being collapsed into a generic score.

## Attempt ledger

The in-memory SolverAttemptLedger is append-only and rejects duplicate attempt IDs and duplicate (run ID, attempt index) pairs. Batch insertion validates all identifiers and reserves capacity before appending, so duplicate/capacity validation failures do not partially append a batch. Distinct retry indexes may describe the same physical time interval and the same input state revision after a rejected attempt.

## State and model safety boundaries

The constructor captures model provenance and solver identity from a validated PhysicalModelManifest; it does not call validate_inputs or execute any model. Callers must still validate model parameters/state before solver use. State revision values are caller-owned monotonic identifiers; the record validates only the local accepted-output progression.

This is a record contract, not a state transaction. It does not mutate authoritative state, reserve/commit external transfers, roll back a failed attempt, schedule retries, enforce contiguous attempt indexes, implement deterministic RNG replay, or choose acceptance tolerances. Those behaviours belong to the next step-transaction and replay contracts. The ledger is in-memory, not durable storage.

## Validation coverage

Tests cover accepted and degraded outcomes, rejected outcomes with failure evidence and no output revision, model/solver/time/state provenance capture, invalid revision transitions, zero attempt indexes, missing degradation declarations, malformed failure metadata, multiple attempts for the same interval, duplicate attempt IDs, duplicate per-run indexes, and atomic batch rejection.

## Verification status

CI verification is pending for the implementation commit. Formatting, workspace tests, Clippy with warnings denied, CLI checks, and the scientific benchmark/audit workflow must be inspected before this contract is considered validated.

## Next Gate 0 dependency

Implement a state-transition transaction with the explicit sequence propose → evaluate → validate → accept/commit or reject/rollback. It must ensure rejected attempts cannot advance authoritative state revisions, duplicate external event IDs, consume the wrong physical interval, or advance stochastic streams inconsistently. Then connect structured numerical residuals and solver-specific tolerance descriptors without introducing universal thresholds.
