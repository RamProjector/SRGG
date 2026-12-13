# Seedrift Research: Planetary Geochemistry, Mineral Systems, Ore Formation, Elemental Cycling, Weathering and Geological Archives

**Date:** 2026-12-02  
**Repository:** RamProjector/SRGG  
**Branch:** feature/biome-ground-cover-instancing  
**Status:** Completed research and proposed architecture. No runtime implementation is included.

## Executive synthesis

Planetary geochemistry is the study of how elements and isotopes are partitioned, transported, reacted, concentrated, diluted, stored and recycled across planetary reservoirs. A planet's mineral inventory is not a static palette. It is a time-dependent outcome of accretion, differentiation, melting, crystallization, fluid circulation, atmospheric exchange, weathering, biological activity, sedimentation, metamorphism, impact processing and escape to space.

The central simulation requirement is to model **element inventories and transfers**, not merely mineral labels or resource abundance. A mineral phase stores elements in a particular structure and oxidation state. Dissolution releases components into fluids; precipitation removes them; melting partitions them into liquids and residual solids; weathering redistributes them into secondary phases; erosion transports them; sedimentation buries them; metamorphism may recrystallize or remobilize them. Each transfer must conserve atoms, charge and relevant mass, while energy and phase constraints govern feasibility.

Ore deposits are special geochemical concentration outcomes, not arbitrary high-value patches. They arise when source reservoirs, ligands, fluids or melts, transport pathways, chemical/physical triggers and trapping sites coincide. Deposit families include magmatic sulfide and oxide accumulations, porphyry and epithermal systems, skarns, orogenic gold, volcanogenic massive sulfides, sediment-hosted systems, banded iron formations, placer deposits, evaporites, laterites, carbonatites, pegmatites and impact-related concentrations. Their occurrence depends on planetary composition, tectonic regime, water availability, redox state, heat flow, crustal evolution and preservation.

Weathering is equally dynamic. It depends on parent mineralogy, reactive surface area, water-to-rock ratio, temperature, pH, redox, ligands, hydrology, erosion, biology and transport. Weathering can consume or release CO2/alkalinity depending on reaction pathway and downstream context. Dissolution and precipitation form a continuum from soil and regolith through rivers, groundwater, lakes, oceans and deep sediments. Chemical weathering can store water and cations in clays or carbonates for geologic periods, changing both surface habitability and long-term climate.

For Seedrift, the recommended foundation is a deterministic, conservative, multi-reservoir geochemical network. It should track element inventories, mineral phases, aqueous/gas species, redox/electron balance, fluid parcels, reaction extents, sediment fluxes and provenance. Use bounded reaction networks and thermodynamic lookup tables for routine runtime; reserve full Gibbs-energy minimization, kinetic reactive transport, isotope fractionation, melt/fluid partitioning and inverse geochemical reconstruction for specialist or offline tiers. This document proposes architecture; it does not claim those complete solvers currently exist.

## 1. Scope and geochemical system boundaries

Geochemical domains include:
- planetary core, mantle and crust;
- magma, melt inclusions and crystallizing intrusions;
- hydrothermal reservoirs, faults and fracture networks;
- regolith, soils, weathering profiles and groundwater;
- rivers, lakes, oceans, brines, sea ice and pore waters;
- atmosphere, aerosols, dust, volcanic gases and condensates;
- sediments, sedimentary basins and diagenetic fronts;
- biospheres, rhizospheres, microbial mats and subsurface ecosystems;
- impact melts, ejecta, meteorites and space-exposed surfaces.

Each domain owns a finite inventory and exports/imports through typed fluxes. A domain may own state variables but should not directly mutate another domain's inventory. Transfers are explicit, timestamped and auditable.

Distinguish bulk composition, mineral modal abundance, elemental concentration, aqueous speciation, oxidation state, isotope ratio, chemical activity, saturation state and inferred resource grade. These quantities are related but not interchangeable.

## 2. Planetary elemental abundance and cosmochemical starting conditions

Initial elemental abundances depend on stellar nucleosynthesis, protoplanetary disk chemistry, condensation sequence, radial mixing, volatile depletion/enrichment, accretion history, impact delivery and atmospheric loss. Planetary bodies need not share Earth's bulk composition or oxidation state.

Separate:
- stellar/nebular source composition;
- refractory and volatile element inventories;
- accreted planetesimal contributions;
- core-forming metal/silicate partitioning;
- mantle/crust differentiation;
- late veneer or late accretion;
- volatile delivery and escape;
- subsequent geological and biological redistribution.

Cosmochemical abundance patterns provide priors, not exact surface composition. A surface sample is biased by differentiation, weathering, transport, exposure and sampling geometry.

## 3. Element reservoirs and conservation

For each element i, maintain inventory across phases and domains:
\[
N_i^{total}=N_i^{solid}+N_i^{aqueous}+N_i^{gas}+N_i^{melt}+N_i^{adsorbed}+N_i^{biological}
\]
with additional reservoirs as needed. Transfers alter partitioning, not total inventory, unless a modeled boundary adds or removes material (impact delivery, atmospheric escape, accretion, burial beyond the modeled boundary).

Conservation must operate at element and, where appropriate, isotope level. Charge balance is required for aqueous solutions and electrochemical processes. Reaction networks must conserve atoms and charge. A mineral formula is not a free resource token.

A ledger should identify source, destination, element/isotope, amount, phase, time, mechanism, uncertainty and provenance. Do not count the same element simultaneously as an available ore resource and as an unchanged mineral inventory.

## 4. Mineral phases, crystal chemistry and solid solutions

Mineral phases are defined by composition, crystal structure, site occupancy, defects, polymorph, solid-solution range, pressure-temperature stability and formation history. Solid solutions can continuously substitute ions (for example, Fe-Mg in olivine) while preserving a structure. Exsolution may create distinct mineral phases during cooling.

Represent phases with:
- chemical formula and element stoichiometry;
- structure and polymorph;
- composition ranges and site occupancy;
- density, heat capacity, conductivity and elastic properties where needed;
- thermodynamic properties and stability range;
- grain size, texture, surface area and morphology;
- alteration, damage and reaction history;
- uncertainty and database/model version.

Mineral identity alone does not determine behavior: grain size, defects, coatings, porosity and fluid access strongly affect kinetics. Do not force every composition into a single ideal endmember.

## 5. Phase equilibria and thermodynamic stability

Mineral stability depends on Gibbs free energy under pressure, temperature and composition. Phase diagrams, activity models and thermodynamic databases constrain equilibrium assemblages, but real rocks may be kinetically inhibited, metastable or chemically isolated.

Use equilibrium calculations for long-time tendencies or where reaction rates are fast relative to system evolution. Use kinetic laws where nucleation barriers, passivation, diffusion or limited fluid access control progress. Preserve metastable phases when they are physically plausible.

A computed equilibrium assemblage is not automatically the observed assemblage. Geological systems preserve reaction fronts, inherited minerals and incomplete reactions. Model discrepancy and database validity must remain visible.

## 6. Mineral reaction kinetics and reactive surface area

A dissolution or precipitation rate depends on affinity from equilibrium, temperature, pH, catalysts/inhibitors, fluid composition, reactive surface area and transport limitation. Laboratory rates on powders may overestimate field rates because natural rocks have lower reactive surface area, near-equilibrium fluids, coatings and limited access.

Track reactive surface area separately from bulk mineral mass. Surface area evolves with grain comminution, fracture opening, coatings, precipitation, aggregation and passivation. Reaction rate may be surface-controlled, transport-controlled or mixed.

Use calibrated rate laws only within their measured validity range. If a rate is unknown, represent uncertainty or use a bounded phenomenological law rather than fabricated precision.

## 7. Aqueous speciation, activity and complexation

Total dissolved concentration does not determine chemical behavior. Aqueous species depend on pH, redox, ionic strength, temperature, pressure and complexing ligands. Metals may form chloride, sulfate, carbonate, hydroxide, sulfide or organic complexes; speciation controls solubility, mobility and mineral saturation.

Activity coefficients depart from ideality in concentrated brines. High ionic strength requires appropriate activity models. Complexation can keep metals mobile even where a free ion would precipitate. Conversely, ligand destruction or mixing can trigger deposition.

A reduced runtime model may use precomputed speciation tables over bounded ranges. Full equilibrium speciation is suitable for specialist domains. Never silently treat total dissolved metal as free metal ion.

## 8. pH, alkalinity and acid-base buffering

pH is an intensive measure of hydrogen-ion activity, not a conserved inventory. Alkalinity represents acid-neutralizing capacity and depends on the chemical system. Carbonate, silicate, phosphate, sulfide, ammonia and organic acid systems can buffer solutions.

Acid generation may occur through sulfide oxidation, volcanic gas dissolution, organic matter degradation or hydrothermal reactions. Neutralization may occur through carbonate dissolution, silicate weathering and other mineral reactions. Mixing two waters can produce nonlinear pH and precipitation responses.

Track acid/base equivalents or a chemically consistent speciation state; do not average pH values linearly. Distinguish pH from alkalinity and dissolved inorganic carbon.

## 9. Redox chemistry and electron balance

Redox state controls the speciation and mobility of Fe, Mn, S, C, N, As, U, Cr and many trace elements. Redox couples transfer electrons; electron balance must close across coupled reactions. Oxygen availability is not the only oxidant: ferric iron, sulfate, nitrate, perchlorate/chlorate and other species may act as electron acceptors in appropriate environments.

Represent redox potential only with clear reference conditions and equilibrium assumptions. In natural systems, mixed potentials, kinetic barriers and spatial gradients can prevent a single Eh value from describing all reactions.

Couple redox to mineral stability, aqueous speciation, microbial metabolism and atmospheric exchange. Do not impose Earth's modern oxygenated surface conditions on every planetary epoch.

## 10. Water-rock interaction and water-to-rock ratio

Water-to-rock ratio (W/R) influences dissolution, saturation, buffering and secondary mineral formation. Low W/R systems may become fluid-limited and strongly altered; high W/R systems can flush solutes and maintain open-system conditions. The same parent basalt can yield different assemblages depending on fluid composition, oxidant supply, temperature, W/R and system openness.

Track fluid parcel residence time, flow path, cumulative reaction progress and exchange with external reservoirs. A static “wet biome” flag cannot represent water-rock reaction history.

## 11. Silicate weathering continuum and carbon cycle

Silicate weathering releases cations and dissolved silica; downstream reactions and marine sediment formation can consume or release alkalinity. Weathering is connected from uplands and soils through rivers and groundwater to estuaries, oceans and sediments. Local weathering fluxes depend on lithology, erosion history, hydrology, temperature, vegetation and transport.

On long timescales, silicate weathering and carbonate burial influence atmospheric CO2 and climate. But weathering feedback is not a simple temperature-only thermostat: supply limitation, erosion, kinetic limitation, hydrological routing, reverse weathering and sediment burial alter the response.

Represent carbon as separate pools: atmospheric CO2, dissolved inorganic carbon, organic carbon, carbonate minerals, reduced carbon, methane and sedimentary stores. Track fluxes and timescales.

## 12. Carbonate systems and carbon sequestration

Carbonate formation depends on dissolved inorganic carbon, alkalinity, calcium/magnesium, saturation state, nucleation, biology and diagenesis. Carbonate dissolution can buffer acidity and release ions; precipitation can store carbon and change porosity.

Carbonate mineral formation does not always represent permanent atmospheric carbon removal: carbon provenance, associated alkalinity generation, later dissolution, metamorphism and subduction matter. Distinguish carbonate precipitation from net long-term carbon sequestration.

On Mars, carbonate scarcity or distribution is a constraint on water-rock conditions and carbon cycle pathways, not proof that carbonate formation never occurred.

## 13. Sulfur cycle and sulfide mineral systems

Sulfur cycles among mantle/magma, volcanic gases, sulfide minerals, sulfate minerals, dissolved sulfide/sulfate, organic sulfur and atmospheric species. Sulfur oxidation state strongly affects solubility and ore deposition. Sulfide precipitation may capture Cu, Ni, Co, Zn, Pb and other chalcophile elements.

Oxidation of sulfide minerals can generate acidity and mobilize metals; secondary iron oxides/hydroxides and sulfate minerals may form. In reducing systems, sulfide may precipitate metals or be consumed by microbial sulfate reduction.

Track sulfur species and oxidation state rather than one total-sulfur scalar. Preserve atmospheric oxidation and aqueous transport coupling.

## 14. Iron, manganese and redox-sensitive metal cycling

Fe and Mn occur in multiple oxidation states and mineral phases. Oxic conditions favor certain Fe(III)/Mn(IV) oxides; reducing conditions may dissolve these phases and release sorbed trace elements. Redox fronts can create stratified mineral bands, nodules, coatings and sedimentary enrichments.

Fe minerals can adsorb or co-precipitate phosphate, arsenic and trace metals. Their dissolution may release these elements; precipitation can remove them. Microbial metabolism can accelerate transformations.

Do not equate iron abundance with one mineral or redox state. Track phase-specific Fe/Mn and sorbed species where relevant.

## 15. Nitrogen, phosphorus and nutrient geochemistry

Nitrogen cycles through N2, ammonium, nitrite, nitrate, organic N and mineral-associated pools. Phosphorus occurs in apatite, adsorbed pools, organic matter and dissolved phosphate; it is often strongly controlled by mineral surfaces and redox. Nutrient limitation depends on bioavailability, not total elemental abundance.

Weathering supplies nutrients, while sorption, precipitation, burial and biological uptake remove them from solution. Phosphorus may be trapped in Fe oxides under oxic conditions and released under reducing conditions. Nitrogen fixation and denitrification alter atmospheric/biological pools.

Couple nutrient cycles to soil, hydrology and ecology with explicit stoichiometry and turnover. Avoid a single “fertility” scalar.

## 16. Halogens, alkalis and volatile elements

Cl, F, Br, I, Na, K and other volatile/mobile elements partition among minerals, fluids, brines and gases. Halogens can complex metals, influence magma viscosity and volatile transport, and concentrate in evaporites or hydrothermal fluids. Alkali elements are important in feldspars, micas, clays and brines.

Evaporation, freezing, boiling and fluid mixing can concentrate salts and precipitate mineral sequences. Solubility depends on temperature, pressure and solution composition. Preserve brine history and salt fractionation rather than simply increasing “salinity” without a mass source.

## 17. Trace elements and partition coefficients

Trace elements partition differently among melt, crystals, fluids, sulfide liquid and accessory minerals. Partition coefficients depend on temperature, pressure, composition, oxidation state and mineral structure. Fractional crystallization can enrich incompatible elements in residual melts; compatible elements may be sequestered in early crystals.

Use phase-specific partition coefficients with declared conditions. A single universal coefficient is invalid across all magmas and minerals. Track trace element budgets even when using grouped elements in low-cost tiers.

## 18. Magmatic differentiation and ore concentration

Magmatic systems concentrate elements through partial melting, fractional crystallization, crystal settling/accumulation, liquid immiscibility, sulfide saturation, volatile exsolution and late-stage melt evolution. Chromite, magnetite, ilmenite, Ni-Cu sulfides, PGE-bearing sulfides and rare-element pegmatites arise under different conditions.

Sulfide saturation can strip chalcophile metals from silicate melt. Immiscible sulfide liquid may accumulate in conduits or magma chambers. Oxide crystallization can concentrate Fe-Ti-V. Pegmatitic residual melts can enrich incompatible elements and volatiles.

Do not generate deposits solely from a magma composition label. Require source inventory, process pathway, physical trap, preservation and a mass balance.

## 19. Hydrothermal ore formation and fluid chemistry

Hydrothermal deposits form when fluids transport metals and ligands and then lose carrying capacity through cooling, boiling, pressure change, mixing, pH/redox change, wall-rock reaction or ligand destruction. Metal transport can involve chloride, bisulfide, carbonate and other complexes.

Fluid source may be magmatic, meteoric, metamorphic, basinal, seawater-derived or mixed. Deposit chemistry depends on fluid evolution and host rocks. Fluid inclusions, mineral chemistry, isotopes and textures constrain pathways but often allow competing models.

Thermodynamic models should use pressure-temperature-composition-dependent properties and aqueous speciation. Do not assume all hydrothermal ore is magmatic or all gold is transported by one ligand.

## 20. Major ore deposit families

Represent deposit families as process templates with parameterized conditions, not guaranteed resource recipes:
- porphyry Cu-Mo-Au systems;
- epithermal Au-Ag systems;
- skarn Fe-Cu-Zn-W systems;
- orogenic gold systems;
- volcanogenic massive sulfide (VMS) deposits;
- sediment-hosted stratiform copper;
- sedimentary exhalative Zn-Pb-Ag;
- magmatic Ni-Cu-PGE sulfides;
- layered mafic-ultramafic chromite/oxide deposits;
- iron oxide-copper-gold systems;
- banded iron formations;
- lateritic Ni-Co and bauxite;
- placer gold, cassiterite, ilmenite and heavy minerals;
- evaporite halite, gypsum and potash;
- carbonatite rare-earth and Nb deposits;
- pegmatite Li-Cs-Ta-Be deposits;
- phosphate and apatite accumulations;
- impact-related melt and shock concentration systems.

Each template needs a source, mobilization process, transport medium, deposition trigger, host geometry, competing sinks and preservation model.

## 21. Weathering profiles, regolith and critical-zone architecture

A weathering profile may include soil, saprolite, fractured bedrock, alteration fronts and fresh substrate. Boundaries are gradational and vary with lithology, climate, topography, erosion, tectonic uplift and hydrology. Chemical weathering can weaken rock and create porosity; physical weathering exposes new surfaces.

Represent parent material, profile depth, mineral transformations, porosity, reactive surface area, water storage, redox zonation and biological influence. Weathering depth is dynamic and may be truncated by erosion or buried by sediment.

Do not make soil and regolith merely surface textures; they are reactive reservoirs and hydrological infrastructure.

## 22. Chemical weathering mechanisms

Mechanisms include hydrolysis, dissolution, hydration, oxidation, reduction, carbonation, complexation, ion exchange, ligand-promoted dissolution and biologically mediated reactions. Temperature and moisture influence rates but are not sufficient controls. Mineral composition, grain size, fluid chemistry, residence time, flow and saturation matter.

Weathering products include clays, oxides, hydroxides, carbonates, sulfates, salts and dissolved species. Reaction pathways can vary vertically and laterally within one landscape. Preserve inherited minerals and reaction fronts.

## 23. Physical weathering and chemical-mechanical feedback

Freeze-thaw, thermal fatigue, salt crystallization, unloading, abrasion, impact gardening and biological root/fungal action fragment rock and expose new surfaces. Chemical alteration weakens grain boundaries and promotes physical disaggregation. Erosion removes weathered products, exposing fresh rock and changing reaction supply.

Couple geomorphology to geochemistry: sediment flux exports elements and reactive surface area; deposition changes burial and diagenesis. Do not treat weathering and erosion as independent sliders.

## 24. Planetary surface weathering diversity

Earth-like weathering requires liquid water and suitable chemistry, but other bodies can experience:
- oxidation and hydration on Mars;
- sulfur-rich volcanic alteration on Io;
- space-weathering and impact gardening on airless bodies;
- hydrocarbon/organic surface chemistry on Titan;
- brine and ice-rock reactions on ocean worlds;
- CO2 frost, salts and transient brines on cold planets;
- thermal and photochemical alteration on Mercury;
- acidic sulfate and sulfur chemistry on Venus.

Each world needs its own atmosphere, temperature, radiation, liquid stability, oxidant supply, water activity and transport context. A terrestrial soil model should not be transplanted unchanged.

## 25. Mars: clay, sulfate, carbonate and oxidative weathering archives

Martian phyllosilicates, sulfates, iron oxides/oxyhydroxides, carbonates and halides record diverse aqueous conditions. Assemblages depend on protolith, water-to-rock ratio, temperature, atmosphere, oxidants, fluid openness and duration. Thick clay-bearing stratigraphies may record prolonged leaching and landscape/climate controls; water and cations can be sequestered in alteration minerals.

Recent modeling explores low-temperature oxidative alteration involving oxychlorine species, while other models show that feldspar-rich protoliths, transport mode and W/R affect carbonate composition and distribution. These are constrained scenarios, not a single settled history. Preserve alternative pathways and uncertain absolute rates.

## 26. Ocean worlds and water-rock geochemistry

Ocean-world geochemistry depends on rock composition, water-rock ratio, pressure, ocean salinity, pH, redox state, ice shell transport, tidal heating and seafloor circulation. High-pressure ice may separate liquid ocean from rocky mantle on some bodies, altering exchange. Brines can concentrate salts and change mineral saturation.

Hydrothermal products may be consumed, diluted, precipitated or trapped before reaching the ocean or plume. A plume composition is not a direct unmodified sample of the seafloor. Couple transport and reaction along the path.

## 27. Atmospheric geochemistry and gas-rock exchange

Atmospheric gases interact with minerals through dissolution, oxidation, carbonation, sulfation, hydration, photochemistry and deposition. Volcanic outgassing, impact delivery, biological production, surface sinks and escape shape atmospheric composition.

Dust transports mineral aerosols; precipitation and condensation scavenge soluble species. Gas-rock exchange depends on temperature, humidity, surface area, reaction kinetics and boundary-layer transport. Track source and sink fluxes with atmosphere ownership.

## 28. Sedimentary geochemistry, burial and diagenesis

Sediments accumulate detrital grains, precipitated minerals, organic matter, pore water and authigenic phases. During burial, compaction, pressure, temperature, fluid expulsion, microbial metabolism and mineral reactions alter the sediment. Diagenesis can dissolve, replace, cement, recrystallize or concentrate minerals.

Redox fronts can migrate with organic matter degradation and fluid supply. Early diagenetic minerals may preserve environmental signals or overprint primary depositional composition. Preserve stratigraphic order, cross-cutting relationships and paragenesis.

## 29. Evaporites and brine evolution

Evaporite precipitation follows brine composition, evaporation/freezing, temperature, pressure, water activity and mineral saturation. Halite, gypsum/anhydrite, carbonates, sulfates, chlorides and potash salts form in sequences that depend on starting chemistry and replenishment. Cryogenic brine concentration can produce related but not identical fractionation.

Evaporites preserve climate, hydrology and basin restriction information, but later dissolution/recrystallization may erase or modify primary textures. Track brine source, evaporation/freeze concentration, mineral sequence and basin history.

## 30. Adsorption, ion exchange and colloidal/nanoparticle transport

Clay minerals, Fe/Mn oxides, organic matter and other surfaces sorb ions with pH- and ionic-strength-dependent selectivity. Ion exchange can release or retain nutrients and metals. Colloids and nanoparticles can transport strongly sorbed elements, but nanoscale inclusions alone do not prove colloidal transport.

Distinguish surface complexation, lattice substitution, discrete nanoparticles, colloidal transport and solid-state redistribution. Sampling/preparation can bias nanoparticle abundance and interpretation. Require multiple lines of evidence before assigning a transport mechanism.

## 31. Biological geochemistry and biomineralization

Organisms alter geochemistry through uptake, excretion, redox metabolism, acid production, ligands, extracellular polymers, mineral nucleation and sediment stabilization. Microbes can mediate sulfide oxidation/reduction, iron/manganese cycling, carbonate precipitation, silica deposition and nitrogen transformations.

Biominerals include carbonate shells/skeletons, silica structures, phosphate hard tissues and magnetite crystals, among others. Biomineralization depends on organism physiology and local chemistry; not every mineral texture is biological. Preserve biogenic versus abiotic hypotheses separately.

## 32. Isotopes and geochemical tracers

Stable isotope ratios can trace sources and processes: H/O for water and hydrology; C for carbon sources and cycling; S for sulfur reservoirs and redox; N for nitrogen cycling; Fe, Si, Li, Mg, Sr and others for weathering, mineral formation and fluid evolution. Radiogenic isotopes (Sr, Nd, Pb, Hf, Os) trace source reservoirs and crustal evolution.

Interpretation requires mass balance, fractionation factors, source endmembers and mixing. A single isotope ratio rarely uniquely identifies a process. Preserve analytical uncertainty, standards, fractionation correction and alternative endmember models.

## 33. Isotope fractionation and kinetic effects

Fractionation can be equilibrium, kinetic, diffusion-controlled, biological, photochemical or non-mass-dependent. Temperature, reaction progress, phase changes and transport affect isotope signatures. Rayleigh distillation is valid only under its assumptions; open-system mixing and replenishment require different treatment.

Do not infer temperature or source directly from isotope ratio without a declared fractionation model. Track isotope inventories and phase-specific fractionation where needed; for low-cost simulation use bounded tracers with explicit assumptions.

## 34. Geochemical clocks and deep-time archives

Mineral ages and isotope systems constrain crystallization, alteration, metamorphism, sedimentation and exposure. Chronometers may be reset by heating, fluid alteration, diffusion, recrystallization or shock. Detrital minerals may inherit older ages. A measured age may date one event rather than the whole rock.

Preserve event chronology as a graph: protolith formation, intrusion, alteration, deformation, weathering, sedimentation, burial, metamorphism, uplift and exposure. Avoid treating a sample age as a single unambiguous world age.

## 35. Mineral textures, paragenesis and geological memory

Textures encode reaction and transport history: zoning, replacement fronts, veins, inclusions, exsolution, overgrowths, fractures, breccias, cements and cross-cutting relationships. Paragenetic sequences order mineral formation and alteration events. Later processes may overprint but not necessarily erase earlier records.

Represent mineral bodies with a persistent event history and links to fluid/melt parcels, host lithology, pressure-temperature conditions and observations. Resource grade and mineral identity should be queryable at a location and time, not just current biome state.

## 36. Geochemical exploration and resource inference

Exploration combines geological mapping, geochemistry, mineral chemistry, hydrogeochemistry, geophysics, remote sensing, geochronology and structural context. Anomalies can be proximal or distal, dispersed by groundwater, dust, rivers, ice or sediment. Background composition varies by lithology and environment.

A high concentration may be a transported anomaly, not an in-place deposit. Distinguish detection, anomaly classification, source attribution, resource estimation and economic interpretation. Seedrift may model scientific discovery without requiring economic extraction mechanics.

## 37. Sampling, analytical methods and observation operators

Relevant methods include XRF, ICP-MS, ICP-OES, electron microprobe, LA-ICP-MS, SIMS, TIMS, isotope-ratio mass spectrometry, XRD, Raman, IR/reflectance spectroscopy, Mössbauer spectroscopy, X-ray absorption, SEM/TEM, fluid inclusion analysis and in-situ electrochemical sensors.

Each instrument has detection limits, matrix effects, calibration, spatial resolution, sample preparation bias and uncertainty. A sensor measures a proxy or signal; mineral abundance and chemical history are inferred through models. Preserve raw data, calibration and processing lineage.

## 38. Thermodynamic databases, kinetics and numerical methods

Potential methods:
- Gibbs-energy minimization and phase-equilibrium solvers;
- aqueous speciation and activity models;
- mineral saturation and reaction-path calculations;
- kinetic dissolution/precipitation networks;
- advection-dispersion-reaction transport;
- reactive surface-area evolution;
- melt/crystal/fluid partitioning;
- isotope mass balance and fractionation;
- sediment diagenesis and redox-front models;
- Monte Carlo and Bayesian inversion;
- reduced-order lookup tables for runtime.

Numerical safeguards include positivity, element/charge conservation, thermodynamic consistency, phase bounds, kinetic stiffness handling, mesh/time convergence, and explicit solver residuals. Never silently remove precipitates or dissolved mass to stabilize a simulation.

## 39. Proposed Seedrift geochemical architecture

Logical ownership:
- Planetary composition registry: initial and evolving element/isotope inventories.
- Mineral phase registry: phase identity, stoichiometry, properties and stability data.
- Geochemical reservoir service: inventories by domain and phase.
- Fluid speciation service: aqueous species, activities, complexes and pH/alkalinity.
- Reaction network service: kinetic/equilibrium reaction extents and products.
- Weathering profile service: parent material, regolith and alteration fronts.
- Magmatic partitioning service: melt/crystal/fluid trace-element transfer.
- Ore system service: deposit process templates and concentration/trapping history.
- Sediment/diagenesis service: burial, pore water and authigenic reactions.
- Isotope tracer service: isotope inventory, fractionation and source mixing.
- Geochemical observation operator: sensor/sample measurement simulation.
- Inference/provenance service: hypotheses, uncertainty and event lineage.

No service may silently own or mutate another service's inventory. Shared interfaces are explicit transfer contracts.

## 40. Proposed logical services

These are proposals, not verified existing runtime components:
1. PlanetaryCompositionRegistry
2. ElementInventoryLedger
3. IsotopeInventoryLedger
4. MineralPhaseRegistry
5. MineralPropertyDatabase
6. PhaseEquilibriumService
7. SolidSolutionPartitioningService
8. ReactiveSurfaceAreaService
9. MineralKineticsService
10. AqueousSpeciationService
11. ActivityCoefficientService
12. PHAlkalinityBufferService
13. RedoxElectronBalanceService
14. WaterRockReactionService
15. SilicateWeatheringService
16. CarbonateSystemService
17. SulfurCycleService
18. IronManganeseRedoxService
19. NutrientGeochemistryService
20. HalogenBrineEvolutionService
21. TraceElementPartitioningService
22. MagmaticDifferentiationGeochemistryService
23. HydrothermalOreFormationService
24. OreDepositProcessTemplateRegistry
25. RegolithWeatheringProfileService
26. PhysicalChemicalWeatheringCoupler
27. PlanetarySurfaceGeochemistryProfileService
28. OceanWorldWaterRockChemistryService
29. AtmosphericGasRockExchangeService
30. SedimentDiagenesisService
31. EvaporiteEvolutionService
32. SorptionIonExchangeService
33. NanoparticleTransportEvidenceService
34. BiomineralizationService
35. StableIsotopeFractionationService
36. RadiogenicIsotopeTracerService
37. GeochemicalChronologyGraphService
38. MineralParagenesisMemoryService
39. GeochemicalExplorationObservationService
40. GeochemicalInverseModelService
41. GeochemicalReactionScheduler
42. GeochemicalConservationAuditService

## 41. Data contracts

**ElementInventory:** domain ID, element/isotope, amount, unit, phase, oxidation state, uncertainty, owning service and provenance.

**MineralPhaseInstance:** phase ID, formula, modal amount, composition, grain size, texture, stability range, reactive surface area, alteration state and lineage.

**FluidParcel:** mass, solvent, species, activity/speciation, pH, alkalinity, redox state, temperature, pressure, salinity, isotope ratios, source and uncertainty.

**ReactionDefinition:** balanced reactants/products, stoichiometry, kinetic law, thermodynamic data, validity range, catalysts/inhibitors and model version.

**ReactionEvent:** location/time, reaction extent, reactant consumption, product generation, energy change, surface area, solver residual and provenance.

**OreSystemRecord:** deposit family hypothesis, source inventory, transport medium, ligand chemistry, deposition trigger, host structure, grade distribution, tonnage uncertainty, preservation state and evidence links.

**WeatheringProfile:** parent lithology, horizon geometry, mineral phases, water flux, W/R, pH/redox, alteration fronts, solute export and erosion history.

**GeochemicalObservation:** sample/instrument, measured analyte, value/unit, detection limit, calibration, matrix, spatial/temporal support, uncertainty, processing lineage and inferred targets.

**ParageneticEvent:** event type, mineral assemblage, relative/absolute age, pressure-temperature-fluid conditions, cross-cutting links, source parcel and confidence.

## 42. Conservation and coupling contracts

Every geochemical update must preserve:
- elemental mass by element and isotope;
- charge in aqueous/electrochemical systems;
- redox/electron balance across reactions;
- fluid mass and phase partitioning;
- mineral solid mass and stoichiometry;
- carbon, sulfur, nitrogen and phosphorus cycle inventories;
- energy/enthalpy where reactions or phase transitions exchange heat;
- provenance from source material through transport, reaction and archive.

Cross-domain exchanges:
- interior/magma exports melt, heat and volatiles;
- volcanology exports ash, gases, melts and hydrothermal fluids;
- hydrology/ocean exports water and dissolved species;
- atmosphere exports oxidants, acids, aerosols and gas exchange;
- ecology exports uptake, excretion and biogenic reactions;
- geomorphology exports sediment and reactive surface area;
- cryosphere exports melt/brine/ice and salt partitioning;
- radiation system exports radiolytic species where modeled;
- observation systems receive read-only samples and produce evidence records.

A transfer must be applied once. Observations and inferred concentrations must never be written back as physical inventory without an explicit assimilation mechanism.

## 43. Safeguards and failure modes

1. Never treat mineral labels as unbounded resource inventories.
2. Conserve every element and isotope across modeled transfers.
3. Conserve charge in aqueous and electrochemical reactions.
4. Close electron balance across coupled redox reactions.
5. Separate total concentration from chemical speciation and activity.
6. Distinguish pH from alkalinity and dissolved inorganic carbon.
7. Do not linearly average pH.
8. Preserve mineral solid-solution ranges and polymorph identity.
9. Do not force all compositions into ideal endmembers.
10. Distinguish equilibrium from kinetically limited assemblages.
11. Preserve metastable phases where plausible.
12. Declare thermodynamic database version and validity range.
13. Track reactive surface area separately from mineral mass.
14. Do not use powdered-laboratory rates as universal field rates.
15. Preserve water-to-rock ratio and system openness.
16. Track fluid provenance, residence time and flow history.
17. Do not assume all hydrothermal fluids are magmatic.
18. Do not assume one ligand transports all metals.
19. Require source, transport, trigger and trap for ore concentration.
20. Do not generate ore deposits as arbitrary biome rewards.
21. Distinguish in-place deposits from transported geochemical anomalies.
22. Preserve host-rock and tectonic context for deposit templates.
23. Track sulfide oxidation and acid generation explicitly.
24. Preserve Fe/Mn oxidation state and phase-specific sorption.
25. Do not equate total nutrient abundance with biological availability.
26. Track brine salt source and evaporation/freezing concentration.
27. Do not treat silicate weathering as a one-way CO2 sink in all settings.
28. Distinguish carbonate precipitation from net long-term carbon sequestration.
29. Preserve weathering, erosion and sediment transport coupling.
30. Do not apply modern Earth oxygen conditions to ancient or alien worlds.
31. Use body-specific liquid stability and atmosphere/oxidant context.
32. Do not assume Martian alteration minerals have one unique formation pathway.
33. Do not infer seafloor chemistry directly from plume composition without transport.
34. Preserve ocean-world high-pressure ice and brine partitioning where relevant.
35. Distinguish colloids, nanoparticles, inclusions and solid-state redistribution.
36. Do not infer biological origin from mineral texture alone.
37. Preserve isotope source endmembers and fractionation assumptions.
38. Do not infer a unique process from a single isotope ratio.
39. Distinguish mineral formation age from later alteration/resetting ages.
40. Preserve paragenetic order and cross-cutting chronology.
41. Account for sampling bias, detection limits and matrix effects.
42. Do not equate sensor proxy with direct mineral abundance.
43. Preserve uncertainty and alternative inverse models.
44. Enforce positivity and phase-fraction bounds.
45. Expose solver residuals and non-convergence.
46. Never silently discard precipitates, solutes or sediment mass.
47. Avoid duplicate ownership of carbon, sulfur, water and heat inventories.
48. Use deterministic reaction scheduling and idempotent replay.
49. Keep scientific discovery separate from economic valuation.
50. Do not claim proposed services are implemented without repository evidence.

## 44. Integrated scenarios

1. Basaltic crust undergoes low-W/R alteration and forms clay-rich horizons.
2. High water flux leaches cations and exports dissolved silica downstream.
3. Clay formation sequesters water and cations over long time periods.
4. Silicate weathering exports alkalinity to an ocean and marine reverse weathering modifies it.
5. Sulfide oxidation generates acidity and mobilizes trace metals.
6. Reducing groundwater dissolves Fe oxides and releases sorbed phosphorus/arsenic.
7. A hydrothermal fluid transports Cu as complexes and deposits sulfide after mixing.
8. A magma chamber reaches sulfide saturation and removes Ni-Cu-PGE from silicate melt.
9. Fractional crystallization enriches incompatible elements in residual melt.
10. A pegmatitic melt forms rare-element minerals after late-stage volatile concentration.
11. A porphyry-style system develops alteration zoning around an intrusion.
12. A VMS system forms sulfide deposits at a submarine hydrothermal discharge zone.
13. A placer system concentrates dense minerals through hydraulic sorting.
14. An evaporating brine precipitates salts in a sequence controlled by composition.
15. A carbonate system alternates dissolution and precipitation as pH/alkalinity change.
16. A redox front migrates through sediment and forms mineral bands.
17. Microbial sulfate reduction precipitates sulfides and changes metal availability.
18. A weathering profile is truncated by erosion and buried by transported sediment.
19. Ancient Martian basalt alters under different oxidant and W/R scenarios.
20. Chlorate-mediated Fe oxidation changes secondary mineral assemblages under cold conditions.
21. A plume carries ocean solutes that precipitate during ascent and depressurization.
22. An icy crust freezes brine and concentrates salts into residual liquid.
23. Dust transports iron-bearing minerals and changes atmospheric/surface chemistry.
24. A later hydrothermal pulse overprints an earlier ore assemblage while preserving cross-cutting veins.
25. A detrital zircon age records source terrane history rather than sediment deposition.
26. Isotope mixing yields multiple plausible source endmembers.
27. A nanoparticle-rich sample is reinterpreted after preparation bias is identified.
28. A geochemical anomaly is traced upstream to a concealed deposit.
29. Weathering releases phosphorus that is then adsorbed by Fe oxides.
30. A carbonate deposit forms but is later dissolved, preventing permanent carbon storage.

## 45. Implementation dependencies and order

1. Define units, coordinates, epochs and canonical element/isotope identifiers.
2. Establish ownership and conservation ledgers for each reservoir.
3. Define mineral phase, fluid parcel and reaction schemas.
4. Add elemental inventory transfers and deterministic event lineage.
5. Add a limited mineral-property and thermodynamic database with validity metadata.
6. Add bounded aqueous speciation, pH/alkalinity and redox state.
7. Add mineral reaction kinetics and reactive surface area.
8. Add water-rock reaction and weathering profiles.
9. Couple weathering to hydrology, erosion and sediment transport.
10. Add carbon/sulfur/iron/nutrient cycles with explicit element budgets.
11. Add magmatic partitioning and ore-forming process templates.
12. Add hydrothermal fluid chemistry and mineral precipitation.
13. Add sediment diagenesis and evaporite evolution.
14. Add stable/radiogenic isotope tracers and chronology.
15. Add body-specific Mars/ocean-world/airless-body geochemical regimes.
16. Add observation operators, sampling bias and uncertainty-aware inference.
17. Consider full equilibrium/reactive-transport solvers only after reduced ledgers are reliable.

## 46. Open research questions

- How should a runtime phase database balance physical breadth with validated parameter ranges?
- Which elements need individual tracking and which can be safely grouped in low-cost regions?
- How can reactive surface area evolve without expensive grain-scale simulation?
- What reduced model best captures pH, alkalinity and redox fronts?
- How should ore-forming templates remain causal without making every deposit deterministic?
- How should planetary composition and oxidation state vary through accretion and differentiation?
- How should ocean-world plume transport preserve chemical fractionation and precipitation?
- Which isotope systems provide the greatest value for planetary discovery gameplay and scientific inference?
- How should metastability and kinetic inhibition persist across deep time?
- How can sedimentary archives preserve event order while allowing diagenetic overprinting?
- How should uncertainty in thermodynamic databases propagate into mineral predictions?
- What minimum observations distinguish a real ore body from a transported geochemical anomaly?

## 47. Research synthesis and Seedrift recommendation

Recent research supports a process-first approach. Hydrogeochemical exploration works because groundwater integrates geochemical signals from depth, but anomalies depend on speciation, redox, dispersion and background lithology. Ore mineral chemistry and textures can reconstruct fluid evolution and source history, while thermodynamic models constrain possible deposition pathways. Planetary weathering records are similarly non-unique: Mars alteration assemblages depend on protolith, water/rock ratio, oxidant availability, atmosphere, temperature and landscape evolution. Silicate weathering links continental and marine systems rather than ending at the shoreline.

Seedrift should therefore treat geochemistry as a conserved, provenance-aware network of reservoirs and reactions. The highest-value initial implementation is not a universal equilibrium solver; it is explicit element inventory, typed fluid/mineral transfers, bounded reaction networks, weathering/erosion coupling and persistent paragenetic history. Higher-fidelity thermodynamics and isotope inference can then be introduced without corrupting the causal foundations.

## 48. Current runtime status and scope boundary

This document is research and architecture guidance. It does not claim Seedrift currently implements a complete planetary geochemistry engine, Gibbs-energy minimizer, aqueous speciation solver, ore genesis simulator, isotope fractionation solver, reactive transport system, mineral paragenesis archive or geochemical inverse model.

Existing atmosphere, hydrology, geology, volcanology, geothermal and ecological systems are simplified foundations and must be inspected independently before any implementation claim. No runtime code was changed for this research document.

## Selected references

1. “Earth’s silicate weathering continuum” (2025), *Nature Geoscience*. https://www.nature.com/articles/s41561-025-01743-y
2. Moore et al. (2025), “Deep chemical weathering on ancient Mars landscapes driven by erosional and climatic patterns,” *Nature Astronomy*. https://www.nature.com/articles/s41550-025-02584-w
3. “Thermodynamic modeling of hydrothermal ore deposit formation” (2025), *Ore Geology Reviews*. https://doi.org/10.1016/j.oregeorev.2024.106436
4. Amoldago & Sunkari (2026), “Application of Hydrogeochemistry in Mineral Exploration: A Systematic Review of Global Practices, Emerging Trends, and Future Directions,” *Minerals*. https://doi.org/10.3390/min16050451
5. Hu, Zhang & Lv (2026), “Using Mineral Chemistry to Characterize Ore-Forming Processes: An Introduction,” *Minerals*. https://www.mdpi.com/2075-163X/16/1/84
6. “A review of hydrogeochemical techniques for mineral exploration: history, present and future” (2025), *Geochemistry: Exploration, Environment, Analysis*. https://doi.org/10.1144/geochem2024-065
7. “Rock Physics of the Critical Zone: Models, Inversion, and Interpretation” (2026), *Reviews of Geophysics*. https://doi.org/10.1029/2025RG000912
8. “Paragenetic Formation of Aqueous Alteration Minerals Under Volcanically Active, Oxidative Weathering Conditions on Mars” (2026), *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2026JE009895
9. “The Role of Chlorate-Driven Oxidative Weathering in Shaping Clay Deposits on Mars” (2026), *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2025JE009493
10. “Alteration of Feldspar-Rich Rocks on Ancient Mars and Its Possible Link to Ca/Fe-Rich Carbonates” (2026), *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2025JE009358
11. “Molten Salts: Fluid Inclusion Record and Role in Forming Mineral Deposits” (2026), *Annual Review of Earth and Planetary Sciences*. https://doi.org/10.1146/annurev-earth-040523-023602
12. “Nanominerals in geochemistry: A critical review of formation, transport and analytical evidence” (2026), *Geochemistry*. https://doi.org/10.1016/j.chemer.2026.126500
13. “Chalcopyrite geochemistry: Advancements and implications in ore deposit research” (2025), *Ore Geology Reviews*. https://doi.org/10.1016/j.oregeorev.2025.106528
14. “A critical review of Sr-K-Mg-Li-Os isotopes for the study of continental weathering” (2026), *Journal of Asian Earth Sciences*. https://doi.org/10.1016/j.jseaes.2026.107004
15. “Differentiation between Fe and Sc in phyllosilicate clays as a proxy for redox state of weathering front” (2025), *Global and Planetary Change*. https://doi.org/10.1016/j.gloplacha.2025.104985

---
**Completion:** Research document authored and indexed. Proposed architecture only. No runtime code changed; no tests, audits, benchmarks or gameplay validation performed.
