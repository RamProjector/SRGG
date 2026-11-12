# 44. Eco-Evolutionary Reference Implementations and Artificial-Life Patent Prior Art

**Status:** Source and patent landscape review, accessed 2026-11-12. No third-party code copied; no implementation adopted.
**Purpose:** Identify inspectable ecological simulators and relevant patent disclosures, compare their actual scope/licensing, and derive safe Seedrift experiments.

## 1. Findings at a glance

Three useful reference classes emerged:

1. **Scientific eco-evolutionary models** such as EcoSim and MetaIBM demonstrate population, trait, patch, disturbance and evolutionary processes. They are research tools, not drop-in game engines.
2. **Small artificial-life projects** such as līlā and Connor Brooks' EcoSim demonstrate readable trait-driven or energy-limited creature loops. They are prototypes, not peer-reviewed evidence.
3. **Patent prior art** includes two-mode high-/low-fidelity creature simulation and video games with simulated evolution. These documents matter for prior-art awareness and counsel review; they do not grant implementation permission.

The most important technical pattern is consistent with document 43: represent large populations cheaply, then promote only selected individuals/events into detailed simulation.

## 2. Open-source and public research implementations

### 2.1 EcoSim-Default — individual-based evolving predator/prey simulation

Repository: https://github.com/EcoSimIBM/EcoSim-Default

The project describes itself as an individual-based evolving predator-prey ecosystem simulation. It includes parameterized runs and save/restore checkpoints and refers to an ODD (Overview, Design concepts, Details) model description. Its repository declares GPL-3.0.

**Useful Seedrift lessons:**
- make model assumptions explicit in an ODD-style description;
- separate parameter sets from code;
- support reproducible start and restore;
- test predator/prey feedback and evolutionary outcomes with controlled parameters.

**Limitations:** This is a research simulator, not a production open-world engine or a Godot module. Its current public repository should be inspected at the exact revision before adapting any code. GPL-3.0 obligations require a deliberate compatibility/licensing decision before copying or linking source into a proprietary/commercial distribution. This document recommends studying the design and tests, not copying implementation.

### 2.2 MetaIBM — multi-scale metacommunity individual-based model

Repository: https://github.com/JianhaoLin1228/MetaIBM

The current README describes a hierarchy of individual, habitat, patch, metacommunity and simulator. Version 3.4.3 includes a tutorial exploring alternative stable states, disturbance, propagule supply, mutation, reproduction mode, and environmental change; it uses repeated parameter combinations and records species/phenotype distributions over time.

**Useful Seedrift lessons:**
- spatial hierarchy can be explicit in the data model;
- local habitats can be nested inside patches and regional communities;
- environmental change and propagule supply can alter the outcome;
- parameter sweeps are essential because a single run is not enough to establish a general result;
- preserve output tables and logs so model behavior can be compared.

**Licensing warning:** the repository's LICENSE.md states academic, educational and non-commercial research use only; commercial use requires a separate written license. Do not incorporate MetaIBM code into Seedrift or use it in a commercial pipeline without separate permission. Conceptual study and citation are distinct from copying code.

### 2.3 līlā — trait-defined ecosystem engine

Repository: https://github.com/hellolifeforms/lila

The public README describes a Python ecosystem engine with species represented as functional trait vectors, derived parameters, resource/energy dynamics, predator-prey interactions, soil nutrients, water depletion, dormancy, recovery and event telemetry. It also describes a Godot 3D client, while the core model runs separately from the visualization clients. The repository declares Apache-2.0.

**Useful Seedrift experiments:**
- test a trait-definition layer separate from actor presentation;
- derive locomotion/energy/interaction parameters from validated trait relationships;
- keep ecological simulation separate from the 3D client;
- use structured event logs and deterministic replay;
- compare model tick rate with client rendering rate.

**Evidence boundary:** repository README claims are not independent benchmark results or peer-reviewed ecological validation. Inspect source, tests, releases and model equations before relying on a behavior. The README's "emergence" wording must not be treated as proof of real biology.

### 2.4 Connor Brooks' EcoSim — energy-limited artificial life

Repository: https://github.com/connor-brooks/ecosim

The README describes agents that lose energy through movement, gain energy through consumption, die below a threshold and reproduce by splitting above a threshold, with possible mutation of behavioral/genetic traits such as metabolic rate, vision range, reproduction rate, diet and flocking.

**Useful Seedrift lessons:**
- energy must be a conserved/limited budget within the model;
- reproduction should depend on acquired reserves;
- mutation and selection can be made observable over generations;
- small artificial-life models are useful for falsifying runaway population assumptions.

**Limitations:** it is a simplified 2D artificial-life prototype. Its README is not a scientific validation of the model or a biological prediction. Confirm the repository's exact license before reusing any source; this research pass does not establish permission to copy it.

### 2.5 HexSim — spatially explicit life-history and genetics model

Project: https://www.hexsim.net/

The project describes a spatially explicit individual-based simulator for multi-species population viability, interactions, disturbance, landscape connectivity, disease, competition, predation and landscape genetics. Its principal citation is Schumaker & Brookes (2018), *HexSim: a modeling environment for ecology and conservation*, Landscape Ecology 33:197–211.

**Useful Seedrift lessons:**
- spatial connectivity and life history must be modeled together;
- disturbance and population viability can be tested as controlled scenarios;
- genetics is a distinct submodel rather than a decorative random trait generator.

**Licensing warning:** the project website says HexSim is not licensed and is available free of charge. "Free" does not mean open-source or permission to redistribute, modify or embed. Treat it as a research/reference tool; do not copy code or assets without explicit permission.

### 2.6 Comparative assessment

| Reference | Main strength | Seedrift transfer | Reuse caution |
|---|---|---|---|
| EcoSim-Default | Individual predator/prey evolution; checkpoints | ODD, parameterized experiments, restore | GPL-3.0; do not copy casually |
| MetaIBM | Individual → habitat → patch → metacommunity | Spatial hierarchy, parameter sweeps | Non-commercial research license |
| līlā | Trait vectors, resources, separate clients, event telemetry | Data-driven species traits, model/client separation | Apache-2.0; still inspect code and validate claims |
| Connor Brooks EcoSim | Simple energy/mutation/reproduction loop | Minimal falsification prototype | Verify exact license before reuse |
| HexSim | Spatial life history, genetics, connectivity | Research comparison for patch/population behavior | No license; free access is not source reuse permission |

## 3. Patent prior-art review

**Important:** this is a technical landscape note, not a legal opinion, freedom-to-operate analysis, or claim construction. Google Patents status labels are not legal conclusions. Verify family members, prosecution history, current status and enforceable claims in official registers before commercialization.

### 3.1 Two-mode creature simulation — low fidelity at scale, high fidelity for important events

- GB2393803A, *Two mode creature simulation* (published 2004-04-07; priority 2002-10-01): https://patents.google.com/patent/GB2393803A/en
- US20040133354A1, same title/family (published 2004-07-08): https://patents.google.com/patent/US20040133354A1/en

The disclosures describe a large low-fidelity simulation for many creatures and a smaller high-fidelity simulation invoked when a creature experiences an event that the coarse model cannot represent adequately, such as mating, eating, fighting, sensing, reproducing or entering a new terrain type. The high-fidelity result can update parameters used by the low-fidelity model. The US application page labels the application abandoned; the GB page labels the application withdrawn. These statuses do not settle every family member or other jurisdiction.

**Seedrift relevance:** this is closely related to the general multi-resolution pattern in documents 12, 23, 25 and 43. It is prior art to study, not a green light. Use independent design reasoning, examine exact claims and family history, and obtain counsel review if a commercial product could overlap.

### 3.2 Video game with simulated evolution

- US7789758B2, *Video game with simulated evolution* (granted 2010-09-07; Google Patents currently labels it active, adjusted expiration 2028-10-25): https://patents.google.com/patent/US7789758B2/en
- Related publication US20110053693A1: https://patents.google.com/patent/US20110053693A1/en

The disclosure discusses game content, player interaction and simulated biological/social evolution, including trait changes and inheritance in embodiments. The related US20110053693A1 application is labelled abandoned, but US7789758B2 is a separate granted patent page currently labelled active. Do not confuse the status of the abandoned application with the granted patent.

**Seedrift relevance:** evolutionary game mechanics and player-facing evolution are known prior-art areas. A broad concept such as creatures inheriting traits is not enough to determine infringement or non-infringement. Exact independent claims, prosecution history, claim construction, jurisdiction and implementation details matter. Do not copy patent drawings/text/code.

### 3.3 Virtual creature breeding system

- JP2000296272A, *Simulation system for breeding virtual creatures* (published 2000-10-24; priority 1997-02-19): https://patents.google.com/patent/JP2000296272A/en

This Japanese publication is a further prior-art lead concerning virtual creature breeding/growth. Google Patents labels the legal status pending; this is an assumption by the service and must be verified through J-PlatPat or another official register. Review the Japanese claims and family before drawing conclusions.

### 3.4 Digital-twin ecosystem simulation

- FR3138716A1, *Method for simulating an ecosystem based on a digital twin and a virtual population* (published 2024-02-09; priority 2022-08-03): https://patents.google.com/patent/FR3138716A1/en
- PCT family application WO2024028252A1 is listed in its priority/family information.

The disclosure concerns an ecosystem model tied to a digital twin and virtual population. Google Patents labels the French application withdrawn; family members and PCT/national phase status require independent verification. It is relevant to virtual population and ecosystem-model prior art, but it is not scientific proof that the disclosed method accurately models ecosystems.

### 3.5 Patent classification lead

The USPTO/CPC G06N3/004 and G06N3/006 classifications explicitly cover artificial-life and simulated virtual individual/collective life-form computing arrangements. They provide useful search vocabulary for future prior-art searches.

USPTO CPC definition: https://www.uspto.gov/web/patents/classification/cpc/pdf/cpc-definition-G06N.pdf

### 3.6 Patent review protocol

For each record:
- distinguish publication number from grant number;
- record priority, filing, publication and grant dates;
- identify all family members and jurisdictions;
- inspect independent and dependent claims, not only the abstract;
- review prosecution events and official legal registers;
- record status review date and source;
- distinguish abandoned application from a separate granted family member;
- do not infer freedom to operate from an expired/withdrawn/abandoned label;
- obtain qualified counsel's FTO opinion before commercialization.

## 4. What Seedrift should prototype independently

The reference projects suggest a disciplined experiment sequence, not a wholesale engine rewrite:

1. **Reference model:** implement a small, standalone, deterministic population model outside the live scene.
2. **Resource closure:** verify that growth and reproduction cannot exceed accounted energy/material supply.
3. **Patch hierarchy:** individual → habitat patch → metapopulation, with stable IDs and explicit transfers.
4. **Trait compiler:** derive a few species parameters from a small, documented trait vector; compare derived values to authored baselines.
5. **Event log:** record births, deaths, resource depletion, migration, disturbance and lineage changes in deterministic order.
6. **Parameter sweeps:** vary resource renewal, mutation, dispersal, reproductive mode and disturbance; run replicates and summarize outcome distributions.
7. **Coarse/fine comparison:** compare aggregate predictions to detailed individual simulation for the same small scenario.
8. **Godot integration only after validation:** then expose aggregate state to the game and promote nearby organisms to visual/physics actors.

Do not use a machine-learning model to invent authoritative genetics or ecology. If ML is ever tested for behavior, it must be bounded by physiology, energy, habitat and deterministic validation contracts.

## 5. Recommended source roles

| Evidence type | Use it for | Do not use it for |
|---|---|---|
| Peer-reviewed ecology/evolution | Model assumptions, limits and mechanisms | Claiming a fictional species is real |
| Public simulator source | Inspectable architecture and experiments | Assuming results are biologically valid |
| Modder/community project | Engineering patterns and performance hypotheses | Unverified benchmarks or scientific claims |
| Patent publication | Prior-art awareness and claim research | Permission to implement or proof of scientific validity |
| License file | Permission/obligations for source reuse | Permission to reuse unrelated assets or trademarks |

## 6. References and inspected resources

1. EcoSim-Default source and GPL-3.0 license: https://github.com/EcoSimIBM/EcoSim-Default
2. MetaIBM source and non-commercial research license: https://github.com/JianhaoLin1228/MetaIBM
3. līlā source and Apache-2.0 license: https://github.com/hellolifeforms/lila
4. Connor Brooks EcoSim: https://github.com/connor-brooks/ecosim
5. HexSim project and principal citation: https://www.hexsim.net/
6. GB2393803A, Two mode creature simulation: https://patents.google.com/patent/GB2393803A/en
7. US20040133354A1, Two mode creature simulation: https://patents.google.com/patent/US20040133354A1/en
8. US7789758B2, Video game with simulated evolution: https://patents.google.com/patent/US7789758B2/en
9. US20110053693A1, Video game with simulated evolution (related application): https://patents.google.com/patent/US20110053693A1/en
10. JP2000296272A, Simulation system for breeding virtual creatures: https://patents.google.com/patent/JP2000296272A/en
11. FR3138716A1, Digital-twin ecosystem simulation: https://patents.google.com/patent/FR3138716A1/en
12. USPTO CPC G06N definition: https://www.uspto.gov/web/patents/classification/cpc/pdf/cpc-definition-G06N.pdf

## 7. Conclusion

The strongest independent engineering direction for Seedrift is not to simulate every creature in full fidelity. It is to maintain a coherent ecological ledger, use compact population/patch models for distant regions, and spend expensive detailed simulation on nearby organisms and consequential events.

Open-source projects provide useful patterns and test ideas, but their licenses differ materially. Patent publications show relevant prior art, including a granted US simulated-evolution patent currently labelled active. Both source reuse and commercialization require deliberate legal review.
