# Seedrift Research: Planetary Mineral Physics, Petrology, Phase Equilibria, Metamorphism, Magma Differentiation and Crustal Evolution

**Date:** 2026-12-02  
**Scope:** Scientific synthesis and proposed architecture; research-only  
**Engine context:** Godot 4.3, Compatibility renderer

## Executive synthesis

Planetary rocks are not static material categories. Their mineral assemblages, textures, porosity, density, strength, electrical and thermal properties, volatile inventories and chemical reservoirs record the pressure-temperature-composition-redox history through which they formed and evolved. Mineral physics and petrology connect microscopic crystal structure and reaction kinetics to planetary-scale density profiles, seismic velocities, melting, volcanism, crust formation, mantle convection, atmospheric outgassing and habitability.

A useful planetary materials model must distinguish:
- Bulk chemical composition from mineral modes and mineral compositions.
- Equilibrium phase stability from the actual kinetic path followed by a rock.
- Solid-state phase transitions from melting, crystallization and fluid-mediated reactions.
- Primary igneous minerals from metamorphic, hydrothermal, weathering and shock products.
- Mineral abundance from spatial distribution, grain size, texture and connectivity.
- Thermodynamic state from inferred geological history.
- Material identity from its constitutive behavior at a particular pressure, temperature, strain rate and fluid/redox condition.

The highest-value design principle is a **thermodynamically consistent material-state graph**. Each rock parcel has conserved bulk components, phase fractions, mineral compositions, fluid/melt fractions, texture and a pressure-temperature-redox history. Constitutive properties are derived from those state variables with declared validity ranges. Reaction and transport models update the state while conserving mass and energy. Observations constrain but do not overwrite the hidden geological state.

High-pressure experimental work, mineral equations of state and phase diagrams are essential because phase transitions alter density, elasticity, rheology and seismic signatures. 2026 research emphasizes diamond-anvil-cell constraints, uncertainty in P–T estimates, planetary crust diversity, magma-ocean evolution and the need for multiphase EOS consistency. [Divya 2026](https://doi.org/10.1038/s43017-026-00787-x); [Wei & Wang 2026](https://doi.org/10.1016/j.lithos.2026.108536); [PALEOS 2026](https://doi.org/10.1051/0004-6361/202660790).

This document proposes scientific architecture and research priorities. It does not claim that Seedrift currently contains a full thermodynamic database, Gibbs-energy minimizer, mantle petrology solver, magma-ocean solver, kinetic metamorphic solver or mineral-scale reactive transport engine.

## 1. Planetary materials as multiscale state

A planetary material is represented at several nested levels: elemental inventory, chemical components, mineral phases, mineral grains, rock textures, lithological units and geologic bodies. A material identifier alone cannot express its evolving state.

A rock parcel should include bulk composition, mineral modes, phase compositions, grain-size distribution, porosity, cracks, fabric, fluid/melt fractions, temperature, pressure, redox state, stress, alteration history, age and uncertainty. Derived properties include density, heat capacity, conductivity, expansivity, elastic moduli, viscosity, permeability and strength.

## 2. Elements, oxides and component bases

Petrologic compositions are commonly expressed as elemental abundances or oxide weight fractions (for example SiO2, Al2O3, FeO, Fe2O3, MgO, CaO, Na2O, K2O, TiO2, P2O5, H2O and CO2). These reporting conventions are not interchangeable with actual molecular species in a melt.

Conversions require molar masses, valence assumptions, volatile accounting and normalization rules. Iron oxidation state must not be hidden in a single total-iron number where redox-dependent phase stability matters.

## 3. Mineral crystal chemistry

Mineral properties depend on crystal structure, coordination, site occupancy, defects, solid solution and ordering. Similar bulk chemistry can produce different phases and properties because atoms occupy different crystallographic sites.

Important families include olivine, pyroxenes, garnet, feldspars, spinel, oxides, sulfides, carbonates, phyllosilicates, amphiboles, hydrous phases, high-pressure silicates, ices and exotic volatile-rich phases. Planetary diversity requires extensible phase catalogs rather than an Earth-only hardcoded list.

## 4. Solid solutions and endmembers

Many minerals are solid solutions between endmembers. Composition varies continuously or across miscibility gaps; endmember mixing may be non-ideal. Mineral composition influences density, elastic properties, melting relations and partitioning.

Represent endmember proportions and activity models explicitly. Do not infer a unique mineral composition from a rock name or bulk chemistry alone.

## 5. Thermodynamic potentials and equilibrium

At specified pressure, temperature and bulk composition, equilibrium minimizes an appropriate thermodynamic potential subject to mass balance and phase constraints. Gibbs free energy is central for many constant-pressure, constant-temperature phase-equilibrium calculations.

For a multicomponent assemblage, equilibrium depends on the thermodynamic data and activity models for every candidate phase. Numerical minimization must enforce nonnegative phase amounts, component conservation and valid phase models.

Equilibrium is a reference state, not a guarantee that geological materials attain it. Kinetic barriers, diffusion limits, fluid access and finite geological time can preserve metastable assemblages.

## 6. Phase diagrams and P–T paths

Phase diagrams map stable assemblages and reactions across pressure-temperature-composition space. A rock's mineral record may preserve a path through that space rather than one final equilibrium point.

Metamorphic P–T paths include burial/heating, decompression/cooling, contact heating, subduction-like trajectories and impact shock/release. Planetary tectonic regimes differ; do not assume Earth plate tectonics is universal.

## 7. Clapeyron slopes and phase boundaries

The slope of a phase boundary relates changes in entropy and volume across a transition. Phase boundaries can shift with composition, water, oxidation state and temperature.

A phase transition may produce density, elasticity and rheology contrasts that affect convection, seismic discontinuities and buoyancy. Uncertainty in phase-boundary location must propagate into planetary interior predictions.

## 8. High-pressure mineral physics

Pressure stabilizes denser structures and can change coordination, bonding and crystal symmetry. Examples in silicate systems include olivine polymorph transitions to wadsleyite and ringwoodite and transformations to bridgmanite and ferropericlase at greater depths, with composition- and temperature-dependent boundaries.

Other planetary bodies may host different phase sequences due to Fe/Mg/Si ratios, water, carbon, sulfur, pressure range and thermal profile. High-pressure minerals found in meteorites can preserve shock or deep-interior histories, but formation and preservation pathways require careful interpretation.

## 9. Equations of state and thermophysical properties

Each phase needs a thermodynamically consistent equation of state over a declared P–T range. Required properties may include density, thermal expansivity, compressibility, heat capacity, entropy, enthalpy, bulk/shear moduli and thermal conductivity.

Do not combine independently fitted properties if they violate thermodynamic consistency. Interpolation must preserve physically meaningful derivatives and avoid extrapolation beyond calibration.

## 10. Elasticity, seismic properties and anisotropy

Single-crystal elasticity and mineral orientation determine aggregate elastic behavior. Seismic velocities depend on density and elastic moduli; anisotropy emerges from crystal preferred orientation, layering, cracks and aligned inclusions.

Effective-medium estimates need assumptions about grain geometry, connectivity, porosity and scale. Seismic inversion observes an aggregate response and rarely uniquely determines mineralogy.

## 11. Rheology and deformation mechanisms

Rock deformation can involve diffusion creep, dislocation creep, grain-boundary sliding, brittle fracture, frictional sliding, pressure solution and melt-assisted weakening. Mechanism depends on stress, temperature, grain size, water content, composition and strain rate.

A single viscosity constant is inadequate across all planetary conditions. Reduced-order rheology should declare its mechanism and calibration range.

## 12. Melting relations and solidus/liquidus

Melting begins at the solidus and completes at the liquidus for a specified composition and pressure. The melt fraction depends on temperature, pressure, composition, volatiles and redox state.

Hydrous and carbonated compositions can melt at lower temperatures than dry equivalents. Melt extraction changes the residue composition, density, buoyancy and later melting behavior.

## 13. Partial melting and melt extraction

Partial melting produces a liquid whose composition differs from the residual solid. Extraction and transport separate incompatible elements and volatiles from the residue, generating compositional heterogeneity.

Batch, fractional and dynamic melting represent different assumptions about melt-solid equilibration and removal. A simulation must state which applies rather than treating melt fraction as an arbitrary scalar.

## 14. Melt segregation and porous flow

Melt migrates through grain boundaries, porous networks, dikes and fractures. Segregation depends on permeability, compaction, buoyancy, viscosity, surface tension, grain size and deformation.

Melt extraction can be episodic and channelized. A continuum porous-flow model and discrete dike model operate at different scales and should exchange mass and energy through explicit interfaces.

## 15. Magma viscosity and dissolution kinetics

Melt viscosity depends on composition, temperature, pressure, water content, oxidation state and polymerization. It controls ascent, crystal settling, mixing and reaction rates.

Mineral dissolution and assimilation rates are kinetic, not instantaneous equilibrium. 2026 review work highlights melt viscosity as a key control on mineral dissolution and melt-rock interaction rates. [Borisova et al. 2026](https://doi.org/10.33063/agc.v2i1.964).

## 16. Fractional crystallization and crystal-melt separation

As magma cools, crystals form and may settle, float, accumulate, compact or be remobilized. Fractional crystallization changes residual melt composition and can create layered intrusions and evolved melts.

Crystal accumulation and liquid extraction must be mass balanced. A simple closed-system crystallization path is not equivalent to an open magma chamber with replenishment, assimilation and eruption.

## 17. Magma mixing, assimilation and recharge

Magma reservoirs may receive new melt, assimilate wall rock, mix with other magmas and lose volatiles. Mixing can be incomplete and preserve disequilibrium textures.

Track endmember provenance, mixing fraction, enthalpy, crystal cargo and chemical disequilibrium. Avoid instant homogenization unless the mixing timescale is justified.

## 18. Magma oceans and early differentiation

Large early impacts and accretional heating can generate global or regional magma oceans. Crystallization, density stratification, cumulate overturn, core segregation and volatile-atmosphere exchange shape early planetary differentiation.

Magma-ocean models must couple energy balance, crystallization sequence, melt density, partitioning, convection, atmospheric pressure and volatile solubility. A 2025 interdisciplinary review synthesizes evolving constraints on Earth's magma-ocean history. [Boukaré et al. 2025](https://doi.org/10.1016/j.pepi.2025.107463).

## 19. Cumulates, overturn and mantle reservoirs

Crystallizing magma oceans and large intrusions can form cumulate layers with different densities and compositions. Unstable density stratification can drive overturn and remixing, while some reservoirs may survive for geological time.

Preserve the possibility of heterogeneous mantle reservoirs rather than assuming complete mixing after differentiation.

## 20. Redox state and oxygen fugacity

Oxygen fugacity controls iron valence, mineral stability, melt structure, volatile speciation and gas release. The same bulk composition under different redox conditions can produce different mineral assemblages and atmospheric outputs.

Redox is a state variable with buffering reactions and finite exchange rates. Do not treat it as a decorative biome or planet-wide label. Recent Ti isotope work constrains changing redox states among planetary mantle reservoirs. [Deng et al. 2025](https://doi.org/10.1038/s43247-025-02692-5).

## 21. Volatile solubility and degassing

Water, carbon, sulfur, nitrogen, halogens and noble gases dissolve in melts with pressure- and composition-dependent solubilities. Decompression can cause exsolution, bubble nucleation, volatile transport and eruption.

Couple melt volatile inventories to atmospheric emission ledgers. Distinguish dissolved species, bubbles, exsolved fluids and emitted atmospheric gases.

## 22. Metamorphism and mineral reactions

Metamorphism changes mineral assemblages and textures through temperature, pressure, stress, fluids and deformation without necessarily melting the entire rock. Reactions may be prograde, retrograde, dehydration, hydration, carbonation, decarbonation or redox-driven.

Reaction progress depends on kinetics, diffusion, fluid pathways, grain boundaries and nucleation. Equilibrium phase diagrams alone do not predict reaction completion.

## 23. Metasomatism and fluid-rock exchange

Metasomatism changes bulk composition through fluid or melt transport. Elements may be added, removed or redistributed while some components remain immobile.

Use explicit component fluxes and fluid-rock reaction stoichiometry. Distinguish closed-system metamorphism from open-system alteration.

## 24. Water, carbon and other volatile-bearing mineral phases

Hydrous minerals, carbonates, sulfates, clathrates and volatile-bearing melts store planetary volatiles. Their stability changes with pressure, temperature, water activity and redox conditions.

Mineral reservoirs can buffer atmospheric and ocean chemistry over long timescales. Volatile release must be coupled to atmospheric and hydrological inventories without double counting.

## 25. Impact metamorphism and shock mineralogy

Impacts create extreme transient pressure-temperature paths and may produce high-pressure polymorphs, glass, diaplectic products, melt and defect-rich minerals. Shock features can be partially erased by later heating, weathering or metamorphism.

A shock mineral is evidence for a pressure path only with context; it does not automatically identify the impact size, location or exact pressure without calibration.

## 26. Planetary crust generation and evolution

Crust forms through magma-ocean flotation, partial melting, fractional crystallization, impact processing, volcanism and differentiation. Crustal compositions differ across bodies and evolve over time.

A 2026 review of Mars emphasizes lithological diversity, ancient crustal growth, later additions and the constraints from InSight and meteorites. [Broquet et al. 2025](https://doi.org/10.1029/2025JE009139); [Post-InSight Martian crust review 2026](https://doi.org/10.1029/2025RG000882).

## 27. Comparative planetary mineralogy

Earth-like, Mars-like, Moon-like, Mercury-like, Venus-like, icy and giant-planet interiors require different phase catalogs and boundary conditions. Iron-rich Mercury, oxidized/hydrated bodies, reduced enstatite-rich compositions and water-rich planets may produce markedly different mineral assemblages.

Do not map terrestrial lithology names directly onto every planetary body. Use composition- and condition-based material definitions.

## 28. Icy worlds and high-pressure ice phases

Water-rich worlds may contain high-pressure ice polymorphs between ocean and silicate interior. Salts, ammonia, dissolved gases and organics alter freezing relations, density and conductivity.

Ice phase boundaries control ocean depth, water-rock contact, convective insulation and chemical exchange. The same water inventory can produce different internal structures under different planetary mass and thermal state.

## 29. Planetary core and mantle mineral interfaces

Silicate-metal reactions, core-mantle partitioning and high-pressure mineral assemblages affect core light elements, mantle composition, heat transfer and magnetic dynamo conditions.

Partition coefficients depend on pressure, temperature, oxygen fugacity and composition. Preserve uncertainty and competing partitioning models.

## 30. Mineral evolution through geological time

Mineral diversity changes as planets differentiate, cool, hydrate, oxidize, develop oceans, experience volcanism and evolve biospheres. Mineral assemblages can encode planetary history and biological-geological feedbacks.

Mineral evolution is not simply increasing complexity: impact resets, metamorphism, weathering and burial can destroy or transform assemblages.

## 31. Weathering, alteration and secondary mineral formation

Surface minerals react with atmospheres, liquids, radiation, organisms and temperature cycles. Weathering can produce clays, oxides, salts, carbonates, sulfates and amorphous phases.

Rates depend on temperature, pH, water activity, redox, surface area, grain size and transport. Surface alteration should couple to soil formation, dust, hydrology and atmospheric chemistry.

## 32. Mineral surfaces, adsorption and catalysis

Mineral surfaces adsorb ions and organics, exchange charge, catalyze reactions and host biofilms. Surface area and defect density can matter more than bulk mineral abundance.

Represent surface site capacity, adsorption affinity, competition, pH/redox dependence and finite reaction rates for selected high-value chemistry. Avoid assigning universal catalytic effects to a mineral name.

## 33. Grain size, texture and microstructure

Grain size controls diffusion length, reaction kinetics, creep, permeability and surface area. Textures preserve growth, deformation, recrystallization, exsolution, shock and alteration histories.

Microstructure should be represented statistically or through reduced descriptors at regional scales, with detailed grain-resolved models reserved for research tiers.

## 34. Mineral partitioning and trace elements

Trace elements partition differently among minerals, melts and fluids. Partition coefficients are condition dependent and help constrain melting, crystallization and reservoir evolution.

Use element-specific partitioning models with uncertainty and temperature-pressure-redox dependencies. Avoid assuming a single constant coefficient across all conditions.

## 35. Isotopic systems and geochemical reservoirs

Radiogenic and stable isotopes trace source reservoirs, melting, differentiation, fluid alteration and chronology. Isotope signatures can be fractionated during phase changes and transport.

Couple to the dedicated Seedrift isotope/radiation research architecture; do not duplicate decay or isotope production logic. Separate measured isotope ratios from inferred source histories.

## 36. Experimental and computational mineral physics

Methods include diamond-anvil cells, multi-anvil presses, laser heating, synchrotron X-ray diffraction, spectroscopy, acoustic measurements, calorimetry, electron microscopy, first-principles calculations and molecular dynamics.

Each method has pressure-temperature limits, calibration uncertainty, sample limitations and timescale differences. Experimental results should enter a versioned evidence database with uncertainty and composition metadata.

## 37. Thermodynamic databases and model provenance

A phase database needs source references, calibration domain, endmember definitions, solution models, heat capacity functions, EOS parameters, covariance and versioning. Database changes can alter equilibrium results and must be traceable.

Do not blend incompatible datasets silently. Maintain alternative database configurations when uncertainty or scientific disagreement matters.

## 38. Numerical methods for equilibrium and kinetics

Equilibrium calculations may use Gibbs-energy minimization, linear constraints, nonlinear optimization and activity models. Kinetic models require reaction networks, rate laws, diffusion, nucleation and transport.

Numerical issues include local minima, phase appearance/disappearance, discontinuous derivatives, stiff reactions, ill-conditioned solution models and mass-balance drift. Solvers must report convergence, residuals and infeasible states rather than fabricate a stable assemblage.

## 39. Coupling to geodynamics and planetary systems

Mineral properties feed back into mantle convection, lithospheric strength, crustal buoyancy, thermal evolution, seismic propagation, magnetic dynamo conditions and atmospheric volatile budgets.

Use one canonical material-state representation and explicit property handoffs. Avoid separate subsystems independently inventing density, heat capacity or redox state for the same material parcel.

## 40. Proposed Seedrift logical services

1. PlanetaryBulkCompositionRegistry — elemental and oxide inventories.
2. MineralPhaseRegistry — phase identities, structures and valid domains.
3. EndmemberSolutionRegistry — solid-solution and activity models.
4. ThermodynamicDatabaseRegistry — versioned thermodynamic parameters.
5. MaterialStateService — canonical rock/mineral parcel state.
6. EquationOfStateService — thermodynamically consistent phase properties.
7. PhaseEquilibriumService — equilibrium assemblage minimization.
8. PhaseBoundaryService — transition surfaces and Clapeyron relations.
9. MineralElasticityService — aggregate elastic and seismic properties.
10. MineralRheologyService — deformation mechanisms and viscosity.
11. MeltingRelationService — solidus, liquidus and melt fraction.
12. PartialMeltingService — melt-residue partition and extraction.
13. MeltTransportService — porous melt flow and segregation.
14. MagmaEvolutionService — crystallization, recharge and assimilation.
15. MagmaOceanService — global/regional early melt differentiation.
16. RedoxBufferService — oxygen fugacity and redox exchange.
17. VolatileSolubilityService — dissolved and exsolved volatile state.
18. MetamorphicPathService — P–T–time histories.
19. MetamorphicKineticsService — finite-rate mineral reactions.
20. MetasomaticTransportService — fluid/melt component fluxes.
21. ImpactMineralogyService — shock phases and transformation.
22. CrustalGenerationService — crust formation and differentiation.
23. MineralWeatheringService — surface alteration and secondary phases.
24. MineralSurfaceChemistryService — adsorption and catalytic sites.
25. TraceElementPartitionService — element partitioning.
26. IsotopeReservoirInterface — isotope state and geochronology handoff.
27. MineralTextureService — grain size, fabric and microstructure descriptors.
28. ExperimentalEvidenceRegistry — experimental calibration and uncertainty.
29. MineralObservationOperator — spectra, seismic, gravity and sample observables.
30. PetrologicInferenceService — competing assemblage and history estimates.
31. MaterialUncertaintyService — covariance and model discrepancy.
32. ThermodynamicResourceGovernor — bounded solve complexity and update cadence.

These are logical responsibilities, not a recommendation to create 32 autoloads. Keep data-driven registries and cohesive managers; run expensive equilibrium calculations offline or on selected samples.

## 41. Data contracts

**Bulk composition:** component_basis, component_fractions, oxidation_state_assumptions, volatile_inventory, normalization, uncertainty and provenance.

**Mineral phase:** phase_id, structure, endmembers, site_occupancies, solution_model, thermodynamic_model, EOS_model, validity_domain and source_version.

**Material parcel:** parcel_id, bulk_composition, phase_amounts, phase_compositions, melt_fraction, fluid_fraction, porosity, grain_size, fabric, P, T, fO2, stress, age and covariance.

**Equilibrium result:** stable_phases, phase_amounts, phase_compositions, chemical_potentials, Gibbs_energy, mass_balance_residual, convergence_state, database_version and uncertainty.

**Kinetic reaction:** reaction_id, reactants, products, rate_law, activation_energy, fluid_dependencies, surface_area, progress_variable, heat_effect and component_fluxes.

**Melt parcel:** melt_mass, composition, volatile_content, temperature, pressure, viscosity, crystal_load, provenance and extraction_history.

**Observation:** instrument, raw_measurement, calibration, sample_context, spectral_or_seismic_features, inferred_properties, uncertainty and processing_lineage.

All contracts declare units, reference frames, intensive/extensive quantities, time basis, valid ranges, missing-value semantics and provenance.

## 42. Safeguards and correctness constraints

1. Keep bulk composition separate from mineral modes.
2. Enforce elemental/component mass balance in every reaction.
3. Track iron valence and redox assumptions explicitly.
4. Do not equate equilibrium assemblage with actual kinetic state.
5. Version thermodynamic databases and solution models.
6. Declare pressure-temperature-composition validity ranges.
7. Avoid silent extrapolation beyond experimental calibration.
8. Maintain thermodynamic consistency among EOS properties.
9. Enforce nonnegative phase amounts and component conservation.
10. Report equilibrium solver convergence and residuals.
11. Preserve alternative stable assemblages near phase boundaries.
12. Propagate uncertainty in bulk chemistry and mineral analyses.
13. Treat phase boundaries as composition and temperature dependent.
14. Distinguish solid-solid transitions from melting and reaction.
15. Preserve metastable phases where kinetic barriers justify them.
16. Do not infer unique mineralogy from seismic velocity alone.
17. Include texture, porosity and anisotropy in effective properties.
18. Make rheology mechanism and strain-rate dependence explicit.
19. Do not use one viscosity across all P–T–composition conditions.
20. Distinguish batch, fractional and dynamic melting.
21. Conserve mass and enthalpy during melt extraction.
22. Track melt provenance and residual-rock composition.
23. Avoid instant magma homogenization without timescale evidence.
24. Account for crystal accumulation and liquid removal separately.
25. Couple magma recharge, assimilation and degassing as open-system fluxes.
26. Treat magma-ocean crystallization and overturn as coupled processes.
27. Track cumulate density and possible long-lived reservoirs.
28. Represent oxygen fugacity as a dynamic state with buffers and exchange.
29. Conserve volatile inventories through melt-fluid-atmosphere handoffs.
30. Distinguish dissolved volatiles, bubbles and emitted gases.
31. Model metamorphic reaction kinetics and fluid access.
32. Separate closed-system metamorphism from metasomatic mass transfer.
33. Preserve shock metamorphic history and later resetting.
34. Use body-specific phase catalogs for icy and rocky planets.
35. Avoid Earth-centric assumptions about crust and tectonic regimes.
36. Keep grain-scale properties separate from regional homogenized values.
37. Do not assume mineral surfaces have universal catalytic behavior.
38. Keep isotope production/decay authoritative in the isotope subsystem.
39. Preserve measured data separately from inferred petrologic history.
40. Include experimental method uncertainty and sample limitations.
41. Bound phase count, component count and solver iterations.
42. Use deterministic solve settings and record solver/database versions.
43. Do not run full equilibrium minimization for every terrain cell each frame.
44. Preserve model discrepancy where thermodynamic data are sparse.
45. Avoid converting proposed services into claims of existing runtime implementation.

## 43. Integrated scenarios

1. A dry peridotitic mantle begins partial melting at a distinct solidus from a hydrous mantle.
2. A reduced mantle stabilizes different iron-bearing phases than an oxidized mantle.
3. A high-pressure phase transition changes density and seismic velocity across an interior boundary.
4. A water-rich super-Earth develops a high-pressure ice layer separating ocean and silicate mantle.
5. A magma ocean crystallizes dense cumulates that later overturn.
6. A buoyant early crust forms by flotation of low-density minerals.
7. Fractional crystallization produces an evolved residual melt.
8. Recharge mixes a new magma batch with a partially crystallized reservoir.
9. Wall-rock assimilation changes magma chemistry and heat budget.
10. Decompression causes volatile exsolution and atmospheric degassing.
11. A melt parcel segregates through porous mantle and focuses into a dike.
12. Metamorphic burial creates a new mineral assemblage along a P–T path.
13. Retrograde fluid infiltration hydrates previously anhydrous minerals.
14. Metasomatic fluid transport adds potassium and removes silica along a fracture.
15. Shock pressure forms high-pressure mineral indicators later partially reset by heating.
16. Mineral dissolution rates differ with melt viscosity and temperature.
17. A Mars-like crust records early magma-ocean differentiation and later localized magmatism.
18. A reduced Mercury-like body develops mineralogy unlike terrestrial basaltic crust.
19. A hot rocky exoplanet's atmosphere responds to melt redox state and volatile release.
20. Grain-size reduction increases reactive surface area and changes metamorphic reaction rate.
21. Crystal preferred orientation creates seismic anisotropy without changing bulk composition.
22. Mineral adsorption changes dissolved nutrient availability in a subsurface brine.
23. Two alternative thermodynamic databases produce different phase-boundary predictions.
24. An inversion returns several viable P–T histories from the same observed mineral assemblage.

## 44. Resource tiers and dependency order

**Tier 0 — Material abstractions:** named rock classes, seeded mineral/chemistry profiles and precomputed material properties. Suitable for broad gameplay, not quantitative petrology.

**Tier 1 — Reduced-order geochemistry:** mass-balanced component vectors, phase lookup tables, simple melt fraction and alteration state transitions.

**Tier 2 — Regional thermodynamic models:** selected phase-equilibrium calculations, kinetic reactions, melt extraction and volatile exchange for important regions or events.

**Tier 3 — Offline research:** Gibbs minimization, high-pressure EOS, detailed solid solutions, magma-ocean evolution, mineral kinetics and coupled petrologic inversion.

**Tier 4 — Planetary-scale/HPC:** global mantle differentiation, coupled interior-atmosphere evolution, uncertainty ensembles and multi-body comparative mineral evolution.

Dependency order:
1. Establish component basis, units and elemental ledger.
2. Build versioned phase/endmember/thermodynamic registries.
3. Define canonical material parcel and uncertainty contract.
4. Add EOS and phase-property lookup.
5. Add equilibrium solver for selected compositions.
6. Add phase-boundary and melting relations.
7. Add melt extraction, crystallization and volatile ledgers.
8. Add redox buffers and open-system fluid/melt transport.
9. Add metamorphic kinetics and metasomatism.
10. Couple properties to geodynamics, seismicity and atmosphere.
11. Add observation operators and petrologic inference.
12. Expand body-specific catalogs and high-fidelity solvers only where justified.

## 45. Evaluation plan (not performed)

If implementation is authorized, evaluation should include:
- Component and elemental mass-balance closure.
- EOS thermodynamic derivative consistency.
- Phase-equilibrium reproduction of benchmark experiments.
- Phase-boundary sensitivity to composition and temperature.
- Solver behavior near phase appearance/disappearance.
- Solid-solution activity-model comparison.
- Elastic aggregate predictions against mineral physics measurements.
- Rheology regime transitions and strain-rate sensitivity.
- Solidus/liquidus and melt-fraction benchmark comparisons.
- Batch/fractional melting mass balance.
- Melt extraction and enthalpy conservation.
- Crystallization and recharge/assimilation ledgers.
- Magma-ocean energy and volatile budget.
- Redox buffer response and iron valence balance.
- Metamorphic reaction kinetics and fluid-limited cases.
- Metasomatic component flux closure.
- Grain-size and surface-area sensitivity.
- Uncertainty propagation and alternate database comparisons.
- Deterministic reproducibility and bounded resource use.

This is a proposed evaluation plan only. No tests, benchmarks, audits or runtime validations are claimed.

## 46. Open research questions

- Which thermodynamic databases cover the material compositions and pressure-temperature ranges required by Seedrift's planetary bodies?
- How should solution models be selected where experimental constraints disagree?
- Which phase assemblages can be represented with reduced-order tables without losing important transitions?
- How should kinetic disequilibrium and metastable phases be retained across long simulation times?
- Which grain-scale descriptors are sufficient for regional rheology and permeability?
- How should melt segregation transition between porous flow and dike transport?
- How do redox and volatile states evolve during magma-ocean crystallization on different planets?
- Which mantle reservoirs survive overturn and convection over geological time?
- How should icy-world mineral and high-pressure ice phase catalogs be parameterized?
- What observations most strongly distinguish crustal petrologic histories?
- How can exoplanet stellar abundances constrain plausible bulk mineralogy without implying unique geology?
- How should model discrepancy be represented when high-pressure experimental data are sparse?

## 47. Selected scientific references

1. Divya, R. V. (2026). **Simulating planetary interiors with a diamond anvil cell.** *Nature Reviews Earth & Environment*. https://doi.org/10.1038/s43017-026-00787-x
2. Wei, C. & Wang, B. (2026). **Phase equilibria and P–T estimation in basic granulites.** *Lithos*. https://doi.org/10.1016/j.lithos.2026.108536
3. Tschauner, O. (2026). **High-Pressure Minerals—Trends in Crystal Chemistry and Chemical Bonding in the Interior of Planets.** *Geosciences*. https://doi.org/10.3390/geosciences16120490
4. Attia, M. et al. (2026). **PALEOS: Multiphase equations of state and mass–radius relations for exoplanet interiors.** *Astronomy & Astrophysics*. https://doi.org/10.1051/0004-6361/202660790
5. Boukaré, C.-É., Schaefer, L. K. & Rizo, H. (2025). **The Earth’s magma ocean: Processes and current interpretations from an interdisciplinary perspective.** *Physics of the Earth and Planetary Interiors*. https://doi.org/10.1016/j.pepi.2025.107463
6. Shang, S. (2026). **Earliest Evolved Rocks: A Solar System Perspective.** *Minerals*. https://doi.org/10.3390/min16030337
7. Deng, Z. et al. (2025). **Redox evolutions of planetary mantle reservoirs constrained by titanium isotopes.** *Communications Earth & Environment*. https://doi.org/10.1038/s43247-025-02692-5
8. Tolotti, C. D. K. & Conceição, R. V. (2026). **Experimental petrology and the upper mantle: simulating peridotitic sources and mantle heterogeneities.** *All Earth*. https://doi.org/10.1080/27669645.2026.2649310
9. Borisova, A., Schott, J. & Toplis, M. J. (2026). **Melt viscosity as a principal factor controlling the dissolution rates of the lithosphere minerals in planetary and geological melts.** *Advances in Geochemistry and Cosmochemistry*. https://doi.org/10.33063/agc.v2i1.964
10. Broquet, A., Maia, J. & Wieczorek, M. A. (2025/2026). **On the crustal architecture of the terrestrial planets.** *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2025JE009139
11. **Composition of the Martian Crust and Its Relationship to the Martian Mantle: A Post-InSight View.** (2026), *Reviews of Geophysics*. https://doi.org/10.1029/2025RG000882
12. **The Spinel-Garnet Phase Transition in the Earth's Upper Mantle: A First-Principles Study.** (2026), *Journal of Geophysical Research: Solid Earth*. https://doi.org/10.1029/2025JB032592
13. **A framework for predicting the geology of rocky exoplanets.** (2026), *Geoscience Frontiers*. https://doi.org/10.1016/j.gsf.2026.102481
14. Seidler, F. L. et al. (2026). **Volatile-bearing mineral atmospheres of hot rocky exoplanets as probes of interior state and composition.** *Astronomy & Astrophysics*. https://doi.org/10.1051/0004-6361/202557276
15. Lourenço, D. L. et al. (2026). **Rocky Planets as Heat Engines.** *Space Science Reviews*. https://doi.org/10.1007/s11214-026-01317-3

## Final recommendation

Seedrift should treat planetary materials as evolving thermodynamic and kinetic states, not fixed rock labels. The foundational implementation should be a versioned component/mineral database, a canonical material parcel, mass-balanced reactions and a consistent property service. Only then should selected regions receive expensive equilibrium, melt transport or metamorphic kinetics.

The most consequential couplings are mineral phase transitions to density/seismic/rheological properties; melting and crystallization to crustal differentiation; redox and volatile solubility to atmospheric evolution; and fluid-mediated reactions to permeability, alteration and habitability. Every inferred petrologic history must remain distinct from the underlying physical state and preserve uncertainty.

Research-only status: scientific synthesis and proposed architecture; no runtime code changed, no tests/audits/benchmarks/validation performed, and no claim that proposed solvers currently exist.
