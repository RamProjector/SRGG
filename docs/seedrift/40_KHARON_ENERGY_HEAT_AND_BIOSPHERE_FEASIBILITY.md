# 40. Kharon Energy, Heat, and Biosphere Feasibility Research

**Status:** RESEARCH + PROPOSED model options; no new world-bible canon is approved by this document.  
**Research date:** 2026-11-12.  
**Engine target:** Godot 4.3, Compatibility renderer.  
**Canon authority:** `docs/narrative/world_bible.md`.

## 1. Why this research exists

Kharon is not an ordinary Earth-like planet with its sunlight removed. The world bible defines it as a rogue planet with no sun, an active interior, a bioluminescent biosphere, and a four-minute pulse. The biosphere's accumulated light illuminates the world; light is also communication and the Chorus's language.

That premise creates a coupled physical and biological feasibility problem:

1. What maintains liquid water and tolerable temperatures without stellar input?
2. What supplies usable free energy to primary producers?
3. How are electron donors and acceptors replenished and brought into contact?
4. How much energy can the biosphere spend on light production?
5. How does light travel through Kharon's atmosphere, water, caves, fog, and mineral structures?
6. What does the four-minute pulse physically change, and what does it merely signal?

This document does not attempt to prove Kharon could exist. It identifies published analogues, constraints, calculable budgets, and canon decisions needed to make the fictional world internally coherent.

## 2. Canon constraints and evidence labels

### Approved canon to preserve

- Kharon is a rogue planet with no present sun.
- Its interior is active and provides internal warmth.
- Its biosphere is bioluminescent; light is meaningful communication, not decorative emissive material.
- The four-minute pulse is the bright/dim cycle.
- Kharon is a seamless closed sphere.
- The Chorus is the distributed intelligence of the biosphere; the Relay carries signals.
- Samples are fragments of the Chorus's memory.

### Evidence labels used here

- **Established Earth observation:** directly supported for Earth organisms or geophysics.
- **Supported physical analogue:** a model or observed analogue makes the mechanism plausible under stated conditions.
- **Emerging / uncertain:** active research or incomplete empirical constraints.
- **Speculative Kharon mechanism:** fictional implementation proposal, not a scientific discovery.
- **Game abstraction:** deliberate reduction for runtime and gameplay.

Do not turn a supported analogue into a claim that Kharon is physically confirmed.

## 3. Rogue-planet habitability: what published models actually allow

### 3.1 Subsurface ocean route

Abbot and Switzer's 2011 *The Steppenwolf* proposal examines a free-floating planet that retains a liquid ocean beneath insulating ice, warmed by geothermal heat. The modeled conditions depend strongly on planetary mass, water inventory, and insulating ice/atmosphere. This supports a plausible **subsurface ocean and hydrothermal biosphere**, not automatically a temperate, exposed global surface.

Reference: Abbot, D. S. & Switzer, E. R. (2011), *The Steppenwolf: A Proposal for a Habitable Planet in Interstellar Space*, The Astrophysical Journal Letters 735, L27. https://doi.org/10.1088/2041-8205/735/2/L27

### 3.2 Dense hydrogen-atmosphere route

Stevenson (1999) proposed that a sufficiently massive rogue planet retaining a very thick molecular-hydrogen atmosphere could trap internal heat through pressure-induced far-infrared opacity. The paper discusses basal pressures of roughly 10^2–10^4 bar in its scenario and the possibility of surface liquid water despite the absence of a star.

This is an important physical analogue, but it has major world-design consequences: atmospheric composition and pressure become defining properties; human exploration would require an appropriately engineered suit or habitat; fluid properties, sound, visibility, weather, and material strength would differ from Earth.

Reference: Stevenson, D. J. (1999), *Life-sustaining planets in interstellar space?*, Nature 400, 32. https://doi.org/10.1038/21811

### 3.3 Newer free-floating-system result — do not misapply it

A 2026 study modeled **tidally heated exomoons orbiting free-floating planets**, finding that hydrogen-dominated atmospheres could retain surface liquid-water conditions for modeled intervals up to 4.3 Gyr under some assumptions. Its tidal heating mechanism depends on a moon and orbital dynamics.

Reference: *Habitability of tidally heated H2-dominated exomoons around free-floating planets* (2026), Monthly Notices of the Royal Astronomical Society 548, stag243. https://doi.org/10.1093/mnras/stag243

This result must not be used as evidence that Kharon itself is tidally heated. The world bible does not establish a companion moon or ongoing tidal driver. Adding one would be a canon decision.

### 3.4 Kharon model options

| Model option | What it supports | Main difficulty | Canon impact |
|---|---|---|---|
| Ice-covered ocean + hydrothermal systems | Strongest conservative basis for persistent subsurface water and chemosynthetic microbial life | Does not alone explain a broadly inhabited, luminous surface | Requires surface ecosystems to cluster around vents, fissures, exposed water, and connected refugia |
| Very thick insulating atmosphere | Could support exposed liquid water under special modeled conditions | Extreme pressure/composition and atmospheric evolution need specification | Major environmental and player-suit implications |
| Tidal heating from companion | Can provide additional internal energy | No companion or tidal mechanism is currently established | Requires explicit canon approval |
| Hybrid: subsurface ocean, thick local/planetary atmosphere, geothermal hotspots | Allows regional variation and multiple habitat types | More parameters and interactions to validate | Likely the most flexible design, but still a proposal |

**Recommendation:** retain the subsurface ocean / hydrothermal route as the conservative scientific foundation. Treat exposed liquid water and widespread surface productivity as unresolved until Kharon's pressure, atmospheric composition, and heat budget are defined. A hybrid may ultimately fit the twelve biomes best, but it needs a quantitative parameter ledger.

## 4. Heat is not the same thing as biological energy

A geothermal gradient is not automatically food.

Chemosynthetic primary producers obtain energy from chemical disequilibria: a usable electron donor and electron acceptor must be available, and their reaction must release enough free energy under local conditions. Hydrothermal vent ecosystems demonstrate that microorganisms can exploit reduced hydrothermal fluids reacting with oxidized seawater; these microbial communities are connected to geology, fluid chemistry, symbiosis, and larger food webs.

Key reference: Dick, G. J. (2019), *The microbiomes of deep-sea hydrothermal vents: distributed globally, shaped locally*, Nature Reviews Microbiology 17, 271–283. https://doi.org/10.1038/s41579-019-0160-2

Additional energy-yield analysis: Lu, G.-S., LaRowe, D. E. & Amend, J. P. (2021), *Bioenergetic potentials in terrestrial, shallow-sea and deep-sea hydrothermal systems*, Chemical Geology 583, 120449. https://doi.org/10.1016/j.chemgeo.2021.120449

### 4.1 Required metabolic bookkeeping

Every Kharon primary-production pathway must declare:

- electron donor;
- electron acceptor;
- carbon or structural feedstock;
- nutrient requirements (including limiting N, P, S, Fe or equivalents);
- energy yield assumption under specified temperature, pressure, pH, and concentrations;
- waste products;
- regeneration/source of donor and acceptor;
- transport path and rate;
- spatial and temporal limits.

Do not simply label a hot spring, glowing mineral, or warm cave as a food source. Heat may drive circulation, but organisms still need usable chemical free energy and material inputs.

### 4.2 Candidate spatial energy architecture

A coherent Kharon energy map could include:

1. **Deep hydrothermal sources:** reduced compounds enter water from water-rock reactions and geothermal circulation.
2. **Oxidant-bearing interfaces:** oxidants or alternative electron acceptors arrive through distinct geological, atmospheric, or hydrological pathways. Their origin is an unresolved parameter, not something to assume.
3. **Chemolithotrophic microbial communities:** primary production occurs where the chemical gradients overlap.
4. **Biofilms, mats, symbioses, and detrital pathways:** energy and biomass move into larger organisms.
5. **Consumers and decomposers:** animals consume producers/other consumers; decomposers return nutrients to reservoirs, while energy is dissipated as heat.
6. **Geological renewal:** volcanism, tectonics, fluid circulation, weathering, and sediment movement renew or redistribute chemical gradients.

This naturally creates ecological hotspots rather than uniform productivity across the sphere.

## 5. Bioluminescence needs an energy and material budget

Earth bioluminescence is produced by chemical reactions, often involving a light-emitting substrate and catalyst; different systems use different chemistry, emit different wavelengths, and have different biological controls. It can function in defense, prey attraction, camouflage, and intraspecific communication.

Useful references:

- Duchatelet, L. & Dupont, S. (2025 collection; first published 2024), *Marine eukaryote bioluminescence: a review of species and their functional biology*, Marine Life Science & Technology 7, 366–381. https://doi.org/10.1007/s42995-024-00250-0
- Collins, S. B. & Bracken-Grissom, H. D. (2024), *The language of light: a review of bioluminescence in deep-sea decapod shrimps*, Biological Reviews 99, 1806–1830. https://doi.org/10.1111/brv.13093
- Oakley, T. H. (2025), *Visual information in the dark: Bioluminescence and perceptual design through evolution*, Functional Ecology 39, 2611–2625. https://doi.org/10.1111/1365-2435.70106
- Syed, A. J. & Anderson, J. C. (2021), *Applications of bioluminescence in biotechnology and beyond*, Chemical Society Reviews 50, 5668–5705. https://doi.org/10.1039/D0CS01492C

The 2021 review reports a maximum quantum yield of about 41% for firefly luciferase under a particular measured condition, while many other systems are lower or incompletely characterized. This is not a universal efficiency for all bioluminescence.

### 5.1 Design consequences

For every luminous lineage, specify:

- light chemistry and required substrate/cofactor/oxidant (or explicitly fictional equivalent);
- whether the light is produced internally or by symbionts;
- emission spectrum and tissue/organ structure;
- intensity, pulse duration, duty cycle, and recovery time;
- energetic and material cost;
- whether light production is reduced during starvation, stress, growth, or reproduction;
- signal range and attenuation in each medium;
- predator eavesdropping and counter-signaling risks.

Because the world bible says every living thing glows, the design need not make every organism equally bright. It can distinguish dim constitutive glow, short defensive flashes, reproductive displays, warning signals, and high-cost long-distance communication. This retains the canon while giving light a real ecological cost and function.

### 5.2 First-order illumination estimate (illustrative only)

This calculation tests the scale of the world-bible statement that accumulated biological glow makes Kharon visible.

Assume, solely for an order-of-magnitude comparison:

- Earth-sized spherical surface: radius (R = 6.371 	imes 10^6) m;
- area (A = 4pi R^2 approx 5.10 	imes 10^{14}) m²;
- spatially uniform target illuminance (E);
- ideal monochromatic 555 nm light, whose photopic luminous efficacy is 683 lm/W;
- no atmospheric absorption, scattering loss, shading, or optical inefficiency.

Then:

[
Phi_v = E A, qquad P_{optical,min} = rac{E A}{683}
]

| Assumed global illuminance | Ideal emitted optical power |
|---:|---:|
| 0.01 lux | about 7.5 GW |
| 0.1 lux | about 75 GW |
| 1 lux | about 0.75 TW |

Davies & Davies estimate Earth's total surface heat loss at 47 ± 2 TW. Comparing the ideal optical numbers to Earth's heat loss gives approximately 0.016%, 0.16%, and 1.6%, respectively. At an illustrative 10% conversion of metabolic chemical energy into emitted light, the corresponding chemical input would be ten times the optical output.

**Interpretation limits:** this is not a Kharon power estimate. Earth's geothermal heat is not all biologically accessible, heat cannot be converted directly into useful metabolism without chemical disequilibrium, and Kharon's radius, heat flux, spectrum, atmosphere, efficiency, and illumination target are unknown. Lux is also a human photopic measure; the player's visual equipment and Kharon's sensory systems may respond differently to cyan, violet, or amber spectra. The calculation only demonstrates that planet-wide ambient glow needs an explicit energy budget; it cannot be treated as free decoration.

Geophysical comparison source: Davies, J. H. & Davies, D. R. (2010), *Earth's surface heat flux*, Solid Earth 1, 5–24. https://doi.org/10.5194/se-1-5-2010

## 6. The four-minute pulse: separate heat, light, behavior, and signal

The world bible describes the core brightening and dimming every four minutes. A deep interior cannot ordinarily conduct a planet-wide surface temperature wave on a 240-second cycle. The pulse should therefore not automatically drive large thermal swings.

Keep four channels separate:

| Channel | Initial treatment |
|---|---|
| Deep geothermal heat | Slowly varying baseline |
| Surface temperature | Changes only through a separately modeled physical process |
| Biological emission | Can synchronize or modulate with the 240-second pulse |
| Chorus / Relay information | Can encode phase, urgency, or state through light patterns |

**Speculative Kharon mechanism:** a core-linked geophysical or bioelectrical signal is transmitted through the Relay / biosphere and synchronizes organismal light emission. This could make the planet appear to breathe without claiming that the whole crust heats and cools every four minutes. The exact physical carrier remains unresolved and requires canon approval.

The game can make the pulse meaningful through behavior: some species forage during dim phases, others signal or reproduce during bright phases, while predators exploit the increased visibility. But these should be species-specific, not a universal day/night switch.

## 7. Atmosphere and light transport are coupled to ecology

A luminous planet needs a defined optical environment. Atmospheric composition, pressure, aerosols, water droplets, dust, ice crystals, and dissolved material determine whether light travels far, scatters, or is absorbed.

Required measurements/parameters:

- pressure, temperature, composition, and vertical density profile;
- wavelength-dependent absorption and scattering;
- aerosol/dust/cloud particle size and concentration;
- underwater absorption and backscatter;
- cave/mineral reflectance and transmission;
- local biological source intensity and spectrum.

This should feed both rendering and gameplay. A signal that is visible across an open plain may be unreadable in a fungal fog, underwater plume, or mineral-rich cave. Scanning should distinguish direct observation from an obscured or ambiguous signal.

Rendering must remain separate from the authoritative ecological signal model: a bloom shader can make a weak signal look bright, but it must not change what an organism can detect.

## 8. Consequences for the twelve biome identities

The biome names are existing canon/content identities; the mechanisms below are research questions and candidate interpretations, not approved facts.

| Biome | Energy / habitat question to resolve |
|---|---|
| Aurora Tundra | How do cold, ice, and low liquid-water availability constrain chemotrophic mats and mobile fauna? |
| Crystal Canopy | Are the crystals geological, biological, or mixed, and how do they transmit, scatter, or modulate light? |
| Fungal Wetland | What redox gradients, waterlogging, and decomposer pathways sustain the fungal network? |
| Tidewater Expanse | What drives currents/tides without a star or established moon, and what are the water chemistry and pressure? |
| Saltwind Dunes | What transports salts and nutrients, and how do osmotic stress and abrasion shape life? |
| Hollowroot Caverns | Which geothermal fluids, mineral interfaces, and chemical gradients supply the food web? |
| Bloomfields | What is the primary producer, where does its chemical energy originate, and what triggers synchronized blooms? |
| Relay Scar | Which habitat changes are natural, engineered, or Relay-related, and what is the biological energy cost of signals? |
| Twilight Ridge | What physical or biological mechanism produces this persistent low-light region on a sunless planet? |
| Ember Mire | What geothermal or chemical process supplies heat, and what prevents the wetland from sterilizing or drying? |
| Deepsea Shelf | What pressure, redox, nutrient, and hydrothermal conditions support its food web? |
| Crystal Grotto | What mineralization process forms the crystals, and do they modify light or chemistry in a measurable way? |

Important correction: ordinary Earth-like tides should not be assumed without an established gravitational driver. Kharon's Tidewater Expanse needs an approved mechanism—e.g., internal fluid oscillations, atmospheric forcing, resonance, or a companion body—before the word “tide” is interpreted literally.

## 9. Simulation and storage implications

The physics/chemistry research does not imply that Seedrift should simulate every atom. It implies that the game should preserve the correct conserved quantities and causal relationships at the scale relevant to gameplay.

### Recommended authoritative regional state

- geothermal heat-flux class and active vent sources;
- water/brine/ice reservoirs and phase state;
- redox donor/acceptor pools;
- limiting nutrient pools;
- producer biomass / primary-production rate;
- detrital organic matter and decomposer activity;
- luminous substrate reserve and emitted-light state;
- pulse phase and species-specific response;
- population cohorts and persistent ecological mutations.

Use coarse regional pools and reaction-rate approximations for distant areas. Expand to detailed chemical or organism states only for a local scan, specimen analysis, or a small experimental simulation. Store deterministic baseline parameters plus sparse persistent changes and periodic checkpoints; do not save every particle, photon, reaction, or frame.

A material-balance test should verify that a reaction consumes its inputs, produces declared outputs, and respects modeled energy bounds. A light-production test should debit the organism's chemical reserve and enforce a recovery/cooldown constraint. A regional energy test should reject net primary production that exceeds the declared available chemical energy after losses.

## 10. Required research experiments before canon lock

1. **Planet thermal model:** compare a subglacial-ocean case and a thick-atmosphere case using declared mass, radius, composition, pressure, heat sources, and heat transport.
2. **Geochemical map:** define at least two donor/acceptor pathways and show where both species can coexist and regenerate.
3. **Primary-production budget:** calculate energy available to each biome and bound total biomass/consumer demand.
4. **Bioluminescence budget:** choose a provisional visible-light target, spectrum, conversion efficiency, and duty cycle; estimate required chemical input and compare it with regional production.
5. **Pulse model:** simulate the 240-second signal independently from bulk thermal state; document its propagation, attenuation, and biological responses.
6. **Optical propagation test:** compare open air, fog, water, and cave/mineral environments at several wavelengths.
7. **Long-run ecological test:** confirm producer biomass, nutrient pools, consumers, and decomposers do not create matter/energy or drift without cause.

Do not lock planetary constants or a detailed biosphere until these experiments reveal which assumptions are mutually compatible.

## 11. Open canon decisions

- Is Kharon's main habitable water reservoir a global subglacial ocean, exposed surface water, or both?
- What are the atmospheric composition and surface pressure?
- What is the planet's radius, mass, gravity, age, and interior heat flux?
- Which redox donor/acceptor pairs power primary production?
- What replenishes oxidants in deep and surface habitats?
- How much of the surface biosphere is powered by geothermal chemistry versus stored/detrital resources?
- Is the Chorus's pulse a biological, geophysical, electromagnetic, or deliberately ambiguous phenomenon?
- Does the pulse alter only signaling/activity/light, or also any physical environmental variable?
- What physical process creates Tidewater Expanse's tides?
- What are the player suit's pressure, temperature, and atmospheric operating limits?

## 12. Research references

1. Stevenson, D. J. (1999). *Life-sustaining planets in interstellar space?* Nature 400, 32. https://doi.org/10.1038/21811
2. Abbot, D. S. & Switzer, E. R. (2011). *The Steppenwolf: A Proposal for a Habitable Planet in Interstellar Space.* ApJ Letters 735, L27. https://doi.org/10.1088/2041-8205/735/2/L27
3. *Constraints on the free-floating planets supporting aqueous life* (2011). Acta Astronautica 69, 788–808. https://doi.org/10.1016/j.actaastro.2011.06.001
4. *Habitability of tidally heated H2-dominated exomoons around free-floating planets* (2026). MNRAS 548, stag243. https://doi.org/10.1093/mnras/stag243
5. Davies, J. H. & Davies, D. R. (2010). *Earth's surface heat flux.* Solid Earth 1, 5–24. https://doi.org/10.5194/se-1-5-2010
6. Dick, G. J. (2019). *The microbiomes of deep-sea hydrothermal vents: distributed globally, shaped locally.* Nature Reviews Microbiology 17, 271–283. https://doi.org/10.1038/s41579-019-0160-2
7. Lu, G.-S., LaRowe, D. E. & Amend, J. P. (2021). *Bioenergetic potentials in terrestrial, shallow-sea and deep-sea hydrothermal systems.* Chemical Geology 583, 120449. https://doi.org/10.1016/j.chemgeo.2021.120449
8. Morono, Y. (2023). *Accessing the energy-limited and sparsely populated deep biosphere: achievements and ongoing challenges of available technologies.* Progress in Earth and Planetary Science 10, 18. https://doi.org/10.1186/s40645-023-00551-5
9. Duchatelet, L. & Dupont, S. (2025). *Marine eukaryote bioluminescence: a review of species and their functional biology.* Marine Life Science & Technology 7, 366–381. https://doi.org/10.1007/s42995-024-00250-0
10. Collins, S. B. & Bracken-Grissom, H. D. (2024). *The language of light: a review of bioluminescence in deep-sea decapod shrimps.* Biological Reviews 99, 1806–1830. https://doi.org/10.1111/brv.13093
11. Oakley, T. H. (2025). *Visual information in the dark: Bioluminescence and perceptual design through evolution.* Functional Ecology 39, 2611–2625. https://doi.org/10.1111/1365-2435.70106
12. Syed, A. J. & Anderson, J. C. (2021). *Applications of bioluminescence in biotechnology and beyond.* Chemical Society Reviews 50, 5668–5705. https://doi.org/10.1039/D0CS01492C

## 13. Decision summary

The most defensible foundation for Kharon is not “a normal planet with no sun.” It is a rogue-planet environment whose internal heat, atmosphere, water reservoirs, and geochemical gradients jointly determine where life can obtain energy. Chemosynthesis can support dark ecosystems, but its productivity must be bounded by donor/acceptor supply. Bioluminescence can illuminate and communicate, but its chemical cost and optical environment must be modeled. The four-minute pulse should remain distinct from bulk thermal change until a mechanism is established.

This research narrows the physical design space. It does not approve new canon, implement a simulation, or prove that the entire surface biosphere is energetically feasible.
