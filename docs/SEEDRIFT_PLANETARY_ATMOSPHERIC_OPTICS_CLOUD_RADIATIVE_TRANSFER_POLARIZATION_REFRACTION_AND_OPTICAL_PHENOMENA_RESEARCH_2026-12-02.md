# Seedrift Research: Planetary Atmospheric Optics, Cloud Radiative Transfer, Polarization, Refraction and Optical Phenomena

**Date:** 2026-12-02  
**Repository:** RamProjector/SRGG  
**Branch:** feature/biome-ground-cover-instancing  
**Status:** Research and proposed architecture only; no runtime implementation.

## Executive synthesis

Planetary atmospheric optics is the coupled transport of electromagnetic radiation through gas, aerosols, clouds, plasma and surfaces. It determines what an observer sees, how solar energy enters and leaves the atmosphere, how the atmosphere heats and cools, and what remote instruments can infer about composition and structure. The visible sky is only one part of the problem: ultraviolet photochemistry, near-infrared molecular windows, thermal infrared emission, microwave opacity, polarization, occultation refraction and transient optical emissions all belong to the same radiative system.

A physically meaningful renderer cannot map “weather type” directly to a sky color. It needs, at minimum, wavelength-dependent gas absorption, molecular scattering, aerosol/cloud extinction and phase functions, illumination geometry, surface reflectance, atmospheric path length and an observer/instrument response. Radiative transfer then supplies both visual appearance and energy fluxes for atmospheric and surface thermal budgets. Optical appearance and climate forcing must share optical properties, but they need not use the same numerical resolution or spectral sampling.

A useful recent computational example is MONKI, a three-dimensional Monte Carlo model for polarized light transfer in planetary atmospheres, published in 2026. It demonstrates how polarization and multiple scattering can be treated in complex 3-D scenes, including a Venus cloud case with sulfuric-acid droplets. Its sophistication is a specialist/offline reference, not a requirement for every real-time frame. <Cite refs={["turn887324search14"]}/>

Other important foundations include line-by-line and correlated-k radiation models designed for Venus- and Mars-like atmospheres; the correlated-k method compresses enormous line spectra into manageable quadrature representations, but introduces assumptions such as spectral-rank correlation across layers. <Cite refs={["turn868763search6","turn868763search10","turn868763search14"]}/>

Planetary differences are dramatic. Martian dust can produce a blue region around the setting Sun because its size-dependent scattering is strongly forward-directed; this is not the same mechanism as Earth's familiar Rayleigh-dominated blue sky. <Cite refs={["turn887324search1","turn887324search6"]}/> Titan's organic haze dominates much of its visible/near-infrared opacity and affects both radiative balance and atmospheric dynamics, while Venus's sulfuric-acid cloud droplets demand composition-specific refractive indices and polarized scattering. <Cite refs={["turn868763search7","turn887324search10","turn887324search14"]}/>

The recommended Seedrift architecture is a shared, wavelength-aware optical-property system feeding multiple consumers: real-time sky/visibility rendering, reduced-order shortwave/longwave climate forcing, sensor simulation and high-fidelity offline radiative transfer. It must preserve the distinction between physical radiation, rendered color, sensor counts, calibrated observations and inferred atmospheric properties.

This document does not claim that the current Seedrift runtime contains a full spectral radiative-transfer solver, polarized light transport, cloud optics engine, atmospheric ray-tracer or physically based planetary sky renderer.

## 1. Scope and boundaries

The domain includes:
- stellar and solar illumination spectra;
- atmospheric gas absorption and emission;
- Rayleigh and molecular scattering;
- aerosol and cloud extinction, absorption and scattering;
- particle size distributions, shapes and complex refractive indices;
- single- and multiple-scattering phase functions;
- polarization and Stokes-vector transfer;
- surface bidirectional reflectance and thermal emission;
- shortwave and longwave energy budgets;
- refraction and curved ray paths;
- halos, coronas, glories, rainbows, crepuscular rays and mirages;
- twilight, airglow, aurora, lightning emission and transient luminous phenomena;
- remote sensing, occultations, spectroscopy and instrument response;
- coupling to atmospheric chemistry, aerosol/cloud microphysics, circulation and climate.

The boundary is broader than the visible sky. A radiative transfer calculation may include surface reflection, atmospheric emission, cloud layers, limb geometry and space-based viewing. The model must identify its spectral range, geometry, boundary conditions and approximation class.

## 2. Radiation quantities and units

Keep spectral radiance, irradiance, actinic flux, spectral flux, photon flux, optical depth, extinction coefficient, absorption coefficient, scattering coefficient, single-scattering albedo, phase function, refractive index and emissivity distinct.

Radiance is directional and is the natural quantity for image formation and many remote sensors. Irradiance integrates incident radiance over a hemisphere and is central to surface/atmospheric energy budgets. Actinic flux weights radiation from all directions and is relevant to photochemistry. A single “light intensity” scalar cannot substitute for all three.

Store spectral coordinates explicitly as wavelength or wavenumber with a declared convention. Convert energy and photon quantities correctly; equal energy per wavelength interval is not equal photon number per interval.

## 3. Radiative transfer equation

The radiative transfer equation describes how radiance changes along a path due to extinction, in-scattering and emission. For a plane-parallel layer, a common form uses optical depth and direction cosine; spherical, 3-D and refractive geometries require different path treatment.

A Seedrift implementation should make the chosen geometry explicit: local plane-parallel column, multi-column regional approximation, spherical limb, or full 3-D transport. Never mix a plane-parallel flux result with a 3-D image as though they had identical assumptions.

## 4. Optical depth and attenuation

Optical depth is the path integral of extinction. Transmission along a direct beam follows exponential attenuation for a purely attenuating path, but scattered radiation can re-enter the observer's line of sight. High optical depth does not imply a black atmosphere: multiple scattering and emission can make an optically thick atmosphere bright or glowing.

Distinguish vertical optical depth from slant optical depth. Near the horizon, path lengths increase, but curvature, refraction and vertical inhomogeneity eventually invalidate a simple secant approximation.

## 5. Molecular absorption and emission

Molecular spectra consist of line and continuum absorption, with pressure broadening, temperature dependence, collision-induced absorption and composition dependence. Thermal emission follows the source function and local thermodynamic state where LTE is valid; non-LTE processes may matter in upper atmospheres and auroral/airglow regions.

Gas opacity should be sourced from versioned spectroscopy databases or validated tables. Do not hardcode a single broad absorption color per gas if spectral sensing or energy balance matters.

## 6. Line-by-line and correlated-k methods

Line-by-line methods resolve individual spectral lines and are valuable for reference calculations, retrievals and specialist studies. They are expensive for global runtime use. Correlated-k methods reorder absorption coefficients within spectral bands and evaluate a smaller number of quadrature points, enabling efficient climate calculations. Their accuracy depends on band construction, mixing rules, pressure/temperature interpolation and vertical correlation assumptions.

Planetary radiation schemes have been developed specifically for Venus- and Mars-like atmospheres, validating line-by-line and correlated-k models against relevant conditions. <Cite refs={["turn868763search6","turn868763search8"]}/>

Recommendation: use a compact correlated-k or precomputed band model for climate forcing, a limited spectral basis for real-time sky rendering, and line-by-line calculations offline for calibration and reference.

## 7. Rayleigh scattering

Rayleigh scattering applies when scatterers are much smaller than the wavelength. Its strong wavelength dependence makes shorter wavelengths scatter more efficiently in many clear atmospheres. Molecular composition and refractivity determine the amplitude and polarization pattern.

Rayleigh scattering is often a major contributor to Earth's blue sky, but it should not be treated as the universal dominant mechanism on hazy or dusty worlds. It also affects twilight color, polarization and remote retrievals.

## 8. Mie and aerosol scattering

Mie theory describes scattering by homogeneous spheres across particle-size regimes, including strong forward scattering for particles comparable to or larger than wavelength. The phase function can be sharply peaked and strongly dependent on size parameter and refractive index.

Aerosol scattering can dominate molecular scattering in dusty, hazy and cloudy atmospheres. NASA's Planetary Spectrum Generator documentation illustrates how molecular Rayleigh and aerosol Mie scattering produce different angular patterns and planetary sky appearances. <Cite refs={["turn868763search3"]}/>

A single isotropic scatter approximation is unsuitable for realistic dust halos, cloud brightness, planetary phase curves or sensor radiometry.

## 9. Non-spherical particles and aggregate morphology

Mineral dust, ice crystals, volcanic ash and organic haze may be non-spherical or aggregate structures. Their scattering can differ substantially from spherical Mie calculations. Options include spheroid/T-matrix methods, discrete dipole approximation, geometric optics, aggregate parameterizations and laboratory-derived phase matrices.

The selected method should follow particle size, shape complexity and required accuracy. A renderer may use fitted phase functions, while offline science uses explicit shape-resolved models.

## 10. Particle size distributions and optical mixing

Optical properties integrate over particle size and composition distributions. Effective radius and effective variance are useful summaries but do not preserve all distribution details. Bimodal distributions, coatings, internal mixtures and fractal aggregates may produce distinct spectra and phase functions.

Do not infer optical properties from aerosol mass alone. Number, size, shape, refractive index and mixing state are required. Keep optical mixing state consistent with the aerosol microphysics domain.

## 11. Complex refractive index and material optics

The complex refractive index contains real and imaginary components: the real part controls refraction and scattering behavior, while the imaginary part represents absorption. Values vary with wavelength, temperature, composition and phase.

Material databases should include water ice, liquid water, sulfuric-acid solutions, CO2 ice, methane/ethane condensates, silicate dust, iron-rich grains, salts and organic haze where applicable. The refractive index of a material must not be assumed constant across all spectral bands.

## 12. Extinction, absorption, scattering and single-scattering albedo

Extinction is the sum of absorption and scattering. Single-scattering albedo is the scattering fraction of extinction. Two aerosols with the same optical depth may have very different thermal and visual effects if their absorption and scattering fractions differ.

Seedrift should store these quantities independently and derive them from particle optical properties and populations. Avoid using a generic “haze density” as a substitute for optical depth and heating.

## 13. Phase functions and angular redistribution

The phase function describes the angular distribution of scattered light. Strong forward scattering creates halos and bright near-source aureoles; backscattering can influence opposition effects and planetary phase curves. Asymmetry parameter g is a useful summary but cannot reproduce all angular structure.

For image rendering, sample a fitted phase function or lookup table. For climate transfer, use a compatible angular approximation such as delta-Eddington or multi-stream treatment. Ensure that the optical-property dataset identifies which approximation generated it.

## 14. Multiple scattering

Photons can scatter repeatedly before absorption or escape. Multiple scattering is important in optically thick clouds, hazes and dense atmospheres, and changes both radiance and polarization. Single-scattering approximations can fail dramatically at high optical depth.

Discrete-ordinate, adding-doubling, Monte Carlo and spherical-harmonic methods provide different accuracy/cost tradeoffs. A 2026 three-dimensional Monte Carlo polarized-light simulator (MONKI) is a contemporary example for complex planetary atmospheres. <Cite refs={["turn887324search14"]}/>

Runtime should not attempt unrestricted photon tracing. Use precomputed or reduced multiple-scattering solutions, with specialist Monte Carlo used for validation and offline products.

## 15. Polarization and Stokes parameters

Polarized radiation is represented by Stokes parameters I, Q, U and V. Scattering matrices transform polarization as radiation propagates and interacts with particles. Linear polarization can reveal particle size, shape, composition and scattering geometry; circular polarization can arise in more complex interactions.

A color-only sky model cannot reproduce polarization-dependent observations, glories or polarimetric retrievals. Preserve the full Stokes vector when the sensor or scientific question requires it.

## 16. Polarization by molecules, aerosols and clouds

Molecular scattering produces characteristic polarization patterns that depend on scattering angle. Aerosol and cloud polarization depends on particle phase, size, shape and refractive index. Venus cloud polarization has historically constrained sulfuric-acid droplet properties; modern polarized Monte Carlo modeling demonstrates the value of treating these effects in three dimensions. <Cite refs={["turn887324search10","turn887324search14"]}/>

For real-time visuals, a compact polarization approximation may be sufficient. For scientific sensor simulation, use phase matrices and instrument Mueller matrices.

## 17. Cloud optical properties

Cloud optical behavior depends on condensate phase, particle size distribution, shape, optical depth, vertical profile and overlap. Liquid droplets, hexagonal ice crystals, CO2 ice clouds, sulfuric-acid droplets and hydrocarbon clouds require distinct material optical constants and particle models.

Cloud fraction alone does not determine brightness or radiative forcing. Two clouds with identical geometric coverage may differ in optical thickness, absorption, scattering and thermal emission.

## 18. Cloud overlap and vertical structure

Cloud layers may overlap randomly, maximally or through correlated structures. Vertical overlap assumptions affect column transmission and flux. Thin cirrus-like layers above thick clouds can alter reflected shortwave radiation and outgoing longwave radiation.

Represent vertical cloud structure and overlap assumptions explicitly. A single regional cloud-opacity scalar cannot support limb observations or layered radiative heating.

## 19. Shortwave and longwave radiative budgets

Shortwave transfer covers incoming stellar radiation and reflected components; longwave transfer covers thermal emission from atmosphere and surface. Their coupling determines heating rates, surface energy, atmospheric stability and climate feedback.

Radiative heating/cooling should be computed as flux convergence, with energy conservation between atmospheric layers and surface. Rendering exposure and artistic tone mapping must never feed back into physical energy budgets.

## 20. Radiative-convective equilibrium and climate coupling

Radiative transfer couples to convection, circulation, clouds, surface albedo and composition. A radiative-convective model can estimate vertical temperature structure, but it does not replace 3-D circulation or cloud-resolving dynamics. Aerosols may heat one atmospheric layer while cooling another and can alter circulation through vertical heating gradients.

Seedrift should use a multi-timescale coupling: radiation updates energy tendencies on a physically chosen cadence; atmospheric dynamics responds through its own stable integration. Do not add radiative energy as an untracked temperature offset.

## 21. Surface reflectance and bidirectional reflectance

Surface appearance depends on wavelength, incidence angle, viewing angle, roughness, grain size, mineralogy, porosity, frost and shadowing. BRDF models describe directional reflectance; rough surfaces can show opposition effects, forward/backscatter asymmetry and polarization.

Surface albedo should be spectrally and angularly defined where climate or sensor fidelity requires it. A single RGB albedo is only a display approximation.

## 22. Thermal emission and emissivity

Surface and atmospheric thermal emission depend on temperature, emissivity and wavelength. Kirchhoff's law links absorptivity and emissivity under appropriate equilibrium conditions. Thermal infrared sensors observe emitted radiance mixed with reflected solar radiation and atmospheric absorption/emission.

Avoid treating thermal infrared images as direct temperature maps without emissivity and atmospheric correction.

## 23. Atmospheric refraction and refractive index profiles

Refractive index varies with density, composition, wavelength and temperature. Gradients bend light rays, affecting apparent positions, horizon geometry, occultation timing and remote sensing paths. Planetary ray-tracing research shows that refraction can create a refractive boundary that limits transit observations of deep atmospheric layers. <Cite refs={["turn868763search1","turn868763search2","turn868763search4"]}/>

For Seedrift, ray bending should be computed from the same atmospheric state that controls pressure, temperature and composition. Refraction is not a post-processing screen warp independent of weather.

## 24. Mirages and ducting

Vertical refractivity gradients can produce superior/inferior mirages, looming, looming inversions and atmospheric ducting. Temperature inversions and density structure determine the ray path. These phenomena are geometry- and observer-dependent and should emerge from ray tracing or a physically grounded approximation.

Do not add a generic heat-shimmer effect everywhere. Its strength and direction should depend on thermal gradients and optical path.

## 25. Halos, coronas, glories and rainbows

Halos arise from refraction/reflection through ice crystals with specific orientations and shapes; coronas arise from diffraction by small droplets or particles; glories involve backscattering and wave effects; rainbows arise from refraction, internal reflection and dispersion in droplets. These effects are not interchangeable particle halos.

A planetary atmosphere can produce analogous phenomena only if the relevant condensate phase, particle geometry and refractive properties exist. Non-water condensates may create different angular features.

## 26. Crepuscular rays and twilight

Crepuscular rays are geometric illumination paths made visible by spatially varying scattering and occlusion. Twilight depends on solar depression angle, atmospheric height, aerosol vertical distribution, planetary curvature and multiple scattering. High-altitude dust can extend twilight well after sunset.

NASA observations show Martian twilight and dust-dependent sunset colors; Curiosity has also imaged crepuscular rays through clouds. <Cite refs={["turn887324search1","turn887324search2"]}/>

A twilight model must include illumination of elevated atmospheric layers after the surface enters darkness.

## 27. Planetary sky color: Earth

Earth's clear-sky color is often dominated by molecular scattering, while aerosols, humidity, clouds, ozone and surface reflection modify the spectrum. The observed color depends on solar elevation, viewing direction, altitude and observer adaptation. Human-perceived color is not identical to spectral radiance.

A renderer should derive color from spectral radiance integrated through an observer response, then apply display color management.

## 28. Planetary sky color: Mars

Mars's dust has optical properties that produce a different sky and sunset from Earth's. Fine dust preferentially scatters blue light forward near the solar direction, creating the characteristic blue region around the setting Sun while the broader sky can appear yellow-orange. <Cite refs={["turn887324search0","turn887324search1","turn887324search6"]}/>

NASA also notes that dust loading changes sunset brightness and twilight structure; the sky is not a fixed red gradient. <Cite refs={["turn887324search7","turn887324search9"]}/>

The visual model should use dust optical depth, size distribution and phase function, not a planet-specific hardcoded color palette.

## 29. Planetary sky and haze: Titan

Titan's organic haze scatters sunlight and methane absorbs at selected wavelengths. Cassini/Huygens radiative transfer analyses found the atmosphere optically thick in much of the visible/near infrared, with only a small fraction of incident solar radiation reaching the surface in the modeled conditions. <Cite refs={["turn868763search5"]}/>

Haze particles extend from near the surface to the ionosphere and affect radiative balance: they can cool the surface and heat the stratosphere while participating in chemistry and cloud nucleation. <Cite refs={["turn868763search7","turn868763search9"]}/>

Titan therefore needs vertically resolved haze opacity and spectral methane windows, not merely an orange color filter.

## 30. Venus cloud optics

Venus's bright cloud decks are dominated by sulfuric-acid solution droplets and unknown UV absorbers. Their refractive indices, concentration, size distribution and vertical structure determine polarization and scattering. Laboratory optical constants of sulfuric-acid solutions have been used to interpret polarized solar radiation reflected by Venus clouds. <Cite refs={["turn887324search10"]}/>

The 2026 MONKI demonstration uses a Venus cloud layer from 50 to 70 km with sulfuric-acid droplets and polarized transfer, illustrating a modern 3-D treatment. <Cite refs={["turn887324search14"]}/>

A Venus model must include strong multiple scattering and spectral absorbers, and must not assume water clouds.

## 31. Giant planets and ice giants

Jupiter and Saturn have methane/ammonia absorption bands and vertically structured cloud decks. Recent VLT/MUSE analysis uses visible methane and ammonia bands to constrain cloud-top pressure and ammonia abundance, and finds that simple assumptions about pure ammonia-ice cloud composition are inadequate. <Cite refs={["turn887324search13"]}/>

Uranus and Neptune require methane absorption, hazes, ice-cloud candidates and high-altitude aerosol layers. Deep pressure-temperature profiles and wavelength-dependent gas opacity are essential to interpret their colors and spectra.

## 32. Exoplanet transmission, reflection and emission spectra

Transmission spectra sample starlight filtered through a limb; reflection spectra sample scattered stellar light; emission spectra sample thermal radiation. Refraction, clouds, hazes and stellar contamination can mask or mimic molecular features. High-altitude aerosols can flatten spectral features and bias abundance retrievals.

The observable is instrument-integrated and geometry-dependent, not a direct atmospheric composition vector. Model star, planet, phase, limb, instrument bandpass and noise.

## 33. Airglow, aurora and transient optical emission

Airglow is emission from upper-atmospheric chemical and photophysical processes; aurora results from energetic charged-particle precipitation and atmospheric excitation/ionization; lightning and electrical discharges produce transient emission. These sources have distinct spectra, spatial patterns and time behavior.

Do not render all night-side light as a uniform emissive sky. Tie it to chemistry, plasma precipitation, magnetic geometry or discharge events, with appropriate energy sources.

## 34. Optical effects of volcanic plumes and dust storms

Volcanic aerosols and ash alter scattering, absorption and twilight. Dust storms can change direct solar flux, diffuse illumination, surface heating and sensor visibility. Plume optical depth depends on particle size, composition, vertical distribution and aging.

The same aerosol population should inform atmosphere radiative forcing, visibility, sensor observations and visual rendering, while each consumer may use a different approximation.

## 35. Visibility, contrast and atmospheric perspective

Visibility depends on path-integrated extinction and in-scattering, target-background contrast, illumination and observer adaptation. A distant object can fade toward the airlight color; near-surface dust and fog produce local visibility limits. Wavelength-dependent visibility affects sensors differently from human vision.

Do not equate gameplay draw distance with physical visibility. Keep rendering culling and scientific optical extinction separate.

## 36. Camera and instrument response

Cameras measure photon/electron counts after optics, filters, detector quantum efficiency, exposure, gain, saturation, point-spread function, read noise and calibration. Human-eye appearance requires cone response, adaptation and color matching; scientific camera RGB values do not directly equal human color.

Sensor simulation should integrate spectral radiance through the instrument response and then apply detector noise and calibration. Preserve raw counts and calibrated radiance separately.

## 37. Remote sensing and retrieval

Radiance spectra and polarization can constrain temperature, gas abundance, aerosol size, cloud altitude and surface properties. Retrieval is an inverse problem and can be non-unique: cloud opacity can trade off against gas abundance, particle size and surface albedo. Prior assumptions and instrument response strongly influence inferred state.

Store retrieval products with covariance, posterior distributions or uncertainty intervals, model version and data provenance. Never overwrite the simulated physical state with a retrieved estimate.

## 38. Occultation and limb sounding

Solar/stellar occultations and limb observations provide long slant paths and sensitivity to vertical structure. Refraction and extinction alter the ray path and signal. In dense atmospheres, a refractive boundary can prevent probing lower layers even when the instrument is otherwise sensitive. <Cite refs={["turn868763search1","turn868763search4"]}/>

Use spherical geometry and ray tracing for limb/occultation observations; plane-parallel approximations are insufficient near the limb.

## 39. Numerical methods and solver selection

Candidate methods:
- line-by-line spectral integration;
- correlated-k and band models;
- two-stream and multi-stream discrete ordinates;
- delta-Eddington scaling;
- adding-doubling;
- Monte Carlo photon transport;
- polarized vector radiative transfer;
- spherical/3-D ray tracing;
- geometric optics for large particles;
- Mie/T-matrix/discrete dipole particle optics;
- precomputed lookup tables and reduced-order bases.

Choose method by optical depth, geometry, spectral detail, polarization, particle shape and runtime budget. Validate reduced methods against a higher-fidelity reference over the parameter domain where they will be used.

## 40. Proposed Seedrift architecture

A shared optical property layer should be independent of any one renderer. It supplies consistent gas/aerosol/cloud/surface optics to:
- real-time sky and atmospheric visibility;
- reduced climate radiation;
- camera and instrument simulation;
- scientific remote sensing;
- high-fidelity offline reference solvers.

The system should reuse atmospheric composition and state from the current AtmosphereController and research interfaces for aerosol/cloud properties. It should not create a second atmosphere state authority.

## 41. Proposed logical services

Proposals only; not verified runtime components:
1. SpectralBandRegistry
2. GasSpectroscopyDatabase
3. MolecularAbsorptionService
4. GasEmissionService
5. CollisionInducedAbsorptionService
6. RayleighScatteringService
7. AerosolOpticalPropertyService
8. ParticleRefractiveIndexRegistry
9. ParticleSizeOpticsIntegrator
10. MieScatteringLookupService
11. NonsphericalParticleOpticsService
12. AggregateScatteringService
13. CloudOpticalPropertyService
14. IceCrystalOpticsService
15. SurfaceBRDFService
16. SurfaceThermalEmissionService
17. OpticalDepthIntegrator
18. PhaseFunctionRegistry
19. MultipleScatteringApproximationService
20. PolarizedRadiativeTransferService
21. ShortwaveFluxService
22. LongwaveFluxService
23. RadiativeHeatingRateService
24. RadiativeConvectiveCouplingService
25. AtmosphericRefractionService
26. CurvedRayTracingService
27. TwilightIlluminationService
28. HaloAndOpticalPhenomenaService
29. AirglowAuroraEmissionService
30. VolcanicPlumeOpticsService
31. AtmosphericVisibilityService
32. SpectralSkyRadianceService
33. ObserverColorResponseService
34. CameraInstrumentResponseService
35. RadianceObservationOperator
36. OccultationForwardModel
37. PolarimetricObservationOperator
38. AtmosphericOpticsPlanetProfile
39. OpticalUncertaintyService
40. OpticalEnergyConservationLedger
41. RadiativeTransferScheduler
42. OpticalProvenanceRegistry
43. RadiativeModelValidationCorpus
44. OpticalLookupTableCache
45. ReducedOrderRadiationService
46. HighFidelityRadiationBridge

## 42. Data contracts

**SpectralBand:** wavelength/wavenumber bounds, quadrature nodes, units, spectral resolution, opacity database version and validity domain.

**GasOpticalState:** species, pressure, temperature, mixing ratio, line/continuum opacity, emission source and uncertainty.

**ParticleOptics:** material/phase, complex refractive index, size/shape distribution, extinction/scattering/absorption efficiencies, phase matrix and source version.

**CloudOpticalColumn:** condensate phase, vertical profile, optical depth, effective radius/variance, shape model, overlap assumption and uncertainty.

**SurfaceOptics:** spectral BRDF, emissivity, roughness, composition, temperature, geometry and calibration.

**RadiationField:** spectral radiance/irradiance/actinic flux, direction, location, time, Stokes vector, source and uncertainty.

**OpticalPath:** ray geometry, refractive profile, optical depth, path length, scattering events and boundary interactions.

**InstrumentObservation:** instrument ID, bandpass, point-spread function, detector response, exposure, raw counts, calibration and noise.

**RadiativeFluxLedger:** layer, incoming/outgoing shortwave/longwave flux, absorption, scattering, emission, surface exchange and residual.

## 43. Conservation and coupling requirements

- Energy entering or leaving each atmospheric layer must balance radiative flux divergence, absorption/emission and coupled energy terms.
- Scattering redistributes photon direction and polarization but does not create energy.
- Absorption transfers radiative energy to matter; thermal emission transfers energy back to radiation.
- Surface reflection and emission must obey the selected BRDF/emissivity and energy boundary conditions.
- Optical properties must derive from the same aerosol/cloud population used by microphysics.
- Rendering exposure, tone mapping and artistic color grading must never alter physical radiative flux.
- Observation operators may transform physical radiance into sensor counts but cannot modify the atmosphere.
- Refraction changes path geometry and light time; it does not create or destroy radiative energy.
- Spectral integration must conserve units and account for wavelength/wavenumber Jacobians.

## 44. Safeguards and failure modes

1. Do not map weather labels directly to fixed sky colors.
2. Keep radiance, irradiance, actinic flux and photon flux distinct.
3. Declare wavelength versus wavenumber conventions.
4. Preserve spectral units and integration Jacobians.
5. Keep optical depth distinct from extinction coefficient.
6. Keep absorption and scattering coefficients separate.
7. Do not assume high optical depth means a black atmosphere.
8. Include in-scattering and multiple scattering where required.
9. Use gas-specific spectroscopy and temperature/pressure dependence.
10. Do not hardcode one broad opacity tint per gas for scientific use.
11. Preserve line-by-line versus correlated-k assumptions.
12. Validate correlated-k bands over their intended thermodynamic domain.
13. Do not assume perfect vertical spectral correlation without documenting it.
14. Use Rayleigh scattering only in its particle-size regime.
15. Do not assume Rayleigh dominates dusty/hazy planetary skies.
16. Use Mie theory only for appropriate spherical homogeneous particles.
17. Provide non-spherical and aggregate alternatives.
18. Integrate optical properties over distributions, not just mean radius.
19. Preserve aerosol mixing state and coatings.
20. Use wavelength-dependent complex refractive indices.
21. Distinguish extinction, absorption, scattering and single-scattering albedo.
22. Preserve angular phase functions; asymmetry parameter alone is incomplete.
23. Use phase matrices when polarization matters.
24. Track all Stokes components required by the instrument or science case.
25. Distinguish cloud fraction from cloud optical depth.
26. Preserve condensate phase and composition.
27. Model vertical cloud layers and overlap assumptions.
28. Separate shortwave and longwave energy budgets.
29. Couple radiative heating through flux convergence, not arbitrary temperature offsets.
30. Never feed tone mapping or exposure back into physical energy.
31. Use surface BRDF/emissivity rather than one RGB albedo for science.
32. Include thermal emission and atmospheric correction in IR sensor models.
33. Compute refraction from actual refractivity profiles.
34. Use spherical ray paths for limb and occultation geometry.
35. Do not use a generic screen warp for physical mirages.
36. Generate halos/rainbows only when relevant particle geometry and phase exist.
37. Treat twilight as elevated-layer illumination after surface sunset.
38. Model Mars dust optical properties rather than hardcoded red sky.
39. Model Titan haze and methane windows spectrally.
40. Model Venus sulfuric-acid cloud optics rather than water clouds.
41. Use pressure-dependent gas opacity for giant planets.
42. Separate airglow, aurora, lightning and reflected starlight.
43. Keep instrument counts distinct from calibrated radiance.
44. Preserve point-spread function, bandpass, saturation and noise.
45. Keep retrieval/inference separate from simulated truth.
46. Preserve uncertainty and provenance for optical constants and spectroscopy.
47. Bound runtime spectral bands and angular quadrature.
48. Use cached/precomputed tables with versioned validity ranges.
49. Keep high-fidelity Monte Carlo and line-by-line solvers in specialist/offline tiers.
50. Validate reduced approximations against reference calculations without silently extrapolating.
51. Couple aerosol/cloud optical changes to the same physical population.
52. Keep radiative energy ledgers closed across atmosphere and surface.
53. Avoid double counting reflected and emitted radiation.
54. Record observation geometry, illumination and local time.
55. Separate rendering culling from atmospheric extinction and visibility.
56. Make all planet profiles composition- and pressure-aware.

## 45. Integrated scenarios

1. Clear Earth-like sky with Rayleigh-dominated scattering and solar-angle-dependent polarization.
2. Earth-like aerosol haze modifies sky color and direct/diffuse solar flux.
3. High cloud layer changes outgoing longwave and reflected shortwave budgets.
4. Thin cirrus above a thick cloud deck changes vertical radiative heating.
5. Mars dust creates a blue forward-scattering region near sunset.
6. A global Martian dust storm dims the Sun and changes surface energy input.
7. Elevated Martian dust sustains twilight after local sunset.
8. Dust optical depth changes rover camera visibility and sensor counts.
9. Titan haze absorbs/scatters visible and near-IR light while methane creates spectral windows.
10. Titan haze heating/cooling alters vertical thermal structure.
11. Venus sulfuric-acid droplets produce polarized multiple-scattered sunlight.
12. Venus UV absorber changes spectral radiance without being mistaken for cloud water.
13. Jupiter methane/ammonia bands constrain cloud-top pressure.
14. Saturn's layered clouds alter visible color and infrared emission.
15. Neptune methane absorption changes disk color and reflected spectrum.
16. CO2 ice clouds produce distinct scattering and thermal effects on a cold planet.
17. Hydrocarbon clouds on Titan produce optical halos unlike terrestrial water clouds.
18. Volcanic ash plume creates a high-altitude twilight veil.
19. A volcanic aerosol layer changes both climate forcing and optical appearance.
20. A thermal inversion creates a superior mirage near a horizon.
21. Refractive bending shifts the apparent position of a star during occultation.
22. A dense exoplanet atmosphere forms a refractive boundary that limits transit probing.
23. Ice crystals generate a halo under appropriate solar geometry.
24. Liquid droplets create a corona with a size-dependent angular radius.
25. A rain shaft creates rainbow geometry with observer-dependent location.
26. Aurora produces narrow-band upper-atmospheric emission.
27. Airglow persists on the night side with chemistry-dependent brightness.
28. Lightning discharge produces a brief broadband optical flash.
29. Polarimetric camera measures a sky pattern different from RGB camera output.
30. Camera saturation clips a bright cloud while physical radiance remains valid.
31. A retrieval confuses cloud opacity with gas abundance and reports a broad posterior.
32. Correlated-k model is compared against line-by-line reference in a Venus-like atmosphere.
33. Multiple-scattering Monte Carlo reference is compared with a two-stream climate approximation.
34. Surface albedo changes with wavelength and viewing angle, altering both remote spectra and climate forcing.
35. A dust deposition event changes the surface BRDF and subsequent observations.
36. Optical properties change after aerosol aging/coating and must update through shared microphysics state.

## 46. Implementation order and resource tiers

**Tier 0 — optical contracts:** units, spectral bands, radiance/flux distinction, versioned optical constants, provenance and energy ledger.

**Tier 1 — reduced visual optics:** solar spectrum approximation, gas/aerosol extinction, phase-function lookup, sky radiance integration and camera color response.

**Tier 2 — reduced climate coupling:** shortwave/longwave bands, layer fluxes, surface exchange and bounded radiative heating.

**Tier 3 — cloud/aerosol specialization:** size-distribution optics, phase-specific cloud properties, vertical overlap and dust/haze optical depth.

**Tier 4 — refraction and observations:** curved ray tracing, twilight, occultation, camera/sensor operators and visibility.

**Tier 5 — polarized and high-fidelity models:** Stokes transfer, non-spherical particle scattering, 3-D multiple scattering and line-by-line spectroscopy.

The current runtime has simplified regional atmosphere, cloud-water and weather state. A practical initial step is to consume its existing temperature, pressure, composition, cloud and wind samples through a read-only optical interface. The optics system must not create a parallel atmosphere authority or attempt expensive spectral solves every rendered frame.

## 47. Open research questions

- Which spectral bands provide the best balance between visual fidelity and climate forcing for Seedrift's target worlds?
- How should correlated-k tables be mixed when composition varies sharply between layers?
- Which particle-optics approximation is sufficient for irregular mineral dust and fractal organic haze?
- How should optical properties evolve as aerosols age, coat, aggregate or change phase?
- Which polarization effects are important enough to represent in runtime versus sensor-only models?
- How can cloud overlap and sub-grid heterogeneity be represented without excessive cost?
- What is the minimal physically meaningful refraction model for local horizon effects?
- How should surface BRDF and thermal emissivity connect to procedural terrain materials?
- How can sensor observations be rendered without confusing display color with calibrated science data?
- What optical datasets are available for exotic condensates, salts and cryogenic phases?
- How should auroral and airglow spectra couple to Seedrift's plasma/chemistry research?
- Which reduced radiative model can support stable coupling to the existing regional atmosphere timestep?

## 48. Research synthesis and Seedrift recommendation

Planetary optics should be treated as a shared physical layer, not a cosmetic sky shader. The same gas, aerosol, cloud and surface properties that determine visual appearance also determine radiative energy exchange and scientific observables. The architecture should therefore separate physical optical properties from the numerical methods and presentation systems that consume them.

The strongest design is a multi-fidelity hierarchy: spectral lookup and phase-function models for real-time rendering; reduced shortwave/longwave flux models for climate; curved-ray and instrument operators for observations; and line-by-line, polarized Monte Carlo and shape-resolved particle optics for offline reference. Planet profiles must change gas spectroscopy, condensate phases, aerosol optics, pressure regimes and illumination geometry. Observations and rendered colors must remain distinct from physical state.

## 49. Current runtime status and scope boundary

This document does not claim that Seedrift currently implements full spectral radiative transfer, correlated-k radiation, Mie/T-matrix particle optics, polarized Stokes transfer, multiple-scattering cloud solvers, atmospheric ray tracing, physically based halos/rainbows, airglow/aurora spectra or scientific camera response.

Existing atmosphere and weather behavior remains a simplified regional gas/wind/cloud-water model. The proposed optical layer should consume that state through contracts and remain separate from rendering tone mapping. No runtime code was changed.

## Selected references

1. “MONKI: a three-dimensional Monte Carlo simulator for transfer of polarised light in planetary atmospheres” (2026), *Geoscientific Model Development*. https://gmd.copernicus.org/articles/19/9677/2026/
2. Takahashi et al. (2023), “Development of a Line-by-Line and a Correlated k-Distribution Radiation Models for Planetary Atmospheres,” *Journal of the Meteorological Society of Japan*. https://doi.org/10.2151/jmsj.2023-003
3. “Evaluating and improving the treatment of gases in radiation schemes: CKDMIP” (2020), *Geoscientific Model Development*. https://doi.org/10.5194/gmd-13-6501-2020
4. NASA Goddard Planetary Spectrum Generator, atmospheric scattering and aerosol documentation. https://psg.gsfc.nasa.gov/helpatm.php/data/surfaces/apps/mars
5. Griffith et al. (2012), “Radiative transfer analyses of Titan’s tropical atmosphere,” *Icarus*. https://doi.org/10.1016/j.icarus.2011.11.034
6. “Titan's atmosphere and climate” (2017), *Journal of Geophysical Research: Planets*. https://doi.org/10.1002/2016JE005240
7. Palmer & Williams (1975), “Optical Constants of Sulfuric Acid; Application to the Clouds of Venus,” *Applied Optics*. https://doi.org/10.1364/AO.14.000208
8. NASA, “What Do Sunrises and Sunsets Look Like on Mars?” https://science.nasa.gov/solar-system/planets/mars/what-does-a-sunrise-sunset-look-like-on-mars/
9. NASA, “Color Variations in the Sky at Sunset.” https://science.nasa.gov/resource/color-variations-in-the-sky-at-sunset/
10. “Analytical ray-tracing in planetary atmospheres” (2019), *Astronomy & Astrophysics*. https://doi.org/10.1051/0004-6361/201834962
11. “Refraction in planetary atmospheres: improved analytical expressions and comparison with a new ray-tracing algorithm” (2015), *MNRAS*. https://doi.org/10.1093/mnras/stv1078
12. “Clouds and Ammonia in the Atmospheres of Jupiter and Saturn Determined From a Band-Depth Analysis of VLT/MUSE Observations” (2025), *JGR: Planets*. https://doi.org/10.1029/2024JE008622
13. “Dual Origin of Aerosols in Titan's Detached Haze Layer” (2011), *The Astrophysical Journal Letters*. https://doi.org/10.1088/2041-8205/741/2/l32
14. “Aerosols optical properties in Titan’s detached haze layer before the equinox” (2017), *Icarus*. https://doi.org/10.1016/j.icarus.2017.03.026
15. “Refraction in planetary atmospheres” (NASA overview of spacecraft signal bending and occultation). https://science.nasa.gov/learn/basics-of-space-flight/chapter6-6/

---
**Completion:** Research and proposed architecture documented. No runtime code changed; no tests, audits, benchmarks or gameplay validation performed.
