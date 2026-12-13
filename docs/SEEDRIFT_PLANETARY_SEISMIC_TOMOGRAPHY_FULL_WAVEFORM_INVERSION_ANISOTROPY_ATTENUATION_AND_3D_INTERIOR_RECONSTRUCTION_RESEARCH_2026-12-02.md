# Planetary Seismic Tomography, Full-Waveform Inversion, Anisotropy, Attenuation and Three-Dimensional Interior Reconstruction

**Date:** 2026-12-02 | **Project:** Seedrift | **Status:** Research and architecture proposal only.

## Executive synthesis

Seismic tomography reconstructs interior properties from wave propagation. It is not a direct scan of planetary truth. Results depend on source locations and source-time functions, station geometry and orientation, instrument response, frequency bandwidth, noise, the forward solver, parameterization and prior assumptions. Different interior models can explain the same finite dataset.

Seedrift should treat an interior model as a versioned scientific estimate with spatially varying resolution and uncertainty, not as a replacement for the authoritative physical planet. The physical simulation owns actual density, temperature, composition, phase, damage, melt, porosity, stress and geometry fields. The observatory receives sensor observations and reconstructs selected seismic properties. A truth-comparison service may score estimates in controlled simulation experiments but must never feed hidden truth into the observatory.

Recommended hierarchy: establish coordinate and waveform contracts; build body-specific reference models and priors; use travel-time, receiver-function, surface-wave and ambient-noise constraints for broad structure; apply finite-frequency and waveform methods only where bandwidth, source knowledge and geometry support them; estimate anisotropy and attenuation as coupled but distinct parameters; publish resolution, uncertainty, sensitivity and provenance with every model; revise incrementally as observations arrive.

A high-resolution image without a resolution mask is misleading. A low-resolution but honest model is a valid scientific product.

## 1. What tomography estimates

A seismic model may include P-wave speed VP, S-wave speed VS, density, attenuation factors QP and QS, anisotropic elastic parameters and symmetry axes, interfaces and layer thicknesses, scattering strength, heterogeneity scales, source/receiver corrections and posterior uncertainty.

Seismic observations constrain elastic and anelastic response, not unique mineralogy. Petrological interpretation needs independent constraints: gravity, moment of inertia, heat flow, geochemistry, meteorite analogues, radar, magnetism and thermal evolution. A low-velocity zone may reflect temperature, partial melt, composition, fluids, porosity, cracks, anisotropy or unresolved layering.

A conceptual forward model is:

\[
d_{s,r}(t)=\mathcal{R}_r[\mathcal{G}(m,s,t)]+\epsilon_{s,r}(t)
\]

where m is the interior model, s source parameters, G wave propagation, R receiver/instrument response and epsilon noise/model discrepancy.

## 2. Tomography method hierarchy

### Travel-time tomography

Travel-time tomography uses picked arrivals and ray or finite-frequency sensitivities to estimate velocity structure. It is interpretable and often a good first inversion stage. Limitations include sparse ray coverage, ray-theory assumptions, trade-offs with origin time/source location, and loss of waveform amplitude/shape information. For sparse planetary networks, begin with 1D radial profiles, broad crustal layers or a few regional anomalies. A fine 3D grid is not justified because the renderer can display one.

### Receiver functions

Receiver functions isolate converted phases generated at impedance contrasts near a receiver. They can constrain crustal thickness and intracrustal discontinuities when geometry and signal quality are adequate. They are sensitive to velocity assumptions, anisotropy, dipping interfaces, reverberations and source-side structure. A single lander primarily characterizes paths beneath and around the station, not a global crustal map.

### Surface-wave dispersion and ellipticity

Rayleigh and Love dispersion constrain depth-dependent elastic structure over wavelength-dependent sensitivity ranges. Ellipticity and polarization add information but depend on mode identification, layering, anisotropy and noise. InSight ambient vibrations have been inverted using Rayleigh-wave ellipticity to constrain shallow Martian structure to roughly 200 m at the landing site. Nearby meteoroid impacts have supplied surface- and body-wave dispersion constraints on the first kilometres of Martian crust.

### Ambient-noise and coda methods

Ambient-noise interferometry can recover empirical Green's-function-like information under appropriate illumination, stationarity and correlation assumptions. Autocorrelation, cross-correlation, coda-wave interferometry and diffuse-field approaches can extend passive imaging where discrete earthquakes are rare. Planetary noise is directional and nonstationary; lander, wind, thermal and instrument noise must be modeled rather than blindly stacked.

Coda waves sample multiply scattered paths and can constrain scattering and attenuation. Coda decay is not a pure intrinsic-Q measurement: geometrical spreading, scattering, source spectrum, window selection and site response matter. Prior Seedrift ambient-noise research should feed quality-controlled correlations and coda products into tomography without bypassing provenance.

### Finite-frequency tomography

Finite-frequency sensitivity kernels account for wavefront healing and off-ray sensitivity. They reduce the misleading narrow-ray picture and explain why structures away from a geometrical ray affect observations. Kernel width depends on frequency, propagation regime and model. They do not create resolution where acquisition geometry contains no information.

### Full-waveform inversion

FWI compares observed and synthetic seismograms and updates model parameters to reduce a data-misfit objective. It can exploit phase and amplitude information and produce high resolution, but is nonlinear, computationally expensive and non-unique. It requires a sufficiently accurate starting model, known or jointly estimated source wavelets, calibrated receivers, adequate bandwidth and trustworthy wave simulation.

Cycle skipping occurs when phase mismatch is too large for the chosen objective to guide inversion toward the correct solution. Low-to-high frequency continuation, time-windowing, envelope/phase objectives, traveltime objectives, waveform alignment and model/source extension strategies can improve convergence, but each changes what data constrain and can introduce bias. A 2026 review organizes FWI non-convexity mitigation around model extension, misfit modification and source/receiver extensions. These are alternatives to evaluate, not a turnkey recipe.

### Adjoint-state methods

For PDE-constrained FWI, adjoint-state methods compute gradients without explicitly storing a full sensitivity matrix. Forward and adjoint wavefields are combined to estimate sensitivity. This is powerful but still requires many forward/adjoint solves, correct gradients, stable discretization, boundary conditions and memory/checkpointing strategy. Research literature identifies computational cost as a barrier to comprehensive uncertainty analysis. Seedrift should not run 3D FWI every frame; use scheduled batches and reduced-order experiments.

## 3. Parameterization and model hierarchy

Candidate forms include radial 1D profiles; layered 1D/2D local crustal models; regional 2D transects; coarse 3D voxel/tetrahedral models for well-covered regions; spherical-harmonic or spectral coefficients for smooth global fields; discontinuity surfaces with uncertain depth; sparse anomaly fields around a reference model; and multi-resolution meshes with local refinement.

Use a hierarchy: global radial model → regional structural domains → local high-resolution patches. Each level has explicit resolution and validity bounds. Upsampling a 1D profile into a visually detailed 3D volume does not create information.

Parameterization determines identifiability. VP, VS, density and interface depth may trade off. Anisotropic models add parameters and require directional/path diversity. Attenuation parameters are often weaker still. Begin with a small parameter set; unlock additional dimensions only when diagnostics show that data can constrain them.

## 4. Resolution, uncertainty and non-uniqueness

Resolution varies with position, direction, depth, frequency, source/receiver distribution and parameter family. A network may resolve a broad crustal boundary but not small-scale mantle heterogeneity. A local station may resolve shallow structure while global deep structure remains prior-dominated.

Represent posterior mean/median and credible intervals; point-spread or resolution kernels; posterior covariance/correlation and trade-offs; checkerboard and synthetic recovery results; model ensemble spread; data coverage/path density; depth/frequency sensitivity; prior-dominated/unresolved regions; and sensitivity to source, receiver, noise and reference-model perturbations.

A checkerboard test alone does not prove resolution. Recovery depends on anomaly shape, amplitude, spacing, noise, geometry and regularization. Include realistic non-checkerboard structures, blind synthetic tests and alternative parameterizations. A 2024 global-resolution framework stresses quantifying and representing resolution/uncertainty, not merely publishing a model.

Bayesian inversion expresses:

\[
p(m\mid d)\propto p(d\mid m)p(m)
\]

where likelihood describes data fit and prior describes admissible models. Linearized Gaussian approximations are useful but can misrepresent uncertainty in nonlinear FWI. A 2026 comparison reports that linearized uncertainty estimates can be substantially less accurate than nonlinear posterior inference, particularly for interpreted quantities such as geological body volumes. Use ensembles or approximate posterior methods where feasible; label linearized intervals as approximations.

Preserve model ensembles when several hypotheses remain plausible.

## 5. Anisotropy and fabric

Anisotropy means wave speed depends on propagation direction and/or polarization. Causes include aligned cracks, mineral lattice-preferred orientation, layering, foliation, flow-induced fabric, stress-aligned fractures, partial-melt films and ice-crystal fabrics. Apparent anisotropy can also arise from unresolved isotropic layering, path averaging, topography or model error.

Parameterizations include radial anisotropy; azimuthal anisotropy with fast direction and strength; transverse isotropy with a symmetry axis; and orthorhombic/general elastic tensors only with unusually rich data. For transversely isotropic media, distinct quasi-P, quasi-SV and quasi-SH responses can be represented through elastic stiffness parameters. Do not expose every coefficient as a free parameter without sufficient geometry.

Observables include shear-wave splitting, Love/Rayleigh dispersion differences, polarization, receiver functions, directional travel-time residuals, converted phases, rotational components and repeated paths. One path measures path-integrated behavior, not a unique local map.

Mars studies report radial anisotropy and layered crustal interpretations, but path-averaged anisotropy is not necessarily local to the lander. A 2026 crustal stratigraphy study reports substantial SH–SV differences in inferred low-velocity layers along source-to-receiver paths, underscoring the distinction between local and path-average structure. A 2026 petrophysical/Bayesian interpretation associates a Martian intracrustal discontinuity near 24 km and a deeper boundary near 38 km with differentiated mafic/ultramafic layers; this compositional interpretation combines seismic and petrological modeling.

On the Moon, impact-fractured regolith, layered crust and thermal history may create anisotropy, but sparse Apollo geometry limits global resolution. On icy worlds, crystal fabric, tidal stress, fracture orientation, brine inclusions and shell flow may dominate. Anisotropy is both a fabric signal and a confounder for isotropic tomography.

## 6. Attenuation, dispersion and scattering

Attenuation is commonly parameterized by quality factor Q. High Q implies weak energy loss per cycle; low Q stronger dissipation. Q may vary with frequency, temperature, pressure, composition, melt, fluids, porosity and deformation mechanism.

Intrinsic attenuation converts seismic energy into heat/internal dissipation. Scattering redistributes coherent energy into other directions/modes. Observed amplitude decay combines intrinsic attenuation, scattering, geometrical spreading, focusing/defocusing, source radiation, site response and instrument effects.

QP and QS need not be identical. Their relation depends on bulk and shear dissipation; avoid hard-coded universal ratios. Attenuation and velocity dispersion are causally linked. A model that changes Q but leaves velocity frequency-independent may be inconsistent over broad bands. Use an appropriate viscoelastic/anelastic constitutive model or state the approximation and frequency range.

Coda decay, spectral ratios, amplitude-distance trends and waveform envelopes constrain effective attenuation, but separating intrinsic and scattering effects is difficult. Use multi-method constraints and report effective Q when separation is not identifiable. Mars coda analyses estimate scattering characteristics from high-quality events; InSight studies suggest substantial shallow-crust scattering/attenuation compared with lunar crust.

The Moon's near-surface scattering zone produces long reverberating trains. Mars shows frequency- and depth-dependent attenuation, with studies indicating weak attenuation in parts of the deep mantle at relevant seismic periods. Icy shells may exhibit temperature-, grain-size-, brine- and fracture-dependent dissipation. Venus high-temperature rheology and Titan's ice/rock/ocean layering imply distinct response regimes.

## 7. Interfaces and 3D geometry

Interfaces may represent crustal layering, Moho-like transitions, mantle phase boundaries, core boundaries, ice-shell/ocean interfaces, porous regolith bases, sediment packages, magma reservoirs or damage zones. A velocity discontinuity is not automatically compositional. Gradual transitions, anisotropic layers and unresolved thin beds can produce similar signatures.

Represent interface hypotheses with posterior depth/roughness, lateral continuity and confidence. Avoid forcing globally continuous shells when data support only regional patches. Terrain affects propagation near craters, basins, ridges, fractures and ice-shell relief. A 2024 Mars impact-crater modeling study explores topography's influence on waveforms, supporting topography-aware forward models where relevant.

A 3D model needs curved planetary geometry, topography/depth datum, body-fixed/local transforms, irregular mesh/voxel addressing, interface surfaces, mesh-quality/numerical-dispersion metrics, regional validity masks and versioned interpolation.

## 8. Source, receiver and model-error coupling

FWI can misattribute source-wavelet errors to structure. Incorrect source location/time, radiation pattern or duration can generate velocity anomalies. Receiver orientation, clock drift, coupling, topography, station relocation and instrument response likewise contaminate inversion.

Joint inversion may estimate selected nuisance parameters, but too much source/receiver freedom can absorb real structural signal. Use calibration events, known artificial impacts, station health telemetry and independent source estimates. Keep separate parameter blocks and priors for body structure; source location/time/mechanism/time function; receiver position/orientation/coupling; instrument response/clock; environmental noise; and numerical/model discrepancy.

Source-independent or receiver-extension methods may help when source/receiver uncertainty matters, but extension parameters must be regularized and reported. Never silently shift a receiver to improve fit without recording the correction as an inferred parameter.

## 9. Joint constraints with other geophysics

Seismic velocity alone does not uniquely determine composition, temperature or melt fraction. Gravity and moment of inertia constrain density/differentiation; tidal deformation and Love numbers constrain elastic structure/dissipation; heat flow and thermal evolution constrain temperature/rheology; magnetic induction/remanence constrain conductivity and crustal history; radar constrains dielectric interfaces and ice layering; geodesy constrains deformation/loading; geochemistry and meteorites constrain plausible compositions; topography/isostasy constrain support and density.

Joint inversion should share physical parameters only through explicit constitutive relations and uncertainty. Do not equate seismic velocity with a unique rock type. Joint evidence narrows admissible compositions but may still leave multiple solutions.

## 10. Comparative planetary reconstruction

**Moon.** Apollo's four-station passive network and artificial impacts enabled major constraints, but geometry and data quality limit global 3D tomography. Lunar seismograms exhibit long reverberating trains associated with near-surface scattering. Apollo data-cleaning research published in 2025 identifies acquisition artifacts and glitches, including a systematic Apollo 14 issue. Historical data quality must be versioned before inversion. Combined Apollo seismic and GRAIL/LLR constraints indicate seismic data principally constrain to around 1,200 km while geodetic data add deeper constraints; a low-velocity zone near the base of the mantle is important in some inferred models. This is joint inference, not seismic-only certainty.

**Mars.** InSight enabled receiver functions, body-wave travel times, surface waves, ambient vibrations and coda analysis. Shallow structure includes low-velocity and fractured layers; a landing-site profile is local, not automatically global. Impact-generated waves provide additional constraints. 2026 work refines Martian crustal stratigraphy and composition using seismic, petrophysical and Bayesian inference. A 2025 study examines weak attenuation in the deep mantle, emphasizing period dependence. Preserve the distinction between observations, path-averaged models and global extrapolations.

**Venus.** No long-lived modern surface seismic network has provided Earth- or InSight-like tomography. High temperature/pressure, atmospheric forcing, lander coupling and short instrument lifetime are major constraints. Future designs may use short-lived distributed stations, long-lived high-temperature sensors, orbital geodesy and atmospheric context. Do not invent a Venus tomography dataset.

**Europa and Enceladus.** Seismic imaging may target ice-shell thickness, fracture networks, ocean interface, basal thermal structure and water-rock interactions. Propagation is complicated by temperature gradients, brines, porosity, anisotropic ice fabrics, tidal stress, ocean loading and complex boundaries. Seismic waves, hydroacoustic signals and plume measurements are distinct channels; joint interpretation may constrain shell/ocean systems. Current work is largely forward theory and mission design, not mature planetary tomography.

**Titan.** An icy shell over a possible ocean and rocky interior invites layered elastic/acoustic modeling. Dense atmosphere creates strong environmental forcing. Surface weather, dunes, lakes/seas and impact structures may influence coupling and source populations. A network could combine seismic, atmospheric, radar and gravity observations, but must not assume a known seismic dataset.

**Small bodies.** Low gravity, irregular shape, granular regolith and impacts produce unusual wavefields. Conventional spherical layered tomography may be inappropriate. Use shape-conforming meshes, contact-network/granular models and global ringing observables. Sparse observations may constrain effective bulk properties, not detailed internal maps.

## 11. Numerical forward modeling

Solver choice must match physics and resolution: ray-based travel times, normal modes, spectral elements, finite differences/elements, discontinuous Galerkin, lattice/particle methods for granular media and reduced-order surrogates. Trade-offs include geometry, dispersion, stability, boundaries and computational cost.

Enforce spatial resolution of the shortest modeled wavelength; stable CFL time step; quantified numerical dispersion/attenuation; non-reflecting boundaries; correct free-surface and fluid-solid boundaries; energy/traction conditions at interfaces; consistent anisotropy/attenuation; calibrated source injection and receiver sampling; and forward/adjoint consistency checks.

Do not use the game renderer's terrain mesh as a seismic solver mesh. Visual terrain, collision terrain and geophysical discretization have different accuracy and update requirements.

## 12. Computational strategy for Seedrift

**Tier 0 — analytical/lookup response:** precomputed travel-time curves, attenuation bands and simple layered transfer functions for routine feedback.

**Tier 1 — reduced-order regional solver:** bounded 2D/axisymmetric or low-order 3D response for selected events and observatories.

**Tier 2 — offline/batch inversion:** regional tomography and limited FWI over selected windows, with strict iteration, mesh and memory budgets.

**Tier 3 — research-grade synthetic experiments:** higher-fidelity solver, hidden-truth comparisons and ensemble tests outside normal gameplay cadence.

A fully resolved global 3D viscoelastic simulation is not a continuous-gameplay task. Use deterministic scheduling, fixed input snapshots, stable source IDs, explicit data cutoffs, versioned solvers and reproducible random seeds. Jobs should be queued, cancellable, resumable and budget-aware. If a budget is exceeded, retain pending state rather than silently truncating results.

## 13. Data contracts and provenance

Recommended entities:
- SeismicModelPrior: body, reference model, provenance, uncertainty and validity.
- SeismicParameterization: parameter names, units, basis, bounds and regularization.
- WaveformDatasetRevision: immutable observations and station/source metadata.
- TravelTimeObservationSet: picks, phases, weights and covariance.
- SensitivityKernelSet: method, frequency, geometry and model version.
- TomographyRun: algorithm, solver, objective, parameters, software version and data cutoff.
- InteriorModelRevision: estimated fields, posterior/ensemble and parent revision.
- ResolutionProduct: kernels, coverage, synthetic tests and resolution masks.
- UncertaintyProduct: posterior intervals, covariance and prior sensitivity.
- AnisotropyModel: symmetry class, axes, parameterization and uncertainty.
- AttenuationModel: Q fields, frequency law, intrinsic/scattering assumptions.
- InterfaceHypothesis: geometry, uncertainty and evidence.
- JointConstraintSet: gravity, geodesy, heat, magnetic, radar and petrological evidence.
- ModelComparison: competing hypotheses, metrics and review outcome.

Every result stores source observations, preprocessing, source/receiver corrections, prior, forward solver, mesh, objective, regularization, convergence history, posterior approximation and analyst decisions. Old models are never destructively overwritten.

## 14. Proposed Seedrift architecture

These are proposed boundaries, not claims about existing runtime classes:
1. PlanetarySeismicModelRegistry — body-specific reference/prior ensembles.
2. SeismicParameterizationService — parameter bases, bounds and units.
3. SeismicForwardModelService — calibrated wave propagation.
4. SeismicSensitivityKernelService — ray/finite-frequency/adjoint sensitivities.
5. SeismicTravelTimeTomographyService — first-order velocity structure.
6. SeismicReceiverFunctionService — converted-phase constraints.
7. SeismicSurfaceWaveInversionService — dispersion and ellipticity.
8. SeismicAmbientNoiseImagingService — correlations, autocorrelation and coda.
9. SeismicFullWaveformInversionService — bounded FWI batches.
10. SeismicSourceReceiverCalibrationService — nuisance parameter estimation.
11. SeismicAnisotropyInversionService — directional elastic structure.
12. SeismicAttenuationInversionService — intrinsic/scattering Q.
13. SeismicInterfaceReconstructionService — discontinuity geometry.
14. SeismicResolutionAnalyzer — sensitivity, coverage and synthetic recovery.
15. SeismicPosteriorEstimator — ensembles and uncertainty.
16. SeismicJointGeophysicsCoordinator — gravity, thermal, magnetic, radar and geodesy.
17. PlanetaryInteriorInterpretationService — conditional petrological/geodynamic interpretation.
18. SeismicModelVersionArchive — immutable revisions and provenance.
19. SeismicInversionScheduler — deterministic resource-bounded jobs.
20. SeismicTruthBenchmarkService — hidden-truth scoring only in controlled experiments.

Existing Seedrift research covers arrays, ambient-noise interferometry, source inference and planetary physics. It does not establish that these tomography services or a research-grade wave solver exist.

## 15. Failure modes and safeguards

| Failure | Risk | Safeguard |
|---|---|---|
| Over-detailed grid for sparse paths | False fine structure | Adaptive parameterization and resolution mask |
| Wrong starting model | Cycle skipping/local minimum | Low-frequency continuation and alternate starts |
| Source wavelet error | Structural artifacts | Calibrated/joint source estimation |
| Station orientation/coupling error | False anisotropy/anomaly | Health/calibration priors |
| Noise treated as attenuation | Biased Q | Separate intrinsic/scattering/site effects |
| Isotropic model in fabric-rich crust | Biased velocity | Compare anisotropic alternatives |
| Q and velocity coupled incorrectly | Biased dispersion | Causal viscoelastic model |
| Checkerboard treated as proof | Overstated resolution | Blind non-checkerboard synthetic tests |
| Linearized uncertainty overtrusted | Understated nonlinear uncertainty | Ensembles/nonlinear posterior |
| Velocity equated with lithology | False composition | Joint petrological/geophysical constraints |
| Global extrapolation from one station | False planetary map | Regional validity masks |
| Model overwritten after reprocessing | Lost reproducibility | Immutable model archive |

## 16. Integrated scenarios

1. A new impact generates known synthetic phases; travel-time tomography updates a local crustal layer while hidden truth remains inaccessible to inference.
2. A single lander uses ambient ellipticity to infer shallow layering; the resolution mask ends at the supported depth.
3. Several stations observe a regional event family; path coverage supports a coarse anomaly but not a global 3D map.
4. A revised source-time function removes a spurious velocity anomaly; both model revisions remain archived.
5. Low-frequency-only data support broad structure but fail to resolve thin layers; boundaries remain unresolved.
6. An anisotropic crust fits Love/Rayleigh dispersion better than an isotropic model; layered-isotropic alternatives remain in the posterior.
7. Coda decay changes seasonally; station noise and coupling are tested before updating intrinsic Q.
8. A high-Q mantle hypothesis is compared with gravity and tidal dissipation; joint inference narrows but does not eliminate alternatives.
9. A crater basin scatters waves; topography-aware modeling changes inferred source-side structure.
10. An icy shell exhibits tidal anisotropy; shell fabric is distinguished from fracture orientation only where path coverage permits.
11. An inversion exceeds compute budget; it pauses with reproducible checkpoint and pending status.
12. A new station increases coverage; uncertainty narrows only in the newly illuminated volume.
13. FWI conflicts with travel-time tomography; model discrepancy and cycle skipping are investigated rather than selecting the sharper image.
14. A global map marks unobserved regions prior-dominated rather than painting confident interpolation.
15. A low-velocity layer has multiple petrological interpretations until gravity/thermal/geochemical evidence is added.
16. A small-body impact produces global ringing; shape-aware effective-medium inversion replaces an inappropriate spherical ray model.

## 17. Future validation strategy

No tests, audits or validation runs are performed for this research document. Future implementation should include forward-solver convergence/dispersion studies; analytical layered-medium benchmarks; adjoint gradient/dot-product checks; synthetic recovery across geometry/noise/parameterization; checkerboard and non-checkerboard resolution tests; blind recovery with posterior coverage scoring; source/receiver perturbation; anisotropic-versus-layered-isotropic discrimination; intrinsic/scattering separation; FWI cycle-skipping and multi-start tests; prior sensitivity; deterministic checkpoint/resume and budget tests; and independent gravity/thermal/geodetic consistency checks.

## 18. Implementation dependency order

1. Coordinate frames, time, station/source and waveform contracts.
2. Body-specific reference models and priors.
3. Instrument/source/receiver calibration and quality metadata.
4. Forward solver verification at limited fidelity.
5. Travel-time and receiver-function inversion.
6. Surface-wave and ambient-noise imaging.
7. Resolution/uncertainty products and immutable model archive.
8. Regional anisotropy where directional paths support it.
9. Effective attenuation; separate intrinsic/scattering only when identifiable.
10. Limited FWI with calibrated source and starting model.
11. 3D interfaces and regional patches where coverage supports them.
12. Joint gravity, tides, heat, magnetism, radar and petrology constraints.
13. Adaptive station placement informed by expected information gain.
14. Deterministic batch scheduling and benchmark comparisons.
15. Higher fidelity only after lower tiers show measurable scientific value.

## 19. Further research pipeline

Connected domains: wave propagation in strongly heterogeneous/fractured/porous media; finite-fault rupture and dynamic source-time functions; normal modes/global free oscillations; planetary core structure and mantle-core boundary constraints; cryoseismic propagation and ice-ocean coupling; seismic-hydrologic and thermo-hydro-mechanical joint inversion; fracture-network anisotropy/permeability; magma/hydrothermal/volatile monitoring; gravity-seismic density-velocity trade-offs; planetary observability and adaptive sensing; assimilation of reconstructed interiors into geological evolution; and archives of changing interiors rather than static maps.

## 20. Selected references

1. Métivier et al. (2026), “A comprehensive review of strategies to mitigate non-convexity in full waveform inversion,” Geophysical Journal International 247(2), ggag376. DOI: 10.1093/gji/ggag376.
2. “Linearized versus nonlinear estimates of uncertainty in full waveform inversion” (2026), Geophysical Journal International. DOI: 10.1093/gji/ggag248.
3. Zaroli (2024), “A concept for the global assessment of tomographic resolution and uncertainty,” Geophysical Journal International 238(2), 992–1012. DOI: 10.1093/gji/ggae178.
4. “Resolution and trade-offs in global anelastic full-waveform inversion” (2024), Geophysical Journal International. DOI: 10.1093/gji/ggad462.
5. “A high-resolution discourse on seismic tomography” (2024), Proceedings of the Royal Society A. DOI: 10.1098/rspa.2024.0955.
6. “The shallow structure of Mars at the InSight landing site from inversion of ambient vibrations” (2021), Nature Communications 12, 6756. DOI: 10.1038/s41467-021-26957-7.
7. “Constraints on the shallow elastic and anelastic structure of Mars from InSight seismic data” (2020), Nature Geoscience. DOI: 10.1038/s41561-020-0536-y.
8. “Marsquake Locations and 1-D Seismic Models for Mars From InSight Data” (2022), Journal of Geophysical Research: Planets. DOI: 10.1029/2021JE007067.
9. “Structure of the Martian Crust Below InSight From Surface Waves and Body Waves Generated by Nearby Meteoroid Impacts” (2023), Geophysical Research Letters. DOI: 10.1029/2023GL104601.
10. “Scattering Attenuation of the Martian Interior through Coda Wave Analysis” (2021), Bulletin of the Seismological Society of America 111(6), 3035–3054. DOI: 10.1785/0120210253.
11. “Internal structure of the Moon inferred from Apollo seismic data and selenodetic data from GRAIL and LLR” (2015), Geophysical Research Letters. DOI: 10.1002/2015GL065335.
12. “Methods for Cleaning Apollo Passive Seismic Data” (2025), Earth and Space Science. DOI: 10.1029/2025EA004710.
13. “Seismic evidence for a melt-depleted lower crust and transcrustal magmatism on Mars” (2026), Nature Astronomy 10, 1301–1308. DOI: 10.1038/s41550-026-02907-5.
14. “Evidence for weak seismic attenuation in Mars’ deep mantle” (2025), Communications Earth & Environment. DOI: 10.1038/s43247-025-02664-9.
15. “A Seismic Crustal Stratigraphy on Mars Constrained by Seismic Waveforms and Receiver Functions” (2026), Bulletin of the Seismological Society of America. DOI: 10.1785/0120260171.

## 21. Final design decisions

- A tomographic model is an observation-derived estimate, never authoritative planetary truth.
- Resolution and uncertainty vary spatially/directionally; display them with the model.
- Begin with coarse, identifiable parameterizations; add 3D detail only where data support it.
- Treat source, receiver, structure, attenuation and anisotropy as coupled but separately versioned parameter blocks.
- Separate intrinsic attenuation from scattering/site response where possible; otherwise report effective attenuation.
- Use FWI selectively after calibration and starting-model quality are adequate.
- Interpret seismic velocities jointly with gravity, thermal, geodetic, magnetic, radar and petrological evidence.
- Preserve competing models, prior sensitivity, processing lineage and revisions.
- Use batch/offline research tiers, not per-frame global inversion.
- Research/design guidance only; no runtime implementation, tests, audits or validation claimed.
