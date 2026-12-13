# Seedrift Research: Constitutive Models, Physical Parameter Provenance, Calibration Domains, and Uncertainty Contracts

**Date:** 2026-12-13  
**Target:** Existing draft PR #97, `feature/biome-ground-cover-instancing`  
**Gate:** Gate 0 — scientific model credibility and provenance  
**Status:** Research synthesis and architecture specification. No runtime registry, solver, calibration pipeline, or validation benchmark is implemented by this document.

## Executive result

Seedrift cannot reverse-engineer the universe by collecting equations and assigning plausible constants. Every equation closure, material property, reaction rate, transport coefficient, opacity, equation of state (EOS), and empirical biological parameter must carry a traceable scientific identity and a declared domain of validity.

This research increment defines a **Physical Model and Parameter Provenance Contract**. It is the missing bridge between the already researched mechanics, statistical mechanics, numerical error budgets, stochastic execution, cosmological inference, stellar/planetary physics, geochemistry, and abiogenesis.

The core rule is:

> A numerical value is not a physical fact merely because it has units and appears in a paper or dataset. Its meaning depends on definition, source, measurement/evaluation method, conditions, correlations, uncertainty, model assumptions, and validity domain.

## 1. Distinguish constants, measurements, parameters, and closures

Seedrift must not place all numeric inputs in one undifferentiated constants file.

1. **Defined constants and unit conventions:** exact by definition within the selected unit system (for example, SI defining constants). Store the definition and standards revision; do not attach empirical uncertainty where none applies by definition.
2. **Measured quantities:** observations with instrument, calibration, sample, conditions, uncertainty, and possible systematic effects.
3. **Evaluated reference data:** critically assessed values synthesized from multiple measurements/theory, with evaluation method, version, and uncertainty. These are not raw observations.
4. **Model parameters:** fitted or inferred values conditional on a model, data selection, priors, and likelihood. Their posterior is conditional, not universal.
5. **Constitutive closures:** relationships needed to close governing equations, such as EOS, opacity, viscosity, conductivity, diffusion, turbulence, reaction kinetics, or biological response functions.
6. **Numerical controls:** timestep, mesh scale, solver tolerances, iteration caps, stochastic sample count. These are computational choices, not physical constants.
7. **Scenario assumptions:** declared idealizations and boundary conditions, such as ideal gas, LTE, spherical symmetry, no magnetic field, closed box, or a chosen cosmology.

These classes need distinct types and metadata. A fitted opacity table must not be mislabeled as a fundamental constant; a numerical viscosity must not silently become a material property; and a scenario assumption must not masquerade as an observation.

## 2. Provenance record: minimum contract

Each parameter, table, closure, and model version needs a stable identity and immutable provenance record containing:

- stable identifier, semantic name, quantity kind, dimensional units, and value representation;
- source DOI/URL, dataset accession, publisher/institution, authors or evaluation group, publication/version date, retrieval date, and license/redistribution conditions;
- source class: definition, raw measurement, evaluated data, fitted parameter, theoretical prediction, or scenario assumption;
- exact table/record/column/row, interpolation method, extrapolation policy, and any transformation applied;
- experimental or inferred conditions: temperature, pressure, density, composition, phase, redshift, energy range, magnetic field, optical depth, and relevant geometry;
- uncertainty representation: standard deviation, interval, covariance, posterior samples, systematic bounds, or explicitly unknown;
- correlations and shared systematic sources with other parameters;
- model family, equation/closure, calibration dataset, fitting procedure, priors, and objective/likelihood where applicable;
- validity domain, known failure modes, and evidence for extrapolation;
- verification tests, validation cases, benchmark references, and review status;
- content hash, schema version, software implementation version, and supersession/deprecation relation.

Missing metadata must remain explicitly missing. Do not invent error bars, confidence levels, precision, source dates, or validity ranges.

## 3. Validity domains and regime transitions

A parameter table or constitutive relation is not valid everywhere. Define its domain as a structured region in the independent variables and regime descriptors, not just a prose note.

Examples:

- An ideal-gas EOS can fail when interactions, ionization, degeneracy, or relativistic effects matter.
- LTE opacity and radiative-transfer assumptions can fail in optically thin or non-equilibrium regions.
- A Newtonian constitutive law may fail at relativistic speeds or strong gravity.
- A dilute-solution activity approximation can fail at high ionic strength.
- A reaction rate measured at one temperature, pH, pressure, mineral surface, or solvent cannot be silently reused outside those conditions.
- A microbial growth curve calibrated in a laboratory medium is not a universal law for a planetary environment.
- A neutron-star EOS inferred from nuclear and astrophysical evidence remains model-dependent at densities where direct constraints are sparse.

The registry must return one of four outcomes for every query: **in-domain**, **near-boundary**, **out-of-domain**, or **unknown-domain**. Out-of-domain use must fail closed for authoritative predictions unless an explicit extrapolation model is selected and its uncertainty is propagated. Visualization may still show a clearly labeled exploratory result, but cannot promote it to validated physics.

Regime transitions must be explicit. When changing from kinetic to continuum, nonrelativistic to relativistic, optically thick to thin, dilute to nonideal, or individual to aggregate representations, preserve the applicable conserved quantities and record the approximation introduced.

## 4. Uncertainty is structured, correlated, and layered

A scalar error bar is insufficient. Track separately:

- measurement uncertainty;
- calibration and instrument systematic uncertainty;
- evaluated-data uncertainty;
- parameter-estimation uncertainty;
- parameter covariance and cross-correlation;
- model-form discrepancy;
- numerical discretization and solver error;
- stochastic sampling error;
- initial/boundary-condition uncertainty;
- representation and scale-transition error.

Do not combine these by root-sum-square unless independence and the relevant statistical assumptions are justified. Shared experiments, common calibration standards, common priors, or common fitted datasets create correlations.

For a derived quantity (y=f(\theta)), local covariance propagation may use
\[
\Sigma_y \approx J_f\,\Sigma_\theta\,J_f^{T},
\]
but this linear approximation is valid only where local linearization is adequate. Nonlinear, discontinuous, multimodal, or boundary-sensitive problems require sampling, ensembles, interval methods, or other appropriate propagation.

Model-form uncertainty must not be disguised as parameter uncertainty. If several EOS or opacity models fit the same evidence, preserve the model ensemble and its structural spread instead of averaging them into a fictitious single best law.

## 5. Calibration and identifiability

Every fitted parameter must record what evidence constrains it and what remains degenerate.

- Identify the observables and likelihood terms that constrain each parameter.
- Record priors and prior sensitivity.
- Test parameter identifiability and posterior correlations.
- Distinguish data-dominated from prior-dominated results.
- Preserve alternative models when the data cannot discriminate them.
- Record the calibration range separately from the prediction range.
- Require independent or held-out validation evidence where possible.
- Do not use the same data as both calibration and independent validation without declaring the dependence.

A parameter can be precisely estimated within one model and still be physically uncertain because another model family gives a different answer. This is especially important for cosmological parameters, stellar microphysics, dense-matter EOSs, planetary interiors, and prebiotic reaction networks.

## 6. Evidence examples across the universe

### Cosmology

Planck parameter constraints are conditional on a specified cosmological model and data combination; adding BAO data changes inferred parameter values and uncertainties. Store the model, dataset combination, likelihood, parameter convention, covariance, and release version—not just a copied best-fit number. The Planck 2018 parameter tables illustrate why the dataset combination belongs in the provenance record.

### Thermophysical and chemical properties

NIST's Thermodynamics Research Center describes critically evaluated property data with provenance and uncertainty. This is a suitable reference-data pattern for chemistry and materials, but each Seedrift import still needs its own accession, exact record, conditions, and license metadata.

### Nuclear reaction data

ENDF/B-VIII.1 is a versioned evaluated nuclear data library released in 2026. Nuclear rates and cross sections must be tied to the evaluation version and reaction/channel/energy domain. Updating a library can change downstream nucleosynthesis or stellar predictions; the old version must remain reproducible.

### Dense matter and neutron-star EOS

Recent work combines nuclear experiments, astrophysical observations, gravitational-wave constraints, and theoretical priors. Different EOS parametrizations and matching choices can change inferred radii and tidal deformabilities. Seedrift must preserve alternative EOS families and model spread, not encode one table as exact dense-matter truth.

### Planetary and biological systems

NASA's Planetary Data System is a long-lived, curated archive of mission data products. Planetary material properties, spectra, topography, and composition need instrument/product provenance and uncertainty. Chemical kinetic and biological parameters additionally need environment-specific conditions, preparation protocols, and evidence that the mechanism transfers to the target regime.

## 7. Proposed Rust architecture

Do not implement a global mutable `constants.rs` that becomes an untraceable dumping ground. Introduce a versioned, immutable registry layer, separate from solver code.

Proposed conceptual types:

- `QuantityKind`: semantic physical dimension/type, not only a floating-point number.
- `UnitSpec`: canonical unit and conversion definition.
- `EvidenceRef`: DOI, dataset accession, release, record locator, license, and content hash.
- `UncertaintyModel`: exact, interval, covariance, posterior ensemble, bounded systematic, or unknown.
- `ValidityDomain`: ranges and categorical regime predicates with boundary behavior.
- `ConstitutiveModelManifest`: governing relation, assumptions, parameter references, supported regimes, implementation identity, and known limitations.
- `CalibrationManifest`: data, likelihood, priors, fitting version, posterior/covariance, and validation split.
- `ModelSelectionRecord`: alternatives, selection rationale, unresolved discrepancy, and intended-use scope.
- `ProvenanceGraph`: directed links from observations and evaluated sources through parameter estimation, model selection, solver execution, and derived outputs.

A solver should receive a validated immutable model bundle at construction. Every run snapshot should pin the registry release, model-manifest hashes, data hashes, solver version, unit conventions, initial/boundary-condition provenance, and uncertainty seed/ensemble identifiers. A changed dataset or closure creates a new bundle version; it must not silently rewrite the provenance of old runs.

## 8. Runtime query contract

Before a solver evaluates a constitutive relation:

1. Resolve the exact model and parameter versions.
2. Check dimensional consistency and unit conversion.
3. Check the requested state against the declared validity domain.
4. Resolve uncertainty and correlation metadata.
5. Verify that the selected numerical method supports the model's stiffness, discontinuities, positivity, and conservation requirements.
6. Emit a structured diagnostic for unsupported or unknown regimes.
7. Record model and data hashes in the run provenance.

A run must never silently substitute a default constant, clamp an invalid physical state, extrapolate a table, or fall back to a cheaper closure without recording that choice and its scientific consequences.

## 9. Cross-domain dependency graph

The same contract applies across the full reconstruction chain:

- Early universe: particle content, reaction rates, thermodynamic degrees of freedom, cosmological parameters, and perturbation spectrum.
- Nuclear/atomic: masses, decay channels, cross sections, binding energies, ionization and recombination rates.
- Stellar: EOS, opacity, nuclear networks, convection/mixing closures, mass loss, and magnetic transport.
- Galactic: gravity, dark matter model, gas cooling, star-formation and feedback closures.
- Planetary: equations of state, phase diagrams, rheology, thermal conductivity, viscosity, radiogenic heating, volatile partitioning, and impact physics.
- Geochemical: aqueous activities, mineral thermodynamics, adsorption, diffusion, reaction kinetics, and catalytic surface models.
- Biological: polymer kinetics, mutation/fidelity, membrane permeability, metabolic energetics, and ecological response parameters.

The registry is not a claim that all these values are known. Its purpose is to make unknowns, evidence gaps, model alternatives, and invalid extrapolations visible.

## 10. Acceptance tests for Gate 0

Gate 0 cannot close until the architecture has:

1. a schema test suite proving every parameter class has required provenance fields;
2. dimensional-analysis tests and unit-conversion round trips;
3. validity-domain boundary tests, including fail-closed out-of-domain behavior;
4. uncertainty and covariance propagation tests against analytic cases;
5. tests proving correlated parameters are not treated as independent by default;
6. model-version pinning and deterministic replay tests;
7. explicit unknown/missing metadata behavior;
8. benchmark cases that distinguish parameter uncertainty from model-form discrepancy;
9. cross-domain tests for conservation and admissibility during model/representation transitions;
10. a reviewable VVUQ matrix connecting each intended use to verification, validation evidence, uncertainty, and limitations.

Gate 0 remains **open**. The next work after this document is not another broad research topic: build a small, testable Rust provenance/validity contract using a few well-understood quantities, then validate it before expanding the registry to cosmology or other domains.

## 11. Research references

- ASME, *Verification, Validation and Uncertainty Quantification*: https://www.asme.org/codes-standards/publications-information/verification-validation-uncertainty
- ASME V&V 20-2009 (R2021), *Standard for Verification and Validation in Computational Fluid Dynamics and Heat Transfer*: https://www.asme.org/codes-standards/find-codes-standards/standard-for-verification-and-validation-in-computational-fluid-dynamics-and-heat-transfer
- Planck Collaboration, *Planck 2018 results. VI. Cosmological parameters*: https://arxiv.org/abs/1807.06209
- NIST Thermodynamics Research Center: https://www.nist.gov/mml/acmd/trc
- NIST/TRC Web Thermo Tables: https://www.nist.gov/publications/nisttrc-web-thermo-tables-wtt-nist-standard-reference-subscription-database-3
- Nobre et al. (2026), *ENDF/B-VIII.1: Updated Nuclear Reaction Data Library for Science and Applications*: https://doi.org/10.1016/j.nds.2026.04.001
- Ng et al. (2025), *Inferring the neutron star equation of state with nuclear-physics informed semiparametric models*: https://doi.org/10.1088/1361-6382/ae1094
- NASA Planetary Data System: https://pds.nasa.gov/
- ASME/ASCE model-form uncertainty and multifidelity CFD study: https://ascelibrary.com/doi/10.1115/1.4037452

## Scope and honesty statement

This document specifies research findings and proposed contracts. It does not implement the registry, populate a verified physical-constants database, download or license scientific tables, execute a solver, close Gate 0, or establish an origin-of-the-universe mechanism. No cosmological or quantum-gravity claim is promoted beyond its evidence. The next implementation must be narrow, testable, and source-traceable.
