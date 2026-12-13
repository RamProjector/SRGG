# Seedrift Geological–Biological Co-evolution, Oxygenation and Nutrient Cycles Research — 2026-12-01

**Scope:** Mineral evolution, planetary redox transitions, oxygenic and anoxygenic metabolisms, atmospheric/ocean oxygenation, carbon/nitrogen/phosphorus/sulfur/iron cycles, nutrient limitation, microbial ecosystem succession, sedimentary feedbacks, and geological records of biological change.

**Status:** Research and architecture guidance only. Earth history is a reference case, not a universal planetary template. The timing, magnitude, and mechanisms of several early Earth transitions remain debated. No global biogeochemical evolution solver is claimed implemented in Seedrift.

## 1. A planet and its biosphere co-evolve

The biosphere is both a product of planetary conditions and a geological forcing. Organisms alter redox chemistry, nutrient availability, mineral precipitation, sediment composition, atmospheric gases, and climate. Geological processes in turn regulate habitat, nutrient supply, ocean circulation, and the long-term availability of electron donors and acceptors.

A useful causal loop is:
1. Mantle, crust, atmosphere, and ocean establish initial reservoirs and fluxes.
2. Weathering, volcanism, hydrothermal circulation, and impacts redistribute elements.
3. Microbial metabolisms exploit available redox disequilibria.
4. Biological products change sediment chemistry, nutrient recycling, and atmospheric/ocean composition.
5. New environmental conditions select for different metabolisms and ecosystems.
6. The changed biosphere modifies planetary fluxes again.

This is not a one-way progression toward modern Earth. Feedbacks can stabilize, destabilize, or reverse local conditions.

## 2. Mineral evolution and the biosphere

Mineral diversity changes as planetary conditions change. Early mineral assemblages were shaped by accretion, differentiation, magma oceans, mantle/crust redox state, and volcanic outgassing. Later, liquid water, weathering, sedimentation, and biological processes generated new mineral environments and mineral species.

Biological influence includes:
- oxidation of dissolved Fe(II), sulfide, and other reduced species;
- production of oxygen and organic ligands;
- local pH and redox changes in microbial mats and sediments;
- biomineralization and biologically mediated precipitation;
- organic matter burial and diagenetic mineral transformations.

Mineral diversity is not a direct measure of biological complexity. Abiotic processes can produce substantial mineral diversity, and biological effects may be indirect or preserved ambiguously. For Seedrift, mineral phases should be consequences of composition, temperature, pressure, fluid chemistry, redox state, and reaction pathways—not merely labels unlocked by an evolutionary era.

## 3. Early atmosphere and hydrosphere redox history

A 2026 review reconstructs early atmosphere/hydrosphere formation through volatile accretion and magma-ocean/secondary outgassing. It argues that the mantle approached modern redox conditions over a long interval, free oxygen in parts of the hydrosphere preceded the atmospheric Great Oxidation Event, and atmosphere/hydrosphere oxygenation was delayed by interacting geological and geochemical sources and sinks.

The broad implication is that atmospheric composition cannot be inferred directly from a single biological productivity value. Oxygen sources must be compared with sinks such as reduced volcanic gases, oxidation of crustal minerals, reduced ocean species, and organic matter oxidation. A biosphere can produce oxygen locally while the global atmosphere remains nearly anoxic if sinks consume it.

Avoid fixing a single Earth-like timeline into all generated planets. The same biology under a different mantle redox state, volatile inventory, tectonic regime, ocean chemistry, or stellar spectrum can produce a different atmospheric trajectory.

## 4. Oxygenic and anoxygenic metabolisms

Photosynthesis is not a single process. Anoxygenic phototrophs use light but do not produce oxygen; they can use electron donors such as sulfide, hydrogen, or ferrous iron depending on metabolism. Oxygenic photosynthesis uses water as the electron donor and releases molecular oxygen.

The emergence of oxygenic photosynthesis did not instantly oxygenate the whole planet. Local oxygen oases can occur near productive microbial communities, while deeper waters, sediments, and the atmosphere remain reducing. Atmospheric oxygen accumulation depends on net organic carbon and reduced sulfur burial, oxidative weathering, volcanic/metamorphic reductant fluxes, and other sinks.

A simulation should distinguish:
- gross oxygenic photosynthetic production;
- net primary production after respiration and remineralization;
- organic carbon burial;
- reduced sulfur burial;
- oxidation of reduced minerals and gases;
- oxygen consumption in water columns and sediments;
- air-sea gas exchange and atmospheric accumulation.

Gross production is not equivalent to net oxygen accumulation.

## 5. The Great Oxidation Episode was dynamic and uncertain

The initial atmospheric oxygen rise is commonly placed around 2.4–2.45 billion years ago, but estimates of oxygen levels and trajectory remain uncertain and span orders of magnitude. Recent synthesis emphasizes competing interpretations and the difficulty of translating proxy records into precise global atmospheric oxygen values.

The 2026 Nature Communications study of phosphorus cycling across late Great Oxidation glaciations proposes that enhanced weathering after glaciation supplied phosphorus and stimulated oxygenation, while changing sulfate availability and ocean redox state altered sedimentary phosphorus recycling. These feedbacks may have contributed to oxygen instability during the transition.

For Seedrift, represent oxygenation as a dynamic transition governed by competing source/sink fluxes and nutrient feedbacks, not a threshold event triggered by one organism.

## 6. Oxygen is spatially heterogeneous

Atmospheric oxygen, surface-water oxygen, deep-ocean oxygen, porewater oxygen, and local microbial microenvironments can differ strongly. Stratification, circulation, organic matter supply, water depth, sediment oxygen demand, and local photosynthesis determine gradients.

A planet may have:
- oxic surface waters over anoxic deep water;
- oxygenated coastal lagoons beside euxinic basins;
- oxygen oases around microbial mats;
- anoxic sediments beneath oxygenated water;
- seasonal or episodic oxygenation;
- local oxygen accumulation without persistent atmospheric oxygen.

Do not use one global ocean O2 scalar to drive all marine ecology. Use connected water masses or regional reservoirs with exchange and local consumption/production.

## 7. Carbon cycle and organic matter burial

The carbon cycle links atmospheric CO2, dissolved inorganic carbon, biomass, dissolved/particulate organic carbon, carbonate minerals, sediments, and mantle/crust reservoirs. Photosynthesis transfers inorganic carbon into organic matter; respiration and remineralization return it. Burial can remove reduced carbon from rapid exchange, while weathering and volcanic/metamorphic degassing return carbon over longer timescales.

Organic carbon burial is important to net oxygen accumulation because burial prevents a fraction of photosynthetically produced organic matter from being immediately reoxidized. It is controlled by productivity, preservation, sedimentation, oxygen exposure time, mineral association, and basin conditions.

A robust model separates production, export, remineralization, burial, and later geological reoxidation. Do not equate high productivity with high burial.

## 8. Nitrogen cycle evolution

Nitrogen availability and speciation changed with environmental redox state and microbial metabolism. Before biological nitrogen fixation evolved, bioavailable nitrogen could be supplied by abiotic processes including lightning, photochemistry, impacts, and hydrothermal activity. Nitrogen fixation later expanded the biological supply of fixed nitrogen from atmospheric N2.

Relevant transformations include:
- nitrogen fixation: N2 to biologically available reduced nitrogen;
- assimilation and remineralization;
- nitrification under suitable oxygen conditions;
- denitrification and anammox under low-oxygen/anoxic conditions;
- dissimilatory nitrate reduction to ammonium;
- burial and sedimentary recycling.

The pathways require different electron donors/acceptors and environmental windows. A single nitrogen nutrient meter cannot capture this. Track nitrogen species and transformation fluxes, with explicit redox constraints.

## 9. Phosphorus as a nutrient and oxygenation feedback

Phosphorus is often a limiting nutrient for primary production. Its availability depends on weathering, mineral dissolution, adsorption to iron oxides, organic matter remineralization, authigenic mineral formation, and sediment recycling.

Redox changes can reverse phosphorus retention:
- under oxic conditions, iron(III) oxyhydroxides can sorb phosphate;
- under reducing conditions, reductive dissolution can release associated phosphorus;
- sulfide can remove reactive iron and alter the sediment's phosphorus-trapping capacity;
- phosphorus released from sediments can stimulate productivity, increasing organic matter export and oxygen demand/production depending on burial and remineralization.

The sign of the net feedback depends on the coupled system. More phosphorus can increase photosynthetic oxygen production but also increase organic matter remineralization and local oxygen consumption. Burial efficiency and spatial setting determine whether this promotes atmospheric oxygenation.

## 10. Sulfur cycle and microbial redox niches

Sulfur exists in multiple oxidation states and phases: sulfide, elemental sulfur, thiosulfate, sulfite, sulfate, organic sulfur, and mineral sulfides/sulfates. Microbes can oxidize reduced sulfur or reduce sulfate, coupling these transformations to carbon metabolism and other electron-transfer pathways.

Sulfur is a nutrient, redox buffer, mineral-forming element, and record of past environmental conditions. Sulfur isotope patterns are valuable but can be altered by multiple processes, including microbial fractionation, photochemical reactions, sedimentary diagenesis, and mixing.

Do not infer one unique ancient environment from one sulfur isotope ratio. A model should track sulfur species and preserve the process history that generated the signature.

## 11. Iron cycle and mineral redox

Iron is abundant in planetary crusts and is biologically important. Fe(II) is relatively soluble under many anoxic conditions; Fe(III) commonly forms poorly soluble oxides/hydroxides in oxygenated environments. Microbial iron oxidation and reduction can therefore strongly influence iron transport, sediment formation, and redox buffering.

Iron cycling also couples to phosphorus because iron oxides can bind phosphate. Sulfide can precipitate iron sulfides, removing reactive iron from the water/sediment pool. This links Fe, P, S, and O cycles into a tightly coupled network.

Track dissolved, particulate, mineral-bound, and biologically accessible iron pools separately. Redox transformation does not necessarily mean elemental iron is added or removed from the system.

## 12. Microbial ecology and metabolic succession

Microbial ecosystems are structured by energy sources, electron donors/acceptors, nutrients, temperature, pH, salinity, pressure, and transport. Metabolic guilds can occupy different layers of a mat, sediment, vent mixing zone, or water column. Cross-feeding links the waste products of one guild to the resources of another.

Potential guild abstractions include:
- fermenters;
- methanogens and methane oxidizers;
- sulfate reducers and sulfur oxidizers;
- iron reducers and iron oxidizers;
- anoxygenic phototrophs;
- oxygenic phototrophs;
- aerobic and anaerobic heterotrophs;
- nitrogen fixers and nitrogen-transforming guilds.

These are functional guilds, not a claim that each arose in a known strict chronological sequence. The order and timing of early metabolisms remain debated.

A guild should only grow when its energy reaction is feasible, required electron donors and acceptors are accessible, nutrients are sufficient, and local physical conditions are tolerable. Competition and cross-feeding should emerge from shared resource and waste ledgers rather than scripted dominance.

## 13. Climate and planetary feedbacks

Biological and geological transitions can affect climate through CO2 and CH4 changes, organic carbon burial, weathering, aerosol production, and changes in ocean circulation. Climate in turn alters weathering rates, nutrient delivery, ice cover, ocean stratification, and habitat area.

Glaciations can increase weathering during deglaciation and change nutrient fluxes. Ocean stagnation can expand anoxia and alter nutrient recycling. Volcanism can deliver CO2 and reduced gases while also changing nutrient supply through fresh rock exposure.

These feedbacks can create tipping-like transitions, but do not assume every transition is a mathematically sharp bifurcation. Hysteresis and multiple stable states should be added only when the governing flux feedbacks support them.

## 14. Geological records and proxy interpretation

The rock record preserves indirect evidence: elemental abundances, mineral phases, stable and mass-independent isotope signatures, sediment textures, redox-sensitive trace metals, biomarkers, and fossils. Each proxy responds to multiple environmental and diagenetic processes.

A simulated geological archive should store the formation context:
- depositional environment and water depth;
- redox and nutrient state at deposition;
- mineral and organic composition;
- sedimentation rate and burial;
- later diagenesis, metamorphism, fluid alteration, and exposure;
- spatial mixing and uncertainty.

Do not store a proxy as a direct unambiguous measurement of a global variable. The observation model should transform underlying conditions into proxy signatures and include alteration/noise.

## 15. Earth-system modeling implications

The EONS model illustrates a coupled long-timescale architecture with atmosphere, ocean, geosphere, interactive biosphere, and C-N-P-O reservoirs. Its published model includes many fluxes among chemical reservoirs and demonstrates that nutrient limitation and climate feedbacks can emerge from coupled cycling.

The design lesson is not to reproduce a complex 257-flux model immediately. It is to build a transparent reservoir-and-flux framework:
- define reservoirs and units;
- define directed fluxes and stoichiometry;
- enforce elemental conservation;
- distinguish fast biological from slow geological processes;
- make boundary conditions explicit;
- separate local/regional states from global reservoirs;
- preserve model version and parameter provenance.

## 16. Seedrift architecture proposal

Separate responsibilities:
- **PlanetaryBoundaryConditions:** mantle redox, volcanic fluxes, stellar input, ocean/atmosphere initial inventories.
- **MineralEvolution:** mineral formation, weathering, alteration, and biological mineral feedbacks.
- **BiogeochemicalReservoirs:** atmosphere, ocean, sediments, crust, biomass, and dissolved/particulate species.
- **RedoxMetabolismRegistry:** explicit guild reaction definitions and electron donor/acceptor constraints.
- **NutrientCycling:** C/N/P/S/Fe transformations, uptake, recycling, and burial.
- **OceanStratification:** regional water masses, circulation, mixing, and redox gradients.
- **BiosphereEcology:** guild competition, cross-feeding, biomass and detritus.
- **SedimentArchive:** deposition, burial, diagenesis, and proxy generation.
- **ClimateFeedback:** greenhouse gas and albedo feedbacks at an appropriate slow cadence.
- **ObservationModel:** transform model states into isotope/mineral/trace-element evidence with uncertainty.

All fluxes should use shared stoichiometric definitions and explicit units. Long-timescale planetary evolution should not run in the same cadence as creature AI or second-scale regional ecology.

## 17. Conservation and numerical safeguards

- Conserve C, H, O, N, P, S, Fe and other tracked elements across all reservoirs.
- Enforce charge balance in aqueous speciation and redox transformations.
- Separate gross production, consumption, export, remineralization, burial, and geological return.
- Prevent negative reservoir inventories and cap fluxes by available reactants.
- Use explicit timescale separation and stable integration for stiff reactions.
- Do not infer atmospheric oxygen from gross photosynthesis alone.
- Track oxygen sources and geological/chemical sinks separately.
- Represent local oxygen oases and deep-ocean anoxia independently.
- Couple nutrient availability to speciation, mineral sorption, and redox conditions.
- Keep proxy formation separate from the underlying environmental state.
- Preserve uncertainty where proxy interpretation or ancient chronology is disputed.
- Ensure no process consumes or produces the same element twice through overlapping subsystems.

## 18. Recommended implementation tiers

**Tier 0 — planetary history metadata:** define initial volatile/mineral inventories, mantle redox class, ocean/atmosphere size, tectonic/volcanic regime, and external energy input.

**Tier 1 — reduced global reservoirs:** add atmosphere/ocean/sediment/geosphere C-N-P-S-Fe pools with bounded weathering, outgassing, biological uptake, and burial fluxes.

**Tier 2 — regional redox structure:** split oceans into surface/intermediate/deep reservoirs and sediments; add local oxygen oases, anoxic basins, stratification, and exchange.

**Tier 3 — microbial guilds:** introduce a small set of explicitly defined metabolic guilds with stoichiometric energy reactions, nutrient limitation, competition, and cross-feeding.

**Tier 4 — geological feedbacks and archive:** couple weathering, mineral precipitation, nutrient sorption/release, climate feedbacks, burial/diagenesis, and synthetic proxy records.

**Tier 5 — planetary evolutionary scenarios:** run accelerated deep-time scenarios with alternate initial conditions and parameter ensembles. This should be offline/low-frequency simulation, not frame-by-frame gameplay.

## 19. Validation scenarios

When implementation is explicitly approved:
- oxygenic photosynthesis in a reducing world with strong geological oxygen sinks;
- localized oxygen oasis with globally anoxic atmosphere/ocean;
- oxygen accumulation after sink flux declines or organic burial increases;
- phosphorus limitation and redox-dependent sediment recycling;
- nitrogen fixation expanding fixed-nitrogen availability;
- sulfate reduction and sulfur oxidation across anoxic/oxic interfaces;
- iron oxidation, iron-sulfide precipitation, and phosphate sorption coupling;
- nutrient pulse after enhanced weathering and subsequent depletion/recycling;
- ocean stratification with oxic surface and anoxic deep water;
- microbial cross-feeding with donor/acceptor and nutrient limitations;
- carbon burial and delayed geological reoxidation;
- proxy generation followed by diagenetic alteration;
- alternative mantle redox/volcanic outgassing histories producing different atmospheric outcomes.

Verify element and charge balances and compare qualitative trajectories with published coupled Earth-system models. Do not tune every generated planet to reproduce Earth's GOE.

## 20. Source notes

- Vulpius et al. (2026), *Formation and redox evolution of Earth’s early atmosphere and hydrosphere*, Nature Reviews Earth & Environment — volatile accretion/outgassing, mantle redox, hydrosphere formation, oxygen sources and sinks, and delayed atmospheric oxygenation.
- Lyons et al. (2024), *Co-evolution of early Earth environments and microbial life*, Nature Reviews Microbiology — microbial metabolisms and co-evolution of ocean, continent, and atmosphere chemistry.
- Stüeken et al. (2024), *Marine biogeochemical nitrogen cycling through Earth’s history*, Nature Reviews Earth & Environment — nitrogen sources, fixation, redox-dependent transformations, and ecosystem expansion.
- *The history of Earth’s sulfur cycle* (2025), Nature Reviews Earth & Environment — sulfur as nutrient, redox buffer, metabolism, and isotope archive; complexity of proxy interpretation.
- Crockford et al. (2026), *Revisiting the greatness of Earth’s great oxidation*, Communications Earth & Environment — uncertainty in atmospheric oxygen levels and alternative GOE trajectories.
- Alcott et al. (2026), *A nutrient control on oxygenation dynamics during Earth’s Great Oxidation Episode*, Nature Communications — phosphorus phase partitioning, sulfate/redox feedbacks, and oxygenation instability.
- *EONS: A New Biogeochemical Model of Earth's Oxygen, Carbon, Phosphorus, and Nitrogen Systems From the Archean to the Present* (2024), Journal of Geophysical Research: Biogeosciences — coupled reservoir/flux model with interactive biosphere and climate.
- Magnabosco et al. (2024), *Toward a Natural History of Microbial Life*, Annual Review of Earth and Planetary Sciences — microbial ecosystem and geobiological synthesis.
- Planavsky et al. (2021), *Evolution of the structure and impact of Earth’s biosphere*, Nature Reviews Earth & Environment — microbial productivity, anoxygenic photosynthesis, terrestrial mats, and biosphere-scale effects.

## 21. Limits and interpretation

Earth's deep-time record is incomplete and proxy interpretation is non-unique. The GOE's oxygen magnitude and trajectory remain debated. The timing of early metabolisms, their ecological importance, and the relative roles of tectonics, nutrient supply, and biological innovation are active research questions. A Seedrift model should represent alternative scenarios and uncertainty, not encode a single definitive Earth history or imply that Earth-like oxygenation is inevitable on inhabited planets.

## 22. Integration with prior Seedrift research

This research links directly to the previous electrochemistry/prebiotic chemistry, THMC, mantle/volcanic, atmospheric redox, hydrology, sediment transport, and ecological energy-budget work. It provides a long-timescale reservoir-and-flux layer above regional ecology and atmosphere simulation. Shared stoichiometry and conservation contracts are essential; the global history model should exchange bounded boundary conditions with regional simulation rather than duplicate its state.
