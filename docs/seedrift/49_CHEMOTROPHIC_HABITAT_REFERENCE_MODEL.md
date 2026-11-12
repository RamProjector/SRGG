# 49. Chemotrophic Habitat Reference Model: Thermodynamics, Resource Limits, and Ledgers

**Status:** Research-backed prototype specification and code-review record. The companion GDScript implementation is an isolated engineering prototype, not an active Kharon ecosystem.  
**Research date:** 2026-11-12.  
**Engine baseline:** Godot 4.3.  
**Canon boundary:** No new Kharon planetary parameters, electron acceptors, geothermal fluxes, microbial lineages, or pulse explanation are approved here.

## 1. Purpose

The first multiscale-simulation proof should be small enough to validate mathematically and isolated enough not to regress the playable slice.

Prototype A asks:

> Can one bounded habitat patch convert a finite chemical disequilibrium into usable energy and biomass while respecting the modeled carbon, limiting-nutrient, and energy budgets?

This is deliberately narrower than a complete hydrothermal ecosystem. It does not simulate a full reaction network, cell-level biochemistry, fluid transport, planetary heat flow, or predator-prey dynamics.

The reference code is:

- `scripts/simulation/chemotrophic_habitat_patch_model.gd`
- `tests/chemotrophic_habitat_patch_model_test.gd`

The model has no Node, scene, rendering, physics, SaveManager, PlanetSampler, or live Ecosystem dependency. It must remain isolated until its assumptions and test behavior are reviewed.

## 2. Scientific basis

### 2.1 Chemical energy comes from disequilibrium, not temperature alone

Hydrothermal vent ecosystems demonstrate that chemical energy can support primary production without photosynthesis. Reduced hydrothermal fluids mix with more oxidizing seawater; microorganisms exploit the resulting chemical disequilibria, and local geology and fluid chemistry shape the microbial community and its wider food web.

Key sources:
- McCollom, T.M. & Shock, E.L. (1997). *Geochemical constraints on chemolithoautotrophic metabolism by microorganisms in seafloor hydrothermal systems*. Geochimica et Cosmochimica Acta 61(20):4375–4391. DOI: https://doi.org/10.1016/S0016-7037(97)00241-X
- Dick, G.J. (2019). *The microbiomes of deep-sea hydrothermal vents: distributed globally, shaped locally*. Nature Reviews Microbiology 17:271–283. DOI: https://doi.org/10.1038/s41579-019-0160-2

The Kharon implication is conditional: internal heat may drive circulation and maintain gradients, but the biosphere still needs suitable electron donors, electron acceptors, carbon feedstock, nutrients, and transport that brings reactants together. A warm cave, glowing mineral, or geothermal vent is not automatically a food source.

### 2.2 Use actual reaction Gibbs energy, not standard Gibbs energy alone

For a reaction under specified conditions:

[
\Delta G_r = \Delta G_r^\circ + RT\ln Q
]

where (Q) is the reaction quotient expressed using activities, (R) is the gas constant, and (T) is absolute temperature. The standard-state term itself depends on thermodynamic conditions; pressure, temperature, composition, and non-ideal activity behavior matter.

Amend and LaRowe specifically warn that the sign and value of standard Gibbs energy alone do not determine the actual reaction direction or harvestable energy under environmental conditions.

Source:
- Amend, J.P. & LaRowe, D.E. (2019). *Minireview: demystifying microbial reaction energetics*. Environmental Microbiology 21(10):3539–3547. DOI: https://doi.org/10.1111/1462-2920.14778

**Prototype decision:** the model accepts a caller-supplied signed `reaction_delta_g_kj_per_mol`, representing the actual local ΔG for the defined reaction extent. Negative values are exergonic. The prototype does not calculate (Q), activities, speciation, activity coefficients, temperature corrections, pressure corrections, pH effects, or standard transformed Gibbs energies. A future chemistry layer must calculate or look up local ΔG from a versioned reaction/thermodynamic dataset. Because reactant activities change as stocks are consumed, this constant-ΔG interval approximation is only appropriate for short/small steps or a regime where the external chemistry calculation justifies treating ΔG as nearly constant; the next layer must recompute ΔG as conditions change.

This avoids the dangerous shortcut of assigning a fixed energy yield to a reaction regardless of its actual environment.

### 2.3 Energy-limited microbes need distinct rates and states

Deep subsurface microbial communities can function at energy fluxes far below those typical of laboratory cultures. Hoehler and Jørgensen review estimates in which cell-biomass turnover in some subseafloor settings spans hundreds to thousands of years. Lever et al. synthesize active, maintenance-limited, survival, and dormant states, and discuss energy availability per cell and the limits of simple maintenance extrapolations.

Sources:
- Hoehler, T.M. & Jørgensen, B.B. (2013). *Microbial life under extreme energy limitation*. Nature Reviews Microbiology 11:83–94. DOI: https://doi.org/10.1038/nrmicro2939
- Lever, M.A. et al. (2015). *Life under extreme energy limitation: a synthesis of laboratory- and field-based investigations*. FEMS Microbiology Reviews 39(5):688–728. DOI: https://doi.org/10.1093/femsre/fuv020

These are Earth examples, not Kharon-specific clock values. The design implication is that species-specific generation time and maintenance strategy matter. A short-lived surface organism, a slow-growing subsurface microbe, and a dormant propagule should not share one universal simulation tick or growth multiplier.

Do not hard-code a universal biological energy quantum. The minimum recoverable free-energy threshold is uncertain and metabolism-specific; any threshold in Seedrift must be explicitly assigned to a modeled pathway and validated against its assumptions.

### 2.4 In-situ surveys show why reaction yields and patch inventory must both matter

A 2020 bioenergetic characterization of the Milos Island shallow-sea hydrothermal system combined measured geochemistry with thermodynamic calculations for 730 redox reactions involving inorganic H-, O-, C-, N-, S-, Fe-, Mn-, and As-bearing compounds. The study found 379 reactions exergonic at one or more sampled locations. Importantly, rankings based on Gibbs energy per mole differed from rankings based on energy density after accounting for the limiting reactant concentration. It also found that changing the mixing of seawater and hydrothermal fluids could substantially change which donor/acceptor pairs offered the greatest energy potential.

Source:
- *Bioenergetic characterization of a shallow-sea hydrothermal vent system: Milos Island, Greece* (2020), Frontiers in Microbiology. https://pmc.ncbi.nlm.nih.gov/articles/PMC7274409/

This directly supports two design decisions, with a strict Earth-analogue boundary:
1. A reaction's favorable ΔG is not enough to determine a habitat's total usable energy. Finite donor and acceptor inventories and their local concentrations matter.
2. A single fixed reaction ranking should not be assumed to apply across different Kharon patches. Local water/rock mixing and chemistry would need distinct boundary conditions.

It does **not** establish that Kharon contains any of the same species, acceptors, mineral assemblages, concentrations, or energy densities.

### 2.5 Thermodynamic possibility is not proof of biological occupancy

A 2022 review of microbial iron reduction examined documented organisms and calculated reaction Gibbs energies across pH-temperature habitability space. Extreme pH and temperature limits observed separately were generally not observed in combination, except for a small number of acidophilic hyperthermophiles. The authors discuss biochemical/energetic constraints and experimental gaps as possible explanations.

Source:
- *Limitations of microbial iron reduction under extreme conditions* (2022), FEMS Microbiology Reviews 46(6), fuac033. https://doi.org/10.1093/femsre/fuac033

For Seedrift, a negative ΔG is necessary for the modeled reaction direction to be exergonic, but it does not guarantee a real organism can catalyze it or grow there. The gameplay model must separately represent:
- pathway presence and enzyme/catalytic capability;
- transport and contact of reactants;
- local temperature, pressure, pH, salinity, and chemical activities;
- minimum energy/maintenance requirements;
- nutrient availability and biomass yield;
- biological tolerance and adaptation evidence.

The reference patch model currently receives a precomputed actual ΔG and caller-provided rates. It does not make these biological feasibility determinations.

### 2.6 Biomass growth is jointly constrained by energy and elements

Energy availability does not remove elemental requirements. Carbon fixation, nitrogen/phosphorus/sulfur/iron demands, consumer body composition, and nutrient recycling can constrain production and food-web structure.

Source:
- Hall, S.R. (2009). *Stoichiometrically Explicit Food Webs: Feedbacks between Resource Supply, Elemental Constraints, and Species Diversity*. Annual Review of Ecology, Evolution, and Systematics 40:503–528. DOI: https://doi.org/10.1146/annurev.ecolsys.39.110707.173518

Calabrese et al. analyze how microbial mass and energy balances are coupled through reaction stoichiometry, growth yield, and energy dissipation:
- Calabrese, S. et al. (2021). *Energetic scaling in microbial growth*. Proceedings of the National Academy of Sciences 118(47):e2107668118. DOI: https://doi.org/10.1073/pnas.2107668118

**Prototype decision:** growth is independently limited by available energy after maintenance, inorganic carbon, one selected limiting nutrient, and maximum growth capacity. This is a deliberate reduced-order model, not a complete stoichiometric food web.

## 3. Model boundary and units

The current reference model tracks:

| State | Unit | Meaning |
|---|---|---|
| electron_donor_mol | mol per patch | Available donor inventory |
| electron_acceptor_mol | mol per patch | Available acceptor inventory |
| inorganic_carbon_mol | mol C per patch | Dissolved/available inorganic carbon pool |
| limiting_nutrient_mol | mol nutrient per patch | One modeled limiting element |
| biomass_c_mol | mol C in biomass | Biomass represented in carbon-moles |
| detrital_carbon_mol | mol C per patch | Carbon transferred from biomass loss |
| detrital_nutrient_mol | mol nutrient per patch | Nutrient transferred from biomass loss |
| stored_energy_kj | kJ | Usable energy reserve |

Rates use simulation days and per-day units. The reaction extent is measured in moles of the defined reaction extent, not necessarily moles of any single species unless the reaction normalization says so.

### 3.1 Required parameters

- maximum specific catabolic extent per biomass C-mol per day;
- donor and acceptor consumption per unit reaction extent;
- signed actual ΔG per reaction extent;
- optional minimum recoverable ΔG magnitude;
- energy capture efficiency;
- maintenance energy per biomass C-mol per day;
- biosynthesis energy cost per biomass C-mol;
- chemical energy content stored per biomass C-mol;
- nutrient demand per biomass C-mol;
- maximum specific growth rate per day;
- starvation decay rate;
- carbon, nutrient, and starvation-energy recovery fractions;
- maximum free-energy reserve.

The values are caller-supplied and require pathway-specific research/calibration. The synthetic values in the automated test fixture are test data only. They are not Kharon constants, a proposed canonical organism, or measured biological rates.

## 4. Interval calculations

For interval \(\Delta t\), reaction extent is bounded by a biomass-specific capacity and available reactants:

\[
\xi = \min\left(q_{\max} B_0 \Delta t,\frac{D}{\nu_D},\frac{A}{\nu_A}\right)
\]

where \(B_0\) is starting biomass in C-mol, \(q_{\max}\) is maximum reaction extent per biomass C-mol per day, \(D\) and \(A\) are donor and acceptor inventories, and \(\nu_D\) and \(\nu_A\) are their consumption coefficients per unit reaction extent.

This makes maximum metabolic throughput proportional to the amount of viable catalyst represented by patch biomass. An inoculum one tenth the size cannot drive the same maximum patch-wide catabolic flux as a colony ten times larger. The rate remains a calibrated, pathway-specific abstraction, not a universal microbial turnover constant.

The reaction only proceeds when the supplied actual Gibbs energy is more negative than the pathway's configured recoverability threshold. Otherwise the extent is zero. Gross chemical free energy released is:

\[
E_{\mathrm{gross}}=\xi\max(0,-\Delta G_r)
\]

Captured energy is a model parameter:

\[
E_{\mathrm{captured}}=\eta E_{\mathrm{gross}},\qquad 0\leq\eta\leq1
\]

Here \(\eta\) is an abstract effective capture fraction. It is not a universal microbial efficiency and is not inferred from the thermodynamic paper without pathway calibration.

### 4.1 Maintenance before growth

Maintenance demand is calculated from current biomass and the interval:

[
E_{maint,demand}=B\,m\,\Delta t
]

The model pays the lesser of available stored plus captured energy and maintenance demand. Unmet maintenance drives a bounded exponential biomass-loss approximation:

[
B_{after}=B_{before}\exp(-k_s f_{unmet}\Delta t)
]

This is a gameplay/reference-model approximation, not a universal microbial starvation law. It exists to make the no-energy limit observable and testable.

### 4.2 Growth is the minimum of independent constraints

Potential biomass-carbon growth is limited by:
- energy left after maintenance divided by biosynthesis energy cost;
- available inorganic carbon;
- available limiting nutrient divided by its biomass quota;
- the configured biomass-specific growth capacity \(\mu_{\max} B_{\mathrm{after}} \Delta t\), where \(B_{\mathrm{after}}\) is biomass after the starvation-loss step.

The reference implementation uses an explicit interval update, not a continuous ODE solver. It applies the specific-growth cap to post-starvation biomass, then takes the minimum of that cap and the independent energy, carbon, and nutrient limits. This is a first-order approximation. Use controlled simulation steps and test timestep convergence before calibrating fast-growing pathways; do not increase \(\Delta t\) arbitrarily and assume identical results.

### 4.3 Biomass loss and recycling

Starvation loss transfers tracked carbon and nutrient into:
- a recycled dissolved pool; and
- a detrital pool for the portion not immediately recycled.

A configurable portion of biomass chemical energy may return to the patch's free-energy reserve; the remainder is dissipated. In this prototype, recovered energy is made available to the next interval rather than retroactively financing growth during the interval that caused starvation.

This ordering is explicit and deterministic. A future detrital/decomposer system can consume the detrital pools and return nutrients through its own validated process.

## 5. Ledger invariants

The current model checks three explicit budgets.

### 5.1 Carbon

[
C_{total}=C_{inorganic}+B_{C}+C_{detritus}
]

Carbon removed from inorganic carbon becomes biomass carbon. Carbon lost from biomass becomes recycled inorganic carbon or detritus. The total tracked carbon pool should not drift.

### 5.2 Limiting nutrient

[
N_{total}=N_{available}+B_C q_N+N_{detritus}
]

where (q_N) is the configured molar nutrient quota per biomass C-mol. The name (N) represents the selected nutrient pool in the current prototype; the implementation does not assume it must always be nitrogen.

### 5.3 Usable-energy and biomass-energy allocation

[
E_{before}=E_{reserve}+E_{biomass}+E_{gross}
]

[
E_{after}=E_{reserve,new}+E_{biomass,new}+E_{capture,loss}
+E_{maintenance}+E_{synthesis,dissipation}
+E_{starvation,dissipation}+E_{reserve,overflow}
]

The model defines biomass chemical-energy content explicitly so growth transfers energy into biomass rather than silently destroying it. The remaining residual should be near floating-point tolerance.

**Important limitation:** these are ledgers for the variables represented by this reduced model. Donor/acceptor reaction coproducts and the full element-by-element balance of the redox reaction are not yet represented. The prototype must not be described as a complete geochemical solver or complete chemical mass-balance engine. A future reaction-network layer must provide atom-balanced stoichiometry and track all modeled products.

## 6. Tests included

The isolated headless suite covers:
1. A favorable reaction yields captured energy and allows constrained growth.
2. Donor inventory limits reaction extent.
3. Acceptor inventory limits reaction extent.
4. An endergonic reaction does not proceed or generate energy.
5. No inorganic carbon prevents biomass growth.
6. No limiting nutrient prevents biomass growth.
7. Maintenance is paid before new biomass synthesis.
8. Starvation transfers lost biomass carbon/nutrient into recycled and detrital pools.
9. Starvation energy recovery is accounted for.
10. Zero elapsed time leaves state unchanged.
11. Caller-provided state/config dictionaries are not mutated.
12. Negative stocks, invalid efficiencies, and negative time are rejected.
13. Carbon, nutrient, and modeled energy ledgers close in growth, maintenance-limited, and starvation cases.
14. One hundred consecutive quarter-day intervals preserve finite non-negative state and close all tracked ledgers.
15. One hundred deterministic randomized valid state/configuration cases preserve carbon, nutrient, and energy ledger closure and finite non-negative state.
16. Halving starting biomass halves maximum catabolic capacity and specific-growth capacity when other resources are non-limiting.
17. Under a bounded constant-specific-growth fixture, four quarter-day explicit updates are closer to the exponential reference than one one-day explicit update; both meet the selected relative-error limits.

The latest focused Godot 4.3 run [43260743026](https://github.com/RamProjector/SRGG/actions/runs/43260743026) passed 2,499 habitat-model checks and 49 reaction-stoichiometry checks (**2,548 total assertions**) on `4.3.stable.official.77dcf97d8`. It includes biomass-specific catabolic/growth-rate tests, 100 consecutive quarter-day intervals, 100 deterministic randomized valid states, proportional inventory-tolerance clamping, finite-arithmetic checks, and a timestep-convergence comparison against a constant-specific-growth reference. This is evidence for the reduced-order implementation only, not full geochemical or biological validation.

The dedicated workflow `.github/workflows/seedrift-habitat-model.yml` runs the data-only model tests with Godot 4.3 headless on relevant pull requests and can also be manually dispatched. It uses direct `preload()` references and does not invoke the editor's full project-import scan; the separate repository build workflow remains responsible for whole-project import and Linux export.

**Historical import diagnostic:** the first workflow revision included `godot --headless --editor --path . --quit`. That scan emitted existing parse errors from `res://tests/loop_test.gd:31-32` (two `add_item()` calls with five arguments where Godot 4.3 accepts at most four) and Dummy RenderingServer `mesh_get_surface_count` warnings. The direct-preload model tests do not require the global class cache, so the unnecessary editor-import step was removed from this focused workflow. Those diagnostics remain a separate repository issue and must not be hidden when performing a full project import. The latest focused test result is recorded in §6.1.


### 6.1 Companion reaction-stoichiometry helper (separate prototype)

The first patch-growth model still uses its deliberately reduced donor/acceptor bookkeeping. A companion helper has now been added on the implementation branch:

- `scripts/simulation/reaction_stoichiometry.gd`
- `tests/reaction_stoichiometry_test.gd`

The helper accepts a reaction definition with positive reactant/product coefficients and a caller-supplied species catalog containing elemental composition and net charge. It calculates product-minus-reactant net coefficients, checks each elemental residual and total charge, and rejects incomplete or unbalanced definitions. Species appearing on both sides cancel in the net stoichiometry. For a balanced forward reaction, it can calculate a maximum extent from a caller-supplied kinetic extent cap and available reactant inventories, then apply the resulting species deltas to a copy of the inventory dictionary.

This follows the separation used by metabolic network methods: stoichiometric mass balance defines feasible material transformations, while thermodynamic constraints are needed separately to rule out reactions or pathways that violate the second law. Rhea is a useful reference for curated reaction representation: it records chemical participants, stoichiometric coefficients, formulas and charges and curates mass/charge-balanced reactions. Its current release 143 (2026-11-04) lists 19,005 reactions and 15,555 compounds. The prototype does **not** import the Rhea database or any external compound data; species formulas and charges are supplied explicitly by the caller. Rhea publishes downloadable reaction and participant data in formats including RDF, BioPAX, RXN/RD and TSV. The Rhea database is identified as CC BY 4.0 in its PubChem source record; any future exported subset should preserve attribution, release identifiers and data provenance, and its reuse terms should be checked against the current Rhea terms before inclusion.

**Strict boundary:** the helper does not calculate actual ΔG, equilibrium, kinetics, pH/speciation, activity coefficients, or chemical potentials. It does not model compartments, phases, transport, or membrane potentials. It validates stoichiometric conservation and applies inventories only. The caller must still provide a condition-aware ΔG and permit the chosen reaction direction only when it is thermodynamically feasible. The helper is not yet integrated into `chemotrophic_habitat_patch_model.gd`; integration is a later step after the separate layers are validated.

Research basis:
- Alcántara et al. (2012), Rhea curated reaction representation and mass/charge balance, DOI: https://doi.org/10.1093/nar/gkr1126
- Bansal et al. (2022), Rhea knowledgebase, DOI: https://doi.org/10.1093/nar/gkab1016
- Henry, Broadbelt & Hatzimanikatis (2007), thermodynamics-based metabolic flux analysis, DOI: https://doi.org/10.1529/biophysj.106.093138
- Hoppe, Hoffmann & Holzhütter (2007), metabolite concentrations and thermodynamic realizability in flux balance analysis, DOI: https://doi.org/10.1186/1752-0509-1-23
- Peres & Fromion (2020), thermodynamic approaches in flux analysis, DOI: https://doi.org/10.1007/978-1-0716-0159-4_17
- Rhea current database and release metadata: https://www.rhea-db.org/ (accessed 2026-11-12; Rhea release 143 dated 2026-11-04).

**Latest verified Godot 4.3 focused tests:** [run 43260743026](https://github.com/RamProjector/SRGG/actions/runs/43260743026) passed `CHEMOTROPHIC_HABITAT_MODEL_TESTS: PASS (2499 checks)` and `REACTION_STOICHIOMETRY_TESTS: PASS (49 checks)` — **2,548 assertions total** on `4.3.stable.official.77dcf97d8`. The habitat suite now checks timestep convergence against a constant-specific-growth reference.

**Previous full project import and Linux export:** workflow [43255852267](https://github.com/RamProjector/SRGG/actions/runs/43255852267) completed successfully and uploaded Linux artifact [13960853700](https://github.com/RamProjector/SRGG/actions/runs/43255852267/artifacts/13960853700). The build for the latest prototype head is [run 43260743011](https://github.com/RamProjector/SRGG/actions/runs/43260743011); it completed successfully, including project import/global-class-cache generation and Linux export. Linux artifact [13963722772](https://github.com/RamProjector/SRGG/actions/runs/43260743011/artifacts/13963722772) is available (24,134,045 bytes; SHA-256 e09571e9b918a2e7b7a7c961a6c53944d69422038972149af5d3e3d79fab5d5a). Export success is not a clean-import claim. The import/export log still contains:
- `tests/loop_test.gd:31-32` produced two parse errors from five-argument `add_item()` calls (addressed by the inventory API compatibility work in PR #90);
- four Warden animation `.tres` resources produced parse errors (addressed by resource serialization work in PR #91);
- eight Dummy RenderingServer `mesh_get_surface_count` messages were present.

PR #90's own focused tests and Linux build passed; PR #91's own focused animation-resource tests (52 checks) and Linux build passed. Those branch-level runs are not a combined integration result. After both dependencies are merged, the full project import/export workflow must be rerun and remaining Dummy renderer messages reviewed separately.
### 6.2 Empty-patch and abiogenesis boundary

The prototype treats catabolism as biologically catalysed. If the initial community biomass is zero, the patch does not run the modeled metabolism and does not grow a first organism from stored energy or dissolved resources. This prevents an empty habitat cell from behaving as though a viable microbial catalyst has appeared by itself.

This is a scope boundary, not a claim that abiogenesis is impossible. Origin-of-life chemistry is a separate research problem and is not represented by this ecosystem-growth prototype. A later origin-of-life simulation would need its own reaction networks, environmental boundary conditions, prebiotic feedstocks, replication/compartment criteria, and evidence labels; it must not reuse the biomass-growth shortcut as an abiogenesis model.

## 7. Deliberate omissions

This first model does not include:
- integration of the balanced reaction helper into the patch-growth model; the patch model still uses simplified donor/acceptor pools;
- chemical activities, equilibrium quotients, aqueous speciation, pH, ionic strength, or non-ideal activity coefficients;
- pressure/temperature-dependent standard-state thermodynamic datasets;
- actual fluid transport, diffusion, advection, precipitation, or geological renewal;
- multiple nutrient elements or explicit microbial elemental quotas beyond one limiting pool;
- dormancy, active/maintenance/survival state transitions as distinct physiological modes;
- species populations, reproduction, mortality, trophic transfers, or evolution;
- a link to Kharon's four-minute pulse;
- a world clock, save schema, or player-facing visuals.

These omissions are intentional. Add them only when each layer has a defined scientific question, an input data contract, a bounded implementation, and tests.

## 8. Kharon-specific guardrails

1. Kharon's rogue-planet status remains unchanged; no nearby Sun or solar day/night is implied.
2. A generic electron acceptor parameter does not assert oxygen exists on Kharon.
3. Internal heat is not interchangeable with chemical free energy.
4. Heat can drive fluid motion and help maintain gradients, but a productive metabolism needs reactants and enough actual ΔG under local conditions.
5. Bioluminescence is an energy-consuming display/communication output, not a primary energy source.
6. No global surface biomass level is inferred from a local hydrothermal analogue.
7. The four-minute pulse remains unexplained.
8. The test fixture is a mathematical stress case, not an in-world species or canonical metabolic pathway.

## 9. Integration plan

Do not wire this prototype into `Ecosystem`, `PlanetSampler`, or the main scene yet.

Next validated steps:
1. Integrate the independently validated stoichiometry helper with the patch-growth model's reaction inventories and explicit product pools, preserving the carbon/nutrient/energy ledgers.
2. Add a condition-aware chemistry layer for actual ΔG from species activities and conditions, or use a narrow precomputed/versioned lookup only where its validity range is explicit.
3. Add multiple nutrient pools and full element-balance tests across reaction products and biomass.
4. Define deterministic boundary-condition contracts for donor, acceptor, carbon, nutrient, water, and heat exchange.
5. Couple one habitat patch to a resource/chemical-field boundary condition with bounded transport.
6. Compare model output against a reference calculation for a documented pathway.
7. Only then add a tiny patch graph and population cohort abstraction.
8. Integrate with gameplay only after deterministic re-entry, save/load ownership, and bounded workload tests exist.

The next milestone is not “populate all biomes.” It is a repeatable patch whose inputs, outputs, uncertainty, and failure modes can be audited.

## 9.1 Research-backed next step: keep thermodynamics, transport, and metabolism separate

Recent open scientific models show why the next implementation should not collapse all chemistry and ecology into one giant per-cell simulation.

### Reactive transport as a coupled but modular model

Jung, Song, and Meile's 2023 CompLaB model couples fluid flow, advection–diffusion–reaction mass conservation, microbial metabolic models, and biofilm dynamics. Its reaction interface supports kinetic rate expressions or flux-balance analysis (FBA); it can replace expensive repeated FBA calculations with trained surrogate models, while explicitly checking accumulated approximation error against the reference model. The code and input files are published on Zenodo and ongoing development is hosted publicly.

Source:
- Jung, H., Song, H.-S., & Meile, C. (2023). *CompLaB v1.0: a scalable pore-scale model for flow, biogeochemistry, microbial metabolism, and biofilm dynamics*. Geoscientific Model Development 16, 1683–1696. https://doi.org/10.5194/gmd-16-1683-2023
- Model code/data archive: https://doi.org/10.5281/zenodo.7095756
- Development repository: https://bitbucket.org/MeileLab/complab/

**Transferable lessons for Seedrift:**
1. Transport, chemical reactions, cell/metabolic function, and biomass dynamics can be separate modules with explicit exchange contracts.
2. Chemical reactions appear as source/sink terms in transport equations; those terms must be unit-compatible with the material pools and the biomass model.
3. Higher-fidelity metabolism can be an offline/reference solver; a cheaper surrogate or reduced-order model may be used at runtime only after measuring approximation error and its accumulation over repeated updates.
4. Parallelism and pore-scale detail are not free. CompLaB uses a high-performance lattice-Boltzmann and linear-programming stack; this is a scientific reference architecture, **not** a recommendation to port a CFD/FBA stack into Godot or simulate all Kharon pores.
5. For the first Seedrift vertical slice, use a few coarse habitat patches and bounded resource-exchange fluxes. Escalate to spatial transport resolution only when diffusion/advection changes a player-relevant ecological outcome.

The current PR #89 model is deliberately earlier in this hierarchy: a patch-local interval ledger, not a reactive-transport solver. Its stoichiometry helper is not connected to transport, and neither component is coupled to a microbial genome-scale network.

### Offline thermodynamic reference tools

The CHNOSZ package provides aqueous geochemistry and geobiochemistry calculations, including standard molal properties, standard Gibbs energy, equilibrium constants, chemical affinity, and activity diagrams over temperature, pressure, and basis-species activity. CRAN currently lists version 2.3.0, published 31 August 2026, under GPL-3.

Sources:
- CHNOSZ on CRAN: https://cran.r-project.org/package=CHNOSZ
- CHNOSZ project and documentation: https://chnosz.net/

**Proposed use:** use a vetted geochemical tool such as CHNOSZ during research/data-authoring to cross-check a small, curated set of balanced reactions at explicitly specified conditions. Export the resulting parameter/lookup records with source, species identifiers, temperature, pressure, pH, activity assumptions, units, uncertainty, software version, and database provenance. The game runtime should consume a compact validated dataset, not require R or execute a full geochemistry workbench every frame.

Do not copy CHNOSZ source code or its bundled thermodynamic data into Seedrift without a separate license, provenance, and compatibility review. The tool is evidence for an offline validation workflow, not a game dependency.

### Two more open research implementations: BioReactPy and P3D-BRNS

These projects are useful comparative references because they expose different modelling choices and very different engineering costs.

**BioReactPy (Starnoni, Dawi & Sánchez-Vila, 2024)** is an open-source Python implementation for microbial-mediated reactive processes in porous media. Its repository describes Stokes-flow discretization, micro-continuum coupled flow/reactive transport, and fully coupled Monod biomass–nutrient growth. The paper reports validation against established flow, reactive-transport and biomass-growth benchmarks, with reproducible simulation scripts. The GitHub repository identifies an MIT licence.

Sources:
- Starnoni, M., Dawi, M.A., & Sánchez-Vila, X. (2024). *BioReactPy: An open-source software for simulation of microbial-mediated reactive processes in porous media*. Applied Computing and Geosciences 22, 100166. https://doi.org/10.1016/j.acags.2024.100166
- Source repository and MIT licence: https://github.com/upc-ghs/bioreactpy
- Reproducible code/data archive: https://doi.org/10.5281/zenodo.11035052

**P3D-BRNS v1.0.0 (Golparvar, Kästner & Thullner, 2024)** combines OpenFOAM-based multiphase/multicomponent flow with the Biogeochemical Reaction Network Simulator (BRNS), including pore-scale geometry from micro-CT images. The paper compares concentration profiles with analytical solutions in a benchmark. Its public source repository states it was developed around OpenFOAM 4.0 and uses BRNS shared objects; the repository advertises GPL-2.0.

Sources:
- Golparvar, A., Kästner, M., & Thullner, M. (2024). *P3D-BRNS v1.0.0: a three-dimensional, multiphase, multicomponent, pore-scale reactive transport modelling package for simulating biogeochemical processes in subsurface environments*. Geoscientific Model Development 17, 881–900. https://doi.org/10.5194/gmd-17-881-2024
- Source repository and GPL-2.0 licence: https://github.com/amirgolp/P3D-BRNS
- Archived code/data: https://doi.org/10.5281/zenodo.6301317

**What Seedrift should take from this comparison:**

| Reference | Strongest transferable lesson | Why not port it wholesale |
|---|---|---|
| BioReactPy | Clearly coupled local flow, reactive transport, biomass and nutrient-growth contracts; benchmark each coupled process | It is a scientific Python/continuum solver, not a game runtime or Godot module |
| P3D-BRNS | Explicit multiphase domains, pore geometry, reaction networks and analytical benchmark validation | OpenFOAM/BRNS toolchain and pore-scale 3D resolution are far beyond the current game slice; GPL-2.0 terms also require licence review |
| CompLaB | Modular flow/transport/metabolism plus offline FBA and error-audited surrogates | Lattice-Boltzmann and genome-scale metabolic simulation are unnecessary for the first patch proof |

The useful convergence is architectural: separate environment/transport, chemistry, biomass response and geometric change; define units and exchange fluxes; validate conservation and benchmark cases; replace expensive calculations with surrogates only after measuring long-horizon error. The three projects are not evidence that a comparable fully coupled model is affordable at planetary scale in a consumer game.

**Licensing rule:** the repository licence label is not a permission to copy a whole codebase into Seedrift without examining the exact licence file, dependencies, data provenance and distribution obligations. BioReactPy's MIT licence and P3D-BRNS's GPL-2.0 licence are materially different. For Seedrift, cite the science and design an independent implementation unless a deliberate dependency/licence review approves code reuse.

### Maintenance-energy calibration is organism- and condition-dependent

Hunt et al. (2022) experimentally combined microcalorimetry and thermodynamic modeling to estimate microbial maintenance-energy costs. Their model described temperature-dependent energy consumption and biomass yield, including increasing non-growth-associated maintenance at higher temperatures for the studied *Desulfovibrio alaskensis* G20 strain.

Source:
- Hunt, K.A., von Netzer, F., Gorman-Lewis, D., & Stahl, D.A. (2022). *Microbial maintenance energy quantified and modeled with microcalorimetry*. Biotechnology and Bioengineering 119(9), 2413–2422. https://doi.org/10.1002/bit.28155

This result supports a major future refinement: the current scalar `maintenance_kj_per_biomass_c_mol_day` is a caller-provided model parameter, not a universal constant. A calibrated species/pathway model may need to depend on temperature, growth state, substrate availability, and organism-specific physiology. The result is specific to the studied organism and conditions; it must not be copied directly as a Kharon biological rate.

### Thermodynamic constraints can shape slow-growing community structure

A 2023 study developed a microbial consumer–resource model with energetic and thermodynamic constraints on connected metabolic reactions to investigate slow-growing communities near thermodynamic equilibrium. It reinforces that competition and cross-feeding should eventually depend on shared substrate/product pools and reaction feasibility, rather than arbitrary species growth bonuses.

Source:
- *Functional convergence in slow-growing microbial communities arises from thermodynamic constraints* (2023), The ISME Journal. https://pmc.ncbi.nlm.nih.gov/articles/PMC10432562/

This is a future patch-network/consumer-resource direction, not a reason to add many organism agents to the current prototype. Begin with deterministic resource-pool exchanges, then add a limited cohort model if the simpler representation cannot reproduce the behavior under study.

## 10. References

1. McCollom, T.M. & Shock, E.L. (1997). *Geochemical constraints on chemolithoautotrophic metabolism by microorganisms in seafloor hydrothermal systems*. https://doi.org/10.1016/S0016-7037(97)00241-X
2. Dick, G.J. (2019). *The microbiomes of deep-sea hydrothermal vents: distributed globally, shaped locally*. https://doi.org/10.1038/s41579-019-0160-2
3. Amend, J.P. & LaRowe, D.E. (2019). *Minireview: demystifying microbial reaction energetics*. https://doi.org/10.1111/1462-2920.14778
4. Hoehler, T.M. & Jørgensen, B.B. (2013). *Microbial life under extreme energy limitation*. https://doi.org/10.1038/nrmicro2939
5. Lever, M.A. et al. (2015). *Life under extreme energy limitation: a synthesis of laboratory- and field-based investigations*. https://doi.org/10.1093/femsre/fuv020
6. Lu, G.-S. et al. (2020). *Bioenergetic characterization of a shallow-sea hydrothermal vent system: Milos Island, Greece*. PLoS ONE 15(6):e0234175. https://doi.org/10.1371/journal.pone.0234175
7. Nixon, S.L., Bonsall, E. & Cockell, C.S. (2022). *Limitations of microbial iron reduction under extreme conditions*. FEMS Microbiology Reviews 46(6):fuac033. https://doi.org/10.1093/femsre/fuac033
8. Hall, S.R. (2009). *Stoichiometrically Explicit Food Webs: Feedbacks between Resource Supply, Elemental Constraints, and Species Diversity*. Annual Review of Ecology, Evolution, and Systematics 40:503–528. https://doi.org/10.1146/annurev.ecolsys.39.110707.173518
9. Calabrese, S. et al. (2021). *Energetic scaling in microbial growth*. Proceedings of the National Academy of Sciences 118(47):e2107668118. https://doi.org/10.1073/pnas.2107668118
10. Jung, H., Song, H.-S. & Meile, C. (2023). *CompLaB v1.0: a scalable pore-scale model for flow, biogeochemistry, microbial metabolism, and biofilm dynamics*. https://doi.org/10.5194/gmd-16-1683-2023
11. Starnoni, M., Dawi, M.A. & Sánchez-Vila, X. (2024). *BioReactPy: An open-source software for simulation of microbial-mediated reactive processes in porous media*. https://doi.org/10.1016/j.acags.2024.100166
12. Golparvar, A., Kästner, M. & Thullner, M. (2024). *P3D-BRNS v1.0.0: a three-dimensional, multiphase, multicomponent, pore-scale reactive transport modelling package*. https://doi.org/10.5194/gmd-17-881-2024
13. Hunt, K.A. et al. (2022). *Microbial maintenance energy quantified and modeled with microcalorimetry*. https://doi.org/10.1002/bit.28155
14. *Functional convergence in slow-growing microbial communities arises from thermodynamic constraints* (2023). https://pmc.ncbi.nlm.nih.gov/articles/PMC10432562/
15. Dick, J.M. (CHNOSZ). *Thermodynamic Calculations and Diagrams for Geochemistry*, CRAN version 2.3.0 (2026-08-31). https://doi.org/10.32614/CRAN.package.CHNOSZ
16. Alcántara, R. et al. (2012). *Rhea—a manually curated resource of biochemical reactions*. Nucleic Acids Research 40(D1):D754–D760. https://doi.org/10.1093/nar/gkr1126
17. Bansal, P. et al. (2022). *Rhea, the reaction knowledgebase in 2022*. Nucleic Acids Research 50(D1):D693–D700. https://doi.org/10.1093/nar/gkab1016
18. Henry, C.S., Broadbelt, L.J. & Hatzimanikatis, V. (2007). *Thermodynamics-Based Metabolic Flux Analysis*. Biophysical Journal 92(5):1792–1805. https://doi.org/10.1529/biophysj.106.093138
19. Hoppe, A., Hoffmann, S. & Holzhütter, H.-G. (2007). *Including metabolite concentrations into flux balance analysis: thermodynamic realizability as a constraint on flux distributions*. BMC Systems Biology 1:23. https://doi.org/10.1186/1752-0509-1-23
20. Peres, S. & Fromion, V. (2020). *Thermodynamic Approaches in Flux Analysis*. Methods in Molecular Biology 2088:359–367. https://doi.org/10.1007/978-1-0716-0159-4_17
21. Rhea. *Reaction Knowledgebase*, release 143 (2026-11-04). https://www.rhea-db.org/

Software, source-data and licensing references:
- CHNOSZ 2.3.0 package description and GPL-3 licence: https://cran.r-project.org/package=CHNOSZ
- BioReactPy source repository: https://github.com/upc-ghs/bioreactpy
- BioReactPy exact MIT licence file: https://github.com/upc-ghs/bioreactpy/blob/main/LICENSE
- BioReactPy reproducible scripts/data archive: https://doi.org/10.5281/zenodo.11035052
- P3D-BRNS source repository: https://github.com/amirgolp/P3D-BRNS
- P3D-BRNS exact GNU GPL version 2 licence file: https://github.com/amirgolp/P3D-BRNS/blob/main/LICENSE
- P3D-BRNS archived code/data: https://doi.org/10.5281/zenodo.6301317
- Rhea release 143 statistics (19,005 reactions and 15,555 unique reaction participants): https://www.rhea-db.org/statistics
- Rhea reaction-download formats and release archive information: https://www.rhea-db.org/help/download
- Rhea database licence (CC BY 4.0) and citation requirements: https://pubchem.ncbi.nlm.nih.gov/source/Rhea%20-%20annotated%20reactions%20database
- USPTO Patent Public Search: https://www.uspto.gov/patents/search/patent-public-search/

## 11. Evidence boundary

- **Research-supported:** chemical disequilibrium can support primary production; actual reaction energetics depend on local composition and conditions; theoretical thermodynamic opportunity does not prove biological occupancy; energy limitation affects microbial maintenance and growth; biomass production is constrained by matter as well as energy.
- **Game abstraction:** patch pools, one limiting nutrient, configured biomass-specific growth and catabolic rates, exponential starvation loss, and an effective energy-capture fraction.
- **Code present on prototype branch:** data-only interval model, independent elemental/charge-balance and inventory-application helper, and two dedicated headless test scripts.
- **Latest verified focused Godot 4.3 CI:** [run 43259474098](https://github.com/RamProjector/SRGG/actions/runs/43259474098) passed 2,479 habitat-model checks and 49 reaction-stoichiometry checks (**2,528 total assertions**). The test set includes biomass-scaled rate limits, 100 repeated quarter-day intervals, 100 deterministic randomized valid cases, and proportional inventory-tolerance clamping.
- **Full project import/Linux export:** latest-head [run 43260743011](https://github.com/RamProjector/SRGG/actions/runs/43260743011) completed successfully and produced [Linux artifact 13963722772](https://github.com/RamProjector/SRGG/actions/runs/43260743011/artifacts/13963722772). Its import log still has two loop_test.gd arity parse errors (covered by PR #90), four Warden animation resource parse errors (covered by PR #91), and eight Dummy RenderingServer null-mesh messages. The errors are not suppressed by reporting the export as successful.
- **Not yet established:** integration of stoichiometry into the patch-growth model, a Kharon-specific reaction network, actual Kharon energy fluxes, condition-aware ΔG calculation, full geochemical speciation, population/ecosystem behavior, player-facing integration, combined import/export after PR #90 and #91 integration, or performance on target hardware.
