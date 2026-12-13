# Seedrift Planetary Impact Aftermath Research — 2026-12-01

**Scope:** The post-contact evolution of large impacts: shock metamorphism, transient crater collapse, impact melt and vapor, ejecta-atmosphere coupling, re-entry, volatile retention/loss, ocean and climate response, and delayed geological/ecological effects.

**Status:** Research and architecture guidance only. This document does not claim that any of these systems exist in Seedrift runtime code or have been validated in-game.

## 1. Why impact aftermath needs its own model

The previous extreme-energy research covers impact contact, shock generation, excavation, plasma, and first-order crater scaling. The next missing layer is what happens after the projectile's kinetic energy has been partitioned among:
- irreversible deformation and fracture;
- shock heating, melting, and vaporization;
- bulk motion of target and projectile material;
- ejecta launched on bound and escaping trajectories;
- atmosphere/ocean compression, heating, and volatile exchange;
- long-lived thermal and chemical disequilibrium.

An impact should therefore be represented as a sequence of coupled stages rather than a single explosion radius or damage pulse. The partition depends on impact speed, angle, projectile/target density, porosity, composition, gravity, and atmospheric column. No universal fixed percentage is appropriate across all target types.

## 2. Shock metamorphism and irreversible target changes

A shock front imposes a rapid pressure rise followed by release. The resulting permanent record can include fracturing, brecciation, mineral deformation, solid-state phase change, melting, and vaporization. The response depends not only on peak pressure but also on mineralogy, porosity, temperature, and pressure-time history.

A useful simulation abstraction is a material-state transition table indexed by:
- peak shock-pressure band;
- post-shock temperature band;
- material family and porosity;
- release/cooling regime.

Possible outputs include damage fraction, permanent compaction, fractured permeability, melt fraction, transformed-mineral tags, and residual heat. These are state changes, not merely visual decals.

Do not infer one universal shock threshold for every rock. Published classifications emphasize that mineral composition and porosity alter the observed shock effects. A game-scale model should use broad calibrated categories and clearly label them as approximations.

## 3. Transient crater, modification, and gravity-controlled collapse

Crater formation is commonly separated into contact/compression, excavation, and modification. Excavation creates a transient cavity; modification changes its geometry through wall failure, fallback, floor uplift, and gravitational collapse. Large complex craters can develop terraces and central uplift, while small simple craters retain a more bowl-like form.

The transition between simple and complex morphology depends on gravity and target properties, not just a fixed diameter. The lunar transition is much larger than Earth's because surface gravity differs. A planetary generator should therefore not hard-code one universal crater-size threshold.

A reduced-order crater event can store:
- transient diameter and depth;
- rim uplift and ejecta volume;
- target strength and effective gravity;
- collapse fraction and collapse time;
- fallback fraction;
- central-uplift tendency;
- final crater morphology class.

Use a two-stage geometry update: first create a transient excavation footprint, then relax the unstable rim/walls toward a gravity- and strength-limited final profile. The relaxation can be a bounded local process rather than a full continuum mechanics solve.

## 4. Impact melt: formation, transport, and cooling

Impact melt forms when shock energy heats target and projectile material sufficiently; after pressure release, the melt can move with fractured material toward the transient crater floor and spread across it. Melt can mix with variably shocked lithic fragments and form sheets, dikes, sills, glassy droplets, and breccias.

A coarse melt ledger should track mass, sensible heat, latent heat, composition class, and location. Melt cooling should remove energy through conduction into surrounding rock and radiation at exposed surfaces. Crystallization releases latent heat and can change density, viscosity, and strength.

For Seedrift, use a small number of melt pools or deposits rather than per-cell fluid simulation:
1. Estimate melt mass from a target-specific energy threshold and available shock energy.
2. Move it downslope using a viscosity/temperature proxy and terrain gradient.
3. Freeze it as the enthalpy budget falls below the liquidus/solidus interval.
4. Convert the frozen deposit into a distinct material with altered hardness, porosity, roughness, and thermal history.

Keep the mass ledger explicit: melt cannot appear without consuming target/projectile mass.

## 5. Vapor plume and transient impact atmosphere

A sufficiently energetic impact can vaporize projectile and target material. The plume expands, entrains material, interacts with gravity and the background atmosphere, and later cools and condenses. Some mass escapes; some returns ballistically; some is chemically transformed or deposited far from the crater.

The plume is not adequately represented by a permanent global gas addition. A useful staged approximation is:
- **Expansion:** hot vapor and droplets expand; gas dynamics can accelerate material beyond its initial thermal speed.
- **Ballistic/lofted transport:** particles and condensates follow trajectories under gravity and atmospheric drag.
- **Atmospheric interaction:** ejecta transfers mass, momentum, and energy to the atmosphere.
- **Re-entry/fallback:** bound material returns and may create local heating/shock structures.
- **Condensation and deposition:** vapor species condense or chemically react; deposits alter surface composition.
- **Late transport:** volatile species can adsorb, desorb, photolyze, escape, or migrate into cold traps depending on planetary context.

A transient plume state should have a lifetime and decay/transport phases. Do not store it as an indefinitely active atmosphere emitter.

## 6. Ejecta-atmosphere coupling and global thermal pulse

Ejecta entering an atmosphere is a two-way interaction. The atmosphere slows and redistributes ejecta; ejecta deposits mass, momentum, and energy into the atmospheric column. Re-entering hot particles can heat upper atmospheric layers, which then radiate toward the surface. The amount of surface heating depends on impact scale, particle size distribution, atmospheric opacity, and deposition altitude.

A simplified but physically clearer model uses altitude bands:
- ejecta mass and kinetic/thermal energy entering each band;
- drag/deceleration and ablation losses;
- atmospheric energy deposition;
- radiative transfer between bands and surface;
- surface absorption/reflection and cooling.

Avoid a single uniform global temperature spike. A moving deposition footprint and finite pulse duration produce more plausible regional variation. Fine dust and condensed vapor can alter opacity, so the atmospheric response may outlast the visible ejecta shower.

## 7. Ocean response and steam-greenhouse feedback

For ocean impacts or impacts near large water bodies, the initial event may generate water vapor, waves, seafloor disturbance, and atmospheric heating. On longer timescales, atmospheric infrared radiation can heat the surface ocean and drive evaporation. Condensation and precipitation return water, but the timing and geography can differ greatly from the initial impact.

The relevant energy budget must distinguish:
- energy retained in the atmosphere;
- energy deposited directly in ocean and seafloor;
- energy carried by ejecta and plume;
- energy radiated to space;
- latent heat consumed by evaporation;
- sensible heat stored in ocean and crust.

A regional game model can represent ocean response with coupled reservoirs: surface-water heat, vapor mass, cloud/opacity, precipitation, and ocean mixing. Use a bounded shallow-water or wave event for near-field displacement; do not treat a tsunami as a compressible blast wave. Far-field wave propagation needs bathymetry and coast geometry to be credible.

## 8. Atmospheric gain, loss, and volatile retention

Impacts can add volatiles from the projectile and target, remove pre-existing atmospheric gases, or redistribute them into melt and ejecta. The result depends on impact angle, velocity, target composition, atmospheric structure, and gravitational binding. Some volatile material may be trapped in silicate/metal melt or ejected with escaping material.

A volatile ledger should distinguish:
- surface and subsurface reservoirs;
- atmosphere/exosphere;
- dissolved or trapped melt;
- condensed deposits;
- escaping mass.

Each transfer must identify its source and destination. Atmospheric pressure should change only after accounting for retained gas and escape, not from impact energy alone. A shallow-angle impact can produce a different vapor plume and ejecta geometry from a vertical impact, so angle belongs in the event descriptor.

## 9. Long-tail geological and ecological consequences

The aftermath may continue long after the crater is visually complete:
- fractured rock changes infiltration and groundwater pathways;
- impact melt and ejecta alter soil texture, albedo, and thermal conductivity;
- deposited minerals change water-rock chemistry and nutrient availability;
- dust and aerosols alter radiative forcing and photosynthetically available light;
- thermal and hydrological stress changes biomass, decomposition, and food-web energy;
- crater topography creates new drainage basins, lakes, sheltered habitats, and exposed ridges.

These should be downstream consequences of shared state changes, not separate arbitrary debuffs. For example, ejecta deposition can change porosity and albedo; those alter infiltration and surface energy balance; the resulting moisture/temperature then affects regional ecology.

## 10. Event graph and conservation contracts

A large impact should publish a bounded event graph:
1. impactor kinetic energy and momentum;
2. shock/deformation work and target damage;
3. melt/vapor production;
4. transient crater excavation;
5. ejecta launch and atmospheric coupling;
6. crater collapse and fallback;
7. atmospheric/ocean thermal response;
8. volatile escape, condensation, and deposition;
9. long-term geology/hydrology/ecology updates.

Use separate clocks: milliseconds-to-seconds for shock/excavation, seconds-to-hours for plume and ejecta, hours-to-days for re-entry and atmospheric mixing, and days-to-years or longer for thermal, hydrological, and ecological recovery. A gameplay simulation can aggregate these with event summaries and analytically bounded updates rather than attempting to resolve every timestep.

At each stage preserve or explicitly account for:
- total mass (including escaped mass);
- momentum (including external gravitational/atmospheric exchange);
- energy (kinetic, internal, latent, gravitational, and radiated);
- water and volatile species;
- material composition and phase.

The event should report residuals. If a simplified model cannot close a budget exactly, record the modeled loss term rather than silently creating or deleting state.

## 11. Recommended Seedrift implementation tiers

**Tier 0 — event metadata:** add no runtime physics yet. Define impact scenario inputs and document source/target assumptions.

**Tier 1 — local geology:** deterministic crater footprint, damage/porosity changes, ejecta blanket, melt deposit, and gravity-aware crater morphology. Keep this on the regional grid and use existing material profiles as the integration point.

**Tier 2 — atmosphere and hydrology:** transient plume emitters, finite-lived dust/volatile reservoirs, altitude-band energy deposition, and water/precipitation response. Reuse the existing atmosphere/hydrology services only after defining their mass and energy interfaces.

**Tier 3 — long-term aftermath:** update surface albedo, thermal properties, permeability, water chemistry, and ecological stress through explicit regional deltas.

**Tier 4 — advanced solver experiments:** only for a demonstrated gameplay need, investigate hydrocode/strength models, multiphase plume dynamics, and coupled ejecta-atmosphere solvers. These are not reasonable per-frame general gameplay workloads.

## 12. Validation experiments before implementation

When implementation is explicitly approved, validate isolated scenarios:
- same impactor and velocity at several incidence angles;
- same impact energy into competent rock, porous regolith, ice, and ocean;
- identical impact on bodies with different gravity and atmospheric column;
- crater collapse with and without weak target layers;
- plume mass partitioned among bound, escaping, and deposited fractions;
- ejecta energy deposition across altitude bands;
- water/volatile budget through evaporation, condensation, and escape;
- long-term surface-property and ecological recovery after the thermal pulse.

Compare qualitative trends with published impact studies. Do not tune every scenario to one Earth event and then apply it unchanged to every planet.

## 13. Source notes

- NASA Lunar and Planetary Institute, *Shaping the Planets: Impact Cratering* — contact/compression, excavation, modification, central uplift, terraces, ejecta.
- Melosh and Ivanov (1999), *Impact Crater Collapse*, Annual Review of Earth and Planetary Sciences — transient crater collapse and morphology.
- USGS (2024), *Characterizing Meteor Crater impact melts through geochemistry and textural analysis* — impact melt transport, mixing, and deposits.
- Stöffler et al. (2018), *Shock metamorphism of planetary silicate rocks and sediments* — mineralogy/porosity-dependent shock effects.
- Carlson, Melosh & Johnson (2023), *Atmospheric Interactions of Ejecta on Earth and Mars Including the Effect of Vaporization* — coupled ejecta-atmosphere mass, momentum, and energy exchange.
- NASA NTRS, *Climatic Effect of Impacts on the Ocean* — ejecta re-entry heating and atmospheric radiative effects.
- Miyayama & Kobayashi (2024), *Formation of planetary atmospheres: Analytical estimation of vapor production via planetary impacts* — impact vapor production and atmospheric formation.
- *Reduced Atmospheres of Post-impact Worlds: The Early Earth* (2022) — post-impact plume cooling, condensation, ocean evaporation, and steam-greenhouse evolution.
- *Transport of Water in a Transient, Impact-Generated Atmosphere on Mercury* (2025) — plume expansion, re-entry, photolysis, escape, and surface transport.
- *Atmospheric Loss in Giant Impacts Depends on Preimpact Surface Conditions* (2024) — volatile retention and escape dependence on initial conditions.

## 14. Limits and interpretation

These sources span different bodies, impact scales, target materials, and numerical methods. Their numerical results are not interchangeable. The proposed Seedrift tiers are reduced-order game architecture, not validated hydrocode substitutes. No precise impact threshold, crater scaling coefficient, plume lifetime, or global kill radius should be adopted without specifying the planetary and material context.
