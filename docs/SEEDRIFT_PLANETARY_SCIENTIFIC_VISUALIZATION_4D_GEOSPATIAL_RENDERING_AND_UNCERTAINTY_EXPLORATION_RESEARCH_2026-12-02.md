# Planetary Scientific Visualization, 4D Geospatial Rendering and Uncertainty-Aware Exploration
**Research date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Status:** Research and architecture guidance only; no runtime implementation.

## Executive synthesis

Scientific visualization is not simply rendering more detail. It is a controlled mapping from scientific data, coordinate systems, uncertainty and time into visual encodings that help users inspect, compare and reason about physical systems. Planetary visualization is especially demanding because it combines global curvature, local terrain, subsurface volumes, time-dependent fields, multiple reference frames, sparse observations, model ensembles and enormous differences in spatial and temporal scale.

Seedrift should build a scientific visualization layer distinct from gameplay rendering. It should consume versioned scientific products and physical-state snapshots, preserve their units, coordinate/time references and provenance, and expose explicit visual encodings for uncertainty and data quality. It must not silently turn inferred models into authoritative terrain, treat interpolation as measurement, or imply that a rendered field is more precise than its source data.

The recommended design is a multi-resolution, multi-view scientific exploration system:
- planetary overview and region selection;
- terrain-integrated surface overlays;
- vertical profiles and geological cross-sections;
- 3D subsurface and atmospheric/oceanic volume views;
- time navigation and change comparison;
- event-centric seismic/acoustic wavefield views;
- ensemble and uncertainty exploration;
- provenance-aware data inspection.

Rendering should use domain-specific representations: surface meshes for terrain, raster/tile overlays for mapped quantities, volume rendering for scalar fields, glyphs/streamlines for vector fields, particles or fronts for propagating events, and sections for depth-dependent structures. A single visual encoding must not be overloaded to communicate several unrelated variables.

## 1. Scope and connection to previous Seedrift research

This domain connects the scientific data infrastructure and archive research with prior work on planetary geodesy, timekeeping, seismic arrays, ambient-noise interferometry, source localization, tomography, heterogeneous wave propagation, impact physics, seismo-acoustic observatories, atmospheric circulation, oceans, cryospheres, geomorphology, ecology and planetary evolution.

It covers:
1. planetary-scale and local spatial visualization;
2. 2D maps, 2.5D terrain, 3D volumes and 4D time-dependent data;
3. surface and subsurface geoscience;
4. seismic wavefields and observatory networks;
5. atmospheric, oceanic, hydrological and ecological fields;
6. uncertainty, ensemble and data-quality visualization;
7. multiresolution, level-of-detail and streaming;
8. coordinate frames, projections and temporal alignment;
9. scientific interaction, comparison and provenance;
10. integration with Seedrift's rendering architecture.

It does not prescribe one rendering engine or claim that Seedrift already contains these capabilities. It does not propose replacing gameplay visualization or requiring every scientific variable to be rendered continuously.

## 2. Scientific visualization pipeline

Treat visualization as an explicit pipeline:
1. select a scientific product or authoritative state snapshot;
2. resolve its schema, units, coordinate frame and time reference;
3. query and stream the required spatial/temporal subset;
4. apply documented transformations and resampling;
5. derive visualization-specific representations;
6. map values to color, opacity, geometry, glyphs or animation;
7. render with scale-appropriate detail;
8. expose legends, uncertainty, quality and provenance;
9. preserve user selections and analysis state separately from source data.

Every transformation should be inspectable. Reprojection, interpolation, smoothing, normalization, clipping, filtering, decimation and temporal aggregation can change scientific interpretation. Record the method and parameters in the view state and, for reusable derived products, in provenance.

## 3. Separate physical truth, observation, inference and rendering

Maintain four distinct layers:
- **Physical state:** the simulation's authoritative material, field and event state.
- **Observation:** what an instrument or sensor actually records, including response and noise.
- **Inference:** estimates reconstructed from observations or models, with uncertainty and resolution.
- **Visualization:** a view-dependent representation of one of the above.

A seismic tomographic volume is an inference, not the true interior. A satellite-derived elevation model is an observation-derived estimate, not necessarily the current simulation terrain. A smooth color map is a rendering choice, not a physical discontinuity. A rendered wavefront is not itself a recorded seismogram.

Use visible source-type labels and legends. Users must be able to identify whether a layer is simulated truth, observed data, a derived product, a model estimate or an illustrative schematic.

## 4. Planetary global-to-local spatial hierarchy

Planetary visualization spans:
- global body overview;
- hemisphere and major region;
- regional terrain and basin;
- local site and instrument network;
- detailed outcrop, crater, fracture or habitat;
- subsurface volume beneath a selected footprint.

Use a hierarchical spatial index for discovery and streaming, but retain authoritative coordinates in explicit planetary reference frames. Tile IDs are addressing mechanisms, not substitutes for coordinates or datums.

The system should support continuous navigation from a global globe to local tangent frames. It should avoid discontinuities at tile boundaries, preserve feature identity across LOD transitions and make scale changes visible where they affect interpretation. Use a planetary body model and a local projected frame as separate representations.

## 5. Planetary coordinate systems and map projections

A map projection necessarily distorts some combination of area, shape, distance and direction. No single projection is ideal for every planetary task. Choose the projection according to analytical purpose and geographic extent.

Requirements:
- identify body and coordinate frame;
- distinguish planetocentric from planetodetic latitude;
- identify east/west longitude convention and longitude domain;
- state reference ellipsoid or shape model;
- identify vertical datum and height/depth convention;
- store coordinate units and axis order;
- define projection parameters and valid region;
- preserve transformation provenance.

Global visualization should generally use a globe or body-centered view. Regional mapping can use a local projection selected for the region. Polar areas, high-relief terrain and global distance analyses need special treatment. Never silently treat a projected map as metrically uniform across the entire planet.

PDS4's Cartography dictionary provides planetary map-projection and spatial-reference concepts. It is a metadata reference, not a renderer. The view layer should consume the product's cartographic metadata rather than infer projection from image dimensions.

## 6. Terrain-integrated scientific overlays

Surface overlays may include:
- geology and lithology;
- elevation, slope, aspect and curvature;
- soil/regolith properties;
- temperature, moisture, snow and ice;
- hydrology and groundwater;
- vegetation, biomass and ecological observations;
- magnetic and gravity anomalies;
- seismic station locations and event density;
- hazard footprints and uncertainty;
- model residuals and observation coverage.

Overlay semantics must define whether the value is attached to a point, cell, polygon, mesh vertex, face, volume sample or region aggregate. Interpolation across boundaries can fabricate smooth gradients where the underlying geology is discontinuous. Categorical layers should use discrete palettes; continuous fields should use perceptually ordered scales with meaningful units and explicit limits.

Do not allow visual terrain tessellation to determine scientific sampling resolution. A high-resolution mesh does not make a coarse climate or tomography field high resolution.

## 7. Subsurface visualization and geological sections

Subsurface science needs multiple linked views:
- vertical profile beneath a selected point;
- arbitrary vertical section through a region;
- horizontal depth slice;
- fence diagram through multiple wells/stations;
- 3D volume with clipping planes;
- geological surfaces and interpreted boundaries;
- uncertainty or alternative-model views.

A cross-section must identify its horizontal path, vertical datum, vertical exaggeration, depth direction, sample spacing and interpolation method. Vertical exaggeration is useful but can distort apparent geometry; label it prominently.

Geological contacts, faults, fractures, magma bodies, aquifers, ice interfaces and seismic velocity structures should be represented as distinct feature types. Do not imply that an interpreted surface is an exact physical boundary. Show uncertainty bands or alternative surfaces where the boundary is ambiguous.

## 8. Scalar-field visualization

Scalar fields include temperature, pressure, density, porosity, saturation, velocity magnitude, attenuation, chemical concentration and biological abundance.

Useful representations:
- color maps on surfaces or sections;
- contour lines and isosurfaces;
- direct volume rendering;
- slices at selected coordinates;
- distributions and histograms;
- linked plots over time or depth.

Transfer functions map values to color and opacity. They should be documented, editable and reproducible. Default palettes should be perceptually ordered, color-vision accessible where possible, and avoid misleading rainbow transitions for quantitative data. Provide numeric cursor inspection and legends with units.

A nonlinear or clipped scale may reveal low-amplitude features but can exaggerate them. Label logarithmic, percentile, diverging, normalized and clipped encodings. Keep physical values available independently of display normalization.

## 9. Vector and tensor field visualization

Vector fields include wind, ocean currents, groundwater flow, plate motion, gravity, magnetic fields, stress vectors and particle motion. Tensor fields include stress, strain, conductivity, permeability and anisotropic material properties.

Use glyphs, streamlines, pathlines, trajectories, oriented symbols, tensor ellipsoids or principal-direction overlays. Each has limits:
- dense arrows occlude the field;
- streamlines describe a steady field, while pathlines describe time-varying particle paths;
- seed placement strongly influences apparent structure;
- glyph scaling can distort magnitude;
- tensor ellipsoids can become unreadable when densely packed.

Display vector units, coordinate basis, magnitude scale and temporal interpretation. For stress tensors, specify sign convention and whether principal axes are ordered. Do not animate static streamlines as if they were moving particles.

## 10. Volume rendering and multidimensional grids

Volumetric data may represent seismic velocity, attenuation, temperature, density, pressure, porosity, fluid saturation, atmospheric composition, ocean properties or subsurface chemistry.

Support:
- direct volume rendering;
- maximum/minimum intensity projections where scientifically appropriate;
- isosurfaces;
- orthogonal and oblique slicing;
- clipping and region-of-interest extraction;
- multi-variable transfer functions;
- volume plus terrain context.

Rendering quality depends on sampling distance, interpolation, opacity correction, transfer-function design, grid topology and camera direction. Sparse or irregular data need methods that respect the native mesh rather than pretending the samples form a regular grid.

For large multidimensional data, stream chunks and avoid uploading the full volume to GPU memory. Use multiresolution pyramids for exploration while allowing exact-resolution retrieval for analysis.

## 11. Time-dependent 4D visualization

4D visualization means 3D spatial data evolving through time. It is not merely a timeline attached to a static image.

Required controls:
- time cursor with explicit time scale;
- play/pause and bounded playback rate;
- step to next/previous sample or event;
- interval selection;
- synchronized views and linked time cursors;
- event-relative time;
- compare-before/after;
- temporal aggregation with method disclosure.

For planetary work, distinguish simulation time, observation time, mission elapsed time, local solar time and external ephemeris time. Preserve exact source time and display converted time with its reference. Do not assume a uniform cadence or interpolate across gaps without showing that operation.

A playback animation may skip samples for performance. Indicate the display sampling rate and preserve access to the underlying cadence. Time acceleration must not imply that physical processes were simulated at the displayed frame rate.

## 12. Change detection and temporal comparison

Support:
- side-by-side time slices;
- swipe comparison;
- difference maps;
- relative/absolute change;
- trend and anomaly plots;
- event-aligned composites;
- spatially registered animations.

A difference product requires compatible coordinate frames, units, calibration, resolution, masks and temporal semantics. Resampling mismatched data can introduce artifacts. Show source timestamps, registration uncertainty and missing-data masks.

For long-term planetary evolution, compare states at explicit simulation times and identify model-version changes. A difference between outputs from different model versions may reflect software changes rather than physical evolution.

## 13. Seismic and seismo-acoustic visualization

Seismic observatory visualization should link:
- station/network geometry;
- waveform traces and spectrograms;
- event origin and uncertainty;
- phase picks and travel-time predictions;
- source mechanisms;
- wavefront propagation;
- array beamforming or slowness;
- velocity/attenuation volumes;
- residuals and inversion resolution.

Wavefront displays must distinguish simulated propagation from observed arrival picks. P, S, surface, guided and converted phases need distinct labels and propagation assumptions. A wavefront rendered as a simple expanding sphere is only valid under a homogeneous isotropic approximation; layered, anisotropic and heterogeneous media require more faithful geometry or explicit schematic labeling.

Wavefield rendering should be event-driven and bounded. Use regional detail near selected events and coarse/global summaries elsewhere. Preserve causal event identity and link the visualized wavefield to source model, medium version, solver and observation products.

## 14. Ambient-noise, array and tomography views

For ambient-noise interferometry, show station pairs, correlation functions, lag windows, seasonal stacks, directional illumination and quality metrics. Do not display an empirical Green's function as a directly measured source waveform without explaining its derivation and assumptions.

Array visualization should expose aperture, station geometry, azimuthal coverage, slowness/beam power and station outages. Tomography should show resolution kernels or coverage, uncertainty, regularization and competing model realizations alongside the preferred model. A smooth color volume without resolution context invites overinterpretation.

## 15. Uncertainty visualization principles

Uncertainty is multidimensional and should not be collapsed into one opacity or confidence color. Distinguish:
- measurement uncertainty;
- instrument calibration and response uncertainty;
- spatial and temporal registration uncertainty;
- interpolation and resampling uncertainty;
- numerical discretization error;
- parameter and model uncertainty;
- inversion nonuniqueness and resolution;
- classification or interpretation confidence.

Candidate encodings include error bars, bands, opacity, texture, stippling, boundary envelopes, ensemble small multiples, probability maps, distributions and animated samples. Choose an encoding matched to the uncertainty type and user task. Provide numeric access and a legend.

Research reviews emphasize that geospatial uncertainty must be communicated alongside the terrain and data, but visual attention is limited. A practical design should prioritize one analytical question and simplify secondary layers rather than maximize simultaneous detail.

## 16. Ensemble and alternative-model exploration

Ensembles may represent alternative interior structures, climate trajectories, impact outcomes, ecological futures, source mechanisms or parameter posterior samples.

Provide:
- ensemble member selection;
- median/mean and quantile summaries;
- spread and probability maps;
- clustering and representative members;
- difference from a reference member;
- linked time/depth slices;
- distribution plots at selected locations.

Do not render only the mean when it conceals multimodality or competing geological interpretations. Distinguish aleatoric variability from epistemic/model uncertainty where the underlying method supports it. Preserve member IDs and weights. An ensemble spread is not automatically a calibrated confidence interval.

## 17. Data quality and missingness visual cues

Missingness and invalid data must not be rendered as ordinary low values. Use distinct masks or patterns for:
- no observation;
- not applicable;
- below detection limit;
- saturated;
- rejected by quality control;
- model extrapolation;
- interpolated estimate;
- stale or uncalibrated data.

A transparent pixel can mean missing, hidden or zero-opacity; avoid ambiguity. Provide a layer legend and data-coverage view. For waveform displays, gaps must remain visible rather than being joined by a line that implies a continuous record.

## 18. Multivariate and cross-domain visualization

Planetary systems are coupled: seismicity may be compared with tides, thermal anomalies, volcanic gas, hydrology, ice movement, atmospheric pressure and ecological response. Use coordinated multiple views and linked selections rather than encoding every variable in one composite color.

Examples:
- event timeline linked to waveforms, stations, source map and subsurface model;
- volcanic region linked to gas, thermal, seismic and deformation histories;
- glacier change linked to temperature, precipitation, basal hydrology and terrain;
- ecosystem change linked to moisture, nutrients, disturbance and biomass;
- impact aftermath linked to crater geometry, ejecta, seismic wavefield and atmospheric response.

Every cross-domain comparison must align time, spatial reference and provenance. Correlation in a linked display does not establish causality.

## 19. 3D geospatial streaming and standards

OGC 3D Tiles is an open specification for streaming massive heterogeneous 3D geospatial content, including photogrammetry, buildings, point clouds and instanced features. Its hierarchical tileset model and screen-space error concept are useful for planetary-scale progressive visualization. It is not a universal scientific volume format; structured scalar grids, waveforms and time-dependent fields need complementary formats and metadata.

OGC's work on 3D+ spatiotemporal streaming also explores space-oriented coordinate systems and moving features. glTF can carry renderable scene assets; GeoPose and OGC APIs address other aspects of pose, features and access. These standards should be selected by purpose, not treated as one all-encompassing stack.

Seedrift can adopt a compatible hierarchical streaming design even if its internal tile representation is custom. Keep geospatial semantics and scientific values outside render-only mesh payloads.

## 20. Multiresolution and level-of-detail strategy

Use separate resolution hierarchies for:
- rendered terrain;
- scientific surface rasters;
- subsurface grids;
- station/event overlays;
- vector fields;
- time cadence;
- uncertainty and ensemble products.

Visual LOD is not scientific LOD. A terrain mesh may simplify while a selected scientific station or event remains exact. Scientific aggregation must preserve appropriate statistics and metadata. Mean aggregation can erase rare extremes; categorical majority can erase minority habitat; decimation can remove narrow faults.

Use screen-space error for render geometry where appropriate, but use domain-specific criteria for scientific data: gradient, variance, event density, conservation, feature preservation and analysis objective. Make coarse products clearly identifiable.

## 21. Interaction and scientific exploration

Core interactions:
- select a region, station, event, voxel or feature;
- inspect exact value, units, time, quality and uncertainty;
- pin a location and compare vertical/time profiles;
- toggle layers and change transparency;
- define a section path or volume of interest;
- filter by time, event class, quality or processing level;
- compare products and model versions;
- open provenance and source metadata;
- export a view configuration or reproducible analysis package.

Avoid hidden state. Record camera, projection, layer selection, time window, transfer functions, clipping planes, filters and selected product versions in a view-state object. A saved view should be reproducible, not just a screenshot.

## 22. Accessibility and visual encoding

Use palettes with perceptual ordering and accessible contrast. Do not rely on color alone; use shape, line style, texture, labels and direct inspection. Legends must state units and meaningful thresholds. Provide keyboard alternatives to drag-only operations and avoid animation that is required to understand a critical result.

Scientific palettes should be consistent across views only when they represent the same quantity and normalization. Two different variables should not share a palette in a way that suggests comparable magnitude. Diverging palettes need a meaningful center; categorical palettes need distinct classes.

## 23. Performance and rendering budgets

Large scientific scenes can be GPU-, CPU-, memory- and bandwidth-bound. Establish budgets for:
- resident terrain and scientific tiles;
- GPU volume textures;
- active layers and transfer functions;
- particle/streamline counts;
- waveform traces and samples;
- ensemble members simultaneously visible;
- time frames cached;
- background decode and reprojection;
- network transfer and decompression.

Use asynchronous streaming, cancellation, priority queues, cache eviction and progressive refinement. User interaction should remain responsive while high-resolution layers load. Do not let a scientific visualization task stall gameplay simulation or alter physical state.

For Godot 4.3 Compatibility renderer, verify feature support before selecting advanced GPU volume techniques. The Compatibility renderer may require simpler shader paths or CPU/precomputed slices compared with Forward+ capabilities. This document does not claim current runtime support for GPU 3D textures, compute shaders or advanced volume ray marching.

## 24. Integration with current Seedrift architecture

Known runtime context:
- Godot 4.3, Compatibility renderer.
- Planetary terrain and region systems are separate from some visual LOD concerns, but terrain mesh and collision rebuilding are currently closely coupled.
- Regional simulation is deterministic and bounded.
- Atmosphere is a simplified regional approximation.
- Acoustic propagation is bounded/event-driven, not a full wavefield solver.
- Existing visual LOD does not imply scientific data LOD.

Proposed integration:
- ScientificViewRegistry stores product references and display metadata.
- PlanetaryCoordinateViewService handles frame/projection transformations.
- ScientificTileStreamer requests spatial/temporal subsets.
- ScientificLayerRenderer maps scalar/vector/categorical data to views.
- ScientificVolumeView handles subsurface and atmospheric/oceanic volumes.
- ScientificTimeController coordinates time cursors.
- UncertaintyViewService exposes uncertainty encodings and ensemble controls.
- ProvenanceInspector links each layer to source products and processing lineage.
- ViewStateStore persists reproducible exploration state.
- RenderBudgetCoordinator isolates scientific rendering from gameplay budgets.

These are proposed services, not existing autoloads. Scientific views should be opt-in or contextually opened, not always-on background work.

## 25. Data contracts

**Scientific layer descriptor:** layer_id, product_id/version, quantity, units, value_type, geometry_type, coordinate_reference, time_reference, spatial_extent, temporal_extent, native_resolution, interpolation_policy, quality_mask_ref, uncertainty_ref, provenance_ref, recommended_encoding, access_policy.

**Volume descriptor:** volume_id, grid_topology, dimensions, axis_order, coordinate_axes, units, fill_value, chunk_layout, compression, time_axis, depth_reference, uncertainty_representation, source_product_version.

**View state:** view_id, body_id, camera_state, projection, spatial_extent, time_window, selected_products, layer_visibility, transfer_functions, normalization, clipping_planes, section_geometry, ensemble_selection, quality_filter, uncertainty_mode, display_sampling, provenance_snapshot.

**Derived visualization product:** derived_product_id, source_product_versions, transformation, parameters, resampling_method, software_version, output_geometry, uncertainty_propagation, quality_report, provenance_activity.

## 26. Visualization safeguards

1. Never conflate physical truth, observation, inference and rendering.
2. Never imply mesh detail increases scientific resolution.
3. Never hide coordinate frame, datum or projection.
4. Never display a derived map without units and value semantics.
5. Never smooth across categorical or physical discontinuities without disclosure.
6. Never interpolate across gaps silently.
7. Never render missing data as a valid zero.
8. Never use color alone for critical scientific meaning.
9. Never present a tomographic model without resolution and uncertainty context.
10. Never show an ensemble mean as the only plausible state when the distribution is multimodal.
11. Never animate static streamlines as particles.
12. Never display schematic spherical wavefronts as exact propagation in heterogeneous media.
13. Never imply that temporal playback cadence equals simulation or observation cadence.
14. Never compare fields with mismatched time, frame, units or calibration without transformation disclosure.
15. Never let visual LOD mutate authoritative physical state.
16. Never let scientific rendering block bounded gameplay simulation.
17. Never discard provenance when creating a visualization derivative.
18. Never hide vertical exaggeration in sections.
19. Never use a single uncertainty channel for unrelated uncertainty types.
20. Never claim GPU volume capabilities without renderer/platform verification.
21. Never make a render-only mesh the authoritative scientific dataset.
22. Never imply correlation in a coordinated view proves causality.
23. Never apply percentile normalization without stating its reference population.
24. Never silently mix observations and synthetic model outputs.
25. Never let a saved screenshot substitute for a reproducible view state.
26. Never present coarse data as high-resolution through sharp rendering.
27. Never omit data coverage and quality masks.
28. Never assume one planetary map projection is suitable globally.
29. Never allow streaming/cache eviction to change product identity or version.
30. Never allow scientific visualization settings to change physical simulation state.

## 27. Integrated Seedrift architecture

Proposed services:
- ScientificViewRegistry
- PlanetaryCoordinateViewService
- ProjectionAndReprojectionService
- ScientificTileStreamer
- ScientificSurfaceOverlayRenderer
- ScientificVolumeRenderer
- ScientificSectionBuilder
- ScalarFieldRenderer
- VectorTensorFieldRenderer
- SeismicWavefieldVisualizer
- ObservatoryNetworkVisualizer
- ScientificTimeController
- TemporalComparisonService
- EnsembleExplorationService
- UncertaintyViewService
- DataQualityOverlayService
- ProvenanceInspector
- ViewStateStore
- RenderBudgetCoordinator
- ScientificExportService

Authority boundaries: scientific archive owns product identity and data; domain systems own physical state; visualization services own display transformations and view state only. No renderer writes inferred or resampled values back into authoritative simulation state.

## 28. Integrated scenarios

1. **Global-to-local geology:** user selects a planetary basin, zooms to an outcrop and sees lithology without changing the authoritative coordinate frame.
2. **Tomography inspection:** user opens a 3D velocity volume, selects a depth slice and views resolution and posterior spread beside the preferred model.
3. **Seismic event replay:** event time aligns station waveforms, picks, source location uncertainty and a solver-generated wavefield labeled as synthetic.
4. **Ambient-noise seasonality:** station-pair correlations and seasonal stacks show changing illumination and quality masks.
5. **Volcanic unrest:** thermal, gas, seismic and deformation histories are coordinated by time and location without implying causality.
6. **Glacier change:** before/after surfaces show registration uncertainty and distinguish measured elevation change from interpolated gaps.
7. **Subsurface aquifer section:** user defines a section path; vertical exaggeration and depth datum remain visible.
8. **Atmospheric plume:** volume and particle views distinguish concentration field from advected illustrative particles.
9. **Uncertain fault trace:** alternative fault surfaces and spatial envelopes remain inspectable rather than collapsing to one line.
10. **Multiresolution streaming:** coarse overview refines near the camera while selected scientific observations remain at native resolution.
11. **Time discontinuity:** a data gap is displayed explicitly and playback does not interpolate through it silently.
12. **Model version comparison:** differences between outputs are labeled with model and parameter versions.
13. **Cross-planet comparison:** comparable fields are aligned only after frame, units, vertical reference and normalization are specified.
14. **Saved research view:** camera, time, products, transfer functions and filters are saved as a reproducible view-state object.
15. **Renderer fallback:** unsupported volume rendering falls back to slices/sections without claiming identical visual capability.
16. **Budget pressure:** inactive scientific layers are suspended and cached progressively without altering simulation state.

## 29. Implementation dependency order

1. Define scientific layer descriptors and source-type semantics.
2. Implement explicit planetary coordinate/projection handling for views.
3. Add product-aware tile and subset streaming.
4. Add scalar/categorical surface overlays with units and quality masks.
5. Add section and profile views.
6. Add synchronized time controls and temporal comparison.
7. Add station/waveform/event visualization.
8. Add vector/tensor and volume visualization where renderer capabilities permit.
9. Add uncertainty and ensemble views.
10. Add provenance inspection and reproducible view state.
11. Add performance budgets, cache policies and renderer fallbacks.
12. Add export and cross-mission interoperability.

## 30. Research questions and unresolved design choices

- Which scientific views belong in-game versus in a dedicated analysis workspace?
- What volume rendering techniques are feasible in the Compatibility renderer on target hardware?
- Which scientific tile formats best serve global terrain overlays and 4D fields?
- How should sparse, irregular and unstructured meshes be streamed?
- Which uncertainty encodings are understandable to the intended player/research audience?
- How should ensemble data be summarized without hiding multimodality?
- What is the right balance between immersive globe navigation and precise analytical maps?
- How should scientific view state be versioned against evolving source products?
- Which layers should support live simulation state versus immutable archived snapshots?
- How can render budgets coexist with gameplay visual effects and accessibility settings?

## 31. Selected references and standards

1. Fitzpatrick, M. and Hedley, N. (2023/2024), *Review of the state of practice in geovisualization in the geosciences*, Frontiers in Earth Science. https://doi.org/10.3389/feart.2023.1230973
2. Dübel, S., Röhlig, M., Tominski, C. and Schumann, H. (2017), *Visualizing 3D Terrain, Geo-Spatial Data, and Uncertainty*, Informatics. https://doi.org/10.3390/informatics4010006
3. Wang, J. et al. (2018/2019), *Visualization and Visual Analysis of Ensemble Data: A Survey*, IEEE TVCG. https://doi.org/10.1109/TVCG.2018.2853721
4. Sakhaee, E. and Entezari, A. (2016/2017), *A Statistical Direct Volume Rendering Framework for Visualization of Uncertain Data*, IEEE TVCG. https://doi.org/10.1109/TVCG.2016.2637333
5. Kinkeldey, C., MacEachren, A. M. and Schiewe, J. (2014), *How to Assess Visual Communication of Uncertainty?*, The Cartographic Journal. https://doi.org/10.1179/1743277414Y.0000000099
6. Kim, K., Carlis, J. V. and Keefe, D. F. (2017), *Comparison techniques utilized in spatial 3D and 4D data visualizations: A survey*. https://doi.org/10.1016/j.cag.2017.05.005
7. Xu, C., Sun, G. and Liang, R. (2021), *A survey of volume visualization techniques for feature enhancement*. https://doi.org/10.1016/j.visinf.2021.08.001
8. Open Geospatial Consortium, OGC 3D Tiles Community Standard. https://www.ogc.org/standard/3dtiles/
9. Open Geospatial Consortium, Testbed-18: 3D+ Data Streaming Engineering Report. https://docs.ogc.org/per/22-035.pdf
10. NASA Planetary Data System, PDS4 Cartography Dictionary. https://pds.nasa.gov/datastandards/dictionaries/
11. NOAA, Earth Observation Digital Twin Final Report, UI Visualization chapter. https://www.nesdis.noaa.gov/s3/2025-01/NOAA-EODT---Orion-Final-Report---FINAL-dmg-final-20250110.pdf
12. Kniss, J., Kindlmann, G. and Hansen, C. (2002), *Multidimensional Transfer Functions for Interactive Volume Rendering*, IEEE TVCG. https://doi.org/10.1109/TVCG.2002.1021579

## 32. Evidence interpretation and limitations

The 2023/2024 geovisualization review describes the growth of 3D/4D geoscience visualization across GIS, game engines, custom programs and extended reality. Research on uncertainty visualization highlights the need to balance terrain, data and uncertainty because visual attention is limited. Ensemble visualization research emphasizes multiple complementary analysis tasks rather than relying on a single summary.

OGC 3D Tiles addresses streaming heterogeneous 3D geospatial content, not every scientific data type. PDS4 cartographic metadata describes planetary spatial representations but does not dictate a rendering pipeline. Scientific volume and uncertainty techniques have different hardware and data requirements; renderer feasibility must be established for the actual target platform.

This document is a research synthesis and proposed architecture. It does not assert that proposed services exist in the current Seedrift runtime. No runtime code, tests, parser checks, gameplay checks, audits or validation were performed.
