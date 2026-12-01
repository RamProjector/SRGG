# Planetary Geophysical Data Infrastructure, Scientific Archives, Provenance and Reproducible Simulation
**Research date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Status:** Research and architecture guidance only; no runtime implementation.

## Executive synthesis

Planetary science depends on data that remain interpretable long after the instrument, mission team, software stack or original processing environment has disappeared. A waveform without instrument response, clock model, station geometry, calibration epoch, environmental context and processing history is not a complete scientific observation. A simulation output without initial conditions, parameter set, model version, random seed, numerical configuration and dependency provenance is not a reproducible experiment. A checksum can establish that bytes have not changed, but cannot establish that the data are scientifically correct, complete, well calibrated or correctly interpreted.

Seedrift should treat scientific data infrastructure as a core domain spanning acquisition, cataloguing, metadata, provenance, processing, reproducibility, preservation, interoperability and discovery. The recommended architecture combines:
- **Domain-specific scientific products:** geophysical observations, physical states, events, inversions, maps and simulation runs.
- **Stable identity and versioning:** persistent identifiers for datasets, products, instruments, model configurations and processing runs.
- **Machine-readable metadata:** explicit units, coordinate/time frames, instrument response, calibration, uncertainty, quality and provenance.
- **Immutable raw evidence:** raw observations and original simulation outputs are preserved; derived products are versioned.
- **Reproducible computational objects:** workflows, software, inputs, parameters, environments, logs and outputs are linked as one research object.
- **Layered archive packaging:** domain metadata can be represented in PDS4-like product structures; waveform exchange can use appropriate FDSN conventions; RO-Crate can describe workflows and research objects; BagIt can package payloads with fixity manifests.
- **Long-term stewardship:** integrity monitoring, format migration, replica management, documentation preservation and periodic recoverability exercises.

Do not attempt to force one format to represent every scientific object. Choose standards by role and connect them with explicit identifiers and crosswalks. FAIR principles improve findability, accessibility, interoperability and reuse, but do not guarantee scientific quality or reproducibility by themselves. Quality assurance, independent review, computational reproducibility and archival sustainability require additional policies.

## 1. Scope and relationship to prior Seedrift research

This domain consolidates prior research across planetary geodesy, timekeeping, seismic sensing, arrays, ambient-noise interferometry, tomography, coupled seismo-acoustics, observatory autonomy, atmosphere, ocean, cryosphere, geodynamics, impacts and ecological systems. It addresses how evidence and simulation products are represented, versioned, connected, processed, distributed and preserved.

It includes raw sensor observations; instrument and platform metadata; event catalogues; source and propagation models; environmental and geological state snapshots; inversion products; maps and grids; numerical simulation runs; scientific workflows; model parameter ensembles; publications; mission/observatory records; and archival packages.

It does not prescribe a single global ontology, require all data to be public, or assume Seedrift must implement NASA PDS4 or FDSN in full. These standards are reference architectures and interoperability targets. Internal simulation formats may be optimized for runtime, provided lossless or scientifically documented export paths exist.

## 2. Scientific data lifecycle

Represent the lifecycle as a graph, not a folder convention:
1. acquisition or simulation initialization;
2. raw product creation;
3. metadata and provenance capture;
4. local quality assessment;
5. immutable ingest and integrity manifest;
6. calibration/correction and processing;
7. event association or physical-state derivation;
8. analysis, inversion or visualization;
9. publication and citation;
10. preservation, replication and format migration;
11. reuse in later models and experiments.

Each transition creates a new product or activity record. Do not overwrite raw data with corrected data. A derived product must point to exact input versions and processing activity. A reprocessing activity creates a new output version, even when the scientific result appears unchanged.

## 3. Distinguish data, metadata, provenance, quality and interpretation

These concepts answer different questions:
- **Data:** what values or bytes were recorded or generated?
- **Metadata:** what does the product contain, how is it structured, where/when was it created and how should it be interpreted?
- **Provenance:** which agents, instruments, software, activities and input products contributed to it?
- **Quality:** what checks were performed, what passed/failed, what limitations remain?
- **Interpretation:** what scientific hypothesis or estimate is drawn from the evidence?

A quality flag is not a provenance record; a DOI is not an instrument calibration; a checksum is not a validation report; a model output is not an observation; and a scientific interpretation is not the raw physical state. Keep these as linked but distinct objects.

## 4. FAIR principles and their limits

The FAIR principles—Findable, Accessible, Interoperable and Reusable—apply to data, metadata, software and workflows. Persistent identifiers, rich metadata, standardized protocols, machine-readable vocabularies, clear licensing and provenance improve reuse. The original FAIR paper explicitly extends the principles to algorithms, tools and workflows, not only datasets.

FAIR does not mean all data must be openly accessible. Access may be restricted for mission operations, licensing, privacy or embargo reasons, while metadata and access conditions remain discoverable. FAIR also does not certify accuracy, calibration, representativeness, completeness, statistical validity or reproducibility. Add quality and reproducibility policies alongside FAIR.

Seedrift requirements:
- globally unique or namespace-scoped persistent IDs;
- searchable descriptive metadata;
- explicit access and license status;
- standard formats or documented mappings;
- machine-readable units, time and spatial references;
- provenance from raw input through every derived product;
- reusable software/workflow descriptions;
- clear version and deprecation policies.

## 5. Planetary Data System PDS4 as archival design reference

NASA's Planetary Data System requires PDS4 for NASA-funded mission and research archives, and PDS4 uses a model-driven information architecture with XML labels and controlled dictionaries. The archive model groups products into collections and bundles and describes them with stable identifiers, versions and references. It is valuable as a reference for planetary mission archives because it emphasizes discipline-aware metadata and consistent relationships among products.

PDS4 should not be copied blindly into Seedrift's runtime. Its key lessons are:
- product labels are machine-readable and governed by an information model;
- data files are accompanied by descriptive labels;
- product, collection and bundle relationships are explicit;
- controlled vocabularies and context products support discovery;
- archive completeness and referential integrity are first-class concerns;
- version identifiers distinguish product identity from product revision.

The PDS4 Data Provider's Handbook describes validation of labels, file existence, checksums, collection inventory and LID/LIDVID references. A valid XML label alone is insufficient if its referenced data are absent or its checksums fail. Archive validation therefore spans both metadata and payload.

## 6. Product identity and version semantics

Separate:
- **Logical identity:** the conceptual product across revisions.
- **Version identity:** a specific immutable revision.
- **Content identity:** cryptographic digest of exact bytes.
- **Run identity:** one execution of a workflow or simulation.
- **Scientific identity:** the physical event, station, model or region being described.

A file path is not a persistent identifier. A Git commit identifies repository state, not necessarily a scientific data product. A checksum identifies bytes, not scientific meaning. A DOI may identify a released dataset or publication, while internal products need stable IDs and version IDs.

PDS4 LID/LIDVID provides a useful model: logical identifiers and version identifiers are distinct; collection and bundle versions may need increments when membership changes. Seedrift can use URI/URN-style identifiers or UUIDs with semantic metadata, but must never reuse an identifier for different content.

## 7. Metadata model and required dimensions

Every scientific product should describe:
- product ID, version, title, abstract and product type;
- creator, contributor, organization and responsible instrument/platform;
- creation time, observation time interval and time scale;
- coordinate reference frame, datum, projection and location uncertainty;
- units, quantity definitions, sample dimensions and encoding;
- instrument response, orientation, calibration epoch and deployment state;
- environmental and geological context references;
- processing level and transformation history;
- uncertainty, quality flags and known limitations;
- license/access conditions, citation and persistent references;
- schema, dictionary and software versions.

Metadata must be sufficient for an independent consumer to understand how to decode the payload and whether it is suitable for a scientific task. Do not rely on filename conventions or undocumented project lore.

## 8. Time, space and units are mandatory metadata

Planetary time may involve UTC, TAI, TT, TDB, spacecraft clock counts, local solar time and mission elapsed time. Preserve original source time and explicit conversion models. Store time scale, epoch, clock correction, drift, uncertainty and leap-second/ephemeris context as applicable.

Spatial metadata must identify body, coordinate frame, reference ellipsoid or shape model, datum, coordinate order, units, altitude/depth convention, vertical reference and location uncertainty. Planetocentric and planetodetic latitude must not be conflated. A projected coordinate without its CRS is incomplete.

Quantities require explicit unit identifiers and dimensional meaning. Do not infer units from column names, sensor labels or numerical magnitude. Preserve original units and conversion activity where data are normalized.

## 9. Instrument, station and platform metadata

Seismic and seismo-acoustic products require station/network/channel identity, sensor type, orientation, location, sample rate, response poles/zeros or equivalent response, sensitivity, digitizer, anti-alias filter, calibration epoch, clock quality, installation and coupling state, platform configuration and environmental ancillary channels.

FDSN StationXML is a standard XML representation for common seismic station metadata. FDSN miniSEED 3 is a waveform/time-series format for data collection, archiving and exchange, with support for state-of-health and recording parameters. miniSEED's provenance URI, CRC, high-resolution timestamps and source identifiers are useful ideas for Seedrift's own channel format and registry.

These are not universal planetary formats for every field. Atmospheric chemistry, imagery, radar, geodesy, ocean hydrophones, biological time series and simulation grids need domain-specific schemas. Use crosswalks rather than flattening everything into waveform conventions.

## 10. Processing levels and derived product semantics

Define a clear processing-level vocabulary, adapted from planetary and geophysical archives:
- **Raw:** instrument or solver-native measurements, minimally transformed.
- **Reformatted:** lossless re-encoding or packet reconstruction with no scientific correction.
- **Calibrated:** instrument response, clock, orientation or calibration corrections applied.
- **Derived:** filtered, resampled, event-picked, gridded, inverted or otherwise transformed products.
- **Interpreted:** scientific models, classifications, source estimates or geological conclusions.
- **Synthetic:** simulated data produced by a model rather than observed by a physical sensor.

Processing levels are not necessarily a linear ladder. Some branches are parallel (e.g. raw waveform to response-corrected waveform and raw waveform to spectral quality product). Store a directed acyclic provenance graph rather than a single mutable level field.

## 11. Provenance: W3C PROV and RO-Crate

W3C PROV-O models provenance through three foundational concepts: Entity, Activity and Agent. An entity may be a data product, model configuration or calibration record; an activity may be acquisition, conversion, inversion or simulation; an agent may be a person, organization, instrument or software service. Relations express generation, use, attribution, association and derivation.

RO-Crate packages research data with structured JSON-LD metadata describing the dataset, payload files and contextual entities such as people, organizations, equipment, software, workflows and publications. It is suitable for packaging a reproducible Seedrift simulation or analysis: include the input snapshot, parameter files, software revision, environment description, workflow, logs, outputs, references and licenses.

Use PROV-like relations internally even if JSON database records are the initial implementation. Export RO-Crate for portable research packages. Avoid treating a single free-text "source" field as sufficient provenance.

## 12. Workflow provenance and reproducible computational experiments

A reproducible run needs more than a code commit. Capture:
- workflow definition and version;
- exact source revision and dirty-tree status;
- executable/runtime version and platform;
- dependencies, package lockfiles and relevant system libraries;
- configuration, parameters and input dataset IDs/versions;
- random seed and random stream policy;
- simulation clock, time step, solver tolerances and numerical method;
- hardware/accelerator details where they can affect results;
- environment variables and feature flags that affect behavior;
- start/end time, exit status, warnings and resource usage;
- output product IDs and checksums;
- logs and provenance graph.

Distinguish bitwise reproducibility from numerical reproducibility and scientific reproducibility. Parallel floating-point reduction order, hardware differences, compiler behavior and nondeterministic scheduling may prevent byte-identical output. Define acceptable tolerances and invariant-level checks for those cases. A deterministic seed alone does not guarantee determinism if execution ordering or hidden state varies.

## 13. Simulation snapshots and geological time

Seedrift simulates planetary systems whose state evolves over long periods. A snapshot must identify the simulation time and clock convention; world/region coordinate frame; authoritative state version; active model versions; initial conditions and historical event lineage; numerical discretization; random seeds/streams; conservation ledgers; and any omitted/coarsened regions.

Do not store only a rendered world or terrain mesh as the scientific snapshot. Preserve physical state separately from visual representations: material composition, water/ice/carbon/nutrient inventories, stress/damage, atmosphere/ocean state, biological populations and geological structures. Derived meshes and visual LOD are reproducible products, not authoritative geophysical state.

For long time jumps, record the transition method, skipped process approximations, integrated fluxes, event scheduling policy and error bounds. A state reached by coarse regional integration is not equivalent to a fully resolved trajectory unless demonstrated.

## 14. Model and parameter registry

A model registry should record model identity, version, purpose, domain, governing assumptions, equations/algorithm family, validity envelope, calibration data, parameter schema, units, uncertainty, training/fit dataset references, known limitations and owner.

Parameter sets should be immutable, versioned objects. Separate model code version from parameter calibration version and scenario configuration. A model update must not retroactively change the interpretation of archived outputs.

For uncertain planetary properties, store ensembles or distributions and their provenance rather than one apparently authoritative number. Record whether a value is measured, inferred, literature-derived, assumed, synthetic or user-configured.

## 15. Scientific uncertainty and quality metadata

Represent uncertainty at the appropriate level: measurement noise, calibration, timing, location, environmental context, numerical discretization, parameter uncertainty, model discrepancy, inversion nonuniqueness and interpretation. Avoid collapsing all uncertainty into one score.

Quality flags should be machine-readable, defined in a controlled vocabulary, scoped to a product/channel/time interval and accompanied by explanation. Distinguish:
- missing or incomplete samples;
- saturation/clipping;
- clock uncertainty;
- calibration invalidity;
- platform/environment contamination;
- numerical instability;
- out-of-domain model use;
- failed conservation or solver residual;
- low inversion resolution;
- unresolved ambiguity.

A product may be technically valid but scientifically unsuitable for a particular question. Record task-specific suitability separately from generic integrity.

## 16. Archive architecture and storage tiers

Use distinct tiers:
- **Hot operational store:** current observations, active buffers, recent event candidates and mutable operational state.
- **Warm analysis store:** calibrated products, current catalogues, derived products and active simulation runs.
- **Cold preservation archive:** immutable released datasets, raw observations, reproducible packages and long-term documentation.
- **Replica/disaster recovery:** independent copies with separate failure domains and periodic restore exercises.

Object storage is suitable for large immutable payloads; relational/catalogue indexes are suitable for metadata and relationships; time-series stores can support operational queries; content-addressed stores can deduplicate identical objects. Do not let a catalogue database be the only copy of raw science payloads.

Storage layout must support partial retrieval by time, station, channel, spatial tile, variable and processing level. Large global files should be chunked according to realistic access patterns, not arbitrary convenience. Chunk metadata must preserve coordinate axes, units, fill values, compression and dimension order.

## 17. Integrity, fixity and archival packaging

Cryptographic checksums detect accidental corruption and support transfer verification. RFC 8493 BagIt defines a directory packaging structure with payload manifests and tag manifests; SHA-256 and SHA-512 support is required for BagIt 1.0 implementations. A bag is valid only when complete and all listed checksums verify.

Seedrift should use a layered integrity model:
- per-object cryptographic digest at ingest;
- manifest for each released package;
- transfer checksum and acknowledgement;
- periodic fixity checks on stored replicas;
- immutable audit record for checksum mismatch and repair;
- independent replica verification;
- package-level inventory and metadata validation.

Checksums do not protect against malicious replacement if the attacker can replace both data and manifest. Use signed manifests, authenticated transfer, access controls and independent audit logs for adversarial integrity. Checksums also do not prove semantic correctness.

## 18. Preservation and format migration

Long-term preservation requires more than keeping bytes. Maintain format specifications, decoders, schema versions, units, vocabularies, software dependencies, instrument response and domain documentation. Preserve original files even when normalized derivatives are created.

When a format becomes obsolete:
1. identify affected products and dependencies;
2. select a target representation;
3. define semantic mapping and known losses;
4. migrate a sample corpus;
5. compare decoded values, metadata and scientific invariants;
6. preserve source and target checksums;
7. record migration activity and software version;
8. retain original bitstreams;
9. update discovery metadata and deprecation notices.

Never silently convert a lossy legacy format and discard the source. Preserve both the original and migration product with explicit relation and error report.

## 19. Interoperability and standards strategy

Use standards by purpose:
- **PDS4:** planetary mission archive products, labels, bundles, collections and controlled metadata.
- **FDSN miniSEED 3 + StationXML:** seismic time series and station/instrument metadata where the domain fits.
- **PROV-O:** interoperable provenance graph vocabulary.
- **RO-Crate:** packaging research data, workflows, software, equipment and provenance.
- **BagIt:** payload packaging, transfer and checksum manifests.
- **CF conventions / NetCDF:** gridded geoscience and climate fields where applicable; maintain coordinate, units and metadata conventions.
- **GeoTIFF / cloud-optimized rasters / Zarr:** spatial grids and chunked multidimensional arrays where appropriate, with explicit CRS and variable metadata.
- **JSON-LD / Schema.org:** linked descriptive metadata and web discovery.

Avoid using a standard outside its semantic scope. FDSN waveform formats are not a substitute for a geochemistry archive; PDS4 labels do not automatically capture every numerical workflow detail; BagIt does not describe the scientific meaning of its payload; RO-Crate does not guarantee long-term bit preservation without a storage policy.

## 20. Cross-mission and cross-planet comparability

Comparative planetary science requires harmonized concepts without erasing mission-specific differences. Preserve original mission fields and source dictionaries, then provide normalized crosswalks for common concepts such as time, location, pressure, temperature, gravity, seismic channel, material composition and event type.

A crosswalk must state mapping quality: exact, transformed, approximate, ambiguous or unavailable. Do not map incomparable measurements to a common scalar without units, measurement context and uncertainty. Different planets may have different vertical datums, coordinate frames, atmospheric chemistry, sensor response and calibration regimes.

## 21. Data discovery and scientific catalogue design

Search should support both human and machine use:
- faceted metadata search by body, mission, instrument, station, time, region, variable, event class, processing level and quality;
- spatial and temporal queries;
- lineage traversal from a publication or figure to derived products and raw inputs;
- model/version search;
- API and bulk manifest access;
- persistent citation and access terms.

A catalogue is an index, not the archive itself. It must tolerate reindexing from authoritative product metadata and should not be the only location where product identity or provenance exists.

## 22. Citation, attribution, licensing and access governance

Released datasets should have stable citation guidance, version-specific identifiers, creators/contributors, release date, publisher/repository, license and recommended citation. A citation to a mutable web page is not a substitute for a versioned data product.

Support embargo, restricted, mission-internal and public access states. Record who can access a product and under what conditions. Preserve metadata for restricted products where policy permits. Licensing must cover data, software, documentation and derived products separately when their terms differ.

## 23. Security and trust boundaries

Scientific archives ingest data from sensors, external missions, collaborators and user-generated simulations. Treat all external payloads and metadata as untrusted until parsed and checked. Validate schema and resource limits; sandbox parsers for complex formats; reject path traversal and archive bombs; enforce upload quotas; scan executable content; verify signatures where available; and keep raw originals quarantined until ingest completes.

Separate scientific provenance from access-control logs. An audit trail records who changed permissions or metadata; scientific provenance records how the data were created and transformed. Both may refer to the same activity but have different retention and access policies.

## 24. Safeguards and failure modes

1. Never overwrite raw observations with corrected data.
2. Never treat a file path as a persistent product identifier.
3. Never equate a checksum with scientific validity.
4. Never equate FAIR compliance with data quality or reproducibility.
5. Never store a derived product without exact input versions.
6. Never omit time scale, coordinate frame or units.
7. Never reuse a product identifier for different content.
8. Never confuse logical identity, version identity and content digest.
9. Never treat a Git commit as a complete simulation provenance record.
10. Never assume a random seed alone guarantees deterministic execution.
11. Never discard original data during format migration.
12. Never apply an instrument response without its calibration epoch.
13. Never represent model assumptions as measured planetary facts.
14. Never silently collapse uncertainty or inversion ambiguity.
15. Never make the metadata catalogue the sole copy of science data.
16. Never rely on a single storage replica or untested backup.
17. Never claim a BagIt package is valid before checksum verification.
18. Never trust a checksum manifest if it can be replaced by the same attacker.
19. Never flatten planetary coordinate/time differences in cross-mission harmonization.
20. Never use a format outside its semantic scope.
21. Never let schema evolution silently change old product meaning.
22. Never publish workflow metadata without software/input/output links.
23. Never accept untrusted archive paths or executable payloads without safeguards.
24. Never confuse scientific provenance with security audit logs.
25. Never interpret absence of a catalogue result as proof that the underlying product does not exist.
26. Never let lossy compression masquerade as reversible preservation.
27. Never call a simulation result observational evidence.
28. Never claim reproducibility when required dependencies or external services are unavailable.

## 25. Integrated Seedrift data architecture

Proposed services, not existing runtime systems:
- **ScientificProductRegistry:** stable identity, product type, version and lifecycle.
- **ScientificMetadataService:** units, spatial/time references, dictionaries and schema.
- **ObservationArchiveService:** immutable raw and calibrated observations.
- **SimulationRunArchive:** initial state, run configuration, output snapshots and logs.
- **ScientificModelRegistry:** model code, parameters, validity envelope and calibration.
- **ProvenanceGraphService:** entity/activity/agent lineage.
- **WorkflowRegistry:** reusable workflows, dependencies and execution definitions.
- **ReproducibleRunCoordinator:** capture complete execution context.
- **ScientificQualityService:** quality flags, validation reports and task suitability.
- **ScientificUncertaintyRegistry:** uncertainty components and ensembles.
- **ArchivePackagingService:** PDS4-like labels, RO-Crate and BagIt export.
- **FixityAndIntegrityMonitor:** digest creation, verification, repair and audit.
- **FormatMigrationService:** versioned transformation and preservation of originals.
- **ScientificCatalogueIndexer:** searchable metadata and spatial/temporal indexes.
- **CrossMissionInteroperabilityService:** vocabularies, mappings and crosswalk confidence.
- **ScientificCitationService:** identifiers, release metadata and citation exports.
- **ArchiveReplicaManager:** replication, restore and retention policy.
- **ScientificAccessPolicyService:** access, embargo and licensing.

Authority: domain simulation systems own physical state; sensor/observation systems own raw measurements; processing activities create derived products; registry owns identity/version metadata; provenance service records lineage; archive owns preserved bitstreams; catalogue is a rebuildable index.

## 26. Data contracts

**Scientific product:** product_id, logical_id, version_id, content_digest, product_type, title, abstract, creator_agents, creation_activity, time_coverage, spatial_coverage, coordinate_reference, units, schema_version, processing_level, quality_summary, uncertainty_ref, license, access_policy, archive_location.

**Observation product:** station_id, instrument_id, channel_id, raw_sample_range, original_timebase, time_mapping_version, response_version, calibration_epoch, orientation, location_ref, environment_refs, sample_encoding, quality_flags.

**Simulation run:** run_id, model_ids_and_versions, parameter_set_ids, initial_state_product, scenario_id, simulation_time_range, clock_policy, solver_configuration, random_seed_policy, software_revision, dependency_manifest, execution_environment, resource_usage, logs, output_product_ids, reproducibility_class.

**Provenance activity:** activity_id, activity_type, start/end time, agent_ids, used_entity_versions, generated_entity_versions, parameters, software, environment, status, warnings, quality_report.

**Archive package:** package_id, package_format, schema_version, payload_inventory, metadata_files, checksum_algorithm, checksum_manifest, signature_ref, completeness_state, fixity_state, creation_activity, migration_history.

Every contract must declare units, timebase, coordinate frame and schema version where relevant. Product payloads and metadata are linked by stable identifiers, not copied untracked fields.

## 27. Validation and quality assurance strategy

Validation is layered:
1. syntactic decoding and schema validation;
2. metadata completeness and controlled vocabulary checks;
3. payload existence and checksum verification;
4. cross-reference and version consistency;
5. physical range and dimensional checks;
6. instrument/calibration compatibility;
7. numerical solver residual and conservation checks;
8. provenance completeness;
9. reproducibility or tolerance-based rerun;
10. domain expert review and scientific suitability.

Passing one layer does not imply passing all layers. For example, an XML label can be schema-valid while the waveform is corrupt; a waveform can be intact while its response metadata is wrong; a simulation can rerun bitwise while its physical model is invalid.

## 28. Reproducibility classes

Use explicit classes:
- **R0 – Descriptive:** metadata and method description only; execution cannot be reconstructed.
- **R1 – Reconstructable:** inputs, parameters, software version and workflow are preserved, but dependencies or external services may be unavailable.
- **R2 – Environment-captured:** dependency lock, container/environment, hardware context and execution logs are preserved.
- **R3 – Repeatable within tolerance:** independent rerun produces outputs within declared numerical/scientific tolerances.
- **R4 – Bitwise reproducible:** rerun produces identical output bytes under a fully specified execution environment.

Do not promise R4 for GPU, parallel, nondeterministic or platform-dependent simulations unless demonstrated. The class should apply to a specific run and output set, not permanently to a project.

## 29. Performance and resource policy

Archive design must support large time-series and global simulation outputs without loading entire datasets. Use chunked immutable objects, time/spatial indexes, multiresolution products and metadata-first discovery. Preserve native precision in authoritative outputs; derived browse products may be lower resolution if clearly labeled.

Provenance graphs can become large. Use append-only activity records and indexed relationships; materialize common lineage paths for queries without duplicating authority. Fixity checks should be scheduled across replicas and prioritize high-value or recently migrated data while eventually covering the full archive.

## 30. Implementation dependency order

1. Define stable product identity, logical/version/content IDs and schema versioning.
2. Establish mandatory units, time scales, coordinate frames and uncertainty metadata.
3. Add immutable raw/derived product distinction and provenance activity records.
4. Capture complete simulation-run configuration and dependency manifests.
5. Add model and parameter registry with validity envelopes.
6. Implement product catalogue and lineage queries.
7. Add checksums, package manifests, signed release metadata and replica policy.
8. Add RO-Crate/BagIt export and selected domain-format adapters.
9. Add domain-specific waveform and planetary archive crosswalks.
10. Add layered validation and reproducibility classes.
11. Add migration and long-term preservation procedures.
12. Add cross-mission discovery, citations and data access governance.

## 31. Integrated scenarios

1. **Reprocess Mars waveform:** new pressure correction creates a derived version while preserving raw SEIS waveform, original response and correction provenance.
2. **Instrument response correction:** calibration epoch changes; products using the previous epoch remain reproducible and traceable.
3. **Planetary simulation rerun:** same seed but changed solver order produces numerically close, non-bitwise-identical output; run class and tolerance are explicit.
4. **Long-time geological snapshot:** state snapshot includes event lineage, conservation ledgers, model versions and coarse-step approximations.
5. **Archive transfer corruption:** checksum mismatch is detected; corrupted replica is quarantined and restored from independent verified copy.
6. **Schema evolution:** new metadata field is introduced; old products retain original schema version and receive a documented migration view.
7. **Cross-planet comparison:** Mars and Earth pressure observations are harmonized only after units, sensor response, atmospheric regime and coordinate/time mappings are represented.
8. **RO-Crate research release:** inputs, workflow, software, environment, outputs and references are packaged as one research object.
9. **BagIt preservation transfer:** a package is transferred with SHA-512 manifest; receiver verifies completeness and fixity before ingest.
10. **Catalogue rebuild:** search index is lost; it is reconstructed from authoritative product metadata and provenance records.
11. **External dataset ingest:** an untrusted archive contains path traversal or malformed metadata; ingest is sandboxed and rejected without affecting archive state.
12. **Model recalibration:** parameter set changes; historical outputs continue to reference the original parameter version.
13. **Non-deterministic parallel run:** hardware and reduction order differ; provenance captures environment and tolerance-based comparison.
14. **Restricted mission data:** metadata is discoverable but payload access is controlled by mission policy.
15. **Lossy format migration:** original bitstream remains preserved; transformed output records error bounds and migration activity.
16. **Publication lineage:** a figure can be traced to an inversion, workflow run, exact input observations, station metadata and calibration.

## 32. Research questions and unresolved design choices

- Which internal product types need persistent identifiers beyond UUIDs and content digests?
- Which data should be PDS4-compatible exports versus native Seedrift schemas?
- How will simulation snapshots represent sparse/dormant regions and approximated long-time transitions?
- Which deterministic guarantees are feasible across platforms and parallel execution?
- What is the minimum provenance payload for every runtime event and simulation step?
- How should large provenance graphs be compacted without losing causal lineage?
- Which archive formats best serve global 4D grids, waveform collections, event catalogues and ecological histories?
- What retention and replication policies are realistic for multi-century or geological-time simulation archives?
- How should model calibration datasets and parameter posterior distributions be versioned?
- How will external mission data licenses and access restrictions propagate into derived products?

## 33. Selected references and standards

1. Wilkinson et al. (2016), *The FAIR Guiding Principles for scientific data management and stewardship*, Scientific Data. https://doi.org/10.1038/sdata.2016.18
2. NASA Planetary Data System, PDS4 Data Standards and current version. https://pds.nasa.gov/datastandards/about/
3. NASA Planetary Data System, PDS4 Documents and Data Provider's Handbook. https://pds.nasa.gov/datastandards/documents/
4. NASA Planetary Data System, PDS4 Training and information for providers. https://pds.nasa.gov/datastandards/training/
5. FDSN, miniSEED 3 specification. https://docs.fdsn.org/projects/miniseed3/en/latest/
6. FDSN, StationXML schema and publications. https://fdsn.org/publications/
7. W3C (2013), *PROV-O: The PROV Ontology*. https://www.w3.org/TR/prov-o/
8. RO-Crate Community, RO-Crate 1.2/1.3 specification. https://www.researchobject.org/ro-crate/
9. Kunze et al. (2018), RFC 8493, *The BagIt File Packaging Format*. https://www.rfc-editor.org/rfc/rfc8493
10. *Applying the FAIR Principles to computational workflows* (2025), Scientific Data. https://doi.org/10.1038/s41597-025-04451-9
11. USGS, Fundamental Science Practices and Information Quality Guidelines. https://www.usgs.gov/office-of-science-quality-and-integrity/fundamental-science-practices/usgs-information-quality-guidelines
12. NASA PDS4 Data Provider's Handbook, archive validation and LIDVID versioning. https://pds.nasa.gov/data/pds4/system_bundle/document_pds4_standards/1.20.0.0/PDS4_DataProvidersHandbook_1.20.0.pdf

## 34. Evidence interpretation and limitations

PDS4, FDSN, PROV-O, RO-Crate and BagIt solve related but distinct problems. PDS4 provides planetary archive information models and product structures; FDSN formats support seismic time series and station metadata; PROV-O expresses provenance relationships; RO-Crate packages research objects with linked metadata; BagIt supports file packaging and fixity verification. None alone provides a complete scientific archive.

The FAIR principles are guidance for stewardship, not a quality certification. Reproducibility can be limited by hardware, dependencies, numerical nondeterminism, inaccessible external services and incomplete historical context. Long-term preservation requires both technical integrity and preservation of the knowledge needed to interpret the data.

This document is a research synthesis and proposed architecture. It does not assert that the proposed services exist in the current Seedrift runtime. No runtime code, tests, parser checks, gameplay checks, audits or validation were performed.
