# Seedrift Ecological Memory, Environmental DNA and Biological Archives Research — 2026-12-02

**Scope:** Ecological legacies, seed and microbial banks, dormancy, environmental DNA (eDNA/sedaDNA), sedimentary archives, epigenetic memory, learned behavior, ecosystem hysteresis, and the physical limits of reconstructing past environments.

**Status:** Research and architecture guidance only. This document does not claim Seedrift currently implements persistent environmental DNA fields, sedimentary DNA reconstruction, heritable epigenetic memory, a generalized ecosystem-memory service, or a complete ecological legacy system.

## 1. Executive synthesis

Ecosystems preserve traces of past conditions through several distinct mechanisms. Some are living and potentially reactivated (seed banks, dormant microbes, resting stages, surviving organisms); some are physical residues (deadwood, charcoal, sediment layers, mineral-bound DNA, altered soil structure, nutrient pools); some are physiological or behavioral (within-life priming, learned avoidance, persistent gene-regulatory states); and some are inherited (genetic change and, in specific cases, epigenetic marks or parental effects).

These should not be represented as one generic “memory” variable. Their carriers, lifetimes, accessibility, spatial mobility, and causal effects differ. A seed bank can regenerate a population; dormant microbes can reactivate and alter biogeochemical fluxes; extracellular DNA can preserve evidence of past organisms but may move between layers; soil chemistry can retain a disturbance legacy without storing a readable biological record; and inherited epigenetic states may persist in some systems but can be reset or confounded by parental provisioning.

The strongest Seedrift design insight is to distinguish:
1. **Material legacy:** persistent matter from the past (organic matter, nutrients, toxins, charcoal, deadwood, mineral-bound DNA).
2. **Viable biological legacy:** living propagules or dormant organisms capable of reactivation.
3. **Information legacy:** persistent biological state that changes future responses (community composition, epigenetic state, learned behavior, developmental priming).
4. **Archive/proxy:** a record from which past conditions may be inferred, without necessarily affecting present ecosystem function.

A trace is not automatically a memory, and a memory is not automatically an accurate historical record.

## 2. A taxonomy of ecological memory

### 2.1 Living propagule memory

Seeds, spores, cysts, resting eggs, dormant stages, and microbial propagules can persist through unfavorable conditions. Their reactivation depends on species-specific dormancy controls and environmental cues such as moisture, temperature, light, oxygen, fire-associated compounds, nutrient availability, and seasonal timing.

A seed bank is not simply a stored population waiting to emerge. It is a biased sample of past reproduction and dispersal, filtered by dormancy, mortality, predation, pathogens, burial, and germination cues. The viable composition may differ substantially from the standing vegetation.

Seed-bank traits create temporal bet-hedging: not every propagule germinates during the first favorable interval. Delayed emergence can reduce exposure to catastrophic timing, but dormancy has costs: reserves are finite, viability declines, and environmental cues can become unreliable under climate change.

### 2.2 Microbial dormancy and the microbial seed bank

Dormancy is a reversible reduction in metabolic activity, but mechanisms vary among taxa. It can include endospores, cysts, persister states, starvation-induced quiescence, and other low-activity strategies. The 2025 Nature Communications perspective argues that microbial dormancy can shape ecological and biogeochemical processes across timescales from hours to millennia.

Dormant organisms can preserve metabolic potential without maintaining current ecosystem flux. Upon reactivation, they may rapidly alter decomposition, nutrient cycling, redox chemistry, or community composition. Dormant pools can maintain rare taxa and buffer communities against disturbance, but reactivation is not guaranteed: dormant cells may be damaged, lack the required cue, or be outcompeted.

Do not equate a dormant cell count with future active biomass. Include viability, resuscitation probability, lag time, resource availability, and environmental compatibility.

### 2.3 Material and structural legacies

Disturbances leave physical structures and materials: deadwood, snags, surviving trees, root systems, seed-bearing canopies, charcoal, ash, altered soil horizons, nutrient pools, contaminants, and modified hydrology. These can influence recovery long after the initiating event ends.

A 2026 meta-analysis of forest biolegacies found positive overall effects on recovery across 74 quantitative studies, with high heterogeneity and legacy type as an important moderator; seed banks had large but variable estimated effects. This supports retaining legacy categories separately rather than applying a universal resilience bonus.

Soil functional legacies can persist after land-use change and affect carbon and nitrogen cycling. A 2025 review distinguishes material legacies (persistent resources) from information legacies (changes in microbial populations or functional potential). These interact and can sustain an altered ecosystem state after the original pressure has ceased.

### 2.4 Physiological and within-lifetime memory

Organisms can change future responses based on prior exposure. Examples include stress priming, acclimation, immune memory-like processes in plants and invertebrates, sensitization, habituation, and learned behavior. Such states may last minutes, seasons, or the organism's lifetime depending on mechanism.

A physiological memory should have:
- a trigger and formation pathway;
- a stored state variable or structural change;
- a decay or reset mechanism;
- a response function when the cue recurs;
- a maintenance cost or trade-off where biologically relevant.

Avoid a generic permanent “experienced” flag. Prior exposure can improve future response in one context and impair it in another.

### 2.5 Epigenetic and transgenerational memory

DNA methylation, histone modifications, chromatin state, and small-RNA pathways can alter gene expression without changing DNA sequence. In plants, some environmentally induced epigenetic states persist into offspring, but persistence is genotype- and locus-dependent and can be reversible.

A 2024 Trends in Plant Science review describes DNA methylation, chromatin modification, and RNA-mediated mechanisms in plant epigenetic inheritance. A 2025 review summarizes examples and emphasizes variable persistence and reversibility. A 2026 review explicitly highlights the need to distinguish genuine inheritance from parental provisioning, microbiome transfer, genetic variation, and incomplete resetting.

For simulation, separate:
- inherited DNA sequence variation;
- epigenetic state transmitted through cell division;
- candidate transgenerational epigenetic marks;
- parental provisioning and microbiome transfer;
- developmental plasticity induced anew by the offspring's own environment.

Do not make every stress experience heritable. Require a specific mechanism, persistence probability, resetting process, and fitness trade-off. Inheritance should be probabilistic and species-specific, not a universal experience-sharing mechanic.

## 3. Environmental DNA and sedimentary archives

### 3.1 What eDNA records

Environmental DNA is genetic material recovered from environmental samples rather than directly from an organism. Sources include cells, tissues, mucus, feces, gametes, root exudates, dead organisms, and extracellular fragments. eDNA can support species detection and community monitoring, but detection does not necessarily prove a living organism currently occupies the exact sampling location.

DNA abundance is affected by shedding, biomass, life stage, behavior, transport, dilution, adsorption, degradation, sampling, extraction, and assay sensitivity. A positive detection is evidence that DNA was present in the sampled material; it is not a direct census of current population size.

### 3.2 Sedimentary ancient DNA (sedaDNA)

Sediments can preserve DNA over long periods, allowing reconstruction of past organisms and ecological change. Preservation depends on burial rate, temperature, water activity, pH, oxygen/redox conditions, microbial activity, radiation, sediment disturbance, and mineral/organic binding.

DNA can adsorb to minerals such as clays, calcite, and iron oxides. Adsorption may protect molecules from enzymatic degradation but can also make extraction difficult. Humic substances and metal ions can inhibit laboratory amplification, illustrating that preservation and recoverability are not the same.

Cave sediments can be favorable archives because stable, cool microclimates reduce some degradation processes. A 2025 review recommends combining DNA with sedimentology, mineralogy, geochemistry, cave climate, microstratigraphy, and independent proxies rather than interpreting DNA in isolation.

### 3.3 Transport and reworking: the archive can lie about location and age

DNA is not necessarily fixed where it was deposited. Water movement, erosion, bioturbation, sediment mixing, root growth, animal burrowing, and redeposition can move fragments between layers. A 2025 review of archaeological deposits examines sedaDNA translocation as a threat to stratigraphic inference. A 2026 wet-temperate soil field study directly investigates DNA movement and longevity in soil, addressing a key uncertainty for warmer, wetter environments.

Therefore:
- DNA in a layer may not originate from organisms living exactly at that location or time.
- Vertical movement can smear temporal boundaries.
- Reworked sediment can contain older DNA in younger layers.
- A preserved sequence can be authentic but contextually displaced.
- Age estimates require independent dating and stratigraphic controls.

### 3.4 Detection bias and false absence

Failure to detect DNA does not prove a species was absent. DNA may have degraded, moved, been diluted, become inaccessible through adsorption, or fallen below sampling/assay sensitivity. Conversely, contamination can create false positives.

A reconstruction should retain detection confidence, sample context, preservation conditions, contamination risk, and taxonomic resolution. Do not convert an environmental DNA sample directly into a perfect historical map.

## 4. Ecosystem memory, hysteresis, and path dependence

An ecosystem's present state can depend on its history even when current external conditions are identical. This is path dependence. Hysteresis occurs when returning the external driver to its earlier value does not immediately restore the original ecosystem state.

Examples include:
- altered soil microbial communities maintaining different nutrient fluxes;
- vegetation loss changing shade, moisture, erosion, and recruitment;
- nutrient enrichment sustaining a different aquatic regime;
- seed-bank depletion reducing recovery potential;
- persistent contaminants or salinity changing which organisms can recolonize;
- surviving structural legacies changing microclimate and dispersal.

A useful conceptual state model is:

\[
\frac{d\mathbf{x}}{dt}=F(\mathbf{x},\mathbf{u},\mathbf{L})
\]

where x is current ecosystem state, u is current external forcing, and L is a vector of persistent legacies. The same current forcing u can produce different trajectories because L differs. This is a conceptual model, not a calibrated universal ecosystem equation.

A recovery metric should distinguish:
- return of visible structure;
- return of species composition;
- return of ecosystem function;
- recovery of resilience to another disturbance;
- recovery of historical state (which may be impossible or undesirable).

The 2026 soil microbiome restoration review warns that contaminant removal or chemical improvement alone does not establish ecological recovery. Community composition and functions may recover along different trajectories; some functions can return through replacement communities while the original taxa remain absent.

## 5. Information theory and archive reliability

A biological archive is a noisy channel from past state X to present observation Y. The observation is filtered by deposition, persistence, transport, sampling, and interpretation.

\[
P(Y\mid X)=P(Y\mid X,\,D,\,P,\,T,\,S)
\]

where D represents degradation, P preservation conditions, T transport/reworking, and S sampling/detection. This notation emphasizes that the observation process matters as much as the original ecological state.

For a probabilistic reconstruction:

\[
P(X\mid Y)\propto P(Y\mid X)P(X)
\]

Use prior ecological plausibility but do not let the prior overwrite the evidence. A practical system may store discrete confidence categories:
- confirmed presence in sample;
- probable presence;
- possible trace;
- ambiguous or displaced trace;
- not detected (not equivalent to absent).

Multiple independent proxies improve inference: DNA, pollen, charcoal, macrofossils, isotopes, sediment grain size, biomarkers, and geochemistry can constrain different aspects of the past. Proxy agreement is powerful; proxy disagreement can reveal transport, preservation, or ecological complexity.

## 6. Proposed Seedrift architecture

This section is a proposal, not an assertion that these systems currently exist.

### 6.1 Legacy record

Represent each persistent legacy as a typed record:
- stable ID and origin event;
- legacy class: viable propagule, dormant organism, material pool, structural feature, physiological state, epigenetic state, learned memory, environmental archive;
- spatial footprint and depth/stratum where relevant;
- formation time and estimated age;
- quantity, viability, integrity, and uncertainty;
- persistence/decay or survival model;
- activation/retrieval conditions;
- ecological effects and affected processes;
- provenance/evidence class;
- persistence budget and storage tier.

Do not merge all legacy categories into one scalar “ecosystem memory.”

### 6.2 Distinct storage and update systems

- **PropaguleBank:** seeds, spores, resting stages; viability loss, dormancy release, germination cues.
- **DormantMicrobialReservoir:** viable dormant pools, resuscitation, lag time, metabolic activation.
- **MaterialLegacyStore:** nutrients, organic matter, charcoal, toxins, deadwood, altered substrate properties.
- **BiologicalStateMemory:** acclimation, priming, learned behavior, and bounded receiver memory.
- **EpigeneticState:** species/locus-specific inherited or mitotic regulatory states with explicit reset rules.
- **EnvironmentalArchive:** eDNA fragments and sediment proxies with depth, age uncertainty, transport, preservation, and detection bias.
- **EcosystemTrajectoryState:** persistent community/soil/hydrology state responsible for path dependence and hysteresis.

These systems can interact but should not share an untyped memory blob.

### 6.3 Archive formation and preservation

An eDNA fragment or proxy record should be created only by a source process: shedding, mortality, excretion, root turnover, or disturbance. Its state changes through:
- fragmentation/degradation;
- adsorption/desorption;
- burial and exposure;
- water transport and erosion;
- sediment mixing/bioturbation;
- sampling/extraction detection probability.

The archive should not provide perfect source identity or exact timestamps. Store taxonomic resolution and uncertainty, not omniscient labels.

### 6.4 Retrieval and ecological use

Most organisms should not directly query environmental DNA. eDNA is primarily a player/scientist sampling and reconstruction mechanic. Organisms may instead respond to living propagules, nutrient legacies, dormant competitors, altered soil chemistry, or persistent structural features.

A research station or sampling tool could infer past species presence, disturbance, or environmental conditions from multiple imperfect proxies. The result should be a confidence-weighted reconstruction, not a perfect replay.

### 6.5 Integration with existing Seedrift systems

Potential integration points:
- RegionSimulation: bounded regional legacy state and dormant pools.
- fungal/microbial ecology: dormant guilds, viability, resuscitation, and functional legacies.
- hydrology: DNA and dissolved material transport, erosion, deposition, and burial.
- PlanetSampler: long-lived biome/substrate conditions and regional initial states.
- atmosphere: deposition of airborne biological material where modeled.
- Ecosystem: seed banks, species recruitment, and structural legacies.
- SaveManager: stable IDs, compact snapshots, deterministic restoration.
- player/science tools: sample collection, analysis, confidence, and provenance.
- EventBus: disturbance and archive-formation events, not continuous per-fragment broadcasts.

Use regional aggregates for far-field archive mass and taxonomic signal. Reserve individual fragment/propagule entities for near-player or mission-critical samples.

## 7. Fidelity tiers and performance

**Near:** explicit seed clusters, dormant organisms, sample sites, sediment strata, and local transport/deposition where gameplay requires it.

**Mid:** regional propagule viability distributions, dormant microbial pools, legacy material reservoirs, and probabilistic recruitment.

**Far:** aggregate viable fractions, regional archive summaries, and functional legacy coefficients.

**Dormant:** long-term survival/decay and event-triggered reactivation; no per-frame update for every dormant cell or DNA fragment.

Use process-specific clocks:
- DNA and chemical degradation: accumulated environmental exposure/time;
- seed viability: seasonal or annual;
- microbial dormancy: hours to years, species-dependent;
- epigenetic state: cell division/generation and stress-specific reset;
- structural legacies: years to centuries;
- sediment archive: burial, erosion, and stratigraphic event steps.

## 8. Conservation, causality, and deterministic simulation

- DNA fragments are material: source shedding, degradation, transport, burial, and sampling must balance mass/count proxies.
- Viable propagules cannot appear from an archive without a source, reproduction, or dispersal event.
- Dormant-to-active transition transfers individuals between pools; it does not create population mass.
- Resuscitation consumes time and may require energy/resources.
- Material legacies must debit/credit the appropriate carbon, nutrient, water, or contaminant ledger.
- Archive age and location must be distinct from sample collection time and location.
- Reworking and contamination must be explicit, not hidden corrections.
- Use stable IDs, deterministic event ordering, bounded record counts, and snapshot-safe state.
- Avoid all-to-all historical queries. Query local strata/regions through spatial and temporal indexes.

## 9. Validation scenarios (proposed, not executed)

1. **Seed-bank persistence:** repeated unfavorable seasons reduce viability; suitable cues release only a fraction of viable seeds.
2. **Dormant microbial activation:** dormant biomass reactivates only with compatible temperature, water, electron donors/acceptors, and resources.
3. **Dormant pool accounting:** transition to active state conserves organism counts and identity.
4. **Disturbance legacy:** removing the original disturbance does not instantly erase altered soil function or community composition.
5. **Structural biolegacy:** retaining deadwood/remnant vegetation changes recovery trajectories through measurable mechanisms, not a generic bonus.
6. **DNA decay contrast:** temperature, moisture, pH, oxygen, and mineral binding change persistence according to configured model.
7. **Adsorption trade-off:** mineral binding can increase persistence while reducing extraction/detection efficiency.
8. **Vertical translocation:** water flow or bioturbation moves DNA across strata and weakens temporal precision.
9. **False absence:** a species can be present but undetected because of degradation or sampling limitations.
10. **Contamination:** introduced DNA produces an ambiguous/false-positive signal with provenance warning.
11. **Multi-proxy reconstruction:** independent DNA, pollen/charcoal, and geochemical evidence narrows uncertainty.
12. **Epigenetic reset:** a species/locus-specific mark persists or resets according to explicit inheritance rules; no universal inheritance.
13. **Parental provisioning confound:** offspring phenotype can be influenced by maternal resources/microbiome without a heritable epigenetic state.
14. **Hysteresis:** same external forcing produces different trajectories under distinct legacy states.
15. **Save/restore:** no duplicate propagules, age reset, or replayed archive formation after loading.

## 10. Implementation sequence if later approved

1. Define typed legacy classes and distinguish material, viable, information, and archive state.
2. Extend regional simulation with one bounded seed-bank or dormant microbial reservoir.
3. Add viability, decay, cue-based activation, and mass/count accounting.
4. Add material/structural legacies to disturbance and recovery pathways.
5. Add within-life priming or learned memory only for a species with a defined mechanism.
6. Add environmental DNA as a sampling/reconstruction mechanic, initially with one source class and a simple decay/transport model.
7. Add sediment depth, burial, reworking, and multi-proxy confidence only when the sampling loop needs it.
8. Add epigenetic inheritance only as species/locus-specific state with reset and confound controls.
9. Compare near and far tiers for outcome equivalence and bounded resource use.

The most practical first slice is not a planetary DNA archive. It is a regional viable-propagule/dormant-microbe legacy with explicit decay, activation cues, and measurable effects on post-disturbance recovery.

## 11. Evidence boundaries and unresolved questions

**Well established:** seeds and microbial propagules can remain dormant; microbial dormancy influences ecosystem processes; soil and structural legacies can persist after disturbance; environmental DNA can be recovered from water, soil, and sediment; mineral adsorption and depositional conditions affect DNA preservation; some plant epigenetic states persist across generations.

**Active research:** exact longevity and mobility of eDNA in warm/wet soils; quantitative contribution of dormant pools to ecosystem flux across taxa; how long different soil functional legacies persist; generality and adaptive value of stress-induced transgenerational epigenetic inheritance.

**Game-design extrapolation:** a unified ecosystem-memory score; procedural ecological archive reconstruction; species-specific historical awareness; long-term regional memory graphs; direct ecological inference from DNA fragments by non-research organisms.

Do not equate DNA detection with living presence, seed-bank composition with current vegetation, dormancy with guaranteed survival, epigenetic persistence with adaptation, or chemical recovery with ecosystem recovery.

## 12. Selected research sources

1. Bradley, J. A. (2025). “Microbial dormancy as an ecological and biogeochemical regulator on Earth.” *Nature Communications* 16, 3909. https://doi.org/10.1038/s41467-025-59167-6
2. Cao, S. & Chen, Z. J. (2024). “Transgenerational epigenetic inheritance during plant evolution and breeding.” *Trends in Plant Science* 29(11), 1203–1223. https://doi.org/10.1016/j.tplants.2024.04.007
3. Auler, P. A. & do Amaral, M. N. (2025). “Marks that persist: DNA methylation in plant transgenerational memory and inheritance.” *Plant Physiology and Biochemistry* 229, 110680. https://doi.org/10.1016/j.plaphy.2025.110680
4. Karalija, E. et al. (2025). “Transgenerational Memory of Phenotypic Traits in Plants: Epigenetic Regulation of Growth, Hormonal Balance, and Stress Adaptation.” *Current Issues in Molecular Biology* 47(6), 404. https://doi.org/10.3390/cimb47060404
5. Singh, G. (2026). “Methylated memories: mechanism, evidence, and skepticism in plant transgenerational epigenetic inheritance.” *Protoplasma*. https://doi.org/10.1007/s00709-026-02272-0
6. Nieland, M. A. & Keiser, A. D. (2025). “Using ecological restoration to disentangle the mechanisms and longevity of soil functional legacies.” *Functional Ecology*. https://doi.org/10.1111/1365-2435.70123
7. “The impacts of biolegacy management on forest restoration and recovery: A meta-analysis.” (2026). *Trees, Forests and People* 26, 101414. https://doi.org/10.1016/j.tfp.2026.101414
8. “Sedimentary ancient DNA from caves: Challenges and opportunities.” (2025). *Journal of Quaternary Science* 40(4), 565–578. https://doi.org/10.1002/jqs.3712
9. Han, X. et al. (2025). “Translocation of sedimentary ancient DNA in archaeological cultural deposits: Mechanism and prospects.” *Journal of Archaeological Science*. https://doi.org/10.1016/j.jas.2025.106424
10. “Can DNA from wet, temperate soils be used for palaeoecological reconstruction?” (2026). *Journal of Quaternary Science* 41(7), 1114–1124. https://doi.org/10.1002/jqs.70100
11. “When remediation is not recovery: a critical review of soil microbiome reassembly, functional resilience, and ecological recovery in post-remediation soils.” (2026). *Applied Soil Ecology*. https://doi.org/10.1016/j.apsoil.2026.107254
12. “Why, when, and how microbes can benefit ecological restorations: current approaches and future directions.” (2026). *New Phytologist*. https://doi.org/10.1111/nph.70995

## 13. Final design conclusions

Seedrift should represent ecological memory as a family of typed, physical and biological legacies rather than a universal memory variable. Living propagules, dormant microbes, material residues, structural legacies, within-life physiological state, inherited regulatory marks, and environmental archives all preserve different aspects of history.

The strongest first implementation candidate is a bounded regional seed-bank or dormant-microbial legacy that changes recovery after disturbance. Environmental DNA should be a separate sampling and inference system with decay, preservation, transport, stratigraphic uncertainty, and false absence. Epigenetic inheritance should remain species-specific and evidence-bounded.

All proposed runtime architecture remains unimplemented until separately approved and integrated.
