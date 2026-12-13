# Seedrift Planetary Geodesy, Navigation, Spatial Reference Systems and World-Scale Localization Research

**Date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Status:** Comprehensive research and architecture proposal only. No runtime implementation or validation is claimed.

## 1. Executive synthesis

A planetary simulation needs one coherent spatial truth that can be queried by every domain without forcing every subsystem to use the same coordinate representation. Planetary geodesy supplies the durable relationship between a location and the rotating body; local frames support nearby physics and navigation; projected maps support regional analysis; render-relative coordinates support graphics; and stable spatial identities support streaming and persistence.

These are related representations, not interchangeable coordinates. A point on an oblate reference ellipsoid, a point on an irregular terrain surface, a body-fixed Cartesian position, a local east-north-up frame, a map pixel and a camera-relative render position can all describe the same physical location while differing in units, origin, axes, epoch and accuracy.

The recommended design is a versioned planetary spatial reference service with explicit transforms among inertial/orbital, body-fixed rotating, geodetic surface, terrain-relative, local tangent, projected regional, simulation-cell and render-relative frames. It must not own terrain, geology, water, organisms or vehicles. It defines spatial identity and transformations; domain systems own their physical state. Observations and navigation estimates retain uncertainty and provenance rather than silently becoming exact world truth.

The most important implementation decision is to avoid storing long-lived identity solely as a floating-point world position. Persist a stable body identifier, reference-frame identifier and version, body-fixed or geodetic coordinates, vertical reference, epoch where relevant, and stable region/cell address. Local floating-point coordinates should be derived for current simulation and rendering.

## 2. Why planetary geodesy is foundational

Every Seedrift domain depends on location. Atmospheric and climate fields depend on latitude, altitude, rotation and terrain. Hydrology depends on slope, drainage direction, catchments and elevation reference. Geology depends on stratigraphic position and material boundaries. Ecology depends on climate, soils and habitat connectivity. Hazards depend on geometry, elevation, exposure and event footprints. Remote sensing depends on sensor pose, target geometry, illumination and map registration. Creatures and vehicles depend on local motion, collision and navigation. Persistence depends on stable identity through chunk loading and origin rebasing.

Inconsistent coordinate conventions produce seams, drift, impossible gradients, duplicated entities, misplaced observations and non-reproducible saves.

## 3. Terminology and coordinate semantics

- **Coordinate system:** mathematical axes, units, origin and handedness.
- **Reference frame:** a coordinate system tied to a physical or conventional realization, including orientation and potentially epoch.
- **Datum:** reference realization relating coordinates to a body and its shape or gravity field.
- **Coordinate reference system (CRS):** coordinate system plus datum/reference context.
- **Coordinate operation:** conversion or transformation from one CRS to another. A conversion changes representation without changing datum; a transformation changes datum or reference realization.
- **Epoch:** time at which a coordinate or frame realization is valid.
- **Geodetic latitude:** angle between the ellipsoid normal and equatorial plane.
- **Planetocentric latitude:** angle between the body-centred radius vector and equatorial plane.
- **Planetographic latitude:** a body-dependent cartographic convention whose historical definitions vary.
- **Ellipsoidal height:** distance along the ellipsoid normal from reference ellipsoid to point.
- **Orthometric height:** height relative to a gravity equipotential surface.
- **Terrain elevation:** height relative to a specified terrain model or local vertical datum.

NASA PDS standards distinguish inertial, body-fixed rotating and body-fixed non-rotating systems, and require coordinate conventions and units to be identified in planetary datasets. IAU working-group recommendations maintain planetary cartographic coordinate and rotational-element conventions. [1][2]

## 4. Planetary shape models

A perfect sphere is useful for simplified worlds but insufficient as a universal reference. Planetary reference shapes include:
1. sphere with one radius;
2. oblate/prolate ellipsoid with two axes;
3. triaxial ellipsoid with three principal axes;
4. harmonic shape or gravity models;
5. geoid-like equipotential surface;
6. digital terrain model relative to a named reference;
7. shape mesh or polyhedral model for irregular small bodies.

Separate the reference figure from terrain. Terrain changes should not silently redefine the global datum. A planet can retain a stable ellipsoid while terrain, ice, ocean and crust evolve. Begin with a sphere or oblate ellipsoid if the world model supports it, but encode shape-model type and parameters so later changes do not invalidate saved locations.

## 5. Body-fixed, inertial and local frames

**Inertial frame:** suitable for orbital mechanics, spacecraft trajectories, external illumination and inter-body relationships. It is not fixed to rotating terrain.

**Body-fixed rotating frame:** rotates with the planet and is suitable for persistent surface coordinates, regional fields and mapping. It requires an origin, pole orientation, prime meridian, rotation model and epoch, handedness and units.

**Body-fixed non-rotating frame:** body-centred but not rotating with the surface. It must not be conflated with the rotating frame.

**Local tangent frame:** east-north-up (ENU) or north-east-down (NED) provides intuitive short-range coordinates. The basis rotates across the curved surface and is only locally valid.

**Platform and sensor frames:** vehicles and instruments need body frames, sensor frames and articulated mount transforms. Extrinsic transforms must be explicit and versioned.

Represent transforms as named, directed operations with documented units, axis order, handedness, time dependence and validity. Avoid anonymous chains of Vector3 transforms.

## 6. Planetocentric and planetodetic coordinates

Planetocentric latitude is derived from the body-centred radius vector. Geodetic/planetodetic latitude is derived from the normal to a reference ellipsoid. On a sphere they coincide; on a flattened ellipsoid they differ except at the equator and poles. This affects map grids, latitude-dependent climate and insolation, navigation, instrument pointing and imported dataset georeferencing.

The convention must be explicit per dataset and API. A display layer may present both, but internal code must never infer one from an unlabelled latitude field.

Longitude conventions vary: 0–360 versus −180–+180 degrees, east-positive versus historical west-positive conventions, and body-specific direction conventions. Normalize only at a named interface; preserve source convention in imported metadata. NASA PDS documentation records these distinctions and notes that conventions vary across planetary bodies. [2][3]

## 7. Planetary orientation and time

A rotating body requires pole orientation and prime-meridian angle as functions of time. Depending on fidelity, orientation may include mean rotation period, pole right ascension and declination, prime meridian angle, precession/nutation, libration, tidal deformation, irregular rotation and uncertainty/model version.

A constant angular velocity is an acceptable early approximation for a stable rotating world. It is not universally valid for tidally locked bodies, irregular asteroids or strongly perturbed systems.

Distinguish simulation time from astronomical time scales and imported ephemeris time tags. Store declared time scale and conversion provenance when ingesting observations.

## 8. Vertical reference systems

A single “height” field is ambiguous. Distinguish ellipsoidal height, geoid/equipotential height, terrain-relative height, depth below a surface, and pressure/geopotential altitude where relevant. Ellipsoidal and orthometric heights differ by geoid undulation. Terrain itself changes through erosion, deposition, tectonics, ice accumulation and subsidence.

Store vertical coordinates with a vertical-reference identifier. A sample must state whether height is relative to ellipsoid, geoid-like surface, terrain mesh, ocean datum or local origin. This avoids false comparisons between terrain and bathymetry or between historical elevation and changed landscapes.

## 9. Gravity field and local vertical

Ellipsoid normal and local gravity direction are not identical in general. Gravity depends on mass distribution, rotation, topography and interior structure. A staged model:
- Tier 0: constant magnitude and radial direction.
- Tier 1: latitude-dependent effective gravity for an oblate rotating planet.
- Tier 2: regional anomalies from crustal density and topography.
- Tier 3: time-varying tidal and mass-redistribution effects.

Gravity-field ownership belongs to planetary physics/geophysics. The spatial reference service consumes the gravity model for vertical and navigation transforms; it must not become authoritative for mass distribution.

## 10. Map projections and distortion

A map projection converts a curved surface to a plane and necessarily distorts some combination of area, shape, distance and direction.

Projection families include cylindrical (Mercator/equirectangular), pseudocylindrical (sinusoidal/Mollweide), conic, azimuthal, transverse cylindrical, local tangent-plane, interrupted and polyhedral projections.

No projection is best for every task. Equal-area projections preserve area; conformal projections preserve local angles; equidistant projections preserve selected distances; azimuthal projections can preserve directions or distances from a centre under defined conditions.

Use a global overview projection for navigation displays, a purpose-selected projection for regional science, local tangent frames for short-range navigation, and geodesic algorithms for planetary distances. EPSG guidance explains CRS definitions, coordinate operations, projection parameters and the distinction between conversions and datum transformations. [4]

## 11. Geodesics, bearings and areas

On a sphere, great-circle distance is often adequate. On an ellipsoid, shortest surface paths are geodesics. A straight 3D chord, surface geodesic and terrain-following path are different quantities.

Expose separate operations for surface geodesic distance, initial/final azimuth, great-circle approximation, 3D chord distance, terrain path distance, slope-aware travel cost and projected-grid distance with declared projection. Area calculations must account for curvature and projection distortion. Catchments, habitats and event footprints should use surface-aware methods or suitable equal-area projections.

Long paths crossing antimeridian or poles require explicit longitude wrapping and singularity handling.

## 12. Coordinate transforms and numerical robustness

Common transforms include geodetic to body-fixed Cartesian, body-fixed to inertial, body-fixed to local tangent, body-fixed to regional projection, physical world to simulation region, and simulation region to render-relative coordinates.

Every transform declares source and target frame IDs. Round-trip error must be bounded and documented. Do not silently mix degrees/radians, metres/kilometres, or right-/left-handed axes. Use double precision for global geodesy and durable coordinate transforms where practical. Convert to local float coordinates near simulation origin for physics and rendering. Use stable formulations near poles, at the centre and around longitude discontinuities.

## 13. Planet-scale floating-point precision and origin rebasing

Large planetary coordinates can exceed the precision needed for nearby physics. Godot's large-world-coordinate documentation identifies planetary-scale simulation as a use case while warning of performance and memory costs and identifying origin shifting as an alternative for constrained hardware. [5]

Seedrift should evaluate double-precision global coordinates, local floating-origin rebasing, region-relative coordinates, hierarchical coordinates and hybrid global-double/local-float representation.

Recommended default: persistent global position uses double precision or integer/fixed-point region coordinates; active physics uses local coordinates around a movable origin; rendering uses camera-relative transforms. Rebasing must not change persistent identity, region keys, event positions or saved coordinates.

A rebase is an atomic coordinate operation for all resident spatial participants: physics bodies, navigation targets, particles requiring world continuity, audio emitters, sensors, decals, active events and cached transforms. Systems storing absolute global coordinates should not be shifted.

## 14. Hierarchical spatial addressing and world identity

Stable spatial address components may include body ID, reference-frame ID/version, face/tile/region ID, hierarchical cell index, local coordinate, vertical band/depth and temporal epoch.

Global partition options:
- latitude/longitude grids;
- cube-sphere tiling;
- hierarchical triangular meshes;
- quadtree/geodesic grids;
- icosahedral grids;
- S2-like spherical cells;
- octrees for local 3D volumes.

Latitude/longitude grids are intuitive but cells shrink toward poles and longitude has singularities. Cube-sphere grids avoid polar convergence but need face-edge adjacency. Icosahedral grids offer near-uniform cells but more complex indexing. Octrees suit local 3D volumes but need a global surface anchor.

Choose a deterministic near-uniform planetary tiling if planet-scale coverage is required. Preserve the current 8m local region simulation semantics as a local scale; do not replace it without implementation-specific evaluation. Use hierarchical IDs for larger regions and fine cells.

## 15. Spatial adjacency and seam correctness

Neighbor relations must derive from the global tiling, not guessed from numeric index increments. Face-based schemes need edge orientation, coordinate rotation/reflection across edges, corner adjacency, canonical neighbor ordering, seam ownership and deterministic tie-breaking.

A point exactly on a tile boundary maps to one canonical owner. Queries may return adjacent cells, but authoritative writes need deterministic ownership to avoid duplicated material or entity state.

## 16. Spatial indexes by workload

Different workloads need different structures:
- point lookup: hash map or direct hierarchical address;
- radius query: hierarchical traversal and distance filtering;
- nearest neighbor: k-d tree, R-tree or hierarchical index;
- terrain ray query: BVH or terrain tile hierarchy;
- region overlap: bounding-volume hierarchy;
- global spherical proximity: spherical cell coverings;
- moving agents: local dynamic index plus stable global identity;
- time-dependent events: spatial-temporal index.

A universal index tends to become inefficient or semantically ambiguous. Keep indexes derived and rebuildable from authoritative data. Persist stable entity IDs and canonical cell IDs, not pointer addresses or transient node paths.

## 17. Navigation state is not world truth

A simulated creature, rover or spacecraft has a true physical state, a navigation estimate, a belief/covariance, a map estimate, sensor observations and a planned trajectory. True state belongs to simulation; estimated state belongs to navigation. A display may show either, but must not conflate them.

A localization estimate includes pose, velocity where relevant, timestamp, frame ID, covariance/uncertainty, sensor provenance and quality/status flags.

## 18. Dead reckoning and odometry

Dead reckoning propagates state from motion estimates. It is cheap and provides high-rate relative motion, but errors accumulate through wheel/track slip, gait variability, inertial bias, vibration, terrain deformation and calibration error.

Odometry is a local prior, not globally exact position. Uncertainty grows with elapsed time and motion, then is reduced by valid absolute or map-relative observations.

## 19. Inertial navigation and attitude estimation

An IMU measures angular rate and specific force. Integration yields attitude, velocity and position, but small biases accumulate into large drift. Sensor axes, scale factors, bias, temperature sensitivity, alignment and sampling time matter.

A staged approach is simplified heading/acceleration noise for gameplay actors; inertial state propagation with bias states for advanced vehicles; and tightly coupled visual-inertial or lidar-inertial estimation for high-fidelity exploration. An IMU alone does not provide stable planetary position.

## 20. Visual, lidar, radar and terrain-relative localization

**Visual odometry/SLAM:** estimates relative motion from features or image alignment. It degrades under low texture, repeated patterns, darkness, dust, haze, changing illumination and moving objects.

**LiDAR:** provides geometric range observations for scan matching and map registration. It is robust to illumination changes but affected by dust, rain, snow, reflective/absorbing surfaces, sparse geometry and dynamic obstacles.

**Radar:** can operate in conditions degrading optical sensors and may penetrate some surface materials depending on wavelength and dielectric properties. Its resolution and ambiguity differ from optical depth.

**Terrain-relative navigation:** compares local terrain observations with a prior map to estimate position. NASA describes descent imagery being compared with stored planetary maps to avoid hazards. [6]

**Landmark localization:** known distant terrain features—ridges, peaks, boulders or crater rims—can constrain odometry drift. NASA/JPL research describes bearing-only landmark observations cross-referenced with Mars maps for globally registered rover localization. [7]

**Global map matching:** NASA reported in February 2026 that Perseverance's Mars Global Localization compared navigation-camera panoramas with orbital terrain maps and determined location to approximately 25 cm in the demonstrated operational context. This is a mission-specific result, not a universal accuracy guarantee. [8]

## 21. Sensor fusion and probabilistic estimation

A robust estimator combines complementary measurements: IMU for high-rate motion; wheel/track odometry for relative travel; camera features for visual structure; LiDAR/radar for geometry; altimeter for height; compass/star tracker/sun sensor for orientation; landmarks or orbital maps for global anchoring; radio ranging where infrastructure exists.

Estimator families include Kalman/EKF/UKF, particle filters for multimodal beliefs, factor graphs and nonlinear least-squares smoothing, visual-inertial odometry, lidar-inertial odometry, SLAM with loop closure and map matching.

A 2026 survey organizes localization around the interaction of estimation algorithms, map representations and sensor modalities, identifying drift, data association, perceptual aliasing, observability and long-term scalability as recurring challenges. [9]

Fusion must preserve uncertainty and reject outliers. Disagreement between sensor and map may indicate sensor fault, changed terrain, incorrect map or genuine localization failure. Never force agreement without an explicit robust data-association decision.

## 22. Map representations for navigation

Navigation maps may include metric occupancy grids, elevation maps, point clouds, triangle meshes, signed-distance fields, voxel maps, topological route graphs, semantic maps, traversability/cost maps and multi-resolution pyramids.

A route planner needs traversability and cost, not merely a detailed mesh. Separate geometry, material/traction, slope/roughness, hazards, dynamic occupancy, semantic affordances, confidence and age. Map layers should be independently versioned with explicit update ownership.

## 23. Terrain-relative traversability

A terrain surface is not just a height sample. Traversability depends on slope, cross-slope, roughness, step height, bearing capacity, compaction, grain size, cohesion, traction, shear strength, sinkage, vegetation, snow, ice, mud, loose debris, water depth/current, hazard probability, vehicle clearance and stability.

The route planner queries domain-owned terrain and material properties through stable interfaces. It must not infer all traction and hazard properties from mesh normals.

## 24. Surface, aerial, orbital and underwater navigation

Different platforms need different motion and observation models.

- **Surface rover:** wheel/track/leg odometry, IMU, stereo/depth camera, lidar/radar, local terrain map and global landmarks.
- **Walking creature:** gait odometry, proprioception, vestibular/visual cues, odor/acoustic landmarks and local path memory. Biological navigation can be imperfect and species-specific.
- **Aircraft:** inertial navigation, airspeed, terrain/radar altimetry, visual flow, wind estimate and global map references.
- **Orbiter:** inertial/orbital frame, star tracker, radiometric tracking, optical navigation and body orientation model.
- **Submersible:** inertial/velocity log, Doppler velocity log, sonar, bathymetric terrain matching, pressure/depth and acoustic ranging. GNSS is unavailable underwater; surface fixes may anchor the estimate.

Share transform and estimator primitives while retaining platform-specific motion and sensor models.

## 25. Navigation under environmental degradation

Seedrift environment systems should influence sensors. Aerosols and dust reduce optical contrast; clouds and fog scatter/attenuate visible and infrared signals; rain and snow affect optical and lidar measurements; ocean turbidity limits underwater optical sensing; magnetic minerals disturb compass-like heading; terrain change invalidates old maps; thermal gradients affect calibration; volcanic ash and lightning can cause interference or contamination.

This directly integrates atmosphere, radiation, remote sensing, cryosphere, ocean and hazard systems.

## 26. Spatial uncertainty and error propagation

Position uncertainty is not one scalar. Pose estimates may have anisotropic uncertainty; orientation uncertainty couples into position at long range.

Represent uncertainty using covariance or another declared representation. Include sensor measurement noise, calibration uncertainty, map registration error, datum/frame uncertainty, temporal staleness, model approximation and terrain-change uncertainty. Preserve per-cell confidence and provenance. A high-resolution raster with low positional accuracy is not a high-accuracy map.

## 27. Scientific mapping and georeferencing

Remote-sensing products should record body/frame ID, coordinate convention, reference shape/datum, vertical reference, acquisition time and time scale, sensor pose/calibration, projection parameters, spatial resolution/footprint, uncertainty, processing algorithm/version and source observation IDs.

A spectral detection, terrain classification or geological boundary retains original measurement and processing lineage. If reference frame or map is improved, products can be transformed or recomputed without pretending old coordinates were exact.

## 28. Spatial-temporal data and moving terrain

Tectonics, erosion, sediment deposition, glaciers, sea ice, dunes, landslides, vegetation and volcanic events alter the surface. Separate stable reference frame, slowly varying global shape, time-varying terrain, transient obstacles/deposits, and moving agents/fluids.

A map cell may have observation epoch and validity interval. Change detection distinguishes true terrain change from registration error and sensor noise.

## 29. Time-dependent spatial entities

Persist stable entity ID, body/frame identity, position/orientation, velocity or motion state, timestamp, uncertainty for estimates, owning simulation region, last authoritative update and migration history. On chunk unload, global identity and state survive. Loading must not spawn duplicates if an entity already exists in a neighboring or dormant region.

## 30. Deterministic simulation and spatial scheduling

1. Derive stable region ownership from global position.
2. Sort cross-region transfers by canonical IDs.
3. Resolve boundary ownership deterministically.
4. Apply coordinate rebases as explicit frame changes.
5. Preserve event IDs across chunk streaming.
6. Use fixed timestep or explicit timestamps for navigation updates.
7. Serialize frame and model versions with saved state.

Do not rely on scene-tree traversal or hash-map iteration order for authoritative spatial decisions.

## 31. Proposed Seedrift spatial architecture

### PlanetarySpatialReferenceService
Defines body/frame IDs, shape and rotation models; performs geodetic/body-fixed/inertial/local transforms; provides geodesic distance/bearing; defines vertical metadata; exposes versions; validates transform compatibility. It does not own terrain or domain state.

### SpatialAddressService
Maps global positions to stable hierarchical cell IDs; resolves neighbors and seam adjacency; provides deterministic cell ownership; supports multiple resolutions; maps local region cells to global addresses.

### NavigationEstimator
Maintains platform state estimate and uncertainty; fuses odometry, inertial, visual, lidar, radar, landmark and map observations; reports quality/failure; keeps estimated state distinct from physical truth.

### SpatialObservationArchive
Preserves measurements and metadata; links observations to frames, timestamps and calibration; stores map registration and processing provenance; supports reprocessing.

### WorldOriginManager
Selects local simulation/render origin; coordinates atomic rebasing of resident objects; preserves global identity and transforms; notifies systems of frame shifts; maintains camera-relative precision.

Atmosphere, hydrology, geology, ecology, hazards, cryosphere, ocean and remote sensing remain domain owners. They consume shared transforms and addresses but retain authoritative data and physical rules.

## 32. Proposed data contracts

Illustrative schemas, not existing code:

**SpatialFrameDefinition:** frame ID, body ID, frame kind, origin, axis convention, handedness, unit, orientation model ID, epoch/time scale, version.

**BodyShapeDefinition:** shape model ID/type, semi-major/minor axes, optional third axis, reference surface ID, validity/version.

**SpatialPosition:** body ID, frame ID, coordinate representation, Cartesian or geodetic values, vertical reference ID, epoch, precision/uncertainty metadata.

**SpatialAddress:** body ID, tiling scheme ID, resolution level, face/tile/cell indices, local coordinates, canonical owner.

**PoseEstimate:** platform ID, timestamp, frame ID, position, orientation, velocity, covariance/uncertainty, source observation IDs, quality state.

**CoordinateOperation:** source/target frame IDs, operation type, parameters, validity interval, version and expected error bounds.

## 33. Persistence and save compatibility

A save records body and spatial-reference version, shape and rotation model versions, global entity position or stable cell address, local coordinates relative to that address, vertical datum, navigation estimate separately from physical state, observation/map provenance and origin-rebase-independent state.

Spatial-model changes require explicit migrations. Never reinterpret old numeric coordinates under a new ellipsoid or prime meridian without a declared transformation. Preserve original frame metadata for rollback and historical observations.

## 34. Performance and fidelity tiers

- **Tier 0 — Local simulation:** local region coordinates, deterministic seeded positions, simple surface mapping.
- **Tier 1 — Stable global identity:** body-fixed global coordinates, explicit frame IDs, geodesic distance and origin-relative rendering.
- **Tier 2 — Planetary geodesy:** ellipsoid, body rotation, local tangent frames, vertical datum and projection metadata.
- **Tier 3 — Navigation:** odometry, sensor noise, map matching, uncertainty and terrain-relative localization.
- **Tier 4 — Scientific mapping:** multi-resolution planetary tiling, temporal maps, observation provenance and georeferencing.
- **Tier 5 — Advanced mission simulation:** inertial/orbital frames, gravity anomalies, sophisticated SLAM, multi-platform mapping and dynamic reference models.

These are options, not a mandate. A coherent low-fidelity reference is preferable to many partially implemented coordinate systems.

## 35. Calibration and evaluation methodology

When implementation is authorized, evaluate forward/inverse coordinate round-trip error; pole and antimeridian behavior; seam adjacency and cell ownership; geodesic distance against trusted references; projection distortion; frame transformation at multiple epochs; origin-rebase invariance of persistent IDs; entity migration across chunk boundaries; save/load preservation; navigation drift with and without global anchors; sensor fusion under missing/noisy/conflicting observations; map registration after terrain change; uncertainty calibration and outlier rejection.

This document is research, not a report that these evaluations have been run.

## 36. Failure modes and anti-patterns

1. Storing unqualified latitude/longitude.
2. Treating planetocentric and geodetic latitude as identical on an ellipsoid.
3. Mixing east-positive and west-positive longitude.
4. Confusing inertial and rotating body-fixed frames.
5. Treating terrain elevation and ellipsoidal height as identical.
6. Using projected pixel distances for planetary geodesics.
7. Persisting positions only as transient scene-local floats.
8. Shifting render origin without shifting all relevant resident systems.
9. Using one global index for all workloads.
10. Assuming odometry is globally accurate.
11. Treating navigation estimate as simulation truth.
12. Ignoring uncertainty, calibration and map age.
13. Assuming high-resolution maps are automatically accurate.
14. Duplicating entities at chunk seams.
15. Assigning cell ownership nondeterministically.
16. Updating datum parameters without migrating saved coordinates.
17. Allowing map projections to become simulation coordinates.
18. Replacing domain ownership with a monolithic spatial manager.

## 37. Cross-domain integration scenarios

**Rover crosses a regional boundary:** true global pose remains continuous while local region ownership changes. Navigation estimate/covariance migrate with the entity. Origin may rebase independently. No duplicate entity or position jump is allowed.

**Landslide changes a mapped slope:** geology/hazard systems update authoritative terrain. The old navigation map remains an observation with acquisition time. Rover detects mismatch, increases uncertainty and remaps locally rather than forcing old alignment.

**Storm reduces visibility:** aerosol/cloud state changes camera and lidar quality. Estimator adjusts measurement covariance or rejects degraded measurements. Inertial and terrain sensors temporarily carry more weight.

**Orbital imagery is registered to a surface sample:** archive records orbital frame, body orientation epoch, instrument pose, projection, terrain datum and uncertainty. The relationship remains reproducible after reference-model updates.

**Glacier or sea ice moves:** cryosphere owns ice displacement and material state. Spatial service supplies stable frame transforms and cell addressing. Observation layers distinguish ice movement from registration error.

## 38. Implementation sequencing recommendation

1. Inventory current coordinate conventions and global/local transform usage before changing code.
2. Define body, frame, units, handedness and vertical-reference metadata.
3. Implement pure deterministic coordinate conversion utilities.
4. Add stable global position and region identity without changing domain physics.
5. Add origin rebasing only after all resident systems can participate atomically.
6. Add geodesic and projection utilities for mapping and analysis.
7. Add navigation estimate types separately from true entity state.
8. Add sensor models and uncertainty-aware fusion.
9. Add hierarchical global spatial indexing if scale/workload justify it.
10. Integrate remote-sensing observations and map provenance.
11. Introduce save migrations only with explicit backward-compatibility design.

Do not begin by replacing all current Vector3 usage or introducing complex global tiling without identifying world-generation and streaming contracts.

## 39. Existing Seedrift foundations versus proposed mechanisms

Known project context includes a seeded planetary sampler, local region simulation, terrain streaming, atmosphere/weather systems, creature scheduling and persistent regional state. Existing regional simulation uses 8m regions and deterministic fixed-step updates. Terrain and rendering are streamed, and visual LOD and physics/collision residency are separate concepts.

This does not establish that Seedrift already has a complete geodetic CRS, ellipsoid datum, global inertial frame, ellipsoidal geodesic solver, planetary map projection system, global hierarchical tiling, uncertainty-aware navigation estimator, SLAM or atomic floating-origin service.

Those mechanisms are proposals. Actual coordinate conventions and transform call paths should be inspected before implementation. No runtime behavior is asserted beyond known project context.

## 40. Further research topics exposed

- Planetary timekeeping, ephemerides and chronometry.
- Gravity-field modelling, geodesy and mass redistribution.
- Cartographic generalization and multi-resolution map design.
- Terrain reconstruction, photogrammetry and structure-from-motion.
- Autonomous exploration and active SLAM.
- Multi-agent localization and cooperative mapping.
- Underwater acoustic positioning and bathymetric navigation.
- Animal navigation, migration and spatial cognition.
- Path planning under uncertainty and risk.
- Spatial databases, temporal GIS and provenance.
- Map change detection and long-term map maintenance.
- Planetary surveying, control networks and geodetic adjustment.
- Orbital determination and spacecraft optical navigation.
- Coordinate-aware multiplayer/network replication.
- World-scale procedural generation and deterministic spatial identity.

## 41. Conclusion

Seedrift should have one stable planetary spatial reference foundation, but not one universal coordinate representation. Global geodesy establishes where a location belongs; local frames make nearby simulation efficient; projections make maps useful; hierarchical addresses make streaming deterministic; navigation estimators represent what an agent believes; and observation archives preserve what instruments actually measured.

The strongest design is layered, versioned and uncertainty-aware. It keeps physical truth, map products, sensor observations and estimated positions separate while relating them through explicit coordinate operations. This connects planetary simulation to credible exploration and scientific discovery without requiring every subsystem to run at the same spatial fidelity.

## References

1. International Astronomical Union, Working Group on Cartographic Coordinates and Rotational Elements, 2021–2024 triennial report: https://www.iau.org/static/science/scientific_bodies/working_groups/100/wg-ccre-triennial-report-2021-2024.pdf
2. NASA Planetary Data System, Cartographic Standards, Chapter 2: https://pds.nasa.gov/datastandards/pds3/standards/sr/stdref2003/Chapter02.pdf
3. NASA PDS4 Data Dictionary, coordinate system type definitions: https://pds.nasa.gov/datastandards/documents/dd/v1/PDS4_PDS_DD_1K00/webhelp/all/ch15s22.html
4. EPSG Guidance Note 7, coordinate conversions and transformations: https://gdal.org/en/stable/proj_list/guid7.html
5. Godot Engine documentation, Large World Coordinates: https://docs.godotengine.org/en/4.4/tutorials/physics/large_world_coordinates.html
6. NASA, Terrain Relative Navigation: https://www.nasa.gov/space-technology-mission-directorate/tdm/terrain-relative-navigation-trn/
7. NASA/JPL, Topographical Landmarks for Ground-Level Terrain Relative Navigation on Mars: https://robotics.jpl.nasa.gov/media/documents/Topographical_Landmarks_for_Ground-Level_Terrain_Relative_Navigation_on_Mars.pdf
8. NASA, Perseverance Mars Global Localization, 18 February 2026: https://www.nasa.gov/missions/mars-2020-perseverance/perseverance-rover/nasas-perseverance-now-autonomously-pinpoints-its-location-on-mars/
9. Alipourvarmazabadi & Ebner (2026), Robot localization: a comprehensive survey from classical methods to intelligent autonomy. https://doi.org/10.1007/s41315-026-00528-9
10. Guerrero Hernández et al. (2026), Mobile Robot Localization and SLAM: A Critical Review of Sensors, Multi-Sensor Fusion, and Neural Representations. https://doi.org/10.3390/robotics15080142
11. Advancements in robotic positioning: A comprehensive review of measurement methods and systems (2026). https://doi.org/10.1016/j.measen.2026.102000
12. Muhammed & Shaker (2026), LiDAR-Based SLAM: A Review of Algorithmic Modules and LiDAR-Inertial Integration Architectures. https://doi.org/10.3390/s26196141
13. International Earth Rotation and Reference Systems Service (IERS), data products and conventions: https://www.iers.org/

**Research-only status:** no runtime code changes, tests, parser checks, audits, gameplay validation or implementation claims are included.
