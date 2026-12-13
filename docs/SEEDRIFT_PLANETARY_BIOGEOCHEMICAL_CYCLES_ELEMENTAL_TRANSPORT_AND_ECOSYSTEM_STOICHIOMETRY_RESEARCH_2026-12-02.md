# Seedrift Planetary Biogeochemical Cycles, Elemental Transport and Ecosystem Stoichiometry Research

**Date:** 2026-12-02  
**Project:** Seedrift (SRGG)  
**Repository:** RamProjector/SRGG  
**Status:** Research and proposed architecture; not an implementation claim  
**Scope:** Carbon, nitrogen, phosphorus, sulfur, oxygen, iron, silicon and trace elements; mineral weathering; atmospheric deposition; soils; microbial transformations; plants; rivers; wetlands; estuaries; oceans; sediment burial; redox; ecological stoichiometry; planetary feedbacks; conservation and multiscale simulation.

---

## 1. Executive synthesis

Biogeochemistry is the set of processes that move and transform chemical elements among rocks, soils, water, air and living organisms. These cycles are not independent. Carbon fixation depends on nitrogen, phosphorus, iron and trace nutrients. Nitrogen fixation consumes energy and depends on suitable chemical and ecological conditions. Phosphorus is strongly coupled to mineral weathering, sorption, microbial mobilization and sediment burial. Sulfur transformations alter acidity and redox conditions. Iron availability influences photosynthesis and microbial metabolism, while iron minerals bind or release phosphorus and organic carbon. Silicon affects the structure and productivity of important aquatic primary producers. Oxygen availability changes the direction and rate of many microbial reactions.

The core architectural requirement is therefore **elemental conservation with process-specific transformations**. Seedrift should not model fertility, pollution, decomposition, water quality or ecosystem productivity as unrelated scalar meters. Each element should have identifiable pools, chemical forms, transfers and transformations. A transformation can change chemical form, oxidation state or biological availability, but it cannot create or destroy the element. Boundary processes such as atmospheric fixation, volcanic emissions, weathering, burial, subduction and atmospheric escape must be explicit.

This research integrates prior Seedrift work on atmosphere, hydrology, soils, plants, microbes, freshwater, marine ecosystems, geological evolution and planetary climate. It proposes a shared elemental ledger with separate carbon, nitrogen, phosphorus, sulfur, iron, silicon and oxygen accounting. A full geochemical solver is not necessary. A deterministic reduced-order network can represent the important pathways at planetary, basin, regional and local scales.

A key contemporary finding is that nutrient limitation is dynamic and coupled. A 2025 global analysis based on more than 80,000 foliar observations reports stronger phosphorus constraints on global vegetation photosynthesis than nitrogen constraints over the studied period. [3] A 2026 review of the global nitrogen cycle estimates that reactive nitrogen entering the biosphere increased roughly fivefold since the 1960s and that terrestrial nitrogen accumulated substantially, while major flux estimates remain uncertain. [2] A 2026 global coastal synthesis finds that marine sources dominate total global coastal N, P and Si inputs in aggregate, but land-based inputs dominate many individual coastal segments; human-driven N and P loading also changes nutrient ratios and coastal eutrophication potential. [1] These results argue against fixed nutrient limitation or one global pollution coefficient.

## 2. Existing Seedrift foundations and evidence boundaries

Known project foundations and prior research include:
- Regional atmosphere with seeded gas composition, wind transport, simplified gas reactions, cloud water and precipitation.
- Planetary sampling for seeded climate, moisture, elevation and biome fields.
- Deterministic regional fixed-step simulation and persistent regional state.
- Soil research covering soil horizons, organic matter pools, decomposition, microbial processes, mineral nutrients, rhizosphere and soil food webs.
- Plant research covering photosynthesis, hydraulics, nutrient acquisition, roots, mycorrhizae, defense and vegetation–climate feedbacks.
- Microbial research covering community interactions, biofilms, metabolism, redox, bioenergetics and evolution.
- Freshwater research covering rivers, groundwater, wetlands, floodplains, nutrient cycling and aquatic–terrestrial connectivity.
- Marine research covering circulation, upwelling, primary production, food webs, carbonate chemistry, blue carbon and coastal systems.
- Geological research covering rock weathering, tectonics, volcanism, mineral resources and planetary evolution.

These are research foundations and partial runtime capabilities, not proof of a unified elemental ledger. Do not claim that Seedrift already has calibrated nutrient fluxes, complete nitrogen fixation/denitrification, global phosphorus cycling, sulfur redox, iron speciation, ocean nutrient limitation, or sediment burial.

### 2.1 Architectural gap

Existing systems are described in terms of their own domains. The missing integration is a consistent way to transfer elemental mass across their boundaries. Soil decomposition may release carbon and nitrogen; plant uptake may remove nitrogen and phosphorus; runoff may transport dissolved and particulate nutrients; rivers may deliver them to estuaries; marine upwelling may return nutrients to surface waters; sediment burial may remove material from active cycling. Each operation needs a common transaction model.

## 3. Elemental pools, chemical forms and accounting

An element pool is a quantity of an element in a defined reservoir and chemical or biological form. Total element mass and bioavailable fraction are different concepts.

### 3.1 Pool dimensions

Each pool should identify:
- Element and isotope where relevant.
- Chemical species or operational fraction.
- Physical phase and reservoir.
- Spatial support and volume/area basis.
- Total elemental mass.
- Bioavailable or exchangeable fraction.
- Oxidation state where chemically meaningful.
- Organic/inorganic and dissolved/particulate distinctions.
- Owner, update cadence and provenance.

### 3.2 Conservation equation

For element E:
`change(E_total) = external_inputs - external_outputs`
Internal transformations move E between pools but conserve its total mass. For example, ammonification moves nitrogen from organic matter to ammonium; nitrification moves ammonium to nitrite/nitrate; denitrification converts nitrate to gaseous nitrogen species. The nitrogen atom is conserved across each reaction, even though chemical form changes.

### 3.3 Avoid false precision

A game-scale model should not imply laboratory-grade speciation if it stores only broad pools. Define operational categories and use calibrated or literature-supported process coefficients. Uncertainty should be represented through ranges, trait variation or environmental dependence rather than invented exact constants.

## 4. Carbon cycle: fixation, respiration, decomposition, export and burial

Carbon moves among atmosphere, vegetation, soil organic matter, dissolved inorganic carbon, dissolved organic carbon, particulate organic carbon, marine biomass, sediments, fossil reservoirs and carbonate rocks.

### 4.1 Atmospheric carbon

Atmospheric CO2 is exchanged with plants, soils, oceans, fires, volcanic systems and microbial respiration. Methane and other reduced carbon gases should remain separate species because their atmospheric chemistry and radiative effects differ.

### 4.2 Primary production

Plants, algae and photosynthetic microbes fix inorganic carbon into organic matter. Production depends on light, temperature, water, nutrients, CO2, physiology and community structure. Gross primary production is not the same as net ecosystem carbon gain: autotrophic respiration consumes part of fixed carbon.

### 4.3 Plant carbon allocation

Fixed carbon is allocated to leaves, stems, roots, storage compounds, exudates, symbionts, reproductive structures and defense. Allocation is species- and condition-dependent. Root exudates transfer carbon to rhizosphere organisms and can stimulate or suppress decomposition.

### 4.4 Soil organic matter

Represent at least particulate organic matter and mineral-associated organic matter as distinct pools, with microbial biomass and dissolved organic carbon where useful. Decomposition depends on substrate quality, temperature, moisture, oxygen, mineral association and microbial community. Carbon may be respired to CO2/CH4, assimilated into biomass, transferred to dissolved pools or stabilized on minerals.

### 4.5 Aquatic carbon

Rivers transport dissolved inorganic carbon, dissolved organic carbon and particulate organic carbon. Lakes and wetlands can process, store, emit or bury carbon. Estuaries transform and export terrestrial carbon. Marine phytoplankton fix dissolved inorganic carbon; food-web processes and sinking particles transport carbon vertically.

### 4.6 Carbonate system

Marine dissolved inorganic carbon includes CO2(aq), bicarbonate and carbonate ions. Alkalinity, pH, temperature, salinity and pressure influence speciation. Calcifiers build calcium carbonate; dissolution and sediment burial alter long-term carbon and alkalinity budgets. Do not use pH as a substitute for total inorganic carbon or alkalinity.

### 4.7 Carbon export and burial

Organic particles sink, are remineralized, consumed or buried. Burial removes carbon from rapid biological cycling; geological uplift, weathering and volcanism can return it over long timescales. A game model can represent export efficiency and burial probability without resolving every particle.

## 5. Nitrogen cycle: fixation, assimilation, mineralization and gaseous loss

Nitrogen exists as N2, ammonium, ammonia, nitrite, nitrate, dissolved organic nitrogen, particulate organic nitrogen, amino acids and gaseous reactive species such as N2O and NO.

### 5.1 Nitrogen fixation

Diazotrophs convert atmospheric N2 into biologically available nitrogen. Fixation requires substantial energy and specialized nitrogenase machinery, is inhibited by oxygen exposure in many systems and responds to nutrient and trace-metal availability. Symbiotic fixation in plants differs from free-living and aquatic fixation.

### 5.2 Assimilation and mineralization

Plants and microbes assimilate ammonium and nitrate into organic nitrogen. Decomposition and microbial mineralization release ammonium from organic matter (ammonification). Plant uptake and microbial immobilization compete for available nitrogen.

### 5.3 Nitrification

Aerobic microbes oxidize ammonium to nitrite and nitrate. Complete ammonia oxidation (comammox) and distinct ammonia-/nitrite-oxidizing guilds can contribute. Nitrification can produce N2O and acidify soils through proton production.

### 5.4 Denitrification

Under low oxygen, microbes can reduce nitrate/nitrite through nitric oxide and nitrous oxide to N2. Incomplete denitrification can emit N2O. Rates depend on oxygen, nitrate, labile carbon, temperature, moisture and microsite structure.

### 5.5 Anammox and alternative pathways

Anaerobic ammonium oxidation couples ammonium and nitrite to produce N2. Feammox and other pathways link nitrogen transformations to iron reduction. These processes matter in anoxic soils, sediments, wetlands and oxygen-deficient marine zones.

### 5.6 Atmospheric deposition

Reactive nitrogen from natural and anthropogenic sources is transported in gases and aerosols and deposited through wet and dry pathways. Deposition can fertilize nutrient-poor systems but can also cause acidification, eutrophication and community shifts.

### 5.7 Nitrogen cycle architecture

Track total N across organic, ammonium, nitrite/nitrate, dissolved organic and gaseous pools. Use oxygen/redox state and microbial guild activity to select transformations. A fixed global nitrogen availability value is not credible.

## 6. Phosphorus cycle: mineral weathering, sorption, microbial mobilization and burial

Phosphorus has no major biologically relevant gaseous phase under ordinary Earth-like surface conditions. Its cycle is therefore strongly tied to rocks, soil minerals, organisms, water and sediment.

### 6.1 Mineral sources

Weathering releases phosphate from apatite and other P-bearing minerals. Weathering rates depend on mineralogy, climate, water, acidity, biological activity and exposed surface area.

### 6.2 Soil phosphorus fractions

Distinguish solution phosphate, exchangeable/sorbed phosphate, organic P, microbial P, mineral-bound P and occluded or slowly available pools. Strong sorption to iron and aluminum oxides can limit availability in highly weathered soils; calcium phosphate precipitation can matter in alkaline soils.

### 6.3 Microbial mobilization

Microbes release phosphatases, organic acids and chelators that mobilize P. Mycorrhizal fungi extend the explored soil volume and can improve plant acquisition. Microbes also immobilize P into biomass, competing with plants.

### 6.4 Plant uptake and allocation

Plants take up phosphate through root transporters and mycorrhizal interfaces. P supports ATP, nucleic acids, membranes and signaling. Deficiency changes root architecture, exudation, leaf chemistry, growth and reproduction.

### 6.5 Aquatic phosphorus

Dissolved phosphate and particulate P move through runoff, groundwater, erosion and river transport. In sediments, P can bind iron oxides under oxic conditions and be released when iron is reduced under anoxia. Sediment resuspension can return P to the water column.

### 6.6 Burial and geological return

Some P is buried in sediments and eventually incorporated into sedimentary rocks. Uplift and weathering return it to active land and water cycles over geological time. Phosphorus limitation therefore depends on both ecological recycling and geological supply.

### 6.7 Dynamic limitation

Do not assume N is always the dominant limitation. Global vegetation evidence indicates that P constraints can be stronger than N constraints in some broad contexts. [3] Limitation varies with biome, soil age, parent material, climate, mycorrhizal strategy and nutrient deposition.

## 7. Sulfur cycle: atmosphere, redox, minerals and biological transformations

Sulfur occurs in sulfate, sulfide, elemental sulfur, organic sulfur, sulfite, sulfur dioxide, hydrogen sulfide and mineral sulfides/sulfates.

### 7.1 Geological and atmospheric sources

Volcanic outgassing and geothermal systems emit sulfur gases. Sea spray and biological emissions contribute sulfur compounds. Atmospheric oxidation of sulfur gases forms sulfate aerosols and acids, influencing clouds, deposition and acidification.

### 7.2 Sulfate reduction

In anoxic environments, sulfate-reducing microbes use sulfate as an electron acceptor and produce sulfide. This is important in sediments, wetlands, anoxic soils and marine oxygen-minimum zones.

### 7.3 Sulfide oxidation

When sulfide encounters oxygen or other oxidants, it can be oxidized to elemental sulfur, sulfite or sulfate. Acid mine drainage and sulfide-rich geological exposures can generate acidity and mobilize metals.

### 7.4 Sulfur and metals

Sulfide precipitates metals such as iron as metal sulfides, changing metal availability and sediment chemistry. Redox transitions can dissolve or re-form these minerals.

### 7.5 Ecological effects

Hydrogen sulfide can be toxic at elevated concentrations; sulfate availability can support microbial metabolism; sulfur aerosols affect atmospheric chemistry and radiation. Separate sulfur chemistry from a generic toxicity meter.

## 8. Iron cycle and trace-metal bioavailability

Iron is abundant in crustal rocks but often poorly available to organisms because Fe(III) minerals are sparingly soluble in oxic conditions. Iron availability depends on oxidation state, pH, ligands, organic chelators, mineral surfaces, redox and transport.

### 8.1 Fe(II)/Fe(III) redox

Microbes and abiotic reactions interconvert ferrous Fe(II) and ferric Fe(III). Under anoxic conditions, microbial iron reduction can dissolve Fe(III) minerals and release sorbed phosphate or organic matter. Oxidation can precipitate iron oxides that bind phosphorus and trace elements.

### 8.2 Siderophores and biological acquisition

Microbes and plants can produce ligands that bind iron and improve acquisition. Mycorrhizae and root exudates alter mineral access. Different organisms use different iron uptake strategies.

### 8.3 Ocean iron limitation

Iron can limit marine primary production in high-nutrient, low-chlorophyll regions. Dust deposition, upwelling, hydrothermal inputs and shelf sources supply iron. Ligand chemistry, scavenging and sinking determine its availability.

### 8.4 Iron fertilization caution

A 2026 process-rich modeling study of ocean iron fertilization found regionally different climate/ecological trade-offs and downstream nutrient depletion effects. [8] Seedrift should model iron as a limiting nutrient and ecological network driver, not as a simple carbon-removal boost.

## 9. Silicon cycle and aquatic producer structure

Silicon is weathered from silicate minerals, transported as dissolved silicic acid and used by diatoms, radiolarians, sponges and other silicifying organisms. Biogenic silica sinks and dissolves, while some is buried.

### 9.1 Terrestrial supply

Chemical weathering releases dissolved silicon; rivers export it to lakes, estuaries and coastal waters. Vegetation can also take up and recycle silicon, especially in grasses and some forest systems.

### 9.2 Diatoms and nutrient ratios

Diatoms require silicon to construct frustules and also need nitrogen, phosphorus, iron and light. Changes in N:P:Si supply can alter phytoplankton community composition. Coastal nutrient loading can therefore change ecosystem structure, not merely total productivity. [1]

### 9.3 Silica dissolution and burial

Biogenic silica dissolves during sinking and sediment storage; burial removes it from rapid cycling. The balance between production, dissolution and burial controls long-term supply.

## 10. Oxygen, redox landscapes and electron acceptor cascades

Oxygen is both a product of oxygenic photosynthesis and a reactant consumed by respiration and oxidation. Oxygen availability controls which metabolic pathways are energetically feasible.

### 10.1 Redox ladder

When oxygen is depleted, microbes may use alternative electron acceptors such as nitrate, manganese oxides, iron oxides, sulfate and carbon dioxide. The sequence is not a rigid universal ladder; microsites, substrate supply and kinetics matter.

### 10.2 Oxic–anoxic mosaics

Soils and sediments contain microsites with different oxygen levels. A region can be globally oxygenated while aggregates, waterlogged horizons and sediments remain anoxic. A regional model can represent oxic/anoxic fractions or redox zones.

### 10.3 Oxygen demand

Organic matter decomposition, nitrification, sulfide oxidation and reduced mineral oxidation consume oxygen. Eutrophication can increase organic matter production and subsequent microbial oxygen demand, producing hypoxia.

### 10.4 Feedbacks

Anoxia can release phosphorus from iron minerals, promote denitrification and sulfate reduction, produce sulfide and alter greenhouse gas emissions. Redox state must therefore influence several elemental cycles simultaneously.

## 11. Weathering, mineral reactions and nutrient supply

Rock weathering supplies dissolved ions and nutrients and modifies atmospheric CO2 over long timescales. It is influenced by temperature, water flux, mineral surface area, pH, vegetation, microbes, erosion and tectonic uplift.

### 11.1 Physical and chemical weathering

Physical weathering fragments rock and exposes fresh surfaces. Chemical weathering dissolves or transforms minerals. Biological weathering includes root penetration, organic acids, microbial ligands and bioturbation.

### 11.2 Silicate weathering and carbon

Silicate weathering consumes CO2 through reactions that ultimately transport alkalinity and cations to the ocean; carbonate precipitation and burial affect long-term carbon balance. The full geological cycle spans long timescales and should be distinct from fast biological carbon exchange.

### 11.3 Phosphorus and trace nutrient release

Weathering supplies phosphate, iron, silica and trace metals. Supply depends on parent material and soil development. Nutrient-poor ancient soils may differ from young mineral-rich substrates.

### 11.4 Erosion and exposure

Erosion can expose fresh minerals and increase nutrient delivery, but can also remove fertile topsoil and export nutrients downstream. Weathering and erosion are not interchangeable.

## 12. Atmospheric transport and deposition

Atmosphere connects distant regions through dust, aerosols, gases, smoke and precipitation. Nutrients can be deposited onto land and ocean far from their source.

### 12.1 Dust transport

Mineral dust contains iron, phosphorus and other elements. Particle size, mineralogy, source aridity, wind, precipitation scavenging and atmospheric chemistry affect deposition.

### 12.2 Nitrogen and sulfur deposition

Reactive nitrogen and sulfur compounds undergo chemical transformation and wet/dry deposition. Their deposition may fertilize or acidify ecosystems.

### 12.3 Fire emissions

Wildfires emit carbon gases, aerosols, nitrogen and sulfur compounds and redistribute nutrients in ash. Ash can be deposited locally or transported downwind. Post-fire runoff can export concentrated nutrient and sediment pulses.

### 12.4 Deposition contract

Atmosphere should emit a deposition flux to a receiving surface reservoir. The land/ocean owner accepts it and records the incoming elemental mass. Do not add nutrients independently in both atmospheric and surface systems.

## 13. Rhizosphere, mycorrhizae and plant–microbe nutrient exchange

Roots alter the chemical and biological environment around them. Exudates supply carbon; microbes mineralize organic matter; mycorrhizal fungi explore soil and trade nutrients for plant carbon; root architecture responds to nutrient patches.

### 13.1 Root exudates

Exudates include sugars, organic acids, amino acids, phenolics and signaling molecules. They can mobilize phosphorus and iron, feed microbes, alter pH and influence pathogen/beneficial interactions.

### 13.2 Mycorrhizal strategies

Arbuscular, ectomycorrhizal and other associations differ in host range, nutrient acquisition, carbon cost and effects on soil organic matter. A single generic “mycorrhiza bonus” hides meaningful strategy differences.

### 13.3 Nutrient trading

Plant carbon allocation to fungi can increase nutrient acquisition but carries a carbon cost. Fungi may redistribute nutrients across soil patches and plant networks. Benefits depend on environmental context and partner identity.

### 13.4 Limitation and stoichiometry

Plant growth depends on ratios and co-limitation. Additional nitrogen can expose phosphorus limitation; added phosphorus can reveal nitrogen or micronutrient limitation. Nutrient response should be nonlinear and constrained by multiple resources.

## 14. Microbial guilds and biogeochemical process networks

Microbes mediate many transformations that would otherwise be kinetically slow. Their functional roles are more useful than an exhaustive list of taxa for a regional simulation.

### 14.1 Functional guilds

Potential guilds:
- Aerobic heterotrophs.
- Fermenters.
- Methanogens and methanotrophs.
- N2 fixers.
- Ammonifiers.
- Ammonia/nitrite oxidizers.
- Denitrifiers.
- Anammox organisms.
- Sulfate reducers and sulfur oxidizers.
- Iron reducers and iron oxidizers.
- Phosphate solubilizers and phosphatase producers.
- Silica dissolvers and silicifiers.
- Phototrophs and chemolithotrophs.

### 14.2 Process rates

Rates depend on substrate, electron donor/acceptor, temperature, moisture, pH, salinity, oxygen/redox, biomass and inhibition. Use bounded Monod-like or empirical response functions, not fixed per-tick transformations independent of environment.

### 14.3 Community adaptation

Microbial communities change through growth, dormancy, mortality, dispersal, mutation and selection. The existing ecological research can provide trait and guild structure. Do not create one agent per microbe; use guild populations or cohorts at regional scales.

### 14.4 Functional redundancy and resilience

Different taxa can perform similar processes. Loss of one species may not immediately stop a pathway, but functional diversity can affect resilience and response to stress. Represent process capacity separately from taxonomic identity where performance requires it.

## 15. Rivers, wetlands and estuaries as elemental conveyors and reactors

Freshwater networks connect terrestrial weathering, soil processes, groundwater and marine systems. They transport dissolved and particulate material while transforming it along the way.

### 15.1 River transport

Flux depends on discharge and concentration. A nutrient load is not concentration alone: a high-flow event can transport large mass even if concentration is diluted. Use mass flux = concentration × water discharge with consistent units.

### 15.2 Wetland transformations

Wetlands create redox mosaics and long residence times. They can retain sediment and phosphorus, support denitrification, produce methane, transform sulfur and export dissolved organic carbon. Their effects vary with hydroperiod, vegetation, temperature and hydrologic connectivity.

### 15.3 Estuarine mixing

Salinity gradients, flocculation, redox changes, residence time and biological uptake alter nutrient transport. Some elements are retained; others are exported. Do not assume rivers deliver all upstream nutrient load unchanged to the sea.

### 15.4 Groundwater pathways

Groundwater transports dissolved nitrogen, phosphorus, iron, silica and carbon. Residence time and aquifer redox state can transform or retain these materials before discharge to streams or coasts.

## 16. Marine biogeochemistry and biological pumps

Marine ecosystems cycle carbon and nutrients through phytoplankton, bacteria, zooplankton, fish, detritus, dissolved pools and sediments.

### 16.1 Nutrient supply

Upwelling, mixing, river discharge, atmospheric deposition, nitrogen fixation and remineralization supply nutrients. The relative importance of these sources differs among coastal segments and ocean biomes.

### 16.2 Nutrient limitation

Nitrogen, phosphorus, iron and silicon can limit marine production individually or jointly. Light, temperature, grazing and stratification also matter. Nutrient limitation can shift seasonally and spatially.

### 16.3 Biological carbon pump

Photosynthesis fixes carbon; food-web processing packages some organic matter into sinking particles; remineralization returns nutrients and carbon at depth. Export efficiency depends on community composition, particle size, temperature and food-web structure.

### 16.4 Nitrogen fixation and oxygen minimum zones

Marine diazotrophs add fixed nitrogen; denitrification and anammox remove fixed nitrogen in low-oxygen waters. These processes influence ocean nutrient inventories and productivity.

### 16.5 Iron and dust

Dust and shelf inputs supply iron, but solubility and ligand chemistry determine bioavailability. Iron limitation is not equivalent to total iron concentration.

## 17. Sediments, burial and geological recycling

Sediments are active biogeochemical reactors and long-term archives. Organic matter, phosphorus, iron, sulfur, silica and trace metals are transformed during settling, burial and diagenesis.

### 17.1 Early diagenesis

Microbial respiration consumes electron acceptors in sequence and generates chemical gradients. Organic matter is decomposed, nutrients are regenerated and minerals dissolve or precipitate.

### 17.2 Phosphorus retention/release

Iron-bound phosphorus can be released under reducing conditions; authigenic mineral formation can immobilize P. Sediment resuspension and bioturbation can return buried material to active water.

### 17.3 Sulfur and iron minerals

Sulfide reacts with iron to form iron sulfides and eventually pyrite under suitable conditions. This affects sulfur burial, iron availability and sediment redox.

### 17.4 Carbon burial

Burial efficiency depends on sedimentation, oxygen exposure time, organic matter reactivity and mineral protection. Carbon burial is not a fixed fraction of primary production.

### 17.5 Geological return

Tectonic uplift, subduction, metamorphism and volcanism return some elements and carbon to surface reservoirs. These processes operate much more slowly than ecosystem cycles and should use a separate deep-time clock.

## 18. Ecological stoichiometry and nutrient limitation

Ecological stoichiometry studies the ratios of elements in organisms, resources and consumers. Organisms require elements in characteristic proportions, but those ratios vary with growth, tissue, species and environment.

### 18.1 Resource ratios

N:P, C:N, C:P, N:Si and Fe:macronutrient ratios can influence competition and community composition. A surplus of one nutrient does not compensate for shortage of another.

### 18.2 Liebig limitation and co-limitation

Single-nutrient limitation is a useful simplification but real systems can experience serial, simultaneous or interactive co-limitation. The limiting nutrient may shift after an input or environmental change.

### 18.3 Consumer–resource coupling

Herbivores and decomposers redistribute elements. Nutrient-poor food can constrain growth even when energy is abundant. Excretion returns elements in forms with different availability.

### 18.4 Trait-based strategy

Plants and microbes can differ in nutrient-use efficiency, tissue stoichiometry, storage, uptake affinity, mycorrhizal dependence and resorption. These traits should influence ecological competition and succession.

## 19. Eutrophication, hypoxia and harmful blooms

Nutrient enrichment can increase primary production, but ecological outcomes depend on nutrient ratios, light, temperature, hydrodynamics, grazing, water residence time and oxygen demand.

### 19.1 Eutrophication sequence

Nutrient loading can increase algal biomass; biomass may settle and decompose; microbial respiration consumes oxygen; stratification can limit reoxygenation; hypoxia or anoxia develops. The outcome is not inevitable and varies by water body.

### 19.2 Harmful algal blooms

Bloom risk depends on community composition, nutrient ratios, temperature, stratification, residence time, light and grazing. A generic algae bloom probability based only on nitrate is insufficient.

### 19.3 Internal loading

Anoxic sediments may release phosphorus and reduced compounds, sustaining blooms even after external loads decline. Recovery can therefore lag management or climate forcing.

### 19.4 Biological consequences

Hypoxia changes habitat availability, food webs, fish movement, benthic communities and decomposition pathways. Some organisms tolerate low oxygen better than others.

## 20. Acidification, alkalinity and mineral dissolution

Acidification can result from atmospheric deposition, nitrification, sulfide oxidation, organic acids, CO2 uptake and other reactions. Alkalinity buffers pH but does not equal pH.

### 20.1 Soil acidification

Nitrification, cation leaching, acid deposition and organic processes can lower soil pH. This changes nutrient availability, metal toxicity, microbial communities and mineral weathering.

### 20.2 Freshwater acidification

Low alkalinity lakes and streams can be sensitive to acid inputs. Acidification affects fish, invertebrates, nutrient cycling and aluminum mobilization.

### 20.3 Ocean acidification

CO2 dissolution shifts carbonate speciation and reduces carbonate ion availability. Calcification and shell/skeleton formation can become more energetically costly or chemically constrained.

### 20.4 Coupled acid–metal–nutrient response

pH changes influence iron, aluminum, phosphorus and trace-metal solubility. Represent pH as a state or derived chemical condition with buffering and reaction capacity, not a universal linear modifier.

## 21. Fire, volcanism, dust and disturbance pulses

Disturbances redistribute elements rapidly and can alter long-term nutrient supply.

### 21.1 Fire

Fire transfers vegetation carbon to atmosphere, char and ash; volatilizes some nitrogen and sulfur; changes phosphorus availability; alters soil hydrophobicity and erosion. Ash deposition can create nutrient pulses, while post-fire runoff exports nutrients and sediment.

### 21.2 Volcanism

Volcanic emissions supply CO2, SO2, water vapor and trace species; ash supplies mineral particles and nutrients. Deposition effects depend on chemistry, particle size, weather and ecosystem context.

### 21.3 Dust storms

Dust transports mineral nutrients and iron across regions and into oceans. Dust emission depends on aridity, soil texture, surface disturbance, vegetation and wind.

### 21.4 Flood and landslide pulses

Floods and landslides mobilize soil, organic matter and mineral nutrients. These pulses can fertilize downstream systems or create turbidity, burial and oxygen demand.

## 22. Human and technological perturbations as optional world processes

Seedrift may include intelligent species, settlements or industrial systems. Their impacts should use the same elemental accounting as natural processes.

Potential processes:
- Fertilizer production and application.
- Wastewater discharge and nutrient recycling.
- Mining, smelting and metal mobilization.
- Fossil carbon extraction and combustion.
- Land clearing and soil erosion.
- Dams and altered sediment/nutrient routing.
- Aquaculture and concentrated nutrient loading.
- Water extraction and groundwater depletion.
- Remediation, restoration and nutrient recovery.

These are optional world-system features, not assumed current gameplay systems. The model should make anthropogenic fluxes explicit rather than hard-code a global pollution penalty.

## 23. Quantitative model families and reduced-order representations

### 23.1 Elemental mass balance

Use reservoir ODEs or discrete flux ledgers with stoichiometric reaction matrices. Each reaction has reactants, products, rate law, environmental controls and conservation coefficients.

### 23.2 Reaction network

A process can be represented as:
- Reaction identifier.
- Elemental stoichiometry.
- Reactant/product pools.
- Rate law and limiting substrate.
- Environmental gates (oxygen, pH, temperature, moisture, salinity).
- Microbial/plant guild capacity.
- Energy or electron donor/acceptor accounting.
- Uncertainty and calibration range.

### 23.3 Michaelis–Menten/Monod-like kinetics

Use saturating responses for substrate-limited uptake or transformation. Include inhibition and co-limitation only where justified. Do not apply unbounded linear rates to finite pools.

### 23.4 Sorption and exchange

Phosphorus and metals can sorb to mineral surfaces. A game model can use fast/slow exchange pools or capped partition coefficients. Redox changes can release/retain sorbed pools.

### 23.5 Transport

Dissolved flux follows water movement and concentration; particulate flux follows sediment transport and settling. Atmospheric transport follows wind and deposition. Marine transport follows circulation and mixing.

### 23.6 Food-web stoichiometry

Consumers ingest biomass and excrete excess elements; growth is constrained by elemental ratios. Use guild/cohort averages at distance and individual-level metabolism near the player.

## 24. Proposed Seedrift architecture and ownership

Conceptual services, not a mandate to create many autoloads:
- **ElementLedger:** authoritative elemental inventory and conservation accounting.
- **ReactionNetwork:** bounded transformations between chemical pools.
- **GeochemicalSupply:** weathering, volcanism and mineral dissolution.
- **AtmosphericDepositionBridge:** gas/aerosol transport and deposition into surface reservoirs.
- **SoilBiogeochemistry:** soil pools, sorption, mineralization, nitrification, denitrification and redox.
- **PlantNutrientExchange:** uptake, storage, resorption, mycorrhizal transfer and litter return.
- **FreshwaterElementTransport:** dissolved/particulate transport, wetland processing and estuarine exchange.
- **MarineBiogeochemistry:** nutrient limitation, biological pumps, redox zones and remineralization.
- **SedimentDiagenesis:** burial, dissolution, mineral formation and benthic flux.
- **BiogeochemicalDiagnostics:** limitation, eutrophication, hypoxia, acidification and elemental anomalies.

Do not instantiate one service per element if shared transaction and reaction infrastructure can support them. Keep process ownership with the domain that owns the reservoir.

### 24.1 Authority table

| Process or state | Primary owner |
|---|---|
| Atmospheric gas/aerosol pool | Atmosphere |
| Weathering and mineral source | Geology/geochemistry |
| Soil organic and mineral nutrient pools | Soil biogeochemistry |
| Plant biomass and nutrient allocation | Vegetation |
| Microbial guild biomass and metabolism | Microbial ecology |
| River/lake/wetland nutrient pools | Freshwater |
| Ocean nutrient and carbon pools | Marine |
| Sediment burial and diagenesis | Sediment/geology |
| Element transfer audit | Shared ElementLedger |
| Ecosystem limitation/hypoxia diagnostics | Biogeochemical diagnostics |

### 24.2 Transaction contract

Each elemental transfer includes:
- Stable transfer ID and timestep.
- Element and chemical species.
- Source and destination pool IDs.
- Elemental mass and units.
- Dissolved/particulate/gaseous/biomass phase.
- Reaction or transport process.
- Spatial location and area/volume basis.
- Associated water, sediment or energy transfer where relevant.
- Donor availability and receiver capacity.
- Deterministic application order and replay identity.

Reactions should be atomic: either all products and reactants are updated or none are. This prevents partial elemental creation when a receiving pool is missing or unloaded.

## 25. Determinism, multirate scheduling and LOD

### 25.1 Timescale separation

- Fast: atmospheric transport, dissolved oxygen response, surface runoff, some microbial reactions.
- Medium: plant uptake, decomposition, nutrient transport, seasonal blooms.
- Slow: soil organic matter stabilization, groundwater nutrient delivery, sediment burial.
- Deep time: mineral weathering, tectonic uplift, subduction and long-term geological recycling.

Do not update all processes at one frequency. Use deterministic substeps or analytically aggregated slow fluxes.

### 25.2 Snapshot-based coupling

All systems read a consistent tick snapshot, propose transfers, resolve donor limits and commit paired updates. This avoids region update order affecting elemental outcomes.

### 25.3 LOD aggregation

Distant regions can store elemental pools by broad chemical fraction and guild capacity. Nearby regions can refine species and reaction detail. Aggregation/disaggregation must preserve total elemental mass.

### 25.4 Persistence

Persist slow pools, soil organic matter, mineral availability, groundwater nutrients, lake/sediment pools, microbial guild states and long-lived disturbance legacies. Recompute short-lived reaction rates from deterministic environmental state.

## 26. Calibration, observations and uncertainty

Potential data resources:
- Global Carbon Project and Global Carbon Budget.
- Global Nitrogen Budget and published global N-cycle syntheses.
- Global phosphorus and nutrient budgets.
- NOAA/WMO atmospheric deposition and air chemistry observations.
- World Ocean Atlas nutrient fields.
- GEOTRACES trace-metal and isotope observations.
- Global river nutrient flux and water-quality datasets.
- SoilGrids and global soil property datasets.
- Critical Zone Observatories and long-term ecological research networks.
- Sediment cores and burial-rate compilations.
- Ocean color, chlorophyll and productivity products.
- Aquatic oxygen and hypoxia observations.

Calibration targets:
- Elemental mass closure.
- Seasonal and spatial nutrient limitation patterns.
- Soil organic carbon and nutrient fractions.
- N fixation and gaseous N loss plausibility.
- River nutrient loads and event pulses.
- Coastal N:P:Si ratios and bloom/hypoxia regimes.
- Ocean iron limitation and dust response.
- Sediment burial and internal loading.
- Disturbance-driven nutrient pulses.
- LOD conservation and deterministic replay.

Uncertainty is high in several global fluxes. The 2026 nitrogen-cycle review highlights major uncertainty in terrestrial fixation and denitrification, as well as incomplete knowledge of ocean biomass and weathering fluxes. [2] The model should expose uncertainty rather than silently select one precise global rate.

## 27. Common failure modes

1. One generic fertility scalar for all nutrients.
2. Assuming nitrogen always limits plant growth.
3. Ignoring phosphorus mineral pools and sorption.
4. Treating total iron as bioavailable iron.
5. Omitting redox control over nitrogen, sulfur, iron and phosphorus.
6. Creating or destroying elements during reaction conversion.
7. Double-counting nutrient mass between soil, plants and microbes.
8. Treating runoff concentration as nutrient load without discharge.
9. Assuming all river nutrients reach the ocean unchanged.
10. Ignoring atmospheric deposition and dust.
11. Treating every algal bloom as a nitrogen-only response.
12. Ignoring sediment internal loading and delayed recovery.
13. Equating pH with alkalinity.
14. Applying fixed carbon burial efficiency.
15. Ignoring mycorrhizal carbon costs and nutrient tradeoffs.
16. Treating all microbial guilds as one decomposition rate.
17. Ignoring spatial and seasonal co-limitation.
18. Updating regions in order-dependent ways.
19. Losing elemental mass during LOD or save/load transitions.
20. Modeling geological fluxes at ecological timescales.

## 28. Integrated process scenarios

### 28.1 Weathering–soil–plant–river–ocean phosphorus pathway

Mineral weathering releases phosphate. Soil minerals sorb some fraction; microbes and roots mobilize a portion. Plants assimilate phosphate and return it through litter. Erosion and runoff export dissolved and particulate P. Rivers and wetlands retain or transform part of the load. Estuaries alter transport; coastal upwelling and marine remineralization provide additional nutrient supply. Some P enters biomass and sediment burial.

### 28.2 Nitrogen deposition and phosphorus co-limitation

Atmospheric reactive nitrogen deposition increases soil N availability. Vegetation growth may initially rise, but phosphorus limitation intensifies if P supply does not keep pace. Mycorrhizal strategies and microbial P mobilization alter the outcome. Runoff exports excess nitrogen and changes downstream nutrient ratios.

### 28.3 Wetland redox transition

Flooding reduces oxygen penetration. Aerobic decomposition and nitrification decline in saturated microsites; denitrification and sulfate reduction become more important. Iron minerals are reduced and may release phosphate. Methane production may increase. When the wetland dries, oxygen returns and reduced compounds oxidize, potentially generating acidity and nutrient pulses.

### 28.4 Dust fertilization and marine food-web response

A dust event transports iron-bearing particles over an ocean region. Only a fraction dissolves into bioavailable forms. Iron-limited phytoplankton may respond, but response depends on macronutrients, light, grazing and stratification. Increased production can alter export, downstream nutrient supply and oxygen demand.

### 28.5 Coastal eutrophication and hypoxia

River discharge delivers nitrogen and phosphorus during a storm. Estuarine mixing and residence time control retention. Algal biomass rises where light and nutrient ratios permit. Organic matter sinks and decomposes; oxygen is consumed. Sediment redox changes and internal phosphorus loading may sustain hypoxia after external loading falls.

### 28.6 Fire and post-fire nutrient pulse

Fire transfers vegetation carbon to atmosphere and char, volatilizes some nitrogen, and leaves ash enriched in some mineral nutrients. Rainfall mobilizes ash and sediment into streams. A short nutrient pulse can stimulate production but may also cause turbidity and oxygen demand. Vegetation recovery gradually restores uptake and erosion control.

## 29. Broader research map: other Seedrift domains that still need comprehensive work

The following are additional research areas to pursue after or alongside the elemental-cycle sequence. This is a gap map, not a claim that every topic is wholly absent from the project.

### 29.1 Planetary boundary-layer ecology and surface exchange
- Turbulent exchange, canopy roughness, stomatal coupling, soil heat and moisture transfer.
- Microclimates beneath vegetation, caves, cliffs, water surfaces and ice.
- Coupling between organism-scale environments and regional atmosphere.

### 29.2 Geomorphology and landscape evolution
- Hillslope diffusion, river incision, sediment budgets, alluvial fans, deltas, dunes, karst and coastal erosion.
- Landscape response to tectonics, climate, vegetation, fire, floods and glaciers.
- Dynamic terrain must be separated from visual terrain LOD.

### 29.3 Natural hazards and cascading disasters
- Landslides, debris flows, lahars, avalanches, rockfalls, sinkholes, wildfires, drought–fire feedbacks and compound coastal hazards.
- Trigger thresholds, runout, exposure, recovery and ecological succession.
- Hazard systems should consume authoritative physical state rather than invent independent event damage.

### 29.4 Cryosphere integration
- Snow metamorphism, firn densification, glacier flow, ice-sheet dynamics, sea ice, permafrost thaw and cryo-hydrological hazards.
- Meltwater, albedo, carbon release, sediment and seasonal river discharge.
- Couple cryosphere to water and elemental ledgers.

### 29.5 Planetary geomagnetism and geophysical observables
- Magnetic field generation, crustal magnetization, auroral phenomena, charged particle interactions and radiation shielding.
- Link to magnetosphere/space-weather research without implying a full MHD solver.

### 29.6 Planetary radiation, photochemistry and radiative transfer
- Spectral solar radiation, UV, visible, infrared, scattering, absorption, surface albedo and greenhouse gases.
- Photochemical reaction networks, biological UV protection and radiation damage.
- Connect atmosphere, cloud, surface and organism exposure.

### 29.7 Sensory ecology and information environments
- Chemical plumes, acoustic propagation, vision under turbidity/fog, mechanosensation, electroreception and magnetic orientation.
- Environmental information reliability and active sensing.
- Existing acoustic work should be extended only with measured performance goals.

### 29.8 Animal movement, population ecology and migration
- Home ranges, dispersal corridors, migration, metapopulations, predator–prey dynamics, disease, sociality and collective movement.
- Link to climate, resources, landscape connectivity and life-history strategy.

### 29.9 Reproduction, development and life-cycle completion
- Gametogenesis, mating systems, fertilization, embryogenesis, metamorphosis, parental care, seed/egg dormancy and recruitment bottlenecks.
- Connect to environmental cues and population persistence.

### 29.10 Evolutionary genetics and population structure
- Mutation, recombination, gene flow, drift, selection, local adaptation, hybridization, speciation and extinction.
- Trait inheritance should connect to actual fitness and developmental constraints.

### 29.11 Ecosystem disturbance, succession and recovery
- Fire, storms, floods, disease, grazing, volcanic disturbance and human land-use change.
- Recovery trajectories, alternative stable states and resilience.
- Couple succession to soil, hydrology, seed banks and nutrient stocks.

### 29.12 Planetary habitability and biosignature systems
- Energy gradients, solvent availability, redox disequilibria, atmospheric composition, mineral catalysts and long-term climate stability.
- Distinguish plausible habitability indicators from unique life detections.

### 29.13 World generation and geological realism
- Plate tectonics, lithosphere, mantle convection, crust formation, mineral provinces, basin evolution, orogeny, rifting and planetary differentiation.
- Link seeded generation to coherent causal geological history.

### 29.14 Simulation engineering and numerical reliability
- Deterministic scheduling, fixed-point or controlled floating-point reproducibility, event queues, state versioning, rollback, streaming boundaries, conservation testing and profiling.
- Research only until implementation is explicitly requested.

### 29.15 Rendering, perception and simulation fidelity
- Visual/physics/ecology LOD separation, material response, volumetric atmosphere, water rendering, terrain collision, animation budgets and perceptual fidelity.
- Visual effects must not become authoritative physical state.

## 30. Cross-domain integration priorities

1. Define common elemental pool and transfer schemas.
2. Connect existing soil, plant, microbial, freshwater, marine and atmospheric owners.
3. Connect the water ledger and nutrient/solute payloads.
4. Connect weathering and mineral supply to soil and freshwater.
5. Connect atmosphere deposition to land and ocean.
6. Connect sediment transport to nutrient burial and release.
7. Connect oxygen/redox to microbial reaction pathways.
8. Connect plant and microbial traits to nutrient limitation.
9. Connect disturbance events to elemental pulses.
10. Add planetary/deep-time fluxes only after fast and intermediate pools close.
11. Maintain explicit fidelity tiers and conservation across region streaming.
12. Build a research index that identifies covered, partially covered and not-yet-researched domains.

## 31. Final conclusions

Seedrift's biogeochemistry should be a connected network of elemental pools, transport pathways and transformations. Carbon, nitrogen, phosphorus, sulfur, oxygen, iron and silicon have different chemical behavior, but their cycles interact through water, minerals, organisms, redox and atmospheric transport. A unified ledger provides consistency without requiring a full geochemical simulator.

The highest-value model is a deterministic reaction-and-transfer network with explicit ownership. It should preserve element mass, use environmental controls, represent chemical availability separately from total abundance, and couple microbial guilds to soil, plant, freshwater and marine processes. Nutrient limitation must be dynamic and multi-element; redox must influence multiple cycles; and sediment must preserve both ecological memory and long-term geological storage.

The broader research map identifies further domains that warrant full treatment: landscape evolution, hazards, cryosphere, radiation and photochemistry, animal movement, reproduction, evolutionary genetics, succession, habitability, world generation and simulation engineering. These should be researched as connected systems, not as disconnected feature lists.

**Primary design decision:** one elemental inventory, domain-owned reservoirs, stoichiometrically valid reactions, paired transport transfers, and explicit timescale/LOD contracts.

---

## Selected scientific and observational sources

1. Wang, J. et al. (2026). “Coastal Nitrogen, Phosphorus, and Silicon Sources: Integrating Land, Sea, and Human Inputs.” *Global Biogeochemical Cycles*. https://doi.org/10.1029/2026GB009128
2. Almaraz, M. et al. (2026). “Fluxes and imbalances in the modern global nitrogen cycle.” *Nature Reviews Earth & Environment*, 7, 656–671. https://www.nature.com/articles/s43017-026-00821-y
3. “Phosphorus constrains global photosynthesis more than nitrogen does.” *Nature Ecology & Evolution* (2025), 9, 2025–2035. https://www.nature.com/articles/s41559-025-02842-0
4. Peñuelas, J. et al. (2026). “Microbial phosphorus cycling in terrestrial ecosystems.” *Nature Reviews Microbiology*, 24, 478–495. https://www.nature.com/articles/s41579-026-01296-w
5. “Exploring the nutrient nexus in environmental systems: Nitrogen and phosphorus cycling, removal, recovery, and management.” *Environmental Research* (2025), 284, 122162. https://doi.org/10.1016/j.envres.2025.122162
6. “Effects of climate change on river and groundwater nutrient inputs to the coastal ocean.” *Communications Earth & Environment* (2025), 6, 761. https://doi.org/10.1038/s43247-025-02594-6
7. “Global Biogeochemical Cycles,” AGU, Volume 40, Issue 1 (2026), including research on mycorrhizal mitigation of nitrogen-induced phosphorus limitation. https://agupubs.onlinelibrary.wiley.com/toc/19449224/2026/40/1
8. Yu, J. et al. (2026). “Climate benefit and ecological cost trade-offs for ocean iron fertilization.” *Nature*, 656, 106–114. https://www.nature.com/articles/s41586-026-10795-y
9. “Revisiting safe and just planetary boundaries for nitrogen and phosphorus.” *Current Opinion in Environmental Sustainability* (2026), 83, 101685. https://doi.org/10.1016/j.cosust.2026.101685
10. “River oligotrophication under global change: A systematic review of long-term nutrient trends and biological responses.” *Ecological Indicators* (2026), 115456.
11. “Functional carriers in simultaneous partial nitrification, anaerobic ammonium oxidation and denitrification.” *Bioresource Technology* (2026), 136134.
12. GEOTRACES international program: https://www.geotraces.org/
13. Global Carbon Project: https://globalcarbonproject.org/
14. World Ocean Atlas: https://www.ncei.noaa.gov/products/world-ocean-atlas
15. Global Runoff Data Centre: https://grdc.bafg.de/

*This document is research and architecture guidance. It does not claim that a unified elemental ledger, complete microbial reaction network, dynamic nutrient limitation, sediment diagenesis or global biogeochemical cycles have been implemented, tested or calibrated in Seedrift.*
