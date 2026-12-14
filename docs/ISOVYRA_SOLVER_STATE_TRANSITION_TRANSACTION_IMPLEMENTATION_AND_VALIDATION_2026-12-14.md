# Solver State Transition Transaction — Implementation and Validation

**Date:** 2026-12-14  
**Repository:** RamProjector/SRGG  
**Branch:** main  
**Status:** Implemented; CI validation pending.  
**Scope:** In-memory acceptance of a candidate state produced by a numerical solver.

## Purpose

The solver-attempt outcome record describes whether a computation was accepted or rejected. This module adds the next boundary: a candidate state must not replace authoritative state unless its attempt record matches the exact input revision and physical time interval, and accepts precisely the next revision.

The implementation is deliberately generic over the state value. It does not implement physical equations or decide whether a candidate is scientifically valid. Domain-specific solvers and validators remain responsible for those decisions.

## State contract

- `VersionedState<T>` owns the authoritative in-memory value and a monotonic `StateRevision`.
- `begin_transition` clones the current value into an isolated candidate and captures its base revision and physical interval.
- Solver code mutates only the candidate while evaluating the requested interval.
- `commit` verifies that the authoritative revision has not changed, the attempt's input revision and interval match the candidate, the outcome is accepted, and the output revision is exactly the next integer revision.
- All validation precedes mutation. A successful commit replaces the value and revision together.
- A stale candidate, rejected attempt, mismatched interval, mismatched input/output revision, or exhausted revision counter cannot change authoritative state.
- `reject` accepts only a rejected attempt matching the candidate's input revision and interval; it returns the attempt record without mutating authoritative state.

The exact-next-revision rule is intentional: one accepted state transition advances one revision. Retrying a rejected attempt uses the same input revision and interval but a distinct attempt index/ID. It must not advance state.

## Tests

The module includes regression tests for:
1. accepted candidate commit and revision advancement;
2. rejected candidate preserving the original state;
3. stale candidate rejection after another transition commits;
4. time-interval mismatch;
5. rejected attempt refusing to commit;
6. output revision gaps;
7. accepted attempt refusing the rejection path;
8. revision counter exhaustion.

These are transaction-contract tests, not tests of a physical solver's equations or numerical accuracy.

## Explicit limits

This is an in-memory state-value transaction only. It does not yet provide:
- durable checkpointing or crash recovery;
- atomic coordination with `SolverAttemptLedger` or a persistent audit sink;
- atomic commit of transfer-ledger events;
- rollback or replay of random-number generator state;
- parallel scheduling, lock-free compare-and-swap, or distributed consensus;
- physical admissibility, convergence, conservation, or uncertainty validation.

Callers must coordinate the returned attempt record with their audit ledger and any external side effects. Do not claim a whole-simulation transaction until state, transfers, stochastic streams, checkpoints, and attempt/audit records share a tested commit protocol.

## Verification gate

Formatting, workspace tests, Clippy with warnings denied, and the current Rust Core workflow must pass before this implementation is considered CI-validated. The independent Lennard-Jones/NIST pressure benchmark remains a separate scientific gate; this transaction feature does not alter its data, protocol, or tolerance.
