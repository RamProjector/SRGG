# Seedrift Research: Planetary Radiation Physics, Nuclear Processes, Isotopes, Radiolysis and Radiation-Driven Environmental Evolution

**Date:** 2026-12-02  
**Scope:** Comprehensive scientific research and proposed architecture only  
**Target:** Planetary interiors, atmospheres, magnetospheres, surfaces, subsurfaces, oceans, regolith, chemistry and biospheres  
**Engine context:** Godot 4.3, Compatibility renderer

## Executive synthesis

Radiation is a family of energy-transport and matter-interaction processes, not a single environmental damage scalar. Planetary environments receive energetic photons, charged particles and neutral particles from stellar, galactic, trapped, atmospheric, radioactive and nuclear sources. Their interactions create ionization, excitation, displacement damage, nuclear reactions, secondary particle cascades, heating, sputtering, radiolysis, chemical alteration, isotope production and biological stress.

The central architecture recommendation is a **source-to-transport-to-interaction-to-response hierarchy**:

1. **Source models** describe stellar energetic particle events, galactic cosmic rays, trapped radiation belts, energetic neutral atoms, ultraviolet/X-ray photons, radionuclides and local nuclear sources.
2. **Transport models** account for magnetic access, atmospheric column mass, topography, material composition, depth, geometry, shielding and secondary cascades.
3. **Interaction models** describe energy deposition, ionization, excitation, nuclear reactions, displacement, sputtering, radiolysis and isotope production.
4. **Response models** translate deposited energy into heat, chemical species, material damage, atmospheric change, ecological stress or instrument effects.
5. **Observation/inference models** represent detector response, calibration, sampling, uncertainty and inverse interpretation.
6. **Long-term evolution models** integrate radionuclide decay, radiogenic heating, isotope inventories, erosion, burial, resurfacing, chemical transport and biological adaptation on distinct timescales.

A single scalar such as radiation level cannot represent particle species, energy spectra, dose, dose rate, linear energy transfer, depth-dependent secondaries, chemical yields or ecological response. It may be useful as a deliberately coarse user-facing hazard indicator, but it must be derived from a richer state and never substituted for that state.

Radiation exposure is strongly body- and location-dependent. Mars provides a useful caution: atmospheric column depth varies with elevation, and regolith shielding can reduce some primary components while producing secondary neutrons. A simplistic assumption that "more shielding always means less radiation" is unsafe. Likewise, irradiation of water ice can create and trap molecular oxygen and ozone; these products can be transported and participate in ocean-world redox chemistry, but their production does not demonstrate life.

For Seedrift, a practical architecture should begin with deterministic source spectra or bounded event distributions, material- and depth-dependent response tables, explicit energy and species ledgers, and slow radionuclide inventories. Detailed Monte Carlo particle transport, nuclear reaction networks, track-structure chemistry and radiation damage cascades should be offline research capabilities until a specific gameplay or scientific question justifies them. This document proposes a design; it does not claim these solvers currently exist.

## 1. Radiation domain and terminology

Radiation includes electromagnetic radiation and energetic particles. Ionizing radiation carries sufficient energy to remove electrons or create ionization in matter; non-ionizing radiation can still heat, excite or drive photochemistry. The relevant distinctions include:
- Photon radiation: radio, microwave, infrared, visible, ultraviolet, X-ray and gamma-ray bands.
- Charged particles: electrons, positrons, protons, alpha particles and heavier ions.
- Neutral particles: neutrons, energetic neutral atoms and secondary neutral products.
- Cosmic radiation: galactic cosmic rays (GCR), solar energetic particles (SEP) and secondary cascades.
- Trapped populations: energetic particles confined by planetary magnetic fields.
- Radioactivity: spontaneous nuclear decay and associated emissions.
- Cosmogenic products: nuclides created by cosmic-ray interactions.
- Radiogenic energy: energy released by radioactive decay and deposited locally or transported by emitted particles.

Radiation field, particle fluence, absorbed dose, dose equivalent, effective dose, dose rate, energy deposition, chemical yield and biological effect are different quantities. They are not interchangeable.

## 2. Sources: galactic cosmic rays

GCR are high-energy nuclei arriving from outside the heliosphere. Protons dominate numerically, with helium and heavier nuclei contributing important high-charge, high-energy interactions. Their spectra extend over broad energy ranges and are modulated by heliospheric magnetic fields and solar activity.

GCR are persistent rather than isolated storm events, but their flux and spectrum vary over the solar cycle and with heliospheric conditions. The NOAA Space Weather Prediction Center describes the solar-cycle modulation and the role of magnetic shielding in the terrestrial environment. [NOAA SWPC: Galactic Cosmic Rays](https://www.spaceweather.gov/phenomena/galactic-cosmic-rays).

For planetary simulation, store a differential spectrum by particle species and energy, together with modulation state and uncertainty. A constant flux is only a coarse scenario assumption.

## 3. Sources: solar energetic particles and stellar events

SEP events are transient populations accelerated during solar eruptions and associated processes. They can produce rapid increases in proton and ion flux, with event spectra, anisotropy, duration and composition varying substantially.

A source model should include:
- Event onset, rise, peak and decay.
- Differential fluence and flux by species and energy.
- Directionality and pitch-angle distribution.
- Event duration and temporal profile.
- Associated flare/CME context where known.
- Heliospheric propagation and uncertainty.
- Planetary magnetic access and atmospheric response.

Do not infer local surface dose from a solar flare label alone. Particle energy, spectrum, magnetic geometry, atmosphere and surface composition determine the local result.

For exoplanet and young-star settings, the stellar particle environment may differ radically from the present Sun. Keep stellar activity and particle spectra as body/system-specific parameters rather than reusing Earth's modern forcing.

## 4. Trapped radiation belts and magnetospheric access

Magnetospheres can trap energetic electrons, protons and ions in radiation belts. Particle populations evolve through radial transport, wave-particle interactions, pitch-angle scattering, atmospheric precipitation, magnetopause losses and moon/plasma interactions.

A planetary radiation environment must distinguish:
- External incoming GCR and SEP.
- Trapped magnetospheric populations.
- Precipitating particles.
- Energetic neutral atoms.
- Local secondary particles generated in atmospheres and surfaces.

The presence of an intrinsic magnetic field does not imply uniform protection. Magnetic topology, latitude, altitude, particle rigidity, field variability and access through cusps or open field lines all matter.

## 5. Photon radiation and photochemistry

UV, X-ray and gamma-ray photons interact through absorption, scattering, excitation and ionization. Their penetration and chemical effects depend on wavelength, atmospheric composition, optical depth, material opacity and geometry.

Photochemical processes overlap with radiation chemistry but should not be collapsed into one category. Photons can initiate electronic excitation and bond-breaking pathways without producing the same track structure as heavy charged particles. Use wavelength-resolved photolysis cross sections and quantum yields where the science requires them.

## 6. Nuclear interactions and secondary particle cascades

High-energy particles interact with atmospheric and solid target nuclei. Processes include ionization, excitation, elastic and inelastic scattering, spallation, fragmentation, neutron production, capture and activation. Primary particles can generate cascades of secondary protons, neutrons, photons, electrons, muons and nuclear fragments.

The local field is therefore not simply the incident spectrum attenuated by a scalar shielding factor. Secondary production depends on:
- Projectile species and energy.
- Target elemental/isotopic composition.
- Density and material thickness.
- Geometry and incidence angle.
- Nuclear interaction cross sections.
- Secondary transport and energy loss.

NASA space-radiation transport work emphasizes the complexity of mixed particle fields and secondary particles generated when radiation interacts with planetary atmospheres and surfaces. [NASA NTRS: Advances in Space Radiation Physics and Transport](https://ntrs.nasa.gov/citations/20200002751).

## 7. Atmospheric shielding and column mass

Atmospheric protection depends primarily on overlying mass column, composition and particle energy, not surface pressure alone as an isolated number. Elevation, weather-independent atmospheric structure, seasonal mass redistribution and atmospheric composition affect the cascade.

Mars illustrates the strong influence of elevation and atmospheric thickness. A study of Mars radiation at different elevations and regolith depths found that atmospheric and subsurface shielding alter the particle mixture, with secondary neutrons contributing significantly and dose metrics varying non-monotonically with depth. [Mars radiation environment across elevations and depths](https://doi.org/10.1029/2021JE007157).

Seedrift should exchange atmospheric column mass and composition with radiation transport, not merely a biome or altitude category.

## 8. Regolith, rock, ice and water shielding

Shielding depends on elemental composition, density, hydrogen content, thickness, porosity and geometry. Hydrogen-rich materials can moderate neutrons effectively, but high-energy cascades and secondary production complicate the response.

A Mars study comparing subsurface compositions found that water-rich regolith can provide different shielding behavior from dry rock and that the optimal depth depends on material composition. [Subsurface Radiation Environment of Mars](https://doi.org/10.1029/2019JE006246).

Avoid a universal "shielding depth" property. A material response table should be indexed by incident spectrum, particle species, energy, composition, density and depth. Shielding should be evaluated for the target quantity: dose, neutron flux, organics preservation, electronics upset or chemical production.

## 9. Dose, fluence and biological weighting

Core quantities:
- Fluence: particles crossing unit area.
- Flux: fluence per unit time.
- Absorbed dose: energy imparted per unit mass, measured in gray (Gy).
- Dose equivalent: absorbed dose weighted by radiation quality, commonly expressed in sievert (Sv).
- Effective dose: tissue-weighted radiation protection quantity defined for human exposure contexts.
- Dose rate: dose per unit time.
- Linear energy transfer (LET): energy deposited per unit track length, with dependence on particle and medium.

Effective dose is a human radiation-protection construct; it should not be repurposed as a universal alien-organism or ecosystem damage metric. For simulated organisms, define explicit response functions for cell type, life stage, repair capacity, oxygenation, shielding, dose rate and exposure history.

## 10. Dose rate, fractionation and temporal exposure

Equal cumulative absorbed dose does not guarantee equal biological or chemical effect. Dose rate, pulse duration, repair between events, oxygen availability, temperature and track structure matter.

A prolonged low-rate exposure may permit repair or radical recombination differently from a short intense event. Acute SEP events and long-term GCR exposure should therefore remain separate exposure histories even when integrated energy deposition is similar.

Use event histories and rolling exposure windows. Do not reduce all exposures to a single cumulative total unless the response model explicitly justifies it.

## 11. LET, track structure and microdosimetry

Heavy ions create dense ionization tracks with localized chemical and biological effects. Electrons and protons often distribute energy differently. Track structure determines local radical concentrations, clustered DNA damage and nanoscale chemistry.

Microdosimetry concerns energy deposition in microscopic volumes. It is important when average macroscopic dose fails to predict cell-scale effects. For gameplay-scale ecology, use validated response tables or mechanistic abstractions rather than simulating individual ionization tracks.

## 12. Radiation damage in solids

Energetic particles can displace atoms, create vacancies and interstitials, generate defect clusters, amorphize crystalline materials, implant species, sputter surfaces and alter optical/electrical properties.

Damage depends on:
- Particle energy and mass.
- Displacement threshold energy.
- Target crystal structure and composition.
- Temperature and defect mobility.
- Annealing and healing rates.
- Dose rate and irradiation history.
- Surface erosion and burial.

Do not treat material damage as a monotonic "health" bar. Defects may accumulate, migrate, recombine or anneal; irradiation can change conductivity, color, strength, permeability and chemical reactivity.

## 13. Sputtering, implantation and surface evolution

Energetic particles can eject surface atoms and molecules (sputtering), implant incident species, desorb volatiles and alter surface composition. Sputtering contributes to tenuous exospheres and surface erosion on airless bodies and icy moons.

Sputter yields depend on species, energy, incidence angle, target composition, temperature, surface binding energy and irradiation history. Track both removed material and released gas/ions; otherwise surface mass and exosphere budgets will diverge.

## 14. Radiolysis: primary chemistry

Radiolysis is chemical transformation caused by ionizing radiation. In water and ice it can produce reactive radicals and molecular products, including hydrogen, oxygen-bearing species and oxidants. The reaction network depends on phase, temperature, impurity content, radiation type, energy deposition density and timescale.

Radiolysis is not synonymous with photolysis, thermal chemistry or ordinary redox reactions. It has distinct initiation pathways and often produces highly non-equilibrium intermediates.

Represent the chain as energy deposition → primary excitation/ionization → radical formation → spur/track chemistry → stable products → diffusion, trapping, desorption or subsequent reaction.

## 15. Radiolysis of water ice

Irradiated water ice can produce H2 and O2, with some products trapped in the ice. Laboratory work on porous water-ice regolith exposed to electrons confirms production and retention behavior relevant to icy moons and comets. [Electron-induced radiolysis of water ice](https://doi.org/10.1029/2024JE008393).

A 2026 laboratory study reports production and storage of oxygen and ozone in irradiated ice regolith, with implications for Ganymede-like surface chemistry. [Ozone production by electron irradiation of regolith ice](https://doi.org/10.1029/2025JE009431).

Seedrift should model surface radiolysis as a spatially shallow process unless transport, gardening or ice-shell exchange moves products deeper.

## 16. Peroxides, oxidants and non-equilibrium oxygen chemistry

Radiation can create O2, O3, H2O2 and other oxidizing species from water-rich ice and mixed materials. Product abundance depends on irradiation spectrum, temperature, porosity, impurities, recombination, sputtering and trapping.

A 2026 laboratory study of ionized CO2-water clusters identifies pathways for oxygen-oxygen bond formation and peroxide-related chemistry on icy surfaces. [Radiation-driven chemistry on icy moons](https://als.lbl.gov/scientists-unveil-radiation-driven-chemistry-on-icy-moons/).

Do not assume all oxidants survive indefinitely or reach the ocean. Their fate depends on diffusion, irradiation destruction, thermal decomposition, chemical consumption, burial and ice tectonics.

## 17. Radiolytic hydrogen and reductant supply

Water radiolysis can generate molecular hydrogen, a potential electron donor for subsurface chemistry. Hydrogen may be consumed by abiotic reactions, mineral catalysis or microbial metabolism, or lost through transport and escape.

Radiolytic H2 supply is controlled by deposited energy, water availability, product yields, recombination, transport and competing sinks. It must be coupled to chemical and biological ledgers rather than treated as free energy.

## 18. Icy moon redox coupling and habitability

Surface irradiation may generate oxidants, while water-rock reactions and hydrothermal systems may supply reductants. Ocean circulation and ice-shell exchange determine whether these chemically disequilibrated reservoirs meet.

A 2026 synthesis of habitable ocean chemistry discusses oxidant production at Europa's surface, possible transport through ice, and the importance of seafloor contact and circulation in balancing oxidants and reductants. [The chemistry of habitable oceans in the Solar System](https://doi.org/10.1038/s41467-026-74955-4).

Important distinction: a chemical energy source is not evidence of metabolism. Habitability requires availability, persistence, transport, kinetics and environmental compatibility; life detection requires independent evidence.

## 19. Radiolysis beyond water

Radiation chemistry also affects CO2, CO, methane, ammonia, nitrogen-bearing species, sulfur compounds, salts, organics and mineral surfaces. Products depend on phase and mixture composition. Titan-like hydrocarbon/nitrogen systems differ substantially from pure water ice.

Use reaction networks with explicit species, stoichiometry, rate coefficients, phase and energy dependence. Where data are sparse, encode uncertainty and avoid asserting precise product yields.

## 20. Organic molecule destruction and preservation

Ionizing radiation can fragment, oxidize, cross-link or polymerize organic compounds. Net preservation depends on production, burial, shielding, exposure duration, mineral association, temperature and chemical environment.

A Mars shallow-subsurface modeling study estimated substantial long-term cosmic-ray degradation of organics near the surface, illustrating why depth and exposure age matter for biosignature preservation. [Pavlov et al., 2012](https://doi.org/10.1029/2012GL052166).

For Seedrift, organic preservation should be a balance of synthesis, transport, burial, irradiation damage, oxidation, thermal alteration and erosion—not a single decay timer.

## 21. Radiation and atmospheric chemistry

Energetic particles ionize and dissociate atmospheric molecules, producing ion chemistry, radicals, excited states and secondary UV emission. Consequences include changes to ozone, nitrogen oxides, hydrocarbons, sulfur chemistry, haze and ionospheric composition.

Particle precipitation and cosmic-ray cascades should feed a species-resolved chemistry interface. The chemistry depends on atmospheric composition, pressure, temperature, altitude and particle energy.

## 22. Atmospheric escape, sputtering and volatile loss

Energetic particles can contribute to atmospheric escape through ion pickup, sputtering, dissociative recombination and other pathways. Escape depends on magnetic topology, exobase conditions, composition, stellar wind and gravitational binding.

Radiation-induced chemistry and particle escape may change atmospheric isotope ratios. Track species-resolved mass loss and isotope fractionation where relevant; do not represent escape as uniform atmosphere thinning.

## 23. Radiogenic isotopes and decay law

For a parent nuclide with decay constant λ, the remaining parent inventory follows:

\[
N(t)=N_0 e^{-\lambda t}, \qquad t_{1/2}=\frac{\ln 2}{\lambda}
\]

Daughter production depends on decay branches, branching ratios and whether the daughter is stable or radioactive. Decay is stochastic at the individual nucleus level but predictable statistically for large populations.

A nuclide registry should contain parent/daughter relationships, half-life, decay modes, branching fractions, emitted particle spectra, decay energy and uncertainty.

## 24. Short-lived radionuclides and early differentiation

Short-lived radionuclides such as 26Al and 60Fe were important during early Solar System evolution because their decay occurred while planetesimals and protoplanets were accreting and differentiating. Their influence depends on initial abundance, formation time, accretion duration, size, porosity and thermal transport.

The National Academies planetary science strategy describes the roles of short-lived 26Al/60Fe and long-lived U, Th and K systems in early planetary heating and differentiation. [Origins, Worlds, and Life](https://www.nationalacademies.org/read/26522/chapter/8).

A late-accreting body may have retained much less short-lived radionuclide heat than an early-formed body. Seedrift's planetary histories should encode formation chronology rather than assign identical initial radiogenic heating.

## 25. Long-lived radionuclides and planetary heat budgets

Long-lived heat-producing nuclides include 238U, 235U, 232Th and 40K. Their decay contributes to mantle and crustal heat budgets over geological timescales. Radiogenic heating interacts with secular cooling, latent heat, tidal dissipation, chemical differentiation and mantle convection.

The heat production model should calculate isotope inventory and decay energy, then distribute deposited heat according to where nuclides reside. Do not add radiogenic heat as an independent arbitrary temperature increment.

## 26. Radiogenic heating and interior evolution

Radiogenic heating influences melt production, mantle viscosity, convection, volcanism, crustal growth, core heat flow, dynamo sustainability and thermal evolution. Partitioning of U, Th and K between mantle and crust changes spatial heat production.

Use coupled thermal evolution with:
- Isotope inventories.
- Decay energy and neutrino losses.
- Partition coefficients.
- Melting and extraction.
- Thermal conductivity and heat capacity.
- Convective transport.
- Latent heat and phase changes.
- Surface heat loss and boundary conditions.

Radiogenic energy must be accounted once. Energy carried away by neutrinos or escaping particles is not locally deposited heat.

## 27. Isotope systems and planetary chronology

Radiometric dating uses parent/daughter systems and isotope ratios to infer ages or event timing. Examples include U-Pb, Pb-Pb, Rb-Sr, Sm-Nd, Lu-Hf, K-Ar/Ar-Ar and extinct radionuclide systems such as Hf-W and Al-Mg.

No single chronometer dates every material or process. Mineral closure, inheritance, alteration, open-system behavior, mixing and analytical uncertainty affect interpretation. A 2025 review of early Solar System chronology highlights the challenge of matching analytical precision with accuracy and resolving heterogeneous source reservoirs. [Recent progress in early Solar System chronology](https://doi.org/10.1093/nsr/nwaf281).

## 28. Cosmogenic nuclides and exposure history

Cosmic-ray interactions produce cosmogenic nuclides through spallation, neutron capture and related reactions. These nuclides can constrain exposure ages, burial, erosion, surface residence and impact gardening.

Cosmogenic nuclide techniques require production-rate calibration, shielding corrections, target chemistry, erosion and inheritance assumptions. A review outlines their use in exposure and burial dating and denudation reconstruction. [Cosmogenic nuclide techniques](https://doi.org/10.1038/s43586-022-00096-9).

Do not equate a cosmogenic isotope concentration with age without a production/decay/transport model.

## 29. Isotope fractionation and mass balance

Isotope ratios can change through radioactive decay, kinetic/equilibrium fractionation, evaporation, condensation, diffusion, biological uptake, phase changes and nuclear spallation. Mass-dependent and mass-independent effects carry different information.

Maintain isotope-resolved inventories when isotope ratios matter. Elemental abundance alone cannot reconstruct isotope chronology or fractionation.

## 30. Nuclear heat versus chemical heat

Radioactive decay, chemical oxidation, tidal dissipation, friction, latent heat and sensible heat are distinct energy sources. They may interact, but they should not be conflated. Radiogenic heat originates in nuclear mass-energy changes; chemical energy derives from changes in chemical free energy.

Use explicit energy-source categories and transfer ledgers. This prevents double counting when geochemical and thermal subsystems exchange energy.

## 31. Radiation effects on biological systems

Ionizing radiation can damage DNA, proteins, membranes and metabolic machinery through direct ionization and indirect reactive oxygen species. Effects depend on species, cell architecture, genome organization, repair, antioxidant systems, pigmentation, dormancy, water content, oxygen, temperature and dose rate.

A 2025 review describes diverse radiotolerance mechanisms and cautions that extreme tolerance may evolve as a correlated response to other environmental stresses. [Extraordinary variation in radiation tolerance](https://doi.org/10.1093/jhered/esaf039).

## 32. DNA damage, repair and genome stability

Damage includes base modifications, single- and double-strand breaks, cross-links, clustered lesions and oxidative damage. Repair mechanisms include base-excision repair, nucleotide-excision repair, homologous recombination, non-homologous end joining, photoreactivation and specialized stress responses.

Repair is not perfect. Misrepair, mutation, cell-cycle arrest, apoptosis or loss of viability can occur. A biological model should represent repair capacity and failure probability rather than deterministic immunity thresholds.

## 33. Antioxidants, pigments and protective proteins

Radiation-tolerant organisms may use antioxidant systems, pigments, protective proteins, DNA-binding proteins, protein repair and macromolecular stabilization. The relative importance is species-specific.

A 2026 review of radiation-resistant microbes discusses DNA repair, protective pigments and antioxidant defenses in microbial extremophiles. [Radiation-Resistant Microbes: Pioneers for Life Beyond Earth](https://doi.org/10.1007/s00284-026-04945-8).

Avoid copying one extremophile's mechanisms into every organism. Treat traits as heritable, costly, context-dependent adaptations with trade-offs.

## 34. Ecological and evolutionary effects

Radiation can alter survival, mutation, reproduction, dormancy, community composition and ecological interactions. Yet observed community patterns are confounded by temperature, dryness, salinity, nutrient supply, habitat structure and other stressors.

At ecosystem scale, radiation exposure should influence demographic rates through species-specific response curves and exposure histories. Mutation is not synonymous with beneficial adaptation; most damage is neutral or harmful, and selection acts on heritable variation over generations.

## 35. Dormancy, spores and protected microhabitats

Dormancy and spores can reduce metabolic activity and alter exposure sensitivity, but protection varies. Mineral pores, ice, water, sediments, caves and subsurface habitats provide shielding that depends on depth and composition.

Model microhabitat shielding separately from organism physiology. A dormant organism can still accumulate damage, and reactivation can expose latent injury or repair limitations.

## 36. Radiation effects on instruments and electronics

Energetic particles can cause single-event upsets, latchup, displacement damage, charging, degradation and sensor noise. Effects depend on semiconductor technology, shielding, energy spectrum, geometry and operating state.

Instrument simulation should include radiation-induced noise and faults separately from environmental measurement. A sensor fault must not be mistaken for a real planetary event.

## 37. Radiation detection and observability

Different instruments measure different aspects:
- Dosimeters: absorbed dose or related response.
- Particle telescopes: species/energy/direction distributions.
- Neutron detectors: neutron flux and spectra.
- Gamma-ray spectrometers: gamma emissions and elemental signatures.
- X-ray/UV instruments: photon spectra.
- Mass spectrometers: chemical/isotopic composition of sampled material.
- Isotope-ratio mass spectrometers: isotope abundance ratios.
- Thermometers and heat-flow probes: thermal response, not direct decay rates.

Calibration, dead time, energy thresholds, geometry, background, saturation and detector material response are essential. Keep raw counts separate from reconstructed flux and inferred source composition.

## 38. Inverse problems and uncertainty

Radiation and isotope inversions can be non-unique. Similar measured dose rates may arise from different particle spectra, shielding compositions and geometries. Similar isotope ratios may arise from different mixing, fractionation, exposure and closure histories.

Preserve priors, forward models, response functions, calibration, uncertainty, covariance, alternatives, residuals and model versions. Do not promote a best-fit inversion to physical truth without an explicit assimilation process.

## 39. Numerical methods and computational tiers

Method families:
- Analytical attenuation and response functions for simple regimes.
- Deterministic Boltzmann transport and discrete ordinates.
- Monte Carlo particle transport for complex geometry and secondary cascades.
- Nuclear reaction network solvers.
- Track-structure and radiation chemistry models.
- Isotope inventory and decay network solvers.
- Thermal evolution and geochemical transport coupling.
- Population/demographic models for ecological response.

Monte Carlo methods need statistical convergence and uncertainty estimates. Deterministic transport needs angular/energy discretization and numerical stability. Chemistry networks can be stiff and require positivity-preserving integration. Isotope solvers must conserve parent/daughter inventories across decay chains and material transfers.

## 40. Multi-scale and multi-rate coupling

Radiation tracks evolve over extremely short times; chemical radicals evolve over short-to-intermediate times; organismal responses may span minutes to generations; radionuclide heating and isotope chronology span millions to billions of years.

Do not force these into one global timestep. Use:
- Precomputed response tables for particle/material interactions.
- Event-driven high-dose episodes.
- Local chemistry submodels.
- Slow ecological exposure accumulators.
- Long-term isotope/thermal evolution.
- Conservative exchanges between timescales.

## 41. Planetary comparative cases

**Earth:** atmosphere and intrinsic magnetosphere strongly modify particle access; cosmic-ray cascades, natural radioactivity, cosmogenic nuclides and radiation ecology vary by altitude, latitude and geology.

**Mars:** thin atmosphere and lack of a global intrinsic dipole permit significant GCR/SEP exposure; depth, elevation and regolith chemistry control secondaries and organic preservation.

**Moon:** airless surface exposed to solar particles and GCR; regolith records exposure and produces secondary particles; local shielding and solar events matter.

**Mercury:** strong solar forcing, weak atmospheric shielding and magnetic geometry produce complex surface space-weathering conditions.

**Venus:** dense atmosphere provides substantial column shielding at the surface, while upper-atmosphere radiation and chemistry remain important.

**Jupiter's moons:** strong trapped-particle environments process icy surfaces; Europa and Ganymede accumulate radiolytic oxidants and other products, while local plasma exposure varies spatially.

**Saturn's moons:** radiation environment varies with magnetospheric location; Enceladus plume chemistry and surface processing connect to subsurface reservoirs.

**Titan:** thick atmosphere shields the surface from many charged particles, while cosmic rays and atmospheric chemistry remain relevant; hydrocarbon/nitrogen radiolysis differs from water ice.

**Ceres and other dwarf planets:** radionuclide and tidal histories may sustain or extinguish internal oceans; surface radiation and exogenic processing alter organics.

**Comets and small bodies:** cosmic-ray exposure, solar irradiation, short-lived radionuclide heating during formation, volatile loss and impact gardening shape material histories.

**Exoplanets:** stellar activity, atmosphere, magnetic fields and orbital environment create radiation regimes that may be unlike any Solar System analogue.

## 42. Proposed Seedrift logical services

1. RadiationSourceRegistry — GCR, SEP, trapped particles, photons and radionuclides.
2. StellarParticleForcingService — event spectra and long-term stellar activity.
3. GalacticCosmicRayService — modulated background spectra.
4. MagnetosphericRadiationService — trapped populations and precipitation.
5. AtmosphericRadiationTransportService — column-mass and composition-dependent transport.
6. RegolithRadiationTransportService — depth, density, composition and geometry.
7. SecondaryCascadeService — secondary neutrons, photons, electrons and fragments.
8. RadiationDoseService — fluence, dose, dose rate and LET summaries.
9. NuclearInteractionService — cross sections, spallation and activation.
10. RadiolysisChemistryService — radicals, products, yields and trapping.
11. IceRadiationChemistryService — phase-dependent ice chemistry.
12. SurfaceSputteringService — erosion, implantation and exosphere source terms.
13. OrganicPreservationService — production, destruction, burial and exposure.
14. AtmosphericRadiationChemistryService — ionization and particle-driven reactions.
15. RadionuclideInventoryService — parent/daughter inventories and decay.
16. RadiogenicHeatService — local deposited decay energy.
17. IsotopeChronologyService — age inference and closure models.
18. CosmogenicNuclideService — exposure, burial and erosion tracers.
19. IsotopeFractionationService — isotope-resolved transfers and fractionation.
20. MaterialRadiationDamageService — defects, annealing and property evolution.
21. BiologicalRadiationResponseService — species-specific damage/repair.
22. EcologicalExposureService — population and community-level exposure histories.
23. RadiationInstrumentService — detector response, noise and fault models.
24. RadiationObservationOperatorRegistry — synthetic observations.
25. RadiationInferenceService — source, shielding and isotope inversion.
26. RadiationEnergyLedger — deposited, escaped and stored energy.
27. NuclearSpeciesLedger — parent/daughter and reaction products.
28. RadiationArchiveService — provenance, spectra, observations and model lineage.
29. MultiRateRadiationScheduler — bounded cross-timescale updates.
30. RadiationResourceGovernor — particle, energy-bin, chemistry and Monte Carlo budgets.

These are logical capabilities, not a recommendation to create 30 autoloads. Keep domain ownership explicit and combine services into a small number of managers/resources where appropriate.

## 43. Data contracts

**Radiation source:** source_id, source_class, species, differential_spectrum, time_profile, directionality, epoch, modulation, uncertainty, coordinate_frame and provenance.

**Particle transport sample:** location, depth, overburden_mass, target_composition, particle_species, energy_bins, angular_bins, flux, secondary_components, uncertainty and solver_version.

**Dose result:** absorbed_dose, dose_rate, LET_distribution, quality_factor_model, target_material, target_geometry, integration_window and uncertainty. Human effective-dose fields must be explicitly typed as human protection metrics.

**Material response:** material_id, elemental/isotopic composition, density, phase, displacement_thresholds, interaction_coefficients, sputter_yields, shielding_response, temperature_range and source.

**Radiolysis state:** phase, species_inventory, radical_yields, stable_products, trapped_fraction, desorption_flux, temperature, dose_history, reaction_network_version and uncertainty.

**Radionuclide inventory:** nuclide_id, parent_id, daughter_id, atom_count or molar_inventory, decay_constant, branches, decay_energy, emitted_spectra, host_phase and provenance.

**Isotope observation:** sample_id, isotope_system, measured_ratios, analytical_uncertainty, standards, blank/correction, closure assumptions, alteration flags and chain of custody.

**Biological exposure:** organism_taxon, life_stage, habitat_shielding, dose_history, dose_rate, radiation_quality, repair_traits, oxygenation, temperature and response uncertainty.

**Instrument observation:** detector_id, raw_counts, energy_channels, geometry, dead_time, calibration, background, saturation, timestamp and processing lineage.

Every contract states units, time basis, coordinate frame, missingness, uncertainty, validity domain and version.

## 44. Conservation, inference and safety safeguards

1. Preserve particle species and energy spectra until a justified reduction is applied.
2. Distinguish source flux, transported flux and locally deposited energy.
3. Track primary and secondary particle contributions separately.
4. Include nuclear secondaries in shielding calculations where relevant.
5. Do not assume more material always reduces every radiation metric.
6. Use composition- and geometry-dependent transport.
7. Distinguish absorbed dose from dose equivalent and effective dose.
8. Do not apply human effective-dose weighting to alien biology.
9. Track dose rate and exposure history, not cumulative dose alone.
10. Preserve LET or radiation-quality information when response depends on track structure.
11. Keep photon photochemistry distinct from particle radiolysis.
12. Account for energy escaping in neutrinos and particles.
13. Do not double-count radiogenic heat and decay energy.
14. Preserve isotope parent/daughter mass balance.
15. Respect branching ratios and decay chains.
16. Distinguish short-lived from long-lived radionuclide inventories.
17. Tie initial radionuclide abundance to formation chronology.
18. Track elemental partitioning during melting and differentiation.
19. Preserve isotope fractionation and open-system effects.
20. Do not infer sample age from isotope ratio without closure and alteration assumptions.
21. Include cosmogenic production, decay, erosion, burial and inheritance.
22. Track sputtered mass into exosphere/space reservoirs.
23. Keep radiolysis product yields phase-, temperature- and spectrum-dependent.
24. Track radical recombination and product trapping.
25. Do not assume all surface oxidants reach a subsurface ocean.
26. Do not equate oxidant production with biological activity.
27. Couple radiolytic reductants and oxidants to explicit chemical sinks.
28. Preserve organic synthesis, destruction, burial and erosion as separate processes.
29. Use body-specific atmospheric and magnetic shielding.
30. Include topographic column-mass variations where they matter.
31. Do not treat one Mars depth result as universal for all planets.
32. Model dose-rate and repair effects in organism-specific response.
33. Do not assume radioresistance is free of fitness trade-offs.
34. Separate individual organism response from population-level selection.
35. Preserve habitat shielding separately from intrinsic biological tolerance.
36. Include radiation-induced instrument faults and detector response.
37. Keep raw counts distinct from reconstructed spectra.
38. Preserve calibration, dead time, background and saturation flags.
39. Quantify Monte Carlo sampling uncertainty.
40. Verify positivity and conservation in transport and chemistry solvers.
41. Bound energy bins, particle histories and reaction-network size.
42. Use multi-rate scheduling rather than one global radiation timestep.
43. Preserve model versions, cross sections and material-property provenance.
44. Separate observations, inferred exposure and authoritative physical state.
45. Keep uncertain mechanisms marked as hypotheses rather than facts.

## 45. Integrated scenarios

1. A solar energetic particle event raises surface and subsurface dose on an airless moon.
2. GCR flux changes with heliospheric modulation over a stellar cycle.
3. A magnetosphere traps particles and creates a latitude-dependent radiation belt hazard.
4. A planetary atmosphere attenuates primary particles while generating secondary neutrons.
5. A high-altitude Martian region receives a different radiation spectrum from a low crater.
6. Hydrogen-rich regolith changes neutron transport and organic preservation.
7. A shielding layer reduces heavy-ion dose but increases a secondary neutron component.
8. Europa's irradiated ice accumulates oxygen and ozone in a shallow regolith layer.
9. Surface radiolytic oxidants are buried and transported through ice-shell recycling.
10. Enceladus surface radiolysis supplies a smaller oxidant flux than a more strongly irradiated Jovian moon.
11. A subsurface ocean receives oxidants while hydrothermal reactions supply reductants.
12. A radiolytic hydrogen flux supports abiotic chemical synthesis but is consumed by competing sinks.
13. A cosmic-ray exposure history degrades near-surface organics while deeper buried material is preserved.
14. A radionuclide-rich early planetesimal heats, melts and differentiates before short-lived isotopes decay.
15. A late-accreting body retains less 26Al heat and remains more primitive.
16. Long-lived U-Th-K decay sustains mantle heat and affects volcanic activity over geological time.
17. Crustal extraction changes the spatial distribution of radiogenic heat production.
18. Cosmogenic isotope concentrations record exposure and burial interrupted by impact gardening.
19. A sample's apparent isotope age is biased by open-system alteration and is flagged as ambiguous.
20. Radiation damages an instrument detector and creates a false transient that is rejected through instrument-health inference.
21. A microbial population with strong repair and antioxidant traits survives a radiation pulse but incurs a growth trade-off.
22. Dormant spores accumulate damage and repair it imperfectly after reactivation.
23. A radiation event changes atmospheric ion chemistry and produces secondary haze.
24. A Monte Carlo transport run exceeds its particle budget and returns bounded uncertainty rather than an unqualified result.

## 46. Resource tiers and implementation dependency order

**Tier 0 — Existing/simple deterministic runtime:** coarse radiation exposure categories driven by body, altitude, local shielding and event schedules. These are gameplay abstractions, not particle transport.

**Tier 1 — Reduced-order physical response:** precomputed spectra/response tables, depth-dependent material attenuation, radiolysis yield tables, isotope inventories and radiogenic heat.

**Tier 2 — Bounded regional solvers:** deterministic transport for selected species/energy bins, atmospheric secondary production, local chemistry and ecological response.

**Tier 3 — Offline research:** Monte Carlo particle transport, nuclear reaction networks, track-structure radiolysis, isotope inversion and detailed biological damage models.

**Tier 4 — Planetary evolution/HPC:** coupled stellar activity, magnetospheric transport, global radiation chemistry, radionuclide thermal evolution and ensemble uncertainty analysis.

Recommended dependency order:
1. Define units, species, energy bins, source classes and time bases.
2. Build body-specific source and modulation data.
3. Define atmospheric column and material shielding contracts.
4. Add primary/secondary transport response for one selected environment.
5. Add dose and energy deposition ledgers.
6. Add material and ice radiolysis response tables.
7. Add isotope inventories and decay-energy accounting.
8. Add cosmogenic production and exposure history.
9. Add atmosphere, ocean and subsurface chemical exchange.
10. Add organism-specific damage/repair and ecological response.
11. Add instrument response and radiation fault models.
12. Add inversion and uncertainty provenance.
13. Expand to Monte Carlo/nuclear chemistry research tiers only where justified.

## 47. Evaluation plan (not performed)

When implementation is explicitly authorized, evaluate:
- Analytic exponential decay and branching-chain inventory conservation.
- Energy deposited versus energy carried away by escaping particles.
- Benchmark spectra and attenuation in simple slabs and spheres.
- Secondary neutron and photon production against validated transport references.
- Atmospheric column-mass and elevation sensitivity.
- Material-composition and hydrogen-content shielding response.
- Depth profiles and geometry convergence.
- Radiolysis yield and temperature/phase response against laboratory data.
- Product trapping, desorption and recombination.
- Parent/daughter isotope ratio and open-system test cases.
- Cosmogenic production/decay/erosion/burial scenarios.
- Organic degradation versus burial depth and exposure time.
- Biological dose-rate/fractionation response sensitivity.
- Detector dead-time, saturation, noise and particle-event response.
- Monte Carlo statistical convergence and reproducibility.
- Multi-rate coupling stability and deterministic scheduling.

This is a proposed evaluation plan only. No tests, audits, benchmarks or runtime validations are claimed.

## 48. Open research questions

- Which stellar particle spectra and event distributions are appropriate for each planetary system?
- How should GCR modulation be represented for young active stars and exoplanets?
- Which secondary particle components dominate different planetary materials?
- How can reduced-order shielding preserve important spectral changes?
- Which ice radiolysis yields transfer reliably from laboratory samples to natural porous regolith?
- How do temperature, salinity, impurities and radiation dose alter product retention?
- What transport rates connect surface oxidants to subsurface oceans?
- How should radiolytic H2 compete with mineral and biological sinks?
- Which isotope systems are useful for each planetary body and material class?
- How should short-lived radionuclide heterogeneity affect planetesimal thermal histories?
- How can cosmogenic exposure ages account for gardening, erosion and burial on airless bodies?
- Which biological traits confer radiotolerance and what are their fitness costs?
- How should community-level radiation effects be separated from correlated environmental stress?
- Which radiation-induced instrument faults matter at Seedrift's simulation scale?

## 49. Selected scientific references

1. NOAA Space Weather Prediction Center. **Galactic Cosmic Rays.** https://www.spaceweather.gov/phenomena/galactic-cosmic-rays
2. NASA. **Advances in Space Radiation Physics and Transport.** NASA Technical Reports Server. https://ntrs.nasa.gov/citations/20200002751
3. Norbury, J. W., & Losekamm, M. J. **Cross sections for space radiation protection.** NASA NTRS, 2024. https://ntrs.nasa.gov/api/citations/20240015733/downloads/0-FINAL%20copy.pdf
4. **From the Top of Martian Olympus to Deep Craters and Beneath: Mars Radiation Environment Under Different Atmospheric and Regolith Depths.** (2022). *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2021JE007157
5. **Subsurface Radiation Environment of Mars and Its Implication for Shielding Protection of Future Habitats.** (2020). *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2019JE006246
6. **Electron-Induced Radiolysis of Water Ice and the Buildup of Oxygen.** (2024). *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2024JE008393
7. **Ozone Production by Electron Irradiation of Regolith Ice: Laboratory Study for the Icy Moons.** (2026). *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2025JE009431
8. **The Chemistry of Habitable Oceans in the Solar System.** (2026). *Nature Communications*. https://doi.org/10.1038/s41467-026-74955-4
9. **Radiation-Driven Chemistry on Icy Moons.** Lawrence Berkeley National Laboratory, 14 October 2026. https://als.lbl.gov/scientists-unveil-radiation-driven-chemistry-on-icy-moons/
10. **Origins, Worlds, and Life: A Decadal Strategy for Planetary Science and Astrobiology 2023–2032.** National Academies Press. https://www.nationalacademies.org/read/26522/chapter/8
11. Schaefer, J. M., et al. (2022). **Cosmogenic nuclide techniques.** *Nature Reviews Methods Primers*. https://doi.org/10.1038/s43586-022-00096-9
12. **Recent Progress and Future Prospects of the Early Solar System Chronology.** (2025). *National Science Review*. https://doi.org/10.1093/nsr/nwaf281
13. **Isotopes in Cosmochemistry: Recipe for a Solar System.** *Journal of Analytical Atomic Spectrometry*. https://doi.org/10.1039/C5JA00411J
14. **Extraordinary Variation in Radiation Tolerance: Mechanisms and Evolution.** (2025). *Journal of Heredity*. https://doi.org/10.1093/jhered/esaf039
15. Coleine, C., & Cordero, R. J. B. (2026). **Radiation-Resistant Microbes: Pioneers for Life Beyond Earth.** *Current Microbiology*, 83, 363. https://doi.org/10.1007/s00284-026-04945-8
16. **Microbial Adaptation to Ionizing Radiation: Comparative Molecular Mechanisms of Radioresistance Across Bacteria, Archaea, Cyanobacteria and Fungi, from Cells to Communities.** (2026). *Frontiers in Microbiomes*. https://doi.org/10.3389/frmbi.2026.1999006

## Final recommendation

Seedrift should model radiation as a **spectral, material-dependent, depth-dependent and time-dependent energy-transport system**. Couple it to radiolysis, isotope evolution, radiogenic heating, surface sputtering, atmospheric chemistry, organic preservation, instrument behavior and biological response through explicit species and energy ledgers.

The most important implementation distinction is between short-timescale radiation exposure and long-timescale radioactive decay. The former transports energy and particles through planetary environments; the latter changes isotope inventories and contributes to interior heat budgets. They share nuclear physics but require different numerical models and update cadences.

For ocean worlds, surface radiolysis can create oxidants and radiolytic reductants, but their delivery, survival, consumption and mixing determine whether a meaningful redox disequilibrium develops. For planetary evolution, radionuclide abundance and formation chronology determine radiogenic heating; do not assign a generic heat bonus to all bodies.

**Research-only status:** This document contains scientific research and proposed architecture. It does not claim the described solvers or services have been implemented. No runtime code was changed and no tests, audits, benchmarks or validations were performed.
