# Planetary Science, Habitability, and World Constraints

**Status:** RESEARCH + PROPOSED framework. No numeric planetary constants are approved by this document.

## 1. Parameter ledger
Every canonical parameter needs value, unit, range/uncertainty, source or rationale, affected systems, and approval state.

| Parameter | Unit | Why it matters |
|---|---|---|
| Mean radius | km / game units with conversion | Gravity, horizon, curvature, map projection |
| Mass and bulk density | kg, kg/m³ | Gravity and interior plausibility |
| Surface gravity | m/s² or g | Locomotion and organism support |
| Rotation period | hours | Day/night and circulation |
| Axial tilt | degrees | Seasonal insolation |
| Orbital period/eccentricity | days, dimensionless | Seasonal timing and orbital forcing |
| Stellar spectrum/luminosity | spectral type, W/m² | Surface energy and photosynthetic constraints |
| Atmospheric pressure/composition | Pa/bar, mole fractions | Gas exchange, greenhouse effect, toxicity |
| Ocean fraction/sea level | fraction, datum | Hydrology and biome distribution |
| Albedo | dimensionless | Planetary energy balance |
| Geothermal flux | W/m² | Subsurface and geothermal habitats |
| Surface chemistry | mineral/dissolved species | Nutrient and toxicity constraints |

Do not use one global “planet temperature” to define climate. Latitude, elevation, season, clouds, circulation, oceans, and substrate all matter.

## 2. Habitability
Habitability is not a single checkbox. For each proposed habitat, record accessible energy, solvent/medium, temperature and pressure, chemical feedstocks, electron donors and acceptors, nutrient availability, transport limits, radiation/exposure, and persistence of the environment.

NASA's astrobiology strategy frames habitability and biosignatures as linked research questions. It does not validate any fictional Seedrift organism or require that every possible life form use Earth biochemistry.

## 3. First-order energy balance
A simplified blackbody equilibrium relation can be used as a sanity check:

T_eq = [L(1-A)/(16 π σ d²)]^(1/4)

where L is stellar luminosity, A is Bond albedo, σ is the Stefan–Boltzmann constant, and d is orbital distance. Use SI units. This is not a climate model: it omits greenhouse effects, heat transport, clouds, and ocean circulation.

## 4. Geology and interior
Decide whether the world has differentiated core/mantle/crust, its tectonic regime, crustal recycling, volcanism, mountain-building, impact history, weathering, sediment transport, cave formation, geothermal gradients, and mineral-deposit processes. A crystal-themed biome does not imply the whole planet is made of crystal; define whether its crystals are geological, biological, engineered, or fictional.

## 5. Atmosphere and climate constraints
Connect atmospheric mass/composition, rotation, stellar input, albedo, topography, ocean heat transport, clouds/aerosols, water vapor, and seasonal variability. Climate categories must be explained by physical drivers, not palette alone.

## 6. Hydrology
Treat water as a connected budget: precipitation/condensation, interception, surface storage, infiltration, groundwater, runoff, evaporation, transpiration, and ocean/lake/wetland/ice reservoirs. A first game model can use deterministic wetness/depth classes and drainage graphs; a fluid solver is not required.

## 7. Hazards
Each hazard needs physical cause, distribution, duration, warning cues, exposure pathway, physiological effect, mitigation, and recovery. Separate natural hazards from engineered anomalies and narrative hazards.

## 8. Biosignatures
Separate direct observation, chemical measurement, contextual inference, candidate biosignature, and confirmed in-world identification. Non-biological processes can mimic biological signals; scanner output should communicate confidence and alternatives.

## 9. Decisions still open
Stellar type/orbit; radius/gravity/rotation/tilt; atmospheric composition/pressure; ocean fraction and water chemistry; geology and tectonics; shared or independent origins of known life; permitted fictional chemistries.

## References
- NASA, [Astrobiology Strategy](https://science.nasa.gov/astrobiology/strategy/).
- National Academies, [Astrobiology Science Strategy](https://nap.nationalacademies.org/catalog/25252/an-astrobiology-science-strategy-for-the-search-for-life-in-the-universe).
- Existing [Seedrift Planet Generation Research](../SEEDRIFT_PLANET_GENERATION_RESEARCH_2026-11-05.md).
