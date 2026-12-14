# Transactional Conservation Ledger — Implementation and Validation

**Date:** 2026-12-14  
**Repository:** `RamProjector/SRGG`  
**Branch:** `main`  
**Scope:** Atomic staging and commit for multi-record conservation-ledger updates.

## Contract

The existing `ConservationLedger` stores append-only transfer records and rejects duplicate transfer IDs. Previously, callers could only record events individually, allowing a multi-transfer solver step to commit an early record before a later record failed.

The new `ConservationTransaction` stages records without changing ledger contents. It preserves the ledger's exact-once ID set and provides these rules:

- A transfer ID already in the ledger or already staged is rejected.
- A duplicate-stage failure poisons the transaction. Ignoring the returned error cannot make a partial batch commit.
- Empty transactions cannot commit.
- Before the commit mutates semantic ledger state, it reserves capacity in both the transfer vector and ID set. Allocation-reservation failure returns an error before any records or IDs are inserted.
- A successful commit appends all staged IDs and records.
- Dropping an uncommitted transaction discards the staged records and releases the exclusive mutable borrow of the ledger.
- The existing single-record `record` method uses the same transaction path.

The transaction holds an exclusive mutable borrow of the ledger, so another ledger write cannot be interleaved with a staged batch.

## Scope and non-claims

This is an in-memory logical transaction for the conservation ledger. It is not a database transaction, durable ACID commit, crash-recovery mechanism, or rollback of a simulation's physical state. Callers must compute and validate the full set of exchange records first, commit the batch, and only then apply the corresponding physical state update—or otherwise provide their own coupled state/ledger transaction boundary.

TransferRecord now carries separated measurement, parameter, model-form, and numerical uncertainty channels. Stated estimates require evidence; unknown and not-applicable states remain explicit. Scalar uncertainty uses the transfer's SI unit. Vector standard uncertainties are componentwise marginal values in the transfer's frame, not a covariance matrix. Channels are never automatically combined, and numerical conservation residuals remain diagnostics rather than physical transfer records.

## Validation coverage

Tests exercise:

1. successful two-record batch commit and net conservation across all involved reservoirs;
2. dropping an uncommitted transaction without changing the ledger, and reusing a dropped staged ID;
3. duplicate IDs against already-committed records poisoning the entire batch;
4. duplicate IDs within one staged batch poisoning the entire batch;
5. rejection of an empty transaction;
6. regression coverage of the existing single-record exact-once `record` path and existing scalar/vector/species/frame accounting tests.

## Verification status

Formatting, the entire Rust workspace test suite, and Clippy with warnings denied must pass for this commit. These checks establish the code-level transaction contract, not physical validity of any domain solver.

The separate NIST Lennard-Jones pressure screening discrepancy remains open. This transaction change does not modify the NIST reference data, benchmark protocol, tolerance, or molecular-dynamics physics.

## Next Gate 0 dependency

Represent defensible covariance/cross-correlation links for transfer uncertainty without inventing independence assumptions. A separate signed conservation-residual record and exact-once in-memory diagnostic log now exist; integrate them with selected solvers only when complete accounting terms, frame, interval, provenance, and dimensional tolerance are supplied. Continue the integrated regime, error-budget, and independent-validation work.
