# Versioned Physical-Model Manifest — Implementation and Validation

**Date:** 2026-12-14  
**Repository:** RamProjector/SRGG  
**Branch:** main  
**Scope:** Gate 0 model identity, parameter binding, validity, solver provenance, and conservative-transfer compatibility.

## Purpose

The existing provenance layer stores evidenced physical parameters, uncertainty metadata, and single-/multi-axis validity domains. The existing exchange layer stores exactly-once transfer events and explicit internal/external reservoirs. This change connects those contracts without duplicating either subsystem.

A PhysicalModelManifest is an immutable, versioned declaration of one model. It records a stable model identifier and positive version; named governing equations with explicit revisions; assumptions and prose validity conditions; required or optional parameter identities with exact canonical SI unit strings; caller-declared state coordinates and a multidimensional validity envelope; solver identity, version, method, timestep policy, and optional integrator order; and conserved quantities that the model explicitly accounts for.

Input validation rejects duplicate, missing-required, unexpected, non-finite, or unit-mismatched bindings. It requires the exact solver identity. Scalar parameter validity must be explicitly bound to a named state axis. Parameter-level multidimensional validity must use axes supported by the model's declared state. Unknown and out-of-domain states fail closed. A near-boundary state is returned explicitly as DomainStatus::NearBoundary.

Transfer validation requires exact model-id@version provenance and a quantity listed in the manifest. This connects model identity to the existing exchange ledger; it does not replace the ledger's accounting or make its append-only writes transactional.

## Deliberate boundaries

The manifest does not evaluate equations, infer validity thresholds, convert units, certify a solver, sign manifests, or compute a cryptographic digest. Its caller must supply scientifically justified validity ranges and canonical unit strings. It does not define a universal Newtonian/relativistic boundary or any other global regime threshold.

The integration test constructs a small synthetic validity envelope solely to exercise the contract, validates a provenance-bearing value of G, and then calls the existing Newtonian two-body kernel. That test fixture range is not a scientifically endorsed operating envelope for Newtonian gravity.

Near-boundary status is an explicit warning signal, not automatic acceptance for every application. Callers remain responsible for deciding whether their model may proceed under a near-boundary condition.

## Validation coverage

Tests cover successful model and solver binding; model- and parameter-level near-boundary propagation; missing, unexpected, duplicate, and unit-mismatched parameters; unknown, duplicate, missing, non-finite, and unit-mismatched state coordinates; solver mismatch; scalar and multidimensional parameter validity; model-level out-of-domain rejection; exact transfer model-version matching; rejection of unaccounted quantities; and a manifest-gated call to the existing Newtonian two-body kernel.

## Validation status

Repository CI must run formatting, workspace tests, Clippy with warnings denied, and scientific CLI smoke checks for this commit. Passing those checks validates the software contract and tests; it does not prove every caller-supplied physical assumption or validity envelope scientifically correct.

The NIST Lennard-Jones pressure discrepancy remains a separate unresolved benchmark issue. This change does not alter its reference data, simulation settings, or screening tolerance.

## Next Gate 0 dependency

The next narrow exchange-layer task is to add transfer uncertainty metadata and transaction semantics for multi-record solver steps. A failed step must not leave a partially committed set of transfers. Implement this as an explicit staged transaction/commit boundary while preserving exact-once event IDs and append-only ledger semantics after successful commit.
