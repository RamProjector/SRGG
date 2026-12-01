# Seedrift Research: Soil Formation, Rhizosphere Biogeochemistry, Nutrient Acquisition, Decomposition and Soil Food Webs

**Date:** 2026-12-02  
**Scope:** Integrated scientific synthesis and proposed simulation architecture. This is research documentation only. It does not claim that the proposed soil-formation, nutrient-cycle, decomposition or soil-food-web systems are implemented in Seedrift.

## 1. Executive synthesis

Soil is not merely a terrain material or a static fertility value. It is a slowly developing, spatially heterogeneous, porous living system in which minerals, organic matter, water, gases, roots, microbes and soil animals interact. Its properties emerge from parent material, climate, topography, organisms, time and disturbance. Soil formation then feeds back into plant productivity, hydrology, atmospheric chemistry, erosion, carbon storage and ecosystem succession.

The most important architectural insight is that Seedrift should represent soil as a **layered reactive habitat and set of conserved resource pools**, not as a single fertility scalar. A useful simulation separates:

1. **Mineral substrate and weathering:** parent material, grain-size distribution, mineral surfaces, acidity, redox conditions and nutrient release.
2. **Soil physical structure:** horizons, aggregates, pores, bulk density, compaction, infiltration, drainage, aeration and erosion.
3. **Organic matter pools:** fresh litter, particulate organic matter, dissolved organic matter, microbial biomass, microbial necromass and mineral-associated organic matter.
4. **Nutrient pools and transformations:** carbon, nitrogen, phosphorus, sulfur and base cations, including mineralization, immobilization, sorption, desorption, fixation, leaching and gaseous losses.
5. **Rhizosphere and mycorrhizosphere:** root exudates, microbial metabolites, fungal hyphae, nutrient mobilization, symbiotic exchange and plant-soil feedback.
6. **Soil food web:** bacteria, fungi, protists, nematodes, microarthropods, earthworms, termites and other detritivores/predators.
7. **Landscape transport:** runoff, erosion, deposition, sediment movement, dissolved nutrient export and floodplain redistribution.

The system must respect conservation. Carbon moved from litter to microbial biomass and then to necromass must not be created or deleted. Nitrogen and phosphorus taken up by plants must leave soil pools. Nutrients mobilized by weathering must originate in mineral pools. Water and solutes transported by drainage or runoff must have an explicit destination.

### Principal conclusions

- Soil formation is a coupled geological, chemical, physical and biological process; rates depend strongly on parent material, climate, relief, organisms and time.
- Tropical soils are not uniformly fertile. Highly weathered soils can be deep yet nutrient-poor, acidic and strongly phosphorus-sorbing, while young volcanic/alluvial substrates can be comparatively nutrient-rich.
- Soil organic matter is not simply undecomposed plant litter. Microbial processing, necromass formation, mineral association and physical protection are central to long-term persistence.
- Particulate organic matter (POM) and mineral-associated organic matter (MAOM) behave differently and should not be collapsed into one carbon pool.
- Root exudates can stimulate microbial nutrient acquisition and also accelerate decomposition of existing soil organic matter (rhizosphere priming). Carbon input can therefore increase both carbon formation and carbon loss.
- Mycorrhizal fungi affect plant nutrient acquisition, microbial nitrogen transformations, soil aggregation and carbon cycling, but their net ecosystem effect is context-dependent.
- Phosphorus is governed primarily by mineral and biological transformations in terrestrial systems, not a large atmospheric cycle. Weathering, sorption, desorption, microbial mobilization, mycorrhizal acquisition and occlusion matter.
- Soil fauna are ecosystem engineers as well as consumers: burrowing, casting, fragmentation and mixing alter pore networks, infiltration, aeration and spatial connectivity.
- Soil food webs regulate decomposition and nutrient availability through trophic interactions and non-trophic engineering. A single “decomposer rate” misses important mechanisms.
- Soil state has memory. Organic matter, aggregation, mineral surfaces, microbial communities and horizon development persist after rainfall, fire or vegetation change.
- A hybrid model—coarse pools and cohorts regionally, explicit soil patches and organisms near the player—offers a practical balance.

## 2. Soil formation: parent material, climate, relief, organisms and time

### 2.1 The soil-forming system

Soil formation is often organized around five interacting factors:
- **Parent material:** bedrock, volcanic deposits, alluvium, colluvium, aeolian sediment, organic deposits or previously formed soil.
- **Climate:** temperature, rainfall, seasonality, freeze-thaw, wet-dry cycles and atmospheric chemistry.
- **Organisms:** plants, microbes, fungi, animals and their accumulated organic inputs and bioturbation.
- **Relief/topography:** slope, aspect, curvature, drainage position, elevation and landscape connectivity.
- **Time:** duration and sequence of weathering, deposition, erosion, biological colonization and disturbance.

These factors interact. A warm, wet climate can accelerate chemical weathering, but steep slopes may export products before thick soil develops. A stable old surface may accumulate deep weathering profiles, while a floodplain can repeatedly receive young nutrient-bearing sediment. Organisms influence both soil chemistry and structure, but their effects depend on the mineral substrate and hydrologic setting.

### 2.2 Parent material and mineral inheritance

Parent material constrains texture, mineralogy, pH buffering, nutrient reserves and weathering products. Important mineral groups include:
- Primary silicates such as feldspars, pyroxenes, amphiboles and micas.
- Quartz, which is comparatively resistant to chemical weathering.
- Clay minerals such as kaolinite, smectite, illite and vermiculite.
- Iron and aluminum oxides/hydroxides.
- Carbonates and evaporite minerals.
- Volcanic glass and short-range-order minerals.
- Organic and organo-mineral complexes.

A soil generated from basalt or volcanic ash can differ substantially from one developed on quartz-rich sandstone or limestone. Carbonate dissolution can raise dissolved calcium and magnesium and buffer acidity. Highly weathered materials can become enriched in iron/aluminum oxides while losing many base cations and readily weatherable minerals.

**Seedrift implication:** soil profile generation should inherit mineralogical priors from geology and depositional history. A biome label must not determine soil chemistry by itself.

### 2.3 Weathering mechanisms

**Physical weathering** breaks rock into smaller fragments without requiring chemical transformation:
- Thermal expansion and contraction.
- Freeze-thaw and salt crystallization.
- Abrasion and transport.
- Root wedging and burrowing.
- Stress release and fracturing.

**Chemical weathering** transforms minerals:
- Hydrolysis of silicates.
- Dissolution of carbonates and evaporites.
- Oxidation and reduction of iron, sulfur and other elements.
- Hydration and ion exchange.
- Complexation by organic acids and ligands.
- Biologically enhanced mineral dissolution.

**Biological weathering** includes root penetration, fungal hyphae, microbial acid production, chelation, redox reactions and animal disturbance. These processes can accelerate mineral breakdown and expose fresh surfaces. They do not imply that organisms always increase nutrient availability: released nutrients may be rapidly immobilized, leached or re-adsorbed.

Weathering is selective. More mobile elements can be leached while less mobile elements accumulate residually. Mineral surfaces evolve as primary minerals are depleted and secondary clays/oxides form.

### 2.4 Soil horizons and profile development

A simplified soil profile can include:
- Organic litter layer (O).
- Topsoil rich in organic matter and biological activity (A).
- Eluviated or leached layer where present (E).
- Subsoil with accumulation or transformation (B).
- Weakly altered parent material (C).
- Consolidated rock (R).

Not every soil has every horizon. Profiles can be truncated by erosion, buried by deposition, mixed by fauna, or altered by waterlogging and redox cycling. Horizon boundaries may be gradual or abrupt.

For a game-scale model, horizon states can be represented as depth bands with properties rather than a full pedological taxonomy. The model should support profile thickness, texture, mineral pools, organic pools, pH, bulk density, moisture and redox state per layer.

### 2.5 Soil development is path-dependent

Soil does not instantly reset when vegetation or climate changes. Existing mineralogy, organic matter, aggregate structure and horizon thickness create legacy effects. A fire can remove litter and alter hydrophobicity without erasing the subsoil. Deforestation can increase erosion and reduce new organic inputs while old mineral-associated carbon persists. Reforestation can rebuild litter and roots over decades while deeper soil properties recover more slowly.

Seedrift should therefore distinguish:
- Fast state: moisture, temperature, oxygen, dissolved nutrients.
- Intermediate state: microbial biomass, litter pools, labile organic matter, root density.
- Slow state: mineral weathering, horizon thickness, stable aggregates, mineral-associated carbon and soil profile development.

## 3. Soil physical structure: pores, aggregates, water and gases

### 3.1 Texture, structure and pore-size distribution

Texture describes sand, silt and clay proportions. Structure describes how particles and organic/mineral components form aggregates. These are different properties. Two soils with similar texture can differ greatly in infiltration, aeration, root penetration and water retention because of aggregation, compaction and pore connectivity.

Pore sizes affect:
- Large pores: rapid drainage, aeration and preferential flow.
- Intermediate pores: plant-available water storage.
- Small pores: tightly held water, often unavailable at high tension.
- Disconnected pores: storage with limited transport.
- Cracks and biopores: preferential water and root pathways.

Bulk density and porosity constrain root growth and gas exchange. Compaction can reduce macroporosity, infiltration and oxygen diffusion even when total water content is high.

### 3.2 Soil water retention and hydraulic conductivity

Water retention relates water content to matric potential. Hydraulic conductivity generally declines strongly as soil dries because water films become thinner and pore pathways disconnect. Texture alone is not enough; organic matter, aggregation, mineralogy, structure and compaction matter.

Seedrift should keep separate:
- Volumetric water content.
- Matric potential or a derived availability state.
- Saturation/porosity.
- Hydraulic conductivity.
- Drainage and infiltration capacity.

This is essential for the plant hydraulics work: roots should not interpret a moisture percentage as a universal plant-available-water fraction.

### 3.3 Aggregation and aggregate stability

Soil aggregates form through interactions among mineral particles, organic polymers, roots, fungal hyphae, microbial products and physical processes. Aggregates create pore networks and can physically protect organic matter from decomposers by restricting access or altering oxygen/water movement.

Aggregate stability is influenced by:
- Clay mineralogy and oxide surfaces.
- Organic binding agents.
- Root and fungal networks.
- Wetting and drying.
- Freeze-thaw and mechanical disturbance.
- Soil fauna and bioturbation.
- Sodium/salinity and dispersion chemistry.

Aggregation is dynamic. It can be disrupted by intense rainfall, tillage-like disturbance, trampling, fire heating or changes in organic inputs. Reformation requires biological activity and time.

### 3.4 Soil aeration and redox

Oxygen availability depends on pore connectivity, water saturation, respiration and gas diffusion. Waterlogged soil can become oxygen-limited, changing microbial pathways and the chemical forms of iron, manganese, nitrogen and sulfur.

Redox conditions can cause:
- Reduction and dissolution of iron/manganese oxides.
- Release or immobilization of phosphorus associated with iron phases.
- Nitrate reduction and denitrification.
- Methane production under strongly reducing conditions.
- Sulfate reduction and sulfide accumulation.
- Root oxygen stress and shifts in plant community.

A regional model should represent oxygen/redox state as a layer property driven by saturation, temperature, organic substrate and aeration. It should not apply anaerobic reactions merely because rainfall occurred.

## 4. Organic matter pools and the microbial carbon pathway

### 4.1 Why a single soil-carbon pool is inadequate

Soil organic matter includes chemically and physically diverse material. A useful functional division is:

- **Fresh litter:** recently deposited leaves, wood, roots, feces and carcasses.
- **Particulate organic matter (POM):** recognizable or partially decomposed fragments, often relatively accessible and responsive to inputs.
- **Dissolved organic matter (DOM):** soluble compounds transported through soil water.
- **Microbial biomass:** living bacterial, fungal and other microbial carbon.
- **Microbial necromass:** dead microbial residues and cell components.
- **Mineral-associated organic matter (MAOM):** organic matter associated with mineral surfaces and fine mineral fractions.
- **Char/pyrogenic carbon:** fire-derived material with variable persistence and reactivity.

POM and MAOM are operationally defined fractions and do not map perfectly onto one simple “young versus old” distinction. MAOM can turn over, and POM can persist under some conditions. Physical accessibility, mineral surface capacity, aggregation, chemistry, oxygen and microbial activity all affect persistence.

### 4.2 Microbial processing and carbon-use efficiency

Microbes consume organic substrates. Carbon is partitioned among:
- Microbial growth and biomass production.
- Respiration to CO2 (or other end products under anoxia).
- Extracellular enzymes and metabolites.
- Storage compounds.
- Residues that later contribute to necromass.

Carbon-use efficiency (CUE) describes the fraction of assimilated carbon allocated to growth rather than respiration, under a particular definition and measurement scale. CUE is not a universal constant. It changes with substrate quality, nutrient limitation, temperature, moisture, pH, microbial community and maintenance costs.

A higher CUE does not automatically guarantee more stable soil carbon: necromass must be formed and stabilized. Mineral surface capacity and environmental conditions matter.

### 4.3 Microbial necromass and mineral association

Microbial necromass can contribute substantially to persistent soil organic carbon. Microbial residues can bind to clay minerals, iron/aluminum oxides and other reactive surfaces, or become protected within aggregates. Recent research emphasizes interactions among pH, mineralogy, microbial activity, necromass composition and mineral loading rather than a simple “more clay means more carbon” rule.

A 2026 study found that soil pH and mineral type jointly affected microbial activity, necromass composition and mineral-associated organic matter stability; higher necromass loading could weaken mineral-organic bonding under tested conditions. [Environmental Science & Technology, 2026](https://doi.org/10.1021/acs.est.6c08883).

A 2026 study of carbonate weathering reported greater microbial-derived carbon accumulation in karst soils, linking parent-material weathering and microbial carbon formation. [National Science Review, 2026](https://doi.org/10.1093/nsr/nwag627).

**Modeling implication:** MAOM capacity and stabilization rates should depend on mineral surfaces, pH and organic loading. Do not let stable soil carbon grow without bound.

### 4.4 Carbon stabilization is not permanent burial

Organic matter can be protected, desorbed, oxidized, transported or exposed by aggregate disruption. MAOM is often more persistent than readily decomposable material, but not inert. Changes in pH, redox, mineral weathering, erosion, warming and land disturbance can alter persistence.

The model should represent stabilization as a rate-limited transfer into a protected pool with finite capacity and possible reversal under specified conditions, rather than an irreversible one-way sink.

### 4.5 Decomposition and litter quality

Decomposition depends on:
- Chemical composition (soluble compounds, cellulose, hemicellulose, lignin, waxes, phenolics).
- C:N:P stoichiometry.
- Particle size and physical accessibility.
- Moisture, temperature and oxygen.
- Soil pH and salinity.
- Microbial decomposer traits and enzyme production.
- Faunal fragmentation and mixing.
- Aggregate protection and mineral association.

Litter quality is not a single universal ranking. High nitrogen can accelerate some processes but also lead to nutrient imbalances or inhibitory compounds. Woody material decomposes differently from leaf litter and fine roots. A model should assign substrate classes and traits, then calculate context-dependent decomposition.

## 5. Rhizosphere: plant-controlled chemical and biological hotspot

### 5.1 Root exudates and rhizodeposition

Roots release sugars, amino acids, organic acids, mucilage, phenolics, enzymes and other compounds. Additional carbon enters soil through sloughed cells, fine-root turnover and mycorrhizal hyphae. These inputs:
- Feed microbes.
- Alter local pH and redox chemistry.
- Mobilize or chelate nutrients.
- Recruit or suppress microbial partners.
- Change aggregation and soil water retention.
- Influence pathogen and herbivore interactions.
- Affect mineral dissolution and organic matter turnover.

Exudation varies with species, root age, nutrient status, drought, salinity, temperature, microbial partners and plant carbon supply. It is not a constant percentage of photosynthesis.

A 2026 review emphasizes that root exudate effects depend on compound identity, concentration, recipient organisms and environmental context; microbial metabolism transforms both root signals and substrates. [Environmental and Experimental Botany, 2026](https://www.sciencedirect.com/science/article/pii/S0098847226002078).

### 5.2 Rhizosphere priming

Rhizosphere priming is the effect of living roots and their inputs on decomposition of pre-existing soil organic matter. Root-derived carbon can stimulate microbes to produce enzymes and mine nutrients from older organic matter, increasing decomposition. In other contexts, microbes may preferentially use fresh inputs, immobilize nutrients or suppress decomposition.

A 2026 global meta-analysis of 8,015 observations across 283 articles found substrate-dependent priming responses, with cellulose-rich non-woody residues producing larger average priming than lignin-rich woody residues in the analyzed data. [Soil Biology & Biochemistry, 2026](https://pmc.ncbi.nlm.nih.gov/articles/PMC13069200/).

This creates a central ecological trade-off: increased plant carbon input can build soil carbon while also accelerating decomposition. The net effect depends on microbial nutrient limitation, substrate quality, mineral protection and environmental conditions.

### 5.3 Nutrient mobilization and mineral weathering

Roots and microbes can mobilize nutrients through:
- Organic acid release and ligand complexation.
- Proton release and local pH change.
- Phosphatase and other extracellular enzymes.
- Siderophores and metal chelation.
- Redox transformations.
- Mycorrhizal exploration of soil pores and mineral surfaces.
- Microbial mineralization of organic nutrients.

Nutrient mobilization does not guarantee plant uptake. Mobilized nutrients can be immobilized by microbes, sorbed to minerals, precipitated, leached or transported away.

### 5.4 Rhizosphere gradients

The rhizosphere is spatially structured. Chemical and biological conditions change with distance from roots. A fully resolved millimeter-scale simulation is not necessary for most gameplay. Use a root-influence field or a few compartments:
- Root surface/mucilage zone.
- Active rhizosphere.
- Mycorrhizosphere/hyphosphere.
- Bulk soil.

The strength and extent of influence should depend on root density, exudate flux, moisture and transport. Overlap between neighboring roots should combine influences without multiplying resource creation.

## 6. Nitrogen cycling

### 6.1 Nitrogen pools

A useful nitrogen ledger separates:
- Organic nitrogen in litter, POM, microbial biomass, necromass and MAOM.
- Dissolved organic nitrogen.
- Ammonium (NH4+).
- Nitrate (NO3-).
- Nitrite and other transient intermediates where needed.
- Atmospheric N2 and reactive nitrogen fluxes.
- Plant and animal biomass nitrogen.

### 6.2 Mineralization and immobilization

Microbial decomposition releases inorganic nitrogen through mineralization. Microbes also immobilize ammonium/nitrate when substrate carbon is abundant relative to available nitrogen. Net mineralization is the difference between gross release and microbial uptake.

The process depends on substrate C:N, temperature, moisture, oxygen, pH and microbial demand. A single “fertility regeneration” rate would hide these constraints.

### 6.3 Nitrification

Aerobic microorganisms oxidize ammonium to nitrite and nitrate. Nitrification is sensitive to oxygen, pH, temperature, moisture and substrate supply. Nitrate is mobile and can be leached or denitrified. Some nitrification pathways produce nitrous oxide.

### 6.4 Denitrification and gaseous loss

Under oxygen limitation, microbes can use nitrate/nitrite as electron acceptors, producing gaseous nitrogen forms including N2O and N2. The pathway depends on redox state, nitrate, labile carbon and microbial community. Waterlogging can therefore shift nitrogen from plant-available nitrate to gaseous losses.

### 6.5 Biological nitrogen fixation

Symbiotic and free-living diazotrophs convert atmospheric N2 to biologically usable nitrogen. Fixation is energetically expensive and constrained by carbon supply, oxygen protection, phosphorus, micronutrients and environmental conditions. Legumes and other symbioses should not receive unlimited nitrogen bonuses.

### 6.6 Mycorrhiza-associated nitrogen transformations

A 2026 review describes arbuscular mycorrhizal hyphospheres as habitats for microbes that mineralize organic substrates and influence ammonium/nitrate transformations, nitrogen retention and fixation. It also highlights unresolved questions around competition between fungi and plants for nitrogen and soil C:N:P constraints. [FEMS Microbiology Ecology, 2026](https://academic.oup.com/femsec/article/102/6/fiag050/8676371).

## 7. Phosphorus cycling and nutrient limitation

### 7.1 Why phosphorus requires a distinct model

Unlike carbon and nitrogen, terrestrial phosphorus has no major gaseous phase in its dominant ecosystem cycle. Its availability is strongly controlled by parent material, weathering, mineral sorption, precipitation, organic matter turnover and biological mobilization.

Useful pools:
- Primary mineral phosphorus.
- Secondary mineral and occluded phosphorus.
- Sorbed/adsorbed phosphorus.
- Dissolved inorganic phosphate.
- Organic phosphorus.
- Microbial biomass phosphorus.
- Plant and animal biomass phosphorus.

### 7.2 Weathering, sorption and occlusion

Primary minerals release phosphorus through weathering. Phosphate can then:
- Remain dissolved and be taken up.
- Adsorb to iron/aluminum oxides and clay surfaces.
- Precipitate with calcium in some conditions.
- Become occluded within mineral structures or aggregates.
- Enter microbial or plant biomass.
- Return through litter and decomposition.

Strong sorption can make total soil phosphorus high while plant-available phosphorus remains low. This is important for highly weathered tropical soils rich in iron/aluminum oxides.

### 7.3 Microbial phosphorus mobilization

Microbes mobilize phosphorus through phosphatases, organic acid production, ligand exchange and other processes. Mycorrhizal hyphae explore soil beyond root depletion zones and can access phosphorus in small pores and patches. Microbes can also immobilize phosphorus, competing with plants.

A 2026 review in Nature Reviews Microbiology synthesizes microbial control over terrestrial phosphorus transformations and emphasizes microbial regulation of this predominantly soil-based cycle. [Nature Reviews Microbiology, 2026](https://www.nature.com/articles/s41579-026-01296-w).

### 7.4 Nutrient co-limitation and stoichiometry

Plant growth is rarely constrained by one nutrient in isolation. Carbon, nitrogen, phosphorus, potassium, sulfur and micronutrients interact. Microbes also have elemental requirements. A model can use C:N:P ratios and limitation functions, but should avoid assuming fixed universal ratios.

Nutrient limitation can shift allocation and symbiosis. Plants may increase root exploration, exudation or mycorrhizal investment, but those responses cost carbon and depend on plant strategy.

## 8. Mycorrhizal systems and fungal nutrient networks

### 8.1 Functional groups

Major mycorrhizal forms include:
- Arbuscular mycorrhizae (AM): widespread associations with many herbaceous and woody plants.
- Ectomycorrhizae (ECM): common in many temperate and boreal trees and some tropical lineages.
- Ericoid mycorrhizae: associated with many plants in acidic, nutrient-poor environments.
- Orchid mycorrhizae: specialized fungal associations important in orchid germination and nutrition.

These groups differ in host range, nutrient acquisition strategies, fungal structures, enzyme capabilities and carbon exchange.

### 8.2 Exchange economics

Plants provide photosynthetically fixed carbon to fungi. Fungi can improve access to phosphorus, nitrogen, water and micronutrients. Exchange is not a free bonus. It is influenced by nutrient availability, carbon supply, fungal identity, host condition and competing partners.

A functional model can represent:
- Plant carbon investment.
- Fungal biomass and exploration extent.
- Nutrient acquisition from soil pools.
- Nutrient transfer to host.
- Fungal maintenance/respiration.
- Host benefit and cost.
- Competition or partner turnover.

### 8.3 Hyphal networks and common mycorrhizal networks

Hyphae connect fungal resource patches and may link multiple plants. Resource movement and signaling can occur, but claims of purposeful plant-to-plant cooperation or universal transfer benefits are often overstated. Outcomes depend on fungal identity, plant species, resource gradients, network continuity and experimental conditions.

For Seedrift, model hyphae first as nutrient-exploration and transport structures. Add plant-to-plant transfer only where a defined mechanism and measurable flux exist. Do not use a global “forest internet” abstraction.

### 8.4 Mycorrhiza and soil carbon

Mycorrhizal fungi can alter plant carbon inputs, microbial competition, decomposition, aggregation, necromass formation and mineral-associated carbon. These effects can point in different directions. Fungal biomass and necromass can contribute to soil carbon, while fungal enzymes and nutrient mining can accelerate decomposition.

A 2026 review frames mycorrhizal regulation of soil organic carbon through plant–fungal interactions, enzyme activity and mineral protection, emphasizing that the net effect depends on relative process strengths. [Journal of Nanjing Forestry University, 2026](https://nldxb.njfu.edu.cn/EN/10.12302/j.issn.1000-2006.202512025).

## 9. Soil food webs and ecosystem engineers

### 9.1 Trophic structure

Soil food webs include:
- Primary producers: roots, algae and photosynthetic microbes in suitable microsites.
- Decomposers: bacteria and fungi.
- Microbial grazers: protists and bacterivorous/fungivorous nematodes.
- Microarthropods: mites, springtails and other small detritivores/predators.
- Macrofauna: earthworms, termites, ants, beetles, millipedes and other invertebrates.
- Larger predators: predatory mites, centipedes, spiders, insect larvae and vertebrates.

The food web controls microbial turnover, nutrient mineralization, decomposition, dispersal and soil structure.

### 9.2 Microbial grazers

Protists and nematodes consume bacteria and fungi. Grazing can:
- Release nutrients in excreta.
- Alter microbial community composition.
- Stimulate microbial turnover.
- Change decomposition rates.
- Influence pathogen suppression and plant health.

The effect depends on prey quality, grazer density, soil moisture and pore connectivity. Soil pores create refuges and spatially limit encounters.

### 9.3 Earthworms and bioturbation

Earthworms can ingest litter and soil, mix organic and mineral material, create burrows, produce casts and alter infiltration/aeration. Effects vary by ecological group, soil type, climate and ecosystem history. Invasive earthworms can radically alter forest-floor structure in ecosystems where native earthworm communities are absent.

### 9.4 Termites and ants

Termites fragment plant material, construct galleries and mounds, redistribute nutrients and influence soil porosity and hydrology. Ants move seeds and organic matter, excavate soil and create nutrient hotspots. Their effects are spatially concentrated and should be represented as patch-forming processes rather than uniform regional modifiers.

### 9.5 Soil fauna as transport infrastructure

A 2026 review emphasizes that soil macrofauna act through bioturbation as well as trophic pathways: burrows, casts and mounds redistribute organic matter, microorganisms and water/air pathways between rhizosphere, detritusphere and bulk soil. [Springer, 2026](https://link.springer.com/article/10.1007/s44378-026-00323-9).

**Seedrift implication:** fauna should change soil structure and connectivity, not only consume detritus or appear as ambient decoration.

## 10. Soil disturbance, erosion and landscape redistribution

### 10.1 Erosion processes

Soil can be detached and transported by:
- Rain splash.
- Sheet and rill runoff.
- Gully erosion.
- Riverbank erosion.
- Wind.
- Mass movement and landslides.
- Glacial or periglacial processes where relevant.
- Animal trails and concentrated flow.

Erosion removes topsoil, organic matter, nutrients and seed banks. It can expose subsoil or bedrock and reduce infiltration. Deposition creates new substrates and nutrient-rich patches, especially on floodplains and footslopes.

### 10.2 Sediment and nutrient transport

Runoff transports dissolved and particulate nutrients. Phosphorus can be carried with eroded particles; nitrate and dissolved organic matter can move in water. Sediment deposition can bury vegetation and organic matter, alter channel geometry and create new soil horizons.

A landscape model should distinguish:
- Detachment.
- Transport capacity.
- Deposition.
- Dissolved solute export.
- Sediment-associated nutrient movement.

The same eroded soil parcel should not disappear: it should be deposited, stored in a channel/floodplain or exported beyond the modeled boundary with an explicit ledger.

### 10.3 Fire and soil change

Fire effects depend on intensity, duration, fuel, soil moisture, organic horizon thickness and vegetation. Fire can:
- Consume litter and surface organic matter.
- Create pyrogenic carbon/char.
- Alter soil water repellency.
- Change aggregate stability.
- Volatilize nitrogen and sulfur.
- Increase short-term mineral nutrient availability.
- Damage roots and soil organisms.
- Expose soil to erosion.
- Alter infiltration and runoff.

A post-fire nutrient pulse does not imply permanent fertility increase. Nutrients can be rapidly taken up, immobilized, volatilized or washed away.

### 10.4 Flooding and sediment renewal

Floods can deposit mineral sediment and organic matter, redistribute seeds and microbes, create anoxic soil layers and alter redox chemistry. Floodplain fertility can be maintained by recurring sediment inputs, but prolonged waterlogging may stress roots and cause nutrient losses.

## 11. Soil–plant–atmosphere feedbacks

### 11.1 Water and energy

Soil structure and organic matter influence infiltration, storage and evaporation. Roots alter aggregation and pore networks. Vegetation returns water vapor through transpiration. Soil and canopy moisture therefore form a coupled water system.

### 11.2 Carbon

Plant litter and root inputs feed microbial decomposition. Microbial respiration returns CO2 to the atmosphere. Some microbial residues become mineral-associated carbon. Erosion and deposition redistribute carbon between locations. Fire and anoxia can alter carbon flux pathways, including methane formation in strongly reducing environments.

### 11.3 Nutrient feedbacks

Nutrient availability controls plant growth and litter quality. Plant species alter exudates, root architecture and litter inputs. Microbes and fauna control nutrient release and immobilization. These feedbacks can change succession and biome persistence.

### 11.4 Soil memory and ecological resilience

Soils store legacies of former vegetation, climate, disturbance and landform. A vegetation shift can occur faster than soil properties adjust. Conversely, soil degradation can constrain plant recovery even after climate becomes favorable. Seedrift should preserve soil state through save/load and regional transitions.

## 12. Quantitative model families

### 12.1 Soil formation and weathering
- Soil chronosequence and state-factor models.
- Mineral weathering kinetics and reactive transport.
- Pedotransfer functions for hydraulic properties.
- Soil profile/horizon development models.
- Landscape soil redistribution and erosion models.

For game-scale regional simulation, use trait- and mineral-informed rate laws rather than atomistic mineral dissolution.

### 12.2 Soil water and physical structure
- Richards equation and simplified bucket/compartment models.
- Soil water-retention curves (van Genuchten-type).
- Hydraulic conductivity functions.
- Preferential flow and dual-permeability models.
- Aggregate stability and pore-network models.

Full Richards-equation simulation across the whole planet is unnecessary. Layered water stores with calibrated infiltration, drainage and availability functions may be sufficient.

### 12.3 Organic matter and decomposition
- First-order multi-pool decomposition models.
- Microbial explicit models such as MIMICS and MEND families.
- POM/MAOM partitioning frameworks.
- Microbial carbon-use efficiency and necromass models.
- Enzyme allocation and substrate accessibility models.
- Priming-effect models.

A two- or three-pool model can be the initial regional tier, with microbial biomass and mineral capacity added when needed.

### 12.4 Nutrient cycling
- Mineralization/immobilization models.
- Nitrification and denitrification process models.
- Biological nitrogen fixation models.
- Phosphorus sorption/desorption and weathering models.
- Nutrient stoichiometry and limitation models.
- Reactive transport models for dissolved nutrients.

### 12.5 Food webs and bioturbation
- Detrital food-web models.
- Soil microbial consumer-resource models.
- Functional-group and trophic network models.
- Earthworm/termite bioturbation and mound/burrow models.
- Spatial patch and metacommunity models.

Use functional groups and patch processes regionally; represent selected macrofauna explicitly near the player.

### 12.6 Calibration and observation

Useful evidence:
- Soil profile descriptions and horizon datasets.
- SoilGrids and national soil surveys.
- Mineralogical and geochemical analyses.
- Soil water retention and hydraulic conductivity datasets.
- Soil respiration and decomposition experiments.
- Litterbag and root turnover measurements.
- Stable isotope tracing of carbon and nitrogen.
- Phosphorus fractionation and sorption measurements.
- Microbial biomass, enzyme and necromass biomarkers.
- Earthworm/termite abundance and bioturbation studies.
- Sediment yield, erosion and deposition records.
- Eddy covariance and catchment nutrient export data.

No one dataset provides all variables. Soil mapping products are estimates with scale and uncertainty; field measurements and regional calibration remain important.

## 13. Proposed Seedrift soil architecture

This is a proposed design, not a description of implemented runtime code.

### 13.1 Soil profile state

Each region should have a small number of soil layers. Candidate state:
- Layer depth/thickness.
- Texture fractions and coarse fragment fraction.
- Bulk density and porosity.
- Aggregate stability.
- Soil water content, potential and conductivity.
- Temperature and oxygen/redox state.
- pH and salinity.
- Parent-material/mineral profile.
- Organic carbon pools.
- Nitrogen and phosphorus pools.
- Exchangeable base cations and selected micronutrients.
- Root density and bioturbation intensity.

### 13.2 Authoritative ownership

Avoid multiple systems independently mutating the same pool.

- **Hydrology owns water:** infiltration, drainage, soil-layer water, runoff and groundwater exchange.
- **Soil biogeochemistry owns nutrient/carbon pools:** mineralization, sorption, weathering, decomposition and gaseous fluxes.
- **Vegetation requests resources:** roots submit uptake demand by layer; soil/hydrology return actual uptake.
- **Microbes own functional process rates, not duplicate ledgers:** microbial processes request substrates and return transformed pools through the soil ledger.
- **Fauna modifies structure and transports material:** burrows/casts/mounds update pore/aggregate and redistribution state through bounded events.
- **Atmosphere receives fluxes:** CO2, CH4, N2O, NH3 and water vapor where modeled, with process-specific source attribution.
- **Geology supplies parent material:** weathering draws from mineral reservoirs and updates secondary mineral pools.

### 13.3 Pool ledger

Every process should declare:
- Source pool.
- Destination pool(s).
- Stoichiometric conversion.
- Rate limiter.
- Environmental dependencies.
- Conservation tolerance.
- Whether mass leaves the modeled boundary.

Example transformations:
- Litter C/N/P → microbial biomass + respiration + dissolved products.
- Microbial biomass → necromass + grazers + respiration.
- Necromass → MAOM/POM + mineralized nutrients.
- Mineral P → dissolved phosphate → plant/microbial uptake or sorption.
- Ammonium → nitrate → plant uptake, leaching or gaseous loss.
- Mineral weathering → dissolved ions + secondary minerals.
- Soil particles → sediment transport → deposition/export.

### 13.4 Rhizosphere interface

Plants export:
- Root biomass/turnover.
- Exudate carbon and compound class.
- Root surface/length density by layer.
- Mycorrhizal association type and carbon investment.

Soil returns:
- Actual nutrient uptake availability.
- Root-zone pH/chemical modifiers.
- Microbial competition and pathogen pressure.
- Water and nutrient stress indicators.
- Mycorrhizal nutrient transfer.

The interface should use aggregate compound classes rather than full metabolomics initially.

### 13.5 Microbial functional groups

A useful initial set:
- Labile-carbon decomposers.
- Cellulose/hemicellulose decomposers.
- Lignin/complex-polymer decomposers.
- N mineralizers and immobilizers.
- Nitrifiers.
- Denitrifiers.
- Nitrogen fixers.
- Phosphorus mobilizers.
- Mycorrhizal fungi.
- Methanogens and methanotrophs for appropriate redox habitats.
- Sulfur oxidizers/reducers where geochemistry supports them.

Do not instantiate every taxon. Functional groups should have trait distributions and environmental optima, not absolute biome locks.

### 13.6 Soil-fauna functional groups

Initial groups:
- Microbial grazers.
- Litter fragmenters.
- Burrowing detritivores.
- Soil engineers (earthworms/termites/ants).
- Root herbivores.
- Predatory soil fauna.

Fauna state can be represented by abundance/biomass cohorts and activity rates. Near-player individuals can be spawned from regional populations when their behavior matters.

## 14. Integration with existing Seedrift foundations

Known foundations from the current project context:
- RegionSimulation uses deterministic fixed-step regional simulation with bounded catch-up, region work and persistence.
- Regional ecology and hydrology state already exist, including fungal ecology and dormant fauna.
- AtmosphereController models regional gas layers, wind transport, simplified reactions, cloud/humidity and precipitation, and receives simplified biomass/fungal fluxes.
- Plant–herbivore, plant immunity, chemical ecology, pollination and mycorrhizal interactions have been researched, but research documentation does not establish runtime implementation.
- Plant hydraulics, detailed photosynthesis, forest demography and coupled vegetation feedbacks are also research proposals, not verified implemented systems.

Proposed integration:
- **Geology/terrain:** initialize parent material, mineralogy, slope, erosion potential and depositional context.
- **Hydrology:** connect infiltration, layered water, drainage, redox and solute transport.
- **Vegetation:** root uptake, litter, exudates, nutrient demand, carbon allocation and canopy fluxes.
- **Microbes/fungi:** decomposition, mineralization, immobilization, symbiosis, necromass and gas production.
- **Fauna:** detritivory, grazing, burrowing, casting, seed movement and soil mixing.
- **Atmosphere:** CO2, CH4, N2O and other fluxes with source accounting; gas transport remains atmospheric responsibility.
- **Fire:** litter/fuel consumption, char, nutrient volatilization, soil heating and erosion vulnerability.
- **Rendering:** soil color, exposed horizons, litter, crusts, burrows, fungal structures and moisture appearance derive from state but do not own it.

## 15. Deterministic bounded simulation schedule

Suggested update tiers:
- Seconds to minutes: infiltration events, local water movement, redox changes in active saturated patches.
- Minutes to hours: microbial activity response, nutrient uptake and gas production.
- Hours to days: decomposition, mineralization, root exudation and microbial turnover.
- Days to weeks: litter breakdown, root turnover, aggregation and fauna activity.
- Seasons to years: horizon organic matter change, nutrient depletion/replenishment, erosion/deposition and soil-profile evolution.
- Decades to centuries: mineral weathering, deep profile development and long-term carbon stabilization.

Use event-driven updates for rainfall, fire, flooding, landslides and mass mortality. Use fixed deterministic ordering for competing uptake requests and transformations. Distant regions should update aggregate pools, not every microbial cell.

## 16. Fidelity tiers

**Tier 0 — terrain material:** soil is visual/physical surface only.

**Tier 1 — layered soil resources:** soil layers, moisture, pH, texture, simple organic matter and nutrient pools.

**Tier 2 — coupled soil ecology:** litter decomposition, microbial biomass, mineralization/immobilization, plant uptake and carbon/nutrient ledgers.

**Tier 3 — rhizosphere and food web:** exudates, mycorrhiza, microbial functional groups, soil fauna, bioturbation and priming.

**Tier 4 — reactive mineral and redox processes:** weathering, phosphorus sorption, mineral-associated carbon, nitrification/denitrification, anoxia, methane and detailed erosion/deposition.

**Tier 5 — research-grade landscape biogeochemistry:** spatial reactive transport, calibrated soil profiles, stable isotope-informed pools, uncertainty propagation and long-term soil–vegetation–climate experiments.

A practical world simulation likely benefits most from Tier 1–3 regionally and selected Tier 4 patches in wetlands, volcanic soils, karst, fire-affected sites and other ecologically distinctive locations.

## 17. Conservation equations and process contracts

### 17.1 Carbon

\[
\Delta C_{soil}=C_{inputs}-C_{respiration}-C_{export}-C_{plant\ uptake}
\]

Track carbon across litter, POM, DOM, microbial biomass, necromass, MAOM and char. Carbon fixation is an external input from plants; decomposition redistributes carbon and releases gas; erosion and leaching move carbon spatially or out of the modeled boundary.

### 17.2 Nitrogen

\[
\Delta N_{soil}=N_{litter}+N_{fixation}+N_{deposition}-N_{uptake}-N_{leaching}-N_{gas}-N_{erosion}
\]

Internal mineralization, immobilization, nitrification and denitrification must transfer nitrogen between pools with explicit stoichiometry.

### 17.3 Phosphorus

\[
\Delta P_{soil}=P_{weathering}+P_{litter}+P_{deposition}-P_{uptake}-P_{erosion}-P_{export}
\]

Sorption/desorption and organic/inorganic transformations are internal transfers. Phosphorus must not be generated by a generic fertility recovery timer.

### 17.4 Water and solutes

Hydrology owns water movement. Solute flux should be linked to water flow, concentration, sorption and reaction. A nutrient cannot leach without a water transport pathway, and water cannot carry more dissolved material than solubility/availability permits.

### 17.5 Bioturbation

Fauna-mediated movement redistributes material among layers and patches. It is not a net source of carbon or nutrients unless the fauna imports material from outside the modeled soil volume.

## 18. Common modeling errors to avoid

- Treating soil as one fertility number or one moisture percentage.
- Assigning soil chemistry solely from biome names.
- Assuming all tropical soils are fertile.
- Treating parent material and mineralogy as irrelevant.
- Equating total phosphorus with plant-available phosphorus.
- Assuming mineral weathering instantly creates available nutrients.
- Treating all soil organic matter as equally decomposable.
- Combining POM and MAOM into one undifferentiated pool.
- Treating microbial necromass as permanently stable.
- Assuming high microbial carbon-use efficiency always creates persistent carbon.
- Ignoring mineral surface capacity and pH in carbon stabilization.
- Assuming root exudates always increase soil carbon or always accelerate decomposition.
- Ignoring rhizosphere priming and nutrient mining.
- Giving mycorrhizae unlimited nutrient transfer or universal plant-to-plant cooperation.
- Treating soil food webs as a simple linear chain.
- Ignoring microbial grazers and soil engineers.
- Treating earthworms/termites as uniform global soil improvers.
- Ignoring redox and oxygen limitation in wet soils.
- Applying denitrification or methane production without appropriate substrate and redox conditions.
- Allowing erosion to delete soil without transport/deposition accounting.
- Allowing nutrient uptake to occur without debiting soil pools.
- Duplicating water or carbon ownership across hydrology, vegetation and biogeochemistry.
- Simulating every microbe explicitly at regional scale.
- Treating soil recovery as immediate after fire, erosion or deforestation.
- Presenting proposed systems as implemented without repository evidence.

## 19. Calibration questions and high-value experiments

Before implementation, resolve:
1. What soil-layer representation and water ledger exist in current code?
2. What soil chemistry and nutrient pools are already represented, if any?
3. Which parent materials and soil profiles occur in the initial playable world?
4. How will geology initialize mineralogy, pH buffering and weathering capacity?
5. What soil survey or field data can calibrate tropical, volcanic, karst, alluvial and upland soils?
6. Which nutrient constraints materially affect plant growth and biome persistence?
7. What is the target granularity for microbial and fauna functional groups?
8. How will POM/MAOM capacity and turnover be bounded?
9. How will redox be coupled to water saturation and gas transport?
10. How will erosion, deposition and nutrient export be represented at region boundaries?
11. What are the deterministic ordering and fairness rules for competing plant uptake?
12. How will long-term soil memory persist through region unload/save/restore?
13. What visual and gameplay outcomes justify higher fidelity?
14. Which processes need uncertainty ranges rather than fixed values?

Useful experiments:
- Compare identical vegetation on basalt-derived, quartz-rich and highly weathered oxide-rich soils; track nutrient pools, plant growth and pH.
- Compare fresh root exudate inputs with no exudates; track microbial growth, mineralization, priming and net soil carbon.
- Compare high and low mineral surface capacity under the same litter input; track POM, necromass and MAOM.
- Compare oxic and waterlogged soil layers; track nitrogen transformations, methane production, phosphorus release and root stress.
- Compare intact versus disturbed aggregate structure; track decomposition, infiltration, runoff and erosion.
- Compare soil fauna absent/present; track mixing, pore structure, litter incorporation and nutrient hotspots.

## 20. Recommended engineering sequence if later approved

1. Inspect the current soil, hydrology, geology, regional ecology and save-state code paths.
2. Document existing pool ownership and units before adding new state.
3. Define authoritative layered water, carbon, nitrogen and phosphorus ledgers.
4. Add soil profile initialization from parent material and topographic context.
5. Add simple litter/POM/DOM and microbial biomass pools with conservative transformations.
6. Add nutrient mineralization/immobilization and plant uptake contracts.
7. Add rhizosphere exudates and root-zone effects.
8. Add mycorrhizal exchange and microbial functional groups.
9. Add soil fauna/bioturbation and patch structure.
10. Add mineral-associated carbon, phosphorus sorption, redox and advanced weathering.
11. Connect erosion/deposition and landscape nutrient transport.
12. Calibrate representative soil/biome scenarios before increasing spatial fidelity.

No new pool should be introduced until its ownership, units, transfer rules, persistence and diagnostics are defined. Avoid destructive changes to existing production or save data.

## 21. Selected scientific sources

1. **Arbuscular mycorrhizal fungi–linked microbial processes in soil nitrogen cycling.** FEMS Microbiology Ecology (2026). Hyphosphere microbial processes, N mineralization, nitrification, denitrification and fixation. https://academic.oup.com/femsec/article/102/6/fiag050/8676371
2. **Microbial phosphorus cycling in terrestrial ecosystems.** Nature Reviews Microbiology (2026). Microbial transformations in the terrestrial phosphorus cycle. https://www.nature.com/articles/s41579-026-01296-w
3. **Root exudates and microbial metabolites in plant–microbe interactions: Mechanisms and implications for rhizosphere ecology.** Environmental and Experimental Botany (2026). Exudate identity, microbial transformation and reciprocal feedback. https://www.sciencedirect.com/science/article/pii/S0098847226002078
4. **Priming Effects on Soil Organic Matter Mineralization by Carbon Substrates: A Global Meta-Analysis.** (2026). 8,015 observations from 283 articles; substrate-dependent priming. https://pmc.ncbi.nlm.nih.gov/articles/PMC13069200/
5. **Interaction of Soil pH and Mineralogy Controls Soil Organic Matter Persistence through Changes in the Composition and Amount of Microbial Necromass.** Environmental Science & Technology (2026). pH/mineral interactions and MAOM stability. https://doi.org/10.1021/acs.est.6c08883
6. **Carbonate rock weathering substantially promotes soil microbial-derived carbon accumulation.** National Science Review (2026). Parent material weathering and microbial-derived carbon. https://doi.org/10.1093/nsr/nwag627
7. **Fertilization and Aridity Legacies Determine Soil Microbial Necromass Persistence Across Climates.** Global Change Biology (2026). Long-term climate and mineral association legacies. https://onlinelibrary.wiley.com/doi/10.1111/gcb.70762
8. **Al-bearing minerals as the primary loci for the sequestration of microbial necromass carbon in soils.** Soil Biology & Biochemistry (2026). Mineral-specific necromass retention. https://www.sciencedirect.com/science/article/abs/pii/S0038071726001082
9. **Research progress on the mechanisms of mycorrhizal fungi regulating soil organic carbon dynamics.** Journal of Nanjing Forestry University (2026). Plant–fungal, enzyme and mineral-protection pathways. https://nldxb.njfu.edu.cn/EN/10.12302/j.issn.1000-2006.202512025
10. **Belowground microbial stewardship underpins sustainable agroecosystem management.** (2026). Soil food webs, rhizosphere, mycorrhiza and bioturbation. https://link.springer.com/article/10.1007/s44378-026-00323-9
11. **Global patterns and drivers of soil microbial nitrogen and phosphorus use efficiency.** Nature Communications (2026). Microbial nutrient-use efficiency and environmental controls. https://www.nature.com/articles/s41467-026-70602-0
12. **Stabilization mechanisms and contributions of mineral-associated microbial necromass to soil organic carbon in coastal wetlands.** CATENA (2026). Mineral-associated carbon in wetland soil profiles. https://www.sciencedirect.com/science/article/pii/S0341816226004571
13. **Organic amendment quality and quantity govern microbial necromass contributions to soil carbon sequestration: a meta-analysis.** Soil Biology & Biochemistry (2026). Organic input quality, quantity and necromass formation. https://www.sciencedirect.com/science/article/pii/S0038071726001781
14. **Rhizosphere priming of soil organic matter in response to multiple global change factors.** (2025/2026). Global-change controls on rhizosphere priming. https://pubmed.ncbi.nlm.nih.gov/41351187/

## 22. Scope and implementation status

This is a scientific research synthesis and proposed architecture. It does not establish that Seedrift currently implements layered soil horizons, mineral weathering, phosphorus sorption, nitrogen transformations, POM/MAOM pools, rhizosphere priming, mycorrhizal nutrient economics, soil food webs or bioturbation. Existing regional ecology, hydrology, atmosphere, fungal and fauna foundations are integration points, not proof of these specific mechanisms.

No runtime code was changed. No tests, parser checks, gameplay checks, audits or runtime validations were run. No pull request was created and no merge was performed.
