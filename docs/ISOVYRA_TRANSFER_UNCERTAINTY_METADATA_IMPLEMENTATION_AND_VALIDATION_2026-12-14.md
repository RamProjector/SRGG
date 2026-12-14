# Transfer Uncertainty Metadata — Implementation and Validation

**Date:** 2026-12-14  
**Repository:** `RamProjector/SRGG`  
**Branch:** `main`  
**Scope:** Separately evidenced measurement, parameter, model-form, and numerical uncertainty on physical transfer records.

## Contract

`TransferRecord` now carries a `TransferUncertaintyMetadata` value with four separately addressable components: measurement, parameter, model-form, and numerical uncertainty.

Each component is one of exact by definition, a one-standard-uncertainty estimate, a documented interval (not automatically a confidence interval), unknown, or not applicable.

Any stated estimate requires an `EvidenceRef` identifying its source, version, and record locator. Unknown and not-applicable components must not carry misleading evidence references. Legacy `TransferRecord::new` callers remain source-compatible and receive explicit `Unknown` entries for all four channels; they do not receive fabricated zero uncertainty.

## Units and vector semantics

Uncertainty magnitudes use the same canonical SI unit as the associated transfer amount. Scalar standard uncertainty is a non-negative scalar. Vector standard uncertainty is three non-negative componentwise marginal standard uncertainties expressed in the same coordinate frame as the vector transfer.

Vector intervals are axis-aligned componentwise bounds in that inherited frame. The nominal transfer value must lie within every component's interval. This representation is not an ellipsoidal confidence region and carries no off-diagonal covariance. The API does not assume the vector components or the four uncertainty channels are independent.

The four channels are never automatically combined using root-sum-square or any other aggregation. Parameter covariance/cross-correlation is not attached as an unsupported pseudo-total; a transfer-level covariance linkage remains open work.

Numerical conservation residuals remain diagnostics. They are not transfer uncertainty estimates and must not be recorded as physical transfers.

## Validation behavior

Construction rejects missing evidence for exact, standard-uncertainty, or interval estimates; evidence attached to unknown or not-applicable estimates; invalid evidence identity fields; negative or non-finite standard uncertainty magnitudes; scalar/vector shape mismatches; non-finite, reversed, or incompatible intervals; and intervals that do not contain the nominal transfer value.

The existing transaction mechanism preserves uncertainty metadata when a transfer is staged and committed.

## Validation coverage

Tests cover the legacy unknown default; all four scalar channels with independent evidence; required/unexpected evidence; invalid scalar and vector standard deviations; interval order, shape, and nominal containment; vector component uncertainty and inherited frame semantics; and metadata preservation through ledger writes.

## Verification status

Formatting, the Rust workspace suite, Clippy with warnings denied, and scientific CLI checks must pass for this commit. These software checks do not certify the quality of the source evidence supplied by a caller, nor do they validate every model's uncertainty methodology.

The NIST Lennard-Jones pressure screening discrepancy remains open and unchanged by this metadata implementation.

## Next Gate 0 dependency

Represent defensible covariance/cross-correlation links for transfer uncertainty without inventing independence assumptions. Keep numerical conservation residuals as a distinct diagnostic record/report type. Continue the integrated physical-regime map, numerical error budgets, and independent validation.
