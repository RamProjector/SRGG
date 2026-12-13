# Seedrift Research: Prebiotic Geochemical Reactors, Mineral Interfaces, Chemical Continuity and the Transition to Evolution

**Research date:** 2026-12-13  
**Status:** Scientific synthesis and simulation-design research; no runtime abiogenesis implementation  
**Scope:** Prebiotic chemistry across planetary environments, mineral–fluid interfaces, organic synthesis and degradation, polymerization, compartments, molecular heredity, and the emergence of Darwinian evolution  
**Repository target:** Existing draft PR #97, branch `feature/biome-ground-cover-instancing`

## 1. Executive conclusion

The origin of life remains unresolved. No experimentally verified, continuous pathway currently reconstructs a plausible early planetary environment through all necessary transitions to an autonomous, self-maintaining population capable of open-ended Darwinian evolution.

The strongest architectural conclusion from this research is that prebiotic chemistry should be modeled as a **spatially connected, chemically open, non-equilibrium reactor network**. A planet can contain many distinct chemical environments—submarine hydrothermal systems, shallow vent fields, volcanic terrains, surface waters, mineral pores, ice–water interfaces, impact-generated hydrothermal systems and atmospheric reaction zones. Each environment has different sources, sinks, gradients, catalytic surfaces, concentration mechanisms, degradation pathways and transport connections.

A favorable reaction in one environment does not establish a complete origin pathway. The product must be made at a sufficient rate, survive competing reactions, avoid irreversible sequestration or dilution, move to a compatible environment if necessary, and participate in subsequent chemistry. The continuity of this sequence is a central constraint.

Newer work strengthens several component-level possibilities:
- Laboratory chemical-garden analogues of hydrothermal structures produced glycine under selected experimental conditions. This supports a possible organic-synthesis route, not the claim that natural vents produced life.
- Recent hydrothermal-fluid research reports systematic molecular functionalization from simple reduced hydrocarbons toward more complex aromatic and heteroatom-bearing compounds. This is evidence about molecular alteration in sampled hydrothermal systems, not a demonstrated prebiotic route to biopolymers.
- Mineral-interface reviews emphasize adsorption, concentration, catalysis, intermediate stabilization and protection as possible functions of mineral surfaces. These effects are mineral-, molecule- and condition-specific; surfaces can also bind compounds too strongly, catalyze degradation, or become passivated.
- A 2024 review of condensation polymers makes the water paradox explicit: water is indispensable to known life, but hydrolysis competes with the formation of peptide and nucleic-acid polymers.
- Protocell and molecular-evolution studies demonstrate important sub-processes, but none establishes the complete historical origin pathway.

**Seedrift decision:** Do not select a single origin-of-life environment or sequence as established fact. Represent alternative pathways, environmental heterogeneity, reaction uncertainty and failures explicitly. Abiogenesis must remain possible but not guaranteed.

## 2. The continuity problem: a chain of individually plausible reactions is not enough

A pathway must satisfy more than thermodynamic possibility. Every transition needs a source of reactants, an adequate reaction rate, product stability, concentration or retention, a route to the next environment, and a mechanism that couples the intermediate into a larger network.

For each proposed transition, record:

1. **Feedstock provenance:** where the atoms and molecules came from.
2. **Reaction conditions:** temperature, pressure, pH or solvent-specific acid/base state, salinity, redox state, radiation, water activity and mineralogy.
3. **Thermodynamic driving force:** chemical potentials and reaction Gibbs energy.
4. **Kinetics:** rate law, activation barriers, catalytic effects and competing pathways.
5. **Yield and selectivity:** product distribution, not only detection of a desired product.
6. **Degradation:** hydrolysis, oxidation, photolysis, thermal decomposition and side reactions.
7. **Concentration and retention:** adsorption, precipitation, pores, phase separation, evaporation, freezing or compartmentalization.
8. **Transport:** diffusion, advection, fluid circulation, aerosol transport, sediment movement or impact ejecta.
9. **Next-step compatibility:** whether the product can enter the following reaction under realistic conditions.
10. **Uncertainty and falsifiability:** which observations or experiments could reject the proposed pathway.

A reaction network that produces a useful molecule but destroys it faster than it accumulates is not a viable source. Likewise, an environment that produces building blocks but cannot concentrate or retain them may not support the later steps.

## 3. Mineral–fluid interfaces are active chemical environments

Mineral surfaces are not inert scenery. Depending on mineral structure, exposed crystal faces, defects, charge, oxidation state, surface area, fluid chemistry and temperature, they can:

- Adsorb and concentrate selected molecules.
- Selectively retain or exclude species.
- Catalyze reactions or alter activation barriers.
- Stabilize some intermediates.
- Provide micropores and spatially structured microenvironments.
- Couple dissolution and precipitation to fluid chemistry.
- Change local pH, redox conditions and ion activities.
- Protect compounds from some forms of radiation or bulk-fluid degradation.

The 2026 review “The role of minerals in prebiotic evolution” synthesizes proposed mineral functions across precursor synthesis, monomer formation, polymerization, compartmentalization and protocell assembly. A 2026 study of surface-driven protocell formation similarly emphasizes solid–liquid interfaces in geologically relevant settings.

These are active research areas, not a universal mineral-catalysis law. A mineral may concentrate one species while excluding another; strongly adsorbed products may become unavailable; catalytic surfaces can be poisoned or passivated; precipitation can seal pores; and the same surface can accelerate both synthesis and degradation.

### Seedrift representation

A mineral interface should carry:
- Mineral phase and composition.
- Exposed surface area and reactive-site density.
- Surface charge or a model-specific surface-complexation state.
- Adsorption and desorption parameters by species.
- Catalytic pathway identifiers and calibrated rate modifiers.
- Surface alteration, passivation and regeneration state.
- Temperature, pressure, fluid composition and ionic-strength validity ranges.
- Uncertainty and provenance for every parameter set.

Do not give a mineral a generic “prebiotic catalyst” flag. Its behavior must be species- and condition-dependent.

## 4. Hydrothermal systems: gradients, pores and chemical gardens

Hydrothermal systems couple heat flow, fluid circulation, rock alteration, mineral precipitation, gas exchange and chemical transport. Their most consequential chemistry often occurs at interfaces where fluids with different temperatures, pH, redox states and compositions mix.

Serpentinization is one possible source of hydrogen and chemical disequilibrium. Water reacts with suitable ultramafic rocks; oxidation of ferrous iron can accompany hydrogen production. Hydrogen may participate in CO2 reduction where appropriate catalysts and conditions exist. The resulting products depend on mineral assemblage, fluid composition, temperature, pressure, reaction progress and transport.

Chemical-garden experiments provide a useful physical-chemistry analogue. The 2025 study by Marlin and colleagues reacted hydrothermal-vent analogues with simple molecules under selected ocean-like conditions and observed products including glycine in some cases. This demonstrates that a particular experimental interface can support a particular synthesis. It does not show that glycine production proceeds to nucleotides, peptides, replication or life.

The 2026 Nature Communications study “Abyssal hydrothermal alteration drives the evolution from simple alkanes to prebiotic molecular complexity” reports molecular patterns across vent fields and activity states, with increasing functionalization from simple alkanes through aromatic compounds to more complex heteroatom-bearing molecules. This supports hydrothermal alteration as a possible contributor to organic molecular diversity. It does not, by itself, identify the origin of life or establish the full mechanism connecting those products to biological monomers.

### Limitations and counter-processes

Hydrothermal environments are not uniformly favorable:
- High temperatures can accelerate synthesis and destruction.
- Dilution can prevent accumulation.
- Mineral precipitation can create compartments but also clog them.
- High pH and divalent cations can affect phosphate availability and RNA stability.
- Salinity and ionic strength can destabilize some membrane systems.
- Deep-sea settings do not naturally provide ordinary surface wet–dry cycling.
- Some products may be transported away from the gradients that produced them.

The Seedrift model must compute both productive and destructive processes.

## 5. Shallow hydrothermal fields and environmental cycling

Shallow alkaline vent fields can differ from deep submarine vents. Research on the Strytan field in Iceland and the Prony field in New Caledonia highlights combinations of wet–dry cycling, temperature variation, and freshwater–seawater mixing. Such variability may create multiple adjacent reaction regimes rather than one chemically uniform vent.

This matters because different reactions can require incompatible conditions. A molecule might form in a hot or strongly alkaline zone but survive, concentrate or polymerize only after transport into a cooler, less saline or periodically drying zone.

Seedrift should therefore support **connected reaction landscapes**:
- Hot source regions can produce reduced gases and dissolved species.
- Mixing interfaces can create redox and pH gradients.
- Porous mineral structures can retain or concentrate selected products.
- Shallow pools or shorelines can undergo wet–dry and temperature cycles.
- Sediments and ice-associated interfaces can preserve or concentrate compounds.
- Transport between regions can either enable a pathway or destroy it through dilution and degradation.

This is a hypothesis architecture, not a claim that a specific connected landscape was the historical birthplace of life.

## 6. The water–condensation problem

Proteins and nucleic acids are condensation polymers. Their formation requires chemical coupling that competes with hydrolysis in aqueous environments. Water is essential to known life, but bulk water can make spontaneous polymer formation thermodynamically and kinetically difficult.

Whitaker and Powner’s 2024 review, “On the aqueous origins of the condensation polymers of life,” frames the challenge in terms of balancing thermodynamic activation and kinetic stability. The important point is not simply “remove all water.” Biological chemistry needs water, while polymer formation requires pathways that can overcome hydrolysis.

Potentially relevant mechanisms include:
- Wet–dry cycling and concentration during evaporation.
- Activated monomers or chemically activated intermediates.
- Mineral-surface assistance.
- Phase boundaries and restricted microenvironments.
- Temperature cycles and non-equilibrium energy coupling.
- Repeated environmental processing that selects for products with greater persistence.

These mechanisms are not interchangeable and have different experimental support. Seedrift must distinguish polymer formation from template-directed copying, faithful heredity and evolution.

## 7. Atmospheric and surface photochemistry

Atmospheres and exposed surface waters can supply or transform prebiotic feedstocks through ultraviolet photochemistry, electrical discharges, volcanic gases, impacts and mineral aerosols. Photochemistry is selective: wavelength-dependent absorption, quantum yields, shielding, atmospheric composition and competing reactions determine which products form and how long they survive.

A physically meaningful model needs:
- A stellar spectral irradiance at the planet.
- Atmospheric absorption and scattering by gases and aerosols.
- Wavelength-dependent reaction cross-sections or parameterized photolysis rates.
- Shielding by water, ice, minerals, aerosols or organic films.
- Production and destruction rates for each modeled species.
- Coupled atmospheric transport and deposition into surface reservoirs.

Lightning and electrical discharges should be treated as localized energy-deposition events with chemistry conditioned on gas composition, pressure, temperature and discharge properties. Do not assign a fixed organic yield to every lightning event.

Impact events can generate shock chemistry, melt, vapor, ejecta and hydrothermal systems. They can create new chemical environments but can also destroy existing molecules and sterilize local regions. The 2026 Chicxulub study estimates that this particular impact-generated hydrothermal system persisted for at least eight million years. Chicxulub is a 66-million-year-old impact structure, not evidence that the earliest life originated there; its value here is demonstrating that impact-generated hydrothermal systems can persist much longer than a short-lived hot crater.

## 8. Compartments and protocells: concentration is not yet life

Compartments can retain molecules, create local concentrations, reduce diffusion losses and couple reactions that would otherwise remain separate. Candidate structures include mineral pores, precipitated inorganic membranes, lipid vesicles and other phase-separated assemblies.

Deamer’s 2024 review describes staged experimental work involving organic compounds, self-assembling membranous compartments, non-enzymatic polymerization of amino acids and nucleotides, and encapsulation of polymers. The review discusses laboratory simulations related to cyclic hydrothermal conditions.

However:
- A vesicle is not automatically alive.
- Encapsulation does not guarantee that the contents replicate.
- Growth and division do not guarantee inheritance.
- A compartment can be chemically active but not self-maintaining.
- Compartments may compete, leak, fuse, rupture or fail to reproduce reliably.

A protocell model should therefore separate membrane formation, permeability, growth, division, encapsulation, internal reaction chemistry, energy coupling and inheritance. Do not collapse these into a single “protocell formed” event.

## 9. From autocatalysis to molecular heredity and evolution

Autocatalysis can amplify chemical components or reaction networks. Template-directed replication can propagate sequence information. Compartments can couple the fate of molecules to the fate of a bounded chemical system. These are related but distinct functions.

A 2025 perspective proposes a staged route from autocatalytic reproduction to coexistence with template-based ligation and eventually template-based replication. This is a proposed theoretical scenario, not an experimentally established historical sequence.

A 2024 Nature Communications experiment demonstrated Darwinian evolution of a self-replicating DNA system in engineered liposome compartments over multiple rounds, with mutations that conferred a selection advantage. This is an important demonstration that compartmentalized molecular replication and selection can be experimentally coupled. It is not a reconstruction of prebiotic chemistry: the system used engineered molecular machinery and laboratory conditions.

A 2026 preprint/research synthesis argues that origin-of-life work should explicitly incorporate population genetics, ecology, mutation, drift, selection, parasites, horizontal transfer and compartmentalization. It also emphasizes that LUCA was already a complex population of cells, not the first living system. The pre-LUCA evolutionary interval must therefore not be conflated with the initial emergence of life.

### Minimum conceptual requirements for open-ended Darwinian evolution

A candidate system needs more than autocatalysis:
- A mechanism for producing descendants or propagating heritable states.
- Variation among descendants.
- A sufficiently stable inheritance channel.
- Differences in persistence or reproduction associated with inherited variation.
- Population-level selection over repeated generations.
- A continuing supply of matter and usable energy.
- A mechanism to avoid immediate collapse from parasites, error accumulation or resource exhaustion.

These criteria are operational modeling requirements, not a universally agreed checklist that identifies the exact first living system.

## 10. Seedrift chemical simulation architecture

### 10.1 Spatial reactor graph

Represent planetary prebiotic chemistry as a graph of local reactors connected by transport pathways.

A reactor may represent a pore, mineral surface, hydrothermal mixing zone, pool, sediment layer, ice interface, atmospheric parcel or larger aqueous reservoir. The model need not instantiate every molecule or every pore. It should preserve the distinctions that control chemistry.

Each reactor stores:
- Volume, porosity and accessible surface area.
- Temperature, pressure, solvent and water activity.
- pH or solvent-appropriate acid/base state.
- Redox couples and chemical potentials.
- Elemental and species inventories.
- Mineral phases and reactive surface state.
- Radiation and energy fluxes.
- Flow, diffusion and exchange coefficients.
- Reaction-network configuration and validity range.
- Uncertainty and causal provenance.

Edges represent diffusion, advection, fluid circulation, phase transfer, sediment transport, aerosol deposition or episodic event-driven exchange.

### 10.2 Reaction network mathematics

Let n be the vector of species inventories, S the stoichiometric matrix, and v the vector of reaction rates. A basic open-reactor balance is:

[
rac{d n}{dt}=S v(n,T,P,	ext{activities},	ext{surfaces})+F_{mathrm{in}}-F_{mathrm{out}}+Q_{mathrm{phase}}
]

This is a structural equation. A production implementation needs consistent units, phase-specific activities, transport discretization and thermodynamic/kinetic parameterizations.

For a chemically closed reaction system, the elemental composition matrix A must satisfy:

[
A S=0
]

Charge must also be conserved by each reaction. Open systems can change their local inventory only through explicit boundary fluxes, sources or sinks. Reactions must not create atoms or net charge.

Thermodynamic consistency requires chemical potentials and reaction affinities. A favorable Gibbs energy does not guarantee a fast reaction; catalysts change rates, not the equilibrium constant. Kinetic laws must be calibrated within stated validity ranges.

### 10.3 Numerical methods

Prebiotic networks can be stiff because reaction timescales may differ by many orders of magnitude. Use stiff ODE integration for deterministic, high-copy-number regimes. For low-copy-number compartments where discrete molecular events matter, consider stochastic methods such as Gillespie simulation or validated tau-leaping approximations.

Do not use one numerical method for every domain:
- Transport may require conservative finite-volume or finite-difference methods.
- Fast local chemistry may require stiff implicit integration.
- Rare molecular events may require stochastic simulation.
- Large ensembles of similar reactors may use reduced statistical models.
- Detailed chemistry should be activated selectively where it changes meaningful outcomes.

### 10.4 Adaptive fidelity

A practical hierarchy:
1. **Planetary screening:** elemental inventories, broad redox/thermal conditions and candidate environment detection.
2. **Regional geochemistry:** species transport, mineral phases, fluid mixing and finite-rate reactions.
3. **Detailed reaction zones:** explicit reaction networks, surface catalysis, adsorption, photochemistry and degradation.
4. **Compartment experiments:** stochastic or deterministic vesicle/mineral-pore chemistry, membrane behavior and polymerization.
5. **Population evolution:** inheritance, mutation, selection, drift, ecological interactions and lineage persistence.

Transitions between tiers must preserve relevant inventories, energy, charge, uncertainty and provenance. A higher-fidelity simulation must not silently invent reactants or erase degradation history.

## 11. Verification, validation and uncertainty requirements

A Seedrift prebiotic chemistry implementation should not be considered scientifically credible merely because it generates organic molecules.

Required tests include:
- Elemental and charge conservation for every reaction and transport operation.
- Non-negative species inventories and bounded numerical error.
- Thermodynamic sign and equilibrium checks for simple benchmark reactions.
- Analytical or published kinetic benchmark comparisons.
- Reaction-network behavior under closed and open boundary conditions.
- Sensitivity to timestep, solver tolerance and spatial resolution.
- Adsorption/desorption balance and surface-site conservation.
- Energy accounting for photochemical, electrical, thermal and chemical inputs.
- Product yields compared with the experimental conditions used for calibration.
- Degradation and competing-pathway tests.
- Reproducible stochastic ensembles with recorded seeds.
- Explicit tests that no pathway creates life merely because a planet passes a habitability threshold.

Validation should be scoped to the phenomenon and conditions actually tested. A laboratory result at one temperature, pressure, pH and mineral composition does not validate extrapolation to every planetary environment.

## 12. Established, experimental, proposed and unresolved

| Topic | Evidence status | Seedrift treatment |
|---|---|---|
| Serpentinization and H2 production | Established geochemical process; product pathways condition-dependent | Model mineral- and condition-dependent kinetics |
| Hydrothermal redox and pH gradients | Established in hydrothermal systems | Resolve or parameterize spatial gradients |
| Chemical-garden organic synthesis | Demonstrated in selected laboratory analogues | Calibrated experiment-specific pathway |
| Mineral adsorption and catalysis | Demonstrated for selected minerals/reactions; generality varies | Species-specific surface models |
| Hydrothermal molecular functionalization | Reported in recent natural-system observations | Treat as observational constraint, not origin proof |
| Wet–dry-assisted polymerization | Demonstrated for selected chemistries | Explicit cycle-dependent reactions |
| Polymerization in bulk water | Challenging due to hydrolysis and activation barriers | Never assume spontaneous high-yield polymerization |
| Protocell self-assembly | Demonstrated in model systems | Separate compartment processes |
| Autocatalytic networks | Multiple experimental/theoretical examples; transition to heredity unresolved | Competing network hypotheses |
| Template-based molecular replication | Important sub-processes demonstrated; full prebiotic pathway unresolved | Explicit copying fidelity and resource constraints |
| Darwinian evolution in engineered compartments | Demonstrated in engineered experimental systems | Benchmark for selection machinery, not abiogenesis proof |
| Historical origin of life | Unresolved | No single canonical pathway |

## 13. Research sources

1. Marlin, T. C. et al. (2025), “Chemical gardens as analogs for prebiotic chemistry on ocean worlds,” *Chem*. https://doi.org/10.1016/j.chempr.2024.08.012
2. “Abyssal hydrothermal alteration drives the evolution from simple alkanes to prebiotic molecular complexity” (2026), *Nature Communications*. https://www.nature.com/articles/s41467-026-68745-1
3. “The role of minerals in prebiotic evolution: Implications for identifying worlds with the potential for life’s origin” (2026), *Fundamental Research*. https://doi.org/10.1016/j.fmre.2026.07.002
4. “Surface-Driven Protocell Formation in Geologically Relevant Early Earth Environment” (2026). https://doi.org/10.1002/syst.202500062
5. Whitaker, D. & Powner, M. W. (2024), “On the aqueous origins of the condensation polymers of life,” *Nature Reviews Chemistry*. https://doi.org/10.1038/s41570-024-00648-5
6. “Diverse geochemical conditions for prebiotic chemistry in shallow-sea alkaline hydrothermal vents” (2022), *Nature Geoscience*. https://www.nature.com/articles/s41561-022-01067-1
7. Deamer, D. (2024), “Perspective: Protocells and the Path to Minimal Life,” *Journal of Molecular Evolution*. https://doi.org/10.1007/s00239-024-10197-6
8. “A stepwise emergence of evolution in the RNA world” (2025), *FEBS Letters*. https://doi.org/10.1002/1873-3468.70065
9. “Darwinian Evolution of Self-Replicating DNA in a Synthetic Protocell” (2024), *Nature Communications*. https://www.nature.com/articles/s41467-024-53226-0
10. “A long-lived impact-generated hydrothermal system at the Chicxulub impact structure” (2026), *Communications Earth & Environment*. https://www.nature.com/articles/s43247-026-03618-5
11. “The Emergence of Life in the Light of Evolution” (2026 preprint/research synthesis). https://pmc.ncbi.nlm.nih.gov/articles/PMC13317645/
12. “Redox chemistry of early Earth and the origin of life” (2026), *Communications Chemistry*. https://www.nature.com/articles/s42004-026-01969-w

## 14. Explicit implementation boundary

This document adds research and architecture constraints only. It does not implement a reaction solver, mineral surface chemistry, atmospheric photochemistry, protocells, replication, abiogenesis, or biological evolution in the Rust engine. Existing Godot ecological systems are not evidence that abiogenesis has been implemented. Any future runtime work must be separately scoped, tested, benchmarked and validated.
