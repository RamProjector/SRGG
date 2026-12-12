# Deep-Time Biosphere Evolution: Oxygenation, Extinctions, Radiations and Planetary Transitions
**Research date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Scope:** Integrated Earth-system history, evolutionary macroecology and planetary habitability  
**Status:** Research and architecture guidance only. No runtime implementation is claimed.

## Executive synthesis

A biosphere evolves through a coupled sequence of planetary states, not along a simple ladder from primitive to complex. Geological processes alter the availability of water, nutrients, energy, habitat area and redox gradients. Life changes weathering, sedimentation, atmospheric composition, ocean chemistry and climate. These changes reshape selection and extinction risk. Long intervals of relative persistence can be interrupted by regime transitions, mass extinctions or ecological reorganizations. Recovery is not a rewind: surviving lineages, altered environments, empty niches, evolutionary innovations and contingent historical pathways create a different biosphere.

This research extends the prior Seedrift synthesis of planetary biospheres and origin/evolution of life into deep time. Its main conclusion is that a credible planetary-life model should represent **state transitions, fluxes, delays, thresholds, heterogeneous reservoirs and historical contingency**. It should not make atmospheric oxygen a direct proxy for complexity, treat extinction as a one-frame population deletion, or assume recovery restores the previous ecosystem.

The document integrates:
1. Archean-to-modern atmosphere, ocean and crustal redox evolution.
2. Oxygenic photosynthesis, nutrient controls, oxygen sinks and oxygenation delays.
3. Proterozoic ecological innovation and the long transition to complex ecosystems.
4. Phanerozoic climate-carbon regimes, continental geography and biodiversity turnover.
5. Mass extinction mechanisms, selectivity, ecological collapse and recovery.
6. Evolutionary radiations, ecosystem engineering and changing planetary feedbacks.
7. Deep-time archives, proxy uncertainty, preservation and temporal resolution.
8. Quantitative models and proposed Seedrift architecture.

## 1. Deep time requires a different causal vocabulary

### 1.1 Geological and ecological timescales

A planetary biosphere spans processes with radically different characteristic times:
- seconds to years: physiological responses, microbial growth, seasonal productivity, disturbance events;
- years to millennia: population turnover, succession, soil formation, local hydrological change;
- thousands to millions of years: migration, speciation, reef development, basin evolution, climate modes and many ecological regime shifts;
- millions to billions of years: tectonic reorganization, long-term carbon cycling, atmospheric oxygenation, mantle cooling, stellar evolution and planetary volatile loss.

A simulator should not update every process at one global timestep. Fast processes can be aggregated into fluxes or event summaries passed to slower reservoirs. Slow state variables should retain the integrated effects of fast activity without storing every microscopic event.

### 1.2 Deep time is an incomplete record

Earth history is reconstructed from multiple imperfect archives:
- sedimentary rocks and stratigraphic relationships;
- fossils and trace fossils;
- stable and radiogenic isotopes;
- mineral assemblages and redox-sensitive elements;
- biomarkers and molecular fossils;
- paleomagnetic data;
- genomic phylogenies and molecular clocks;
- numerical models constrained by geological observations.

These records differ in spatial coverage, preservation, dating precision, alteration and interpretive ambiguity. Fossils are not a census of all organisms. Biomarkers may be altered or have multiple sources. Isotope values can reflect several processes. Genomic trees are affected by horizontal gene transfer, extinction and model assumptions.

A defensible synthesis therefore tracks uncertainty and avoids false precision. A missing fossil is not proof of absence; a geochemical proxy is not a direct atmospheric measurement; a molecular-clock estimate is not an exact timestamp.

## 2. Early Earth: redox evolution before and during oxygenation

### 2.1 Atmosphere and hydrosphere as coupled reservoirs

The early atmosphere and hydrosphere evolved through accretion, magma-ocean degassing, volcanic outgassing, impacts, atmospheric escape, ocean formation, crustal alteration and biological activity. Their redox states were linked but not identical. Local surface waters, hydrothermal systems and shallow basins could sustain chemical conditions unlike the global atmosphere or deep ocean.

The 2026 review by Vulpius and colleagues synthesizes meteorite, ancient-rock and model evidence for formation and redox evolution of Earth's early atmosphere and hydrosphere, emphasizing the importance of reconstructing reservoirs jointly rather than treating atmospheric composition in isolation (Nature Reviews Earth & Environment, 2026, https://doi.org/10.1038/s43017-026-00803-0).

### 2.2 Oxygenic photosynthesis precedes atmospheric oxygen accumulation

Oxygenic photosynthesis generates molecular oxygen, but the existence of the metabolism does not imply immediate atmospheric oxygenation. Produced oxygen can be consumed by reduced volcanic gases, dissolved ferrous iron, reduced sulfur, organic matter and weathering products. Net accumulation depends on source fluxes, sink capacities, burial and the evolution of the solid Earth.

This distinction is fundamental for simulation:
- **gross oxygen production** is a biological flux;
- **net oxygen accumulation** is production minus sinks and exchanges;
- **atmospheric oxygen concentration** is a reservoir state;
- **ocean oxygenation** is a spatially heterogeneous response;
- **ecological oxygen availability** is a local habitat condition.

These quantities must not be collapsed into a single oxygen slider.

### 2.3 Great Oxidation Event: important, but not a single clean step

The Great Oxidation Event (GOE), conventionally placed around 2.4 billion years ago, marks the first sustained major accumulation of atmospheric oxygen. Its magnitude, timing, trajectory and atmospheric concentration remain actively debated. A 2026 review notes that defendable estimates of atmospheric O2 levels span orders of magnitude, with consequences for how the GOE is connected to biospheric evolution and exoplanet interpretation (https://doi.org/10.1038/s43247-026-03518-8).

The term “Great Oxidation Event” can obscure a protracted episode with changing source-sink balance. Recent work frames the first atmospheric rise as a longer interval around 2.43–2.06 Ga, with nutrient supply and organic-matter burial influencing oxygenation dynamics. A 2026 study specifically examines nutrient controls during the Great Oxidation Episode (Alcott et al., Nature Communications, https://www.nature.com/articles/s41467-026-76597-y).

### 2.4 Nutrient limitation and the oxygenation paradox

Oxygenic photosynthesis depends on nutrients. Increased continental weathering can supply phosphorus and trace elements, potentially stimulating productivity and oxygen production. Yet enhanced burial of organic matter on continents and in sediments can remove nutrients from circulation. Nutrient sequestration can eventually constrain productivity and alter the balance between oxygen sources and sinks.

The coupled feedback may be non-monotonic:
1. nutrient delivery increases productivity;
2. organic carbon production and burial increase;
3. burial changes redox balance and nutrient recycling;
4. nutrient limitation reduces further productivity;
5. oxygen accumulation responds to both production and sink evolution.

A simplified model that assumes more nutrients always means more atmospheric oxygen will miss these feedbacks.

### 2.5 Atmospheric and ocean oxygenation are not synchronous

Oxygenation is spatially and temporally heterogeneous. Local “oxygen oases” can occur before global atmospheric oxygen rises. The atmosphere may become more oxidizing while large ocean regions remain anoxic or ferruginous. Conversely, short-term ocean redox changes can diverge from atmospheric trends.

A 2025 study constrains the onset of persistent surface-ocean oxygenation during the GOE (Heard et al., https://doi.org/10.1038/s41467-025-66323-5). A 2026 synthesis describes a staged history in which atmospheric and oceanic oxygenation are positively coupled over billion-year scales but may diverge over million-year scales, with local heterogeneity persisting through major transitions (https://pmc.ncbi.nlm.nih.gov/articles/PMC13556354/).

For Seedrift, this supports separate state fields for atmosphere, surface ocean, deep ocean, sediments and local habitat redox.

## 3. Oxygenation and the evolution of life

### 3.1 Oxygen is both opportunity and stressor

Oxygen enables high-yield aerobic respiration, but it is chemically reactive and can damage cellular components. The expansion of oxygenated habitats creates new energetic opportunities while excluding or stressing anaerobic lineages. Some anaerobes persist in anoxic sediments, guts, wetlands, subsurface environments and stratified waters.

A planetary model should not represent oxygenation as a universal evolutionary upgrade. It creates winners, losers and new ecological partitioning.

### 3.2 Redox diversity supports metabolic diversification

An oxygen-poor world can still host rich microbial metabolisms using hydrogen, sulfur, iron, nitrogen compounds, carbon dioxide and organic substrates. As oxygen becomes available, aerobic respiration adds a powerful electron acceptor, while oxygen gradients create new niche boundaries. The resulting redox mosaic supports metabolic cross-feeding and layered communities.

The 2024 review on co-evolution of early Earth environments and microbial life synthesizes how microbial metabolisms both responded to and transformed the oceans, continents and atmosphere, and emphasizes the distinction between the origin of a metabolism and its later ecological proliferation (https://doi.org/10.1038/s41579-024-01044-y).

### 3.3 Eukaryotes and oxygen: avoid single-cause narratives

Oxygen availability is relevant to energetic constraints and the evolution of complex eukaryotic life, but eukaryogenesis cannot be reduced to “oxygen rose, therefore eukaryotes appeared.” Endosymbiosis, cellular architecture, ecological interactions, nutrient supply, environmental stability and evolutionary contingency all matter. The temporal relationship between oxygenation and eukaryotic diversification is complex, and the fossil record and molecular-clock estimates carry uncertainty.

### 3.4 Proterozoic ecological transitions

The Proterozoic saw changes in oxygenation, nutrient cycling, eukaryotic diversity, microbial mats, eukaryotic algae and eventually larger multicellular organisms. Long intervals sometimes called “boring billion” should not be interpreted as biological stagnation. Microbial evolution, ecological restructuring, ocean redox variation and lineage diversification continued even when conspicuous fossil diversity changed more slowly.

The important modeling lesson is that evolutionary innovation and ecological expansion can be decoupled. A lineage may originate long before it becomes abundant, widespread or fossilizable.

## 4. Phanerozoic climate-carbon regimes and biosphere vulnerability

### 4.1 Persistent regimes and transitions

The Phanerozoic (roughly the last 539 million years) contains long-lived climate-carbon configurations separated by transitions. A 2026 Nature Communications study uses paired carbon and oxygen isotope records and recurrence diagnostics to identify persistent “mega-climate” regimes. It reports elevated biosphere vulnerability near transitions between regimes, connecting climate-carbon state changes to biotic turnover and extinction risk (Sudakow et al., 2026, https://doi.org/10.1038/s41467-026-75655-9).

This is an emerging analytical framework, not a universal law that every regime boundary causes a mass extinction. Proxy resolution, temporal binning, sampling standardization and the chosen vulnerability metric affect the result.

### 4.2 Multiple stable states and hysteresis

Climate-carbon systems can admit multiple quasi-stable configurations. A forcing can push the system away from one state; feedbacks may then sustain a new state after the original forcing weakens. Recovery may require crossing a different threshold than the one that triggered the transition.

Conceptual models can represent this with nonlinear feedbacks:
\[
\frac{dC}{dt}=F_{in}(C,T,B)-F_{out}(C,T,B)
\]
where carbon reservoirs and fluxes depend on temperature, biosphere and geological processes. A system with nonlinear weathering, burial, degassing and climate feedback can have more than one equilibrium.

Do not assume that a single linear response coefficient describes the entire geological history.

### 4.3 Continental configuration and geography

Continental drift changes:
- ocean basin geometry and circulation;
- shelf area and shallow-marine habitat;
- weathering exposure and nutrient delivery;
- mountain building, erosion and sediment routing;
- climate zones, monsoon patterns and rain shadows;
- dispersal barriers and biogeographic provinces;
- coastal and terrestrial habitat connectivity.

The same global climate forcing can produce different regional impacts depending on paleogeography. A high sea level can expand shallow marine habitat in one continental configuration but fragment or eliminate coastal habitats in another.

### 4.4 Tectonics and biological opportunity

Tectonic processes can create new habitats, isolate populations, expose fresh minerals, generate volcanic provinces, alter nutrient delivery and change ocean circulation. These changes can promote diversification, but they can also trigger environmental stress through CO2 release, warming, acidification, anoxia and habitat destruction.

The 2025 review of terrestrial planetary body evolution emphasizes divergent planetary trajectories shaped by size, cooling, tectonics, degassing and surface conditions, providing a comparative framework for why Earth-like biosphere histories should not be assumed on other rocky worlds (https://doi.org/10.1029/2025RG000902).

## 5. Mass extinctions as coupled Earth-system cascades

### 5.1 Five major Phanerozoic events

The conventional “Big Five” are:
- Late Ordovician;
- Late Devonian;
- end-Permian;
- end-Triassic;
- end-Cretaceous.

Each involved major biodiversity loss, but the triggers, kill mechanisms, selectivity and recovery trajectories differed. A 2026 synthesis of mass extinctions and subsequent radiations reviews the five events as distinct episodes of major environmental and biological change (Esmeray-Senlet & Zalasiewicz, 2026, https://doi.org/10.1016/B978-0-443-29092-3.00012-1).

Do not force all extinction events into one universal template.

### 5.2 Trigger versus kill mechanism

A trigger is the initiating forcing; kill mechanisms are the environmental changes that directly stress organisms and ecosystems. For large igneous province eruptions, possible cascades include:
- volcanic CO2 and warming;
- sulfur emissions and short-term cooling/acid deposition;
- ocean acidification;
- stratification and deoxygenation;
- altered weathering and nutrient delivery;
- changes in primary productivity and food-web structure.

For impact events, possible cascades include ejecta, darkness, cooling, fires, acid precipitation, shock effects, food-web collapse and longer-term climate disturbance.

An extinction model should track causal chains rather than label the event only by its trigger.

### 5.3 End-Permian: extreme multi-stressor crisis

The end-Permian mass extinction around 252 million years ago is widely associated with Siberian Traps magmatism and a cascade of warming, ocean anoxia, acidification and ecosystem disruption. Recent synthesis describes severe marine losses and delayed recovery in the Early Triassic (Nicholls et al., 2026, https://doi.org/10.1038/s44185-025-00117-2).

The crisis illustrates nonlinear interactions: warming reduces oxygen solubility and can strengthen stratification; anoxia alters nutrient and toxic-element cycling; acidification stresses calcifiers; ecosystem collapse changes carbon fluxes and can reinforce environmental instability.

### 5.4 Selectivity and ecological structure

Extinction is not a uniform percentage reduction across all organisms. Risk depends on traits and ecological position:
- geographic range and dispersal capacity;
- population size and reproductive rate;
- metabolic flexibility and environmental tolerance;
- habitat specialization;
- trophic position and dependence on mutualists;
- body size and resource demand;
- reproductive and developmental strategy;
- exposure to temperature, oxygen, pH and salinity change.

A global extinction fraction can conceal regional refugia and complete local collapses. The persistence of a lineage does not imply that its former ecological role survives.

### 5.5 Extinction debt and delayed losses

Populations may persist temporarily after their habitat becomes unsuitable. Small populations can remain below viable thresholds, mutualists may disappear before their dependent species, and food-web collapse can propagate with delays. This creates extinction debt: eventual losses are already conditioned by earlier environmental change.

For simulation, population abundance, reproductive success, age structure, genetic diversity and habitat quality should be separate state variables. A species should not be considered secure merely because a few actors remain alive.

## 6. Recovery is ecological reorganization, not restoration

### 6.1 Recovery metrics are not equivalent

Different recovery dimensions include:
- taxonomic richness;
- abundance and biomass;
- functional diversity;
- trophic complexity;
- ecosystem engineering;
- geographic range;
- productivity and biogeochemical flux;
- habitat structure;
- resilience to subsequent disturbance.

A community can regain species richness while remaining functionally different. Abundant opportunistic taxa may dominate before complex food webs return. Recovery of ecological function can precede or lag taxonomic recovery.

### 6.2 Survivorship, refugia and ecological release

Survivors may persist in geographic or environmental refugia. After the crisis, ecological release can allow some lineages to expand into vacated niches. But expansion depends on reproductive capacity, dispersal, habitat restoration, resources and the absence of renewed stress.

A lineage that survives may be rare, geographically restricted or ecologically marginal. Its later radiation is contingent, not guaranteed.

### 6.3 Delayed recovery and feedback traps

Recovery can be prolonged when:
- climate remains unstable;
- ocean anoxia or euxinia persists;
- nutrient cycles remain disrupted;
- soils and vegetation are lost;
- source populations are geographically isolated;
- mutualists or ecosystem engineers disappear;
- sedimentation and erosion reshape habitats;
- repeated disturbances interrupt succession.

The end-Permian recovery literature highlights the need to separate the timing of taxonomic return from the re-establishment of ecosystem structure and function (Nicholls et al., 2026).

### 6.4 Evolutionary radiations

Radiations can follow ecological opportunity, environmental change, key innovations, geographic isolation or coevolutionary escalation. However, not every post-extinction survivor radiates, and not every radiation follows an extinction. The emergence of new dominant groups is historically contingent and may depend on developmental constraints and ecosystem context.

Seedrift should avoid scripted “replacement species” that automatically fill every vacant niche. Allow resource availability, dispersal, trait variation and ecological interactions to shape outcomes.

## 7. Biosphere-engineering transitions

### 7.1 Life changes the mineral record

Biological activity affects mineral precipitation, dissolution, redox state, weathering and sedimentary structures. Oxygenation changed the stability and abundance of many minerals. Microbial mats, reefs, shells, skeletons, soils and organic-rich sediments modify the physical landscape and preserve evidence of life.

### 7.2 Biological weathering and nutrient feedback

Roots, lichens, microbes and fungal networks alter mineral dissolution and soil formation. Biological weathering can increase nutrient supply but also influence carbon consumption through silicate weathering. The effect depends on mineralogy, climate, hydrology, biological traits and transport.

### 7.3 Reef and sediment ecosystem engineering

Reef-building organisms create three-dimensional habitat, attenuate waves, trap sediment and alter carbonate cycling. Their collapse can remove habitat and coastal protection. Reefs are therefore both biodiversity reservoirs and geological agents.

### 7.4 Terrestrialization

The expansion of life onto land changed weathering, soil development, carbon burial, hydrology and atmospheric composition. Plants altered runoff, erosion, sediment retention, albedo and evapotranspiration. Fungal symbioses and nutrient acquisition helped shape terrestrial ecosystems. The land biosphere is thus a planetary geophysical actor, not just a surface decoration.

## 8. Planetary trajectories and comparative habitability

### 8.1 Earth is one realized path

Earth's history reflects a particular combination of planetary mass, orbital position, stellar evolution, water inventory, tectonic regime, atmosphere, magnetic environment, impacts and biological innovations. Other planets may follow very different trajectories even with similar starting materials.

### 8.2 Divergent rocky worlds

Comparisons among Earth, Venus, Mars and Mercury show how size, internal cooling, tectonic style, volatile retention, degassing and solar forcing can yield sharply different surface conditions. A planet may lose surface water, enter a runaway greenhouse, become cold and dry, or preserve subsurface niches.

The 2025 *Reviews of Geophysics* synthesis of terrestrial planetary evolution provides a framework for comparing interior and surface evolution and their implications for habitability (https://doi.org/10.1029/2025RG000902). The 2026 exo-geoscience review expands this perspective to tectonic regimes, continental coverage, volatile cycling, magnetic fields and atmospheric evolution on rocky exoplanets (https://doi.org/10.1007/s11214-026-01265-y).

### 8.3 Habitability can migrate through time and space

A world can be habitable only during a limited geological interval, or only in localized subsurface or surface refugia. Surface habitability may disappear while deep crustal habitats persist. A planet's biosphere may survive planetary deterioration in refugia, but the resulting ecosystem may become less diverse and less detectable.

A planetary model should therefore represent habitability as a spatially and temporally varying field of environmental opportunities, not a permanent Boolean planet property.

## 9. Deep-time biosignatures and archive interpretation

### 9.1 Different records dominate different eras

The earliest life record may rely heavily on isotopic and geochemical traces, while later intervals offer more abundant fossils, biomarkers and molecular data. The ancient deep biosphere may be underrepresented because its record is preserved in fractures, vesicles, vugs and impact structures that are less frequently sampled. A 2025 review describes an incomplete record of deep-biosphere biosignatures extending to approximately 3.5 Ga and emphasizes the importance of ancient crustal habitats (Gustafsson & Drake, 2025, https://doi.org/10.1007/s44288-025-00176-9).

### 9.2 Preservation is selective

Preservation probability depends on:
- depositional environment;
- burial rate and depth;
- mineral association;
- oxygen exposure and microbial degradation;
- temperature and pressure history;
- fluid circulation and metamorphism;
- radiation and chemical alteration;
- later erosion and tectonic recycling.

A robust archive model should distinguish biological production, deposition, preservation, alteration, exposure and detection.

### 9.3 Biosignature expression changes as a planet evolves

A biosphere may produce different observable signals at different stages. An anoxic microbial world may have no oxygen signature; a later oxygenic biosphere may produce O2, ozone and isotopic signals; a land-dominated biosphere may alter weathering and atmospheric gases; an ocean world may hide its biosphere beneath ice.

A 2026 review on the emergence of biosignatures on Earth emphasizes the distinction between broadly universal signatures and biosignatures tied to specific environmental or temporal contexts, and argues that active prebiotic chemistry itself may be a valuable target in the transition between nonliving chemistry and life (https://pubmed.ncbi.nlm.nih.gov/42599786/).

## 10. Quantitative framework for deep-time evolution

### 10.1 Reservoir and flux model

Represent each major element or compound with reservoirs and directed fluxes:
\[
\frac{dM_i}{dt}=\sum_j F_{j\rightarrow i}-\sum_k F_{i\rightarrow k}
\]
For carbon, oxygen, phosphorus, nitrogen, sulfur and iron, include atmosphere, ocean, biosphere, sediments, crust and mantle as appropriate to model scope.

Conservation should be enforced across the modeled system. External forcing (stellar input, atmospheric escape, impacts, mantle degassing) must be explicit.

### 10.2 Redox balance

Track electron equivalents or oxidation-state inventories rather than only gas concentration. A simplified oxygen budget:
\[
\frac{dO_2}{dt}=P_{bio}+P_{abiotic}-S_{red}-S_{weathering}-S_{burial\;coupled}+F_{exchange}
\]
The terms are schematic and must be defined carefully to avoid double-counting. Oxygen production and consumption should be linked to carbon, sulfur, iron and nutrient cycles.

### 10.3 Climate-carbon dynamics

A reduced model can couple carbon reservoir, temperature, weathering, degassing, organic burial and carbonate burial:
\[
C_{t+1}=C_t+F_{degassing}+F_{oxidation}-F_{weathering}-F_{burial}
\]
with temperature responding to radiative forcing and albedo. Nonlinear weathering and climate feedbacks can create long-lived regimes and thresholds.

### 10.4 Biodiversity and extinction risk

Track lineage abundance, geographic occupancy, functional traits and interaction dependencies. A hazard rate may depend on environmental mismatch and demographic vulnerability:
\[
h_i(t)=h_{0,i}+g(\Delta T,\Delta pH,\Delta O_2,\Delta H, R_i, N_i, D_i)
\]
where the function is calibrated or treated as a scenario, not a universal empirical law. Population extinction probability should depend on stochastic demography and connectivity, not just a deterministic hazard scalar.

### 10.5 Recovery dynamics

Use distinct state variables for population recovery, functional recovery and biogeochemical recovery. A simple relaxation term:
\[
\frac{dX}{dt}=\frac{X^*(E)-X}{\tau(E)}
\]
can represent delayed recovery toward an environment-dependent state, but real recovery can be nonlinear, path-dependent and interrupted by new disturbance.

### 10.6 Proxy observation model

Simulated geological observations should be generated from hidden environmental states through a proxy model:
\[
Y_{proxy}=H(X_{true},\mathrm{deposition},\mathrm{preservation},\mathrm{alteration})+\epsilon
\]
This prevents the player or researcher from observing true atmospheric oxygen, diversity or temperature directly through a perfect geological record.

## 11. Proposed Seedrift deep-time architecture

### 11.1 Existing systems and boundaries

Existing project foundations include seeded planetary sampling, regional hydrology and ecology, simplified atmosphere/weather, fungal ecology, dormant-fauna storage and persistence/snapshot concepts. Earlier research documents also define proposed ocean, geology, biosphere and life-evolution layers.

These foundations do not establish a runtime deep-time engine. In particular, no full geological timeline, plate tectonics, long-term carbon-silicate cycle, oxygenation history, mass-extinction engine, macroevolutionary radiation system or proxy archive engine is claimed as implemented.

### 11.2 Deep-time state layers

**Planetary epoch state**
- epoch identifier and elapsed geological time;
- stellar forcing and orbital parameters;
- interior heat and tectonic regime;
- volatile inventories and escape;
- atmospheric and oceanic reservoir state.

**Geochemical state**
- redox budgets and oxidation-state inventories;
- nutrient and trace-metal reservoirs;
- carbon, sulfur, iron, nitrogen and phosphorus pools;
- weathering, degassing, burial and sediment fluxes.

**Biosphere state**
- lineage registry and origin metadata;
- population abundance and spatial occupancy;
- metabolic guild distribution;
- functional diversity and interaction networks;
- extinction risk, refugia and dispersal;
- ecosystem engineering and biogeochemical flux.

**Environmental regime state**
- climate-carbon regime;
- ocean circulation and redox structure;
- habitat availability and connectivity;
- disturbance frequency and intensity;
- resilience, hysteresis and regime-transition confidence.

**Archive state**
- fossil and biomineral production;
- organic and isotopic trace formation;
- depositional context;
- preservation and alteration;
- sampling and detection metadata.

### 11.3 Event-driven deep-time simulation

A practical architecture should combine:
- coarse epoch stepping for slow planetary reservoirs;
- adaptive substeps around threshold crossings;
- event summaries for large impacts, volcanic provinces, oxygenation shifts and extinction cascades;
- region-level ecological simulation for selected active areas;
- stochastic lineage birth, dispersal, splitting and extinction;
- proxy sampling as a separate observation process.

The event system must preserve mass and energy across time-step boundaries. If a million-year step includes a rapid volcanic perturbation, the solver should subdivide or integrate the forcing rather than average away the peak that causes a threshold crossing.

### 11.4 Fidelity tiers

**Tier 0 — Existing world simulation.** Current seeded biomes, regional atmosphere/hydrology, fauna and fungal approximations.

**Tier 1 — Epoch and reservoir history.** Add coarse geological time, climate-carbon state and elemental reservoirs with conserved fluxes.

**Tier 2 — Biosphere history.** Add lineage/population state, metabolic guilds, habitat occupancy, extinction and recovery.

**Tier 3 — Coupled macroevolution.** Add lineage splitting, adaptive trait evolution, dispersal, interaction-network turnover and ecosystem engineering.

**Tier 4 — Proxy and geological archive.** Add fossilization, geochemical proxy generation, preservation, alteration and sampling uncertainty.

**Tier 5 — Comparative planetary histories.** Parameterize multiple planetary trajectories and compare habitability windows and biosignature evolution.

### 11.5 Integration order

1. Define a time-coordinate and units system for geological time.
2. Define elemental reservoir ledgers and external fluxes.
3. Implement a low-dimensional carbon/redox/climate model offline first.
4. Couple biological productivity and burial to nutrient and oxygen budgets.
5. Add regionally heterogeneous ocean/atmosphere states.
6. Add lineage/population dynamics and explicit extinction/recovery metrics.
7. Add paleogeographic habitat connectivity and tectonic forcing.
8. Add archive formation and proxy observation.
9. Validate against broad qualitative Earth-history constraints before attempting detailed event matching.

## 12. Numerical safeguards and failure modes

- **Conservation:** maintain elemental and redox budgets; explicitly account for external forcing.
- **Time resolution:** adapt around rapid events; do not average away short forcing pulses.
- **Proxy uncertainty:** separate true hidden state from observed proxy.
- **Chronological uncertainty:** use age intervals and correlated dating errors where appropriate.
- **Sampling bias:** model rock availability and fossil preservation, not just biological abundance.
- **No deterministic inevitability:** evolutionary outcomes remain contingent.
- **No complexity ladder:** environmental change can favor simplification, dormancy or extinction.
- **No automatic recovery:** ecological function, taxonomy and biogeochemistry recover on different timescales.
- **No oxygen-as-complexity shortcut:** oxygen is one environmental variable among many.
- **Spatial heterogeneity:** local refugia and anoxic zones persist within global transitions.
- **Mass-balance checks:** coupled reservoirs must reconcile across substeps.
- **Stochastic reproducibility:** stable seeds and provenance for lineage and disturbance events.
- **Save compatibility:** version deep-time records and preserve unknown historical data.

## 13. Research questions and high-value next investigations

1. How strongly do estimates of GOE atmospheric oxygen depend on proxy interpretation and atmospheric photochemistry?
2. Which nutrient limitation and burial feedbacks can produce delayed oxygen accumulation despite earlier oxygenic photosynthesis?
3. How did atmosphere and ocean oxygenation diverge across spatial and temporal scales?
4. What conditions enabled persistent eukaryotic diversification and later multicellular ecological expansion?
5. Which climate-carbon regimes are robust across different proxy compilations and chronological models?
6. How do paleogeography and ocean circulation alter extinction selectivity and refugia?
7. Why do some post-extinction ecosystems recover rapidly while others remain functionally simplified?
8. How should evolutionary radiation be distinguished from temporary abundance spikes or Lagerstätten sampling effects?
9. How much deep biosphere history is missing from surface-focused archives?
10. Which planetary biosignatures remain detectable after billions of years of geological alteration?

## 14. Synthesis

Deep-time biosphere evolution is best understood as a coupled dynamical history of reservoirs, ecological networks, lineages and environmental regimes. Oxygenation, climate transitions, extinctions and radiations are not isolated chapters: they are feedback-rich transformations in which biological and geological processes continually alter each other's boundary conditions.

For Seedrift, the most useful first implementation would not be a scripted geological history or a full evolutionary tree. It would be a conservative low-dimensional epoch model with explicit carbon, oxygen/redox, nutrient and climate budgets, coupled to trait-based biosphere fluxes. Population turnover and extinction should then respond to local environmental exposure, dispersal and ecological dependencies. A separate proxy layer should translate hidden history into incomplete evidence. This creates a coherent foundation for emergent planetary histories while retaining uncertainty and avoiding false claims of realism.

## References

1. Vulpius, S. et al. (2026). Formation and redox evolution of Earth's early atmosphere and hydrosphere. *Nature Reviews Earth & Environment*. https://doi.org/10.1038/s43017-026-00803-0
2. (2026). Revisiting the greatness of Earth's great oxidation. *Communications Earth & Environment*. https://doi.org/10.1038/s43247-026-03518-8
3. Alcott, L. J. et al. (2026). A nutrient control on oxygenation dynamics during Earth's Great Oxidation Episode. *Nature Communications*. https://www.nature.com/articles/s41467-026-76597-y
4. Heard, A. W. et al. (2025). Onset of persistent surface ocean oxygenation during the Great Oxidation Event. *Nature Communications*. https://doi.org/10.1038/s41467-025-66323-5
5. (2026). Stagewise oxygenation of the Earth's atmosphere and oceans. https://pmc.ncbi.nlm.nih.gov/articles/PMC13556354/
6. (2024). Co-evolution of early Earth environments and microbial life. *Nature Reviews Microbiology*. https://doi.org/10.1038/s41579-024-01044-y
7. Sudakow, I. et al. (2026). Transitions between persistent climate–carbon regimes coincide with elevated Phanerozoic biosphere vulnerability. *Nature Communications*. https://doi.org/10.1038/s41467-026-75655-9
8. Nicholls, A. L. et al. (2026). The timing and nature of marine ecosystem recovery following the Permian-Triassic mass extinction. *npj Biodiversity*. https://doi.org/10.1038/s44185-025-00117-2
9. Esmeray-Senlet, S. & Zalasiewicz, J. (2026). Mass extinctions and evolutionary radiations in their aftermath. *Fossils and Earth Time*. https://doi.org/10.1016/B978-0-443-29092-3.00012-1
10. Gustafsson, J. & Drake, H. (2025). Biosignatures of an ancient bedrock- and impact structure-hosted deep biosphere: current knowledge and future perspectives. https://doi.org/10.1007/s44288-025-00176-9
11. (2025). Evolution of Terrestrial Planetary Bodies and Implications for Habitability. *Reviews of Geophysics*. https://doi.org/10.1029/2025RG000902
12. Spohn, T. et al. (2026). Exo-Geoscience Perspectives Beyond Habitability. *Space Science Reviews*. https://doi.org/10.1007/s11214-026-01265-y
13. (2026). Emergence of biosignatures on Earth and implications for life detection. https://pubmed.ncbi.nlm.nih.gov/42599786/
14. (2024). EONS: A New Biogeochemical Model of Earth's Oxygen, Carbon, Phosphorus, and Nitrogen Systems From the Archean to the Present. *Geochemistry, Geophysics, Geosystems*. https://doi.org/10.1029/2023GC011252

---
**Implementation status:** Research and architecture guidance only. No gameplay/runtime code, tests, audits, parser checks or performance validation were changed or performed in this batch.
