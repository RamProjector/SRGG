# Planetary Impacts, Bombardment, Cratering and Impact-Generated Environments

**Date:** 2026-12-02  
**Project:** Seedrift  
**Research scope:** Planetary science, impact physics, geology, atmospheric and ocean response, hydrothermal systems, ecological consequences, hazard modelling and deterministic simulation architecture  
**Status:** Research only. No runtime implementation, tests, audits or validation are claimed.

## Executive synthesis

Impacts are cross-domain planetary events whose consequences span many orders of magnitude in space and time. A small meteoroid can produce a local flash, shock, ejecta blanket and glass; a kilometre-scale asteroid can create regional devastation, atmospheric dust loading, fires, ocean waves and ecosystem disruption; a giant protoplanetary collision can melt large fractions of a silicate mantle, redistribute volatiles, alter rotation and orbit, and strip or replenish an atmosphere. The same event may be destructive at the surface while creating fractured, heated, chemically reactive subsurface environments that remain hydrothermally active long after the ejecta settles.

Seedrift should therefore not implement impacts as a single damage radius, crater mesh or generic disaster timer. The scientifically defensible architecture is a causal event pipeline that links an impactor population and orbital encounter to a coupled physical source event, then to domain-owned responses: shock and excavation, target deformation, ejecta, atmosphere, ocean, crustal structure, heat and fluids, ecology, climate and long-term geological memory.

The simulation must preserve scale separation. A high-fidelity local impact calculation is too expensive to run for every historical crater on a planet. Most events should be represented by deterministic statistical or parameterized outcomes; important events can receive progressively more detailed treatment. A planet-scale impact archive should retain event age, location, impactor properties, target properties, uncertainty, crater morphology, ejecta provenance and downstream consequences even when the original region is unloaded.

A crucial distinction is between **impact energy**, **energy deposited in each reservoir**, and **environmental response**. Kinetic energy is not all converted into crater excavation or heat. It is partitioned among shock compression, irreversible heating, melting, vaporization, fragmentation, ejecta kinetic energy, seismic waves, atmospheric motion, ocean waves, deformation and residual motion. Any implementation that deposits the full nominal kinetic energy into a single local heat or damage field will produce physically incoherent results.

## 1. Impact populations and planetary bombardment

### 1.1 Source populations

Planetary impactors can originate from near-Earth asteroids, main-belt asteroids, Jupiter-family comets, long-period comets, irregular satellites, planetary rings, debris from collisions, and remnant planetesimal populations. Early planetary accretion involved a much larger and evolving population of planetesimals and protoplanets. A mature world experiences a lower but nonzero flux of small bodies and occasional large objects.

The impact flux is not a universal constant. It depends on orbital architecture, dynamical excitation, resonances, migration history, collisional evolution, gravitational focusing, planetary cross-section, atmospheric filtering, and the age of the surface record. A world near a dynamically active belt or with strong gravitational perturbations can have a different impact history from an isolated world. Comets and asteroids also differ in density, composition, porosity, volatile content and likely mechanical response.

A population model should distinguish:
- A size-frequency distribution (SFD) for object diameter or mass.
- Orbital-element distributions and encounter velocities.
- Taxonomic/compositional classes and volatile content.
- Bulk density, porosity, strength and internal structure.
- Temporal evolution of the population and its source reservoirs.
- Gravitational focusing and collision probability.
- Atmospheric entry filtering for small impactors.
- Uncertainty and incompleteness in the small-object population.

Do not assume one power law over every size range. Real populations can have slope changes, collisional-family structure, strength/gravity regime transitions and observational selection effects. For procedural world histories, a broken power-law or tabulated distribution is more defensible than a single arbitrary random radius.

### 1.2 Flux, probability and chronology

An impact rate can be expressed as a size-dependent flux per unit area and time, but the rate must be conditioned on planetary gravity, radius, orbital environment, atmosphere and epoch. The probability of at least one event in a time interval can be represented by a Poisson process only when the rate is approximately stationary and events are independent. During early accretion, bombardment may be clustered and non-stationary; resonance changes, collisional breakups and dynamical instabilities can create bursts.

For a constant rate λ, the probability of one or more events over interval Δt is P = 1 − exp(−λΔt). This is a useful statistical baseline, not a universal history generator. A time-varying rate requires an integrated hazard: P = 1 − exp(−∫λ(t)dt). Clustered events need a process with explicit temporal correlation or a pre-generated event chronology.

Seedrift should use deterministic random streams keyed by planet identity, epoch bin, impactor class and event index. This prevents changing the order of unrelated simulation queries from changing the impact history. Store generated event identities rather than rerolling a region's impact record whenever it streams in.

### 1.3 Gravitational focusing and encounter geometry

The collision cross-section is larger than the geometric cross-section when gravity accelerates incoming bodies toward the planet. A common approximation is σ = πR²[1 + (v_esc/v_∞)²], where R is the effective collision radius, v_esc is escape velocity at that radius, and v_∞ is asymptotic encounter speed. This approximation is useful for population-level rates, but detailed encounter geometry requires orbital integration and can be altered by atmospheres, satellites, rings and non-spherical gravity fields.

Impact angle matters. The most probable geometric impact angle for an isotropic flux is not vertical; oblique impacts are common. The impact angle, measured relative to the local horizontal, strongly affects downrange ejecta, crater asymmetry, projectile retention, melt distribution and atmospheric coupling. Very oblique impacts can produce elongated structures, asymmetric ejecta and reduced coupling compared with vertical-impact scaling.

### 1.4 Atmospheric entry and airbursts

Small objects may fragment, ablate, decelerate or explode in the atmosphere before reaching the surface. Entry outcome depends on size, velocity, angle, density, strength, porosity, shape, rotation and atmospheric density profile. Fragmentation can create a cloud of debris whose energy is deposited over a path rather than at a point. An airburst can generate a damaging blast without a conventional crater.

Atmospheric entry must be modelled separately from the solid-target impact solver. The entry model should return a distribution of deposited energy, momentum and surviving fragments as a function of altitude and time. It should not simply subtract a fixed percentage of impact energy based on object diameter. For planets without dense atmospheres, small objects reach the surface more readily; on thick-atmosphere worlds, the same population may produce many airbursts and fewer surface craters.

## 2. Impact physics and energy partition

### 2.1 Kinetic energy and momentum

For impactor mass m and speed v, nominal kinetic energy is E = ½mv² and momentum is p = mv. Diameter alone is not an adequate predictor of outcome: density and speed matter quadratically/cubically through mass and energy. A low-density porous body and a compact iron-rich body of equal diameter can have substantially different mass, penetration, fragmentation and coupling.

Impact angle, target gravity, sound speed, porosity, strength, layering, water content and thermal state alter the outcome. The same nominal energy can produce different crater dimensions and environmental consequences on a small asteroid, an icy moon, a dry basaltic planet, a sedimentary ocean basin or a thick-atmosphere world.

### 2.2 Shock compression and equations of state

Hypervelocity impact generates shock waves that compress and heat projectile and target material. The shock response depends on material equation of state (EOS), phase changes, porosity compaction, strength and damage. At sufficiently high pressure, minerals transform to high-pressure phases, melt or vaporize. Shock attenuation and release waves determine the spatial distribution of peak pressure and residual temperature.

A serious impact model needs material-dependent EOS and constitutive behavior. It should not use a universal damage radius independent of target composition. A reduced model can use calibrated peak-pressure and shock-temperature relations, but should identify their validity domain and uncertainty. For high-energy events, hydrocodes such as iSALE and smoothed-particle hydrodynamics (SPH) are common research approaches; these are offline scientific models, not a recommendation to embed a full hydrocode in the real-time game loop.

### 2.3 Energy reservoirs

The impact energy budget should track at least:
- Shock compression and irreversible internal heating.
- Target and projectile melting.
- Vaporization and volatile release.
- Excavation and uplift of target material.
- Ejecta kinetic and gravitational potential energy.
- Seismic/acoustic wave energy.
- Atmospheric blast and thermal radiation.
- Ocean waves, cavitation and water vaporization.
- Fracture, comminution and permanent deformation.
- Residual projectile motion and retained material.

The terms are coupled and may exchange energy later. They should be recorded as a partition with explicit uncertainty rather than independent arbitrary effects. A conservation audit at the model-design level should ensure that energy is neither created by adding all downstream effects independently nor silently discarded.

### 2.4 Shock propagation, attenuation and damage

Peak pressure generally decreases with distance from the impact point, but attenuation depends on geometry, material impedance, layering, porosity, fractures and phase changes. Shock can propagate through crust and reflect or refract at interfaces. The resulting damaged zone may include shatter cones, brecciation, fractures, faults, melt veins and high-pressure mineral phases. Seismic waves can trigger distant slope failures or affect pre-stressed faults, but triggering is conditional rather than guaranteed.

Seedrift should distinguish transient shock pressure, permanent damage, seismic shaking and long-term structural weakness. A region can experience a short pressure pulse, retain a damaged permeability field and later develop fluid circulation. Those are different state variables and timescales.

## 3. Crater formation and scaling

### 3.1 Contact, compression, excavation and modification

Crater formation is commonly divided into overlapping stages:
1. Contact and compression as the impactor begins to penetrate or couple to the target.
2. Shock propagation and excavation flow.
3. Formation of a transient cavity with uplifted and displaced material.
4. Ejecta curtain launch and deposition.
5. Modification as the transient cavity collapses under gravity and target strength.
6. Longer-term degradation by erosion, tectonics, burial, sedimentation and later impacts.

The transient crater is not necessarily the final visible crater. Simple craters tend to retain a bowl-like form. Larger complex craters can develop central uplifts, terraced walls, peak rings or multi-ring basins depending on gravity, target properties and scale. On low-gravity bodies, large craters can be proportionally deeper and preserve morphologies that would collapse on a larger planet.

### 3.2 Gravity and strength regimes

Crater scaling depends on whether target strength or gravity dominates the excavation process. Small craters often lie in a strength-dominated regime; larger craters are increasingly gravity-dominated. Dimensionless π-group scaling relates crater dimensions to impactor size, velocity, gravity, density, strength and material properties. The transition is gradual and target-dependent.

A game simulation can use calibrated scaling laws for transient crater diameter and depth, then apply a morphology model based on crater size relative to target gravity and material strength. It must not assume one fixed diameter multiplier for every world. The scaling should account for impact angle and atmospheric deceleration where possible.

### 3.3 Simple, complex and basin-scale structures

Simple craters typically have a bowl-shaped cavity and raised rim. Complex craters can show wall terraces, central peaks, peak rings and substantial structural collapse. Very large basins may include multiple rings, extensive crustal thinning, mantle uplift, melt sheets and regional tectonic modification.

The morphology transition diameter is not universal. It depends strongly on surface gravity, target rheology and crustal structure. Icy targets can behave differently from competent silicate rock, and porous regolith differs from coherent bedrock. Seedrift should derive morphology from local physical context rather than selecting a shape solely by visual size thresholds.

### 3.4 Crater depth and target state

Crater depth is affected by impact speed, gravity, target strength, porosity, layering, sound speed and whether the target is solid, partially molten, liquid or icy. Recent work on liquid impacts across subsonic and supersonic regimes illustrates why standard solid-target scaling cannot be blindly applied to magma oceans or liquid surfaces. The physical response changes as energy partition shifts between excavation potential energy and internal energy.

For Seedrift, target-state classes should include competent rock, fractured rock, regolith/sediment, ice, water, magma/melt and layered mixtures. A reduced solver can choose a calibrated model family per class and expose uncertainty bounds.

## 4. Ejecta, fallback and secondary cratering

### 4.1 Ejecta launch and emplacement

Ejecta are fragments and melt droplets expelled from the crater during excavation. Their velocity, launch angle, size, temperature and composition vary with source location and time. Proximal ejecta may form a continuous blanket; farther away, deposits become discontinuous and may be affected by ballistic sorting, atmospheric drag and topography.

A physically meaningful ejecta field needs provenance: source crater, source depth, lithology, grain-size class, launch velocity, launch direction, temperature and emplacement time. This allows later sediment transport, weathering, geochemical exchange and biosphere response to operate on actual material rather than an untyped visual decal.

### 4.2 Ballistic transport and planetary gravity

Ejecta trajectories depend on launch speed, angle, gravity, planetary curvature, rotation and atmosphere. Low-velocity material falls nearby; faster fragments travel farther, and the fastest may escape. On small bodies, escape and re-impact can dominate surface evolution. Some ejecta may enter orbit, form temporary debris rings or re-impact at distant locations.

A local flat-ground ballistic approximation is acceptable only for short ranges relative to planetary radius. Global transport requires spherical trajectories or numerical integration in the planetary gravity field. Rotation and topography can matter for long-range deposition.

### 4.3 Secondary craters

Ejecta fragments that re-impact can form secondary craters. Secondary crater populations may overlap and obscure primary-crater populations, biasing crater-count chronologies and apparent surface ages. The importance of secondaries varies across worlds and time; it is not captured by a universal fixed percentage.

Secondary events must retain lineage to the primary impact. They are not independent draws from the primary impactor population. Their size and distribution depend on ejecta fragment sizes, launch velocities, impact velocities and local target conditions. A simulation should prevent runaway recursive secondary generation by using bounded generations or an aggregate secondary field with explicit source lineage.

### 4.4 Ejecta dust and atmospheric transport

Fine ejecta can be injected into the atmosphere, where settling depends on particle size, density, shape, aggregation, humidity, electrical charge and atmospheric circulation. Coarse ejecta settle rapidly; fine dust may travel regionally or globally. Stratospheric injection can produce longer-lived radiative effects than lower-atmosphere dust. Dust can alter albedo, solar absorption, cloud microphysics, atmospheric chemistry and surface light.

Do not map all ejecta mass to an atmospheric aerosol concentration. Partition ejecta by grain-size and launch altitude, then let atmospheric transport and deposition systems own subsequent movement. This connects naturally to Seedrift's atmosphere, aerosols, radiation and hydrology research.

## 5. Melt, vapor, glass and impact-generated materials

### 5.1 Impact melt

Shock heating can melt target and projectile material. Melt distribution depends on peak pressure, release path, composition, water content and cooling rate. Melt may remain in the crater, form sheets or pools, be ejected as droplets, mix with breccia, or be redistributed by gravity. Large events can generate extensive melt sheets and, in extreme cases, melt or vaporize substantial portions of a planetary surface.

Melt should be represented as a material reservoir with mass, composition, temperature, phase, crystallinity and location. As it cools, it can crystallize into igneous material, form glass, release volatiles and alter permeability. A visual lava-like surface is not a sufficient physical model.

### 5.2 Vapor plumes and transient atmospheres

Very high-energy impacts vaporize projectile, target rock, water and volatile-bearing minerals. A vapor plume expands, cools, condenses and may collapse or rain droplets and particles back onto the surface. If an ocean or wet target is involved, steam and dissolved species can dominate the transient plume. Atmospheric mass and chemistry may change through both addition and loss.

The plume's composition is target-dependent. It may contain silicate vapor, water, carbon-bearing gases, sulfur species, metal-bearing vapor and entrained dust. Condensation can produce glass spherules, condensates and chemically altered deposits. The atmosphere response should be derived from volatile inventories and thermochemistry rather than a generic opaque cloud.

### 5.3 Impact glass and shocked minerals

Rapid quenching can create impact glass and glass-rich breccias. Shock metamorphism can generate diagnostic mineral transformations, planar deformation features, high-pressure phases and melt textures. These materials preserve information about pressure, temperature, composition and event chronology.

Seedrift's material/scan systems could eventually expose impact products as discoverable scientific evidence: shocked quartz-like minerals, melt glass, breccia, spherules, meteoritic fragments and unusual isotopic signatures. These should be observations of generated material, not arbitrary collectible labels detached from geological context.

## 6. Giant impacts and planetary accretion

### 6.1 Protoplanetary collisions

During planetary assembly, collisions among planetesimals and protoplanets can alter mass, angular momentum, spin, obliquity, internal differentiation and volatile inventory. Outcomes include merging, hit-and-run collisions, partial accretion, mantle stripping, core merging, debris disks and satellite formation. A giant impact cannot be reduced to a scaled-up surface crater.

The collision outcome depends on mass ratio, velocity relative to mutual escape speed, impact parameter, material structure, thermal state and differentiation. SPH and related hydrodynamic methods are used to explore these regimes. The resulting planet can have a radically changed interior and atmosphere even if a simple surface crater is no longer meaningful.

### 6.2 Magma oceans and differentiation

Large impacts can generate extensive melting and magma oceans. These permit rapid metal-silicate segregation, volatile dissolution and exsolution, chemical equilibration, crystal settling and formation of layered reservoirs. The depth, duration and redox state of the magma ocean affect the composition and fate of carbon, hydrogen, nitrogen, sulfur and other volatile elements.

Seedrift's existing tectonics/mantle research provides a natural long-term owner for the resulting thermal and compositional state. Impact systems should emit initial conditions and energy/material transfers to the planetary interior model rather than independently simulate long-term mantle cooling.

### 6.3 Atmospheric erosion and volatile delivery

Impacts can both remove and deliver atmosphere-forming volatiles. Atmospheric loss depends on impact geometry, energy, atmospheric structure, surface/ocean state and the mechanisms of near-field ejecta plumes and far-field shock breakout. Volatile-rich impactors can deliver water, carbon and other elements; energetic impacts can simultaneously remove some pre-existing atmosphere. Net change is therefore a balance, not a one-directional rule.

A recent 2025 giant-impact study emphasizes distinct near-field and far-field atmospheric-loss mechanisms. Seedrift should distinguish atmospheric escape, local plume blowoff, global shock-driven loss, volatile delivery and later outgassing. Track each gas species and its source/sink separately.

### 6.4 Moon and satellite formation

Some giant impacts generate orbiting debris that can accrete into a satellite or ring system. Debris evolution depends on orbital angular momentum, material strength, collisional dissipation, Roche limit, thermal state and reaccretion. Satellite formation is a coupled orbital and material-evolution problem and should be kept separate from local crater generation.

## 7. Ocean impacts, tsunamis and hydrospheric response

### 7.1 Water-target impacts

Impacts into oceans and lakes couple shock, water displacement, vaporization, cavitation, crater formation in the seabed and wave generation. The outcome depends on water depth relative to crater scale, impactor size, velocity and angle, seabed properties and coastline geometry. Shallow-water impacts may excavate the seabed and generate a large ejecta plume; deep-water impacts may deposit much of the energy in the water column and atmosphere.

### 7.2 Tsunami generation and propagation

An impact can generate impulsive water displacement and waves. The resulting wave field is not adequately described by simply assigning a tsunami radius. Wave amplitude and energy depend on impact energy coupling, water depth, bathymetry, source geometry, dispersion, nonlinear effects, breaking, coastal focusing and resonance. Long-distance propagation can attenuate and disperse the initial disturbance.

Seedrift's ocean and hazard domains should own wave propagation and coastal inundation. The impact event should supply a physically parameterized initial displacement/velocity field and uncertainty, not directly teleport a flood across all coastlines.

### 7.3 Ocean chemistry and thermal disturbance

Large impacts can heat, vaporize and chemically perturb water. Shock can alter dissolved gases, redox conditions and pH; hydrothermal fluids can inject metals, sulfur, silica and other solutes. Sediment resuspension can create turbidity and bury benthic habitats. A plume can transport nutrients as well as toxins. These effects may be transient or leave persistent geochemical anomalies.

### 7.4 Impact into ice-covered or subsurface oceans

On icy worlds, an impact can fracture ice shells, melt local ice, expose subsurface water, generate cryovolcanic or brine flows, and redistribute salts and volatiles. The response depends on ice thickness, temperature, porosity, ocean depth, pressure and shell rheology. An impact may create a temporary exchange pathway without permanently opening the ocean to space.

## 8. Atmospheric and climatic consequences

### 8.1 Blast, thermal pulse and atmospheric waves

An impact can generate a shock wave, hot plume, pressure disturbance and intense thermal radiation. Surface effects depend on atmospheric density, composition, topography and line of sight. An airburst and a surface impact produce different spatial patterns. The atmosphere can carry pressure waves around the planet, but their energy attenuates and interacts with topography and atmospheric stratification.

### 8.2 Dust, soot, sulfate and climate forcing

Impact-related climate effects may arise from fine silicate dust, soot from fires, sulfur-bearing aerosols, water vapor, nitrogen oxides and changes to atmospheric circulation. Their radiative signs and lifetimes differ. Dust can cool by reflecting sunlight or warm by absorbing radiation; soot can warm the atmosphere while reducing surface light; sulfate aerosols often increase reflection; water vapor can act as a greenhouse gas but may condense and precipitate.

A single global temperature penalty is scientifically inadequate. Use species- and size-resolved aerosol burdens, vertical distribution, optical properties and lifetime, coupled to the radiative-transfer model. The actual climate response depends on background climate, season, ocean heat capacity, atmospheric circulation and biosphere state.

### 8.3 Ozone and photochemistry

High-temperature shock and fire chemistry can generate nitrogen oxides and other reactive species. Aerosols and impact-derived gases can alter photochemistry and atmospheric shielding. The impact's chemical consequences depend on atmospheric composition and stellar spectrum. Seedrift's photochemistry domain should own chemical reaction and radiative consequences; impact events provide source terms and disturbances.

### 8.4 Fire and ecological exposure

Thermal radiation, ejecta heating, blast winds, lightning, ignitions and post-impact climate stress can cause fires. Fire response depends on fuel moisture, vegetation structure, wind, terrain, ignition density and season. It should use the existing wildfire/hazard research architecture rather than a generic global burn state.

## 9. Biosphere impacts, extinction and ecological recovery

### 9.1 Immediate mortality and habitat loss

Impact consequences for life include direct blast, thermal exposure, shock, burial, ocean-wave effects, toxic gases, darkness, temperature change, acidification, habitat destruction and food-web collapse. Vulnerability is strongly dependent on habitat: subsurface organisms may be shielded from surface heating, while organisms dependent on photosynthesis can be affected by reduced light and altered atmospheric chemistry.

### 9.2 Primary productivity and trophic cascades

If sunlight is reduced, photosynthetic productivity can decline, causing cascading effects through herbivores, predators, detrital pathways and nutrient cycles. Marine food webs may be affected through surface-ocean light, stratification, oxygen and nutrient changes. Some systems may temporarily shift toward chemosynthesis or detrital energy pathways.

The biosphere model should receive time-varying environmental stressors and update organisms through their existing physiology, life-history, food-web and dispersal systems. Do not set all organisms within a radius to extinct. Exposure and resilience differ among taxa, life stages, dormancy states, refugia and trophic strategies.

### 9.3 Refugia and survival filters

Potential refugia include deep subsurface pores, caves, hydrothermal systems, groundwater, deep ocean, sediment, sheltered microhabitats and geographically distant regions. Survival depends on temperature, water activity, redox chemistry, nutrients, radiation, pressure and duration of disturbance. A world can experience severe surface extinction while retaining microbial or dormant reservoirs.

### 9.4 Recovery, succession and evolutionary consequences

Recovery is not an instantaneous return to baseline. It may involve pioneer colonization, microbial succession, nutrient pulses, habitat engineering, altered disturbance regimes, dispersal barriers and evolutionary radiations. The impact can reset ecological succession locally, reorganize regional biogeography and create novel habitat mosaics. Seedrift's ecological memory and evolutionary systems should retain the disturbance history rather than merely restoring pre-impact species counts.

## 10. Impact-generated hydrothermal systems and habitability

### 10.1 Formation mechanism

Large impacts fracture and heat crustal rocks. If liquid water is available, the damaged region can become a hydrothermal circulation system. Heat from melt sheets and hot breccias drives convection; fractures and breccia permeability allow fluid flow; water-rock reactions modify mineralogy and fluid chemistry. Cooling, sealing, mineral precipitation and changing permeability progressively reorganize the system.

### 10.2 Duration and scale

Hydrothermal lifetime depends on crater size, melt volume, crustal permeability, fluid supply, thermal conductivity, groundwater conditions, porosity and tectonic setting. Modelling of Martian craters has suggested that some systems could persist for hundreds of thousands to millions of years. A 2026 study of Chicxulub reports hydrothermal activity lasting at least eight million years, illustrating that long-lived systems may exceed earlier estimates for very large structures. These durations are context-specific, not a universal constant for all craters.

### 10.3 Geochemical energy and microbial potential

Hydrothermal circulation can establish chemical disequilibria and gradients involving iron, sulfur, hydrogen, carbon, methane and other species. Water-rock reactions can provide electron donors and acceptors; mineral surfaces can catalyze reactions; pores and fracture networks create protected microhabitats. A 2026 experimental study found rapid microbial enrichment and diverse metabolic potential in simulated impact-crater hydrothermal systems using melt-bearing impact breccia and temperate soils. This demonstrates potential habitability, not proof that life originated in a particular crater.

### 10.4 Biosignature preservation and false positives

Impact glass, mineral veins, alteration halos, isotopic fractionation and sedimentary deposits may preserve evidence of hydrothermal activity or biological processes. But abiotic reactions can produce organic compounds and mineral textures that resemble biological signatures. A robust discovery system must combine multiple independent observations, context, chronology and alternative hypotheses.

### 10.5 Proposed Seedrift coupling

The impact system should create a fractured, heated, melt-bearing geological initial condition. The geology/thermal model owns heat diffusion and phase evolution; hydrology owns water movement; geochemistry owns fluid-rock reactions and elemental reservoirs; microbial ecology owns colonization and metabolism. A shared hydrothermal event identity links the outputs. This avoids four independent subsystems each inventing their own water, heat or mineral mass.

## 11. Crater degradation and long-term geological archives

### 11.1 Erosion and burial

Craters degrade through fluvial erosion, mass wasting, aeolian abrasion and deposition, glaciation, coastal processes, volcanism, tectonic deformation, sedimentation and later impacts. Atmospheric density and hydrological activity strongly influence preservation. Airless bodies can preserve old craters for billions of years, while active Earth-like worlds erase or bury many structures.

### 11.2 Morphology versus geophysical signature

Surface morphology can disappear while subsurface structure and gravity or magnetic anomalies persist. Impact structures may retain uplifted crust, breccia, melt, density contrasts and magnetization even after erosion. A 2026 numerical study connects landscape evolution and lithological differences to crater morphology and gravity signatures. Seedrift should preserve a subsurface impact archive independently from visible crater geometry.

### 11.3 Crater counting and chronology

Crater density can constrain relative surface age when the impactor flux and secondary-crater contribution are understood. It is not a direct absolute clock without a chronology model. Resurfacing, burial, erosion, tectonics and secondary craters alter the observed size-frequency distribution. Crater populations from different terrains cannot be compared naively if their preservation histories differ.

### 11.4 Geological memory

Each major event should leave persistent records:
- Crater and basin geometry.
- Excavated and uplifted stratigraphy.
- Ejecta blanket and secondary-crater distribution.
- Shock metamorphism and melt products.
- Geochemical/isotopic anomalies.
- Fracture and permeability networks.
- Gravity and magnetic anomalies.
- Thermal alteration and hydrothermal mineralization.
- Atmospheric and oceanic sediment layers.
- Ecological disturbance and recovery records.

These records are useful for procedural world history, exploration, scanning and scientific inference. The archive should be queryable by location, age, material, event lineage and confidence.

## 12. Planetary defense and impact-risk prediction

### 12.1 Detection and orbit determination

Planetary defense systems discover and track near-Earth objects, estimate orbits and uncertainties, and update impact probabilities as observations accumulate. Risk tables are dynamic: a possible impact can disappear from a risk list as new observations constrain the orbit. An impact probability is conditional on the current orbit solution and observation set, not a permanent property of the object.

NASA's CNEOS Sentry system continuously scans its asteroid catalog for potential Earth impacts over a 100-year horizon and publishes candidate events. Seedrift can use this as a real-world reference for how an uncertainty-aware risk registry should behave, not as a universal prediction model for fictional planets.

### 12.2 Hazard characterization

A credible hazard record includes object designation, orbit covariance, size/albedo uncertainty, density/composition assumptions, impact probability, possible encounter dates, impact speed, angle uncertainty, entry effects and consequence ranges. Size uncertainty can dominate energy uncertainty because mass scales with diameter cubed. Consequence uncertainty also depends on location, target, atmosphere and ocean state.

### 12.3 Deflection and mitigation concepts

Planetary defense concepts include kinetic impactors, gravity tractors, nuclear standoff or other energetic methods, and civil-protection measures such as evacuation or sheltering. The effectiveness of a deflection depends on warning time, object mass, structure, spin, orbit and mission delivery. A small change in velocity can produce a large miss distance after sufficient lead time, but a late intervention may be inadequate. The simulation should represent the uncertainty and lead-time dependence rather than guarantee success.

### 12.4 Avoiding false certainty

A risk system must communicate probability distributions, uncertainty intervals and model assumptions. It should not label every object as a threat simply because its nominal orbit intersects a planet's orbit. Observations refine the orbit and risk; risk may rise or fall. For fictional world generation, use explicit scenario parameters and disclose that generated event rates are authored approximations.

## 13. Numerical modelling families and fidelity tiers

### 13.1 Statistical bombardment model

Use population distributions and event-rate models to generate long-term impact histories. This is the correct tier for planetary evolution and regions that are not locally simulated. It produces event records and expected crater populations, not detailed shock fields.

### 13.2 Scaling-law event model

Use calibrated scaling relationships to estimate crater size, depth, melt volume, ejecta mass, thermal disturbance and atmospheric coupling. It is appropriate for procedural generation and many gameplay-relevant impacts. Each scaling relation must identify target class, impact regime, calibration range and uncertainty.

### 13.3 Reduced physical field model

For important events, compute spatial fields for peak shock, thermal deposition, excavation, ejecta and damage using analytic or reduced numerical approximations. Use adaptive resolution around the impact and coarser representations at distance. This can drive regional hazards and persistent geological changes.

### 13.4 Hydrocode and SPH reference models

Hydrocodes solve compressible material dynamics with shock-capturing methods; SPH represents material as particles and can handle large deformation and fragmentation. These are suitable for offline research, calibration, authoring tools or precomputed archetypes. They are not suitable as an unbounded per-frame solver in the runtime. Seedrift should not claim hydrocode fidelity from a few heuristic fields.

### 13.5 Coupled hydrothermal and climate models

Post-impact evolution needs different solvers: heat conduction/advection, groundwater flow, reactive transport, atmospheric circulation, radiative transfer, ocean dynamics and ecosystem response. These models have different time steps and state ownership. A single monolithic impact simulation would be difficult to calibrate and too expensive.

## 14. Proposed Seedrift architecture

### 14.1 ImpactPopulationModel

Owns population classes, size-frequency distributions, orbital encounter priors, temporal flux and seeded event sampling. It should expose rates and uncertainty, not mutate terrain or atmosphere directly.

### 14.2 ImpactEventRegistry

Stores immutable event identity and source parameters: planet ID, event ID, epoch, impact location, impact angle, impact speed, impactor mass/diameter/density/composition/porosity, target class, confidence and provenance. Supports primary, secondary and fragmentation lineage.

### 14.3 AtmosphericEntryModel

Determines fragmentation, ablation, deceleration, airburst altitude and surviving fragments. Emits energy/momentum deposition profiles and fragment outcomes.

### 14.4 ImpactPhysicsResolver

Selects the appropriate event-fidelity tier and computes energy partition, shock, melt, vapor, excavation and ejecta descriptors. It is an event resolver, not the long-term owner of geological or atmospheric state.

### 14.5 CraterStructureRegistry

Owns persistent crater/basin geometry descriptors, transient-to-final morphology, uplift, terraces, rings, structural damage and subsurface excavation. It should integrate with terrain and geology systems without forcing every crater into a high-resolution mesh.

### 14.6 EjectaTransportService

Owns ballistic fragments, ejecta blankets, secondary crater lineage, dust injection descriptors and deposition provenance. Atmosphere owns airborne transport after injection; geomorphology owns later erosion and sediment remobilization.

### 14.7 ImpactThermalAndMeltService

Publishes thermal and phase-change initial conditions to geology and interior models. It must not become a competing planetary heat ledger.

### 14.8 ImpactHydrothermalCoordinator

Connects impact fracture/melt geometry to hydrology, heat transfer, geochemistry and microbial ecology. Domain systems own their respective water, energy, chemical and biological state.

### 14.9 ImpactRiskAndObservationService

Maintains observed or simulated impactor tracks, orbit uncertainty, impact probability, scenario forecasts and observation history. It separates an inferred hazard estimate from the authoritative event record.

### 14.10 ImpactArchive

Persists geological and environmental consequences, event lineage, uncertainty and scientific evidence. It must be stream-safe and queryable without loading every affected scene node.

## 15. State ownership and conservation contracts

### 15.1 Mass and composition

Impactor and target material must be partitioned among retained projectile, crater fill, melt, vapor, ejecta, escaping debris and redistributed target material. Each parcel should retain provenance and composition where practical. Secondary craters transfer ejecta material; they do not create new mass.

### 15.2 Energy

The impact resolver supplies a bounded energy budget. Domain owners receive explicitly allocated energy or initial conditions. Atmosphere, ocean, geology and biosphere must not each independently consume the full impact energy. Later transfers—such as hot rock heating groundwater—must debit one reservoir and credit another.

### 15.3 Water and volatiles

Water can remain in the ocean, enter vapor, be trapped in melt/minerals, escape, condense, infiltrate or circulate hydrothermally. Carbon, sulfur, nitrogen and other volatiles similarly move among rock, atmosphere, ocean and biosphere. The existing Seedrift water-cycle and biogeochemical research suggests paired transfers with source, destination, amount, phase/species, timestep and event identity.

### 15.4 Momentum and angular momentum

For giant impacts, momentum and angular momentum are central to spin, obliquity, orbital debris and satellite formation. Surface-scale events can use local momentum budgets for blast/ejecta, but must not claim global conservation if the model does not include planetary recoil and rotation.

### 15.5 Event lineage and idempotency

Every consequence should carry a stable event ID and causal parent. Applying an event to a region twice must not duplicate mass, heat, damage or ecological effects. Event application should be idempotent and persist a processed-event watermark or compact consequence record.

## 16. Deterministic scheduling, time scales and streaming

Impact processes range from microseconds of shock propagation to millions of years of geological cooling. A real-time game cannot integrate every scale continuously. Use staged simulation:
- Instantaneous event resolution for shock and initial partition.
- Seconds to hours for blast, ejecta, atmospheric entry and ocean source waves.
- Hours to years for dust transport, deposition, fires and short-term ecological stress.
- Years to millions of years for hydrothermal cooling, erosion, crater degradation and biosphere recovery.
- Geological epochs for bombardment statistics and surface-age archives.

The impact event is generated once from deterministic world history. Regional systems consume its consequences through bounded fixed steps or analytical aggregation. When a region is unloaded, integrate coarse summaries and retain event state; when it loads, reconstruct local detail from the persistent event archive. Never regenerate an impact from the current random-number generator state.

## 17. Procedural planetary history and world generation

A generated planet should have a coherent impact history conditioned on age, orbital architecture, mass, atmosphere, hydrosphere, crust and tectonic regime. A crater field must agree with resurfacing and preservation: young volcanic plains may erase older craters; airless ancient terrain may retain them; oceans hide or modify impact structures; active tectonics can bury or deform basins.

Generate impacts in a chronology, then apply resurfacing and degradation. Do not independently scatter craters after terrain generation if the world history claims they are older than its geology. Large impacts should influence crustal structure, melt inventory, volatile history and possibly satellite/orbital properties. Small impacts can add regolith, meteoritic material and local disturbance.

## 18. Exploration, scanning and player-facing discovery

Impact sites offer layered scientific exploration:
- Crater morphology and ejecta stratigraphy.
- Impact glass, breccia and shocked minerals.
- Meteorite fragments and projectile/target mixing.
- Melt sheets and cooling textures.
- Hydrothermal alteration zones and mineral veins.
- Gravity/magnetic anomalies and buried structures.
- Sediment layers and atmospheric fallout records.
- Ecological refugia, pioneer communities and post-impact succession.

Scan results should distinguish direct observations from inferred interpretations. A player may observe a glass spherule, infer high-temperature formation, then combine mineralogy, stratigraphy and geochemistry to identify an impact origin. Confidence should increase through independent evidence, not simply by scanning the same object repeatedly.

## 19. Calibration, uncertainty and scientific guardrails

Every model family should record its assumptions, calibration range and uncertainty. Impact energy can be well constrained only if mass and velocity are known; diameter estimates depend on albedo and density; target strength and porosity may be poorly known; atmospheric and ocean coupling add further uncertainty. Crater morphology is not a unique inversion of impactor properties.

Avoid:
- A universal crater diameter-to-impactor diameter multiplier.
- A single global extinction radius.
- Treating every ejecta particle as dust.
- Assuming every large impact produces a global winter.
- Assuming all impact energy becomes heat.
- Treating hydrothermal habitability as proof of abiogenesis.
- Treating crater counts as absolute ages without chronology and resurfacing.
- Generating secondary craters as independent primary impacts.
- Updating the same mass/energy reservoir in multiple subsystems.
- Claiming a physically simulated impact when the implementation is a calibrated event archetype.

## 20. Integrated scenario tests for future implementation planning

These are research scenarios and proposed future validation targets, not tests run in this study.

1. **Airless low-gravity moon:** high ejecta escape fraction, long ballistic transport, abundant secondaries, persistent crater morphology and limited atmospheric effects.
2. **Dense-atmosphere rocky planet:** strong entry filtering and airbursts for small objects, surface impacts for larger objects, atmospheric blast and aerosol transport.
3. **Oceanic impact:** seabed excavation, water vaporization, tsunami source generation, sediment resuspension and coastal inundation.
4. **Ice-shell ocean world:** fractured ice, local melt/brine pathways, transient exposure and possible subsurface exchange.
5. **Large basin on a wet crust:** melt sheet, fracture network, hydrothermal circulation, mineral alteration and microbial habitat succession.
6. **Giant protoplanetary collision:** mantle melting, volatile delivery/loss, angular-momentum redistribution, atmospheric erosion and debris disk formation.
7. **Impact during ecological drought:** interaction with pre-existing stress, wildfire, hydrological deficit and reduced recovery capacity.
8. **Buried ancient crater:** surface morphology erased while gravity, magnetic, geochemical and stratigraphic signals persist.
9. **Repeated bombardment:** overlapping ejecta, secondary-crater contamination, resurfacing and event lineage without duplicate mass.
10. **Uncertain incoming object:** orbit updates change probability; size and density uncertainty propagate into consequence ranges.

## 21. Implementation sequencing and dependency order

A future implementation should proceed in dependency order, not by adding visible crater content first:
1. Stable event identity, chronology, population priors and deterministic random streams.
2. Impactor and target material schemas with explicit units.
3. Energy/mass partition contract and uncertainty representation.
4. Crater scaling and morphology archetypes for a small set of target classes.
5. Ejecta mass/size/velocity distributions and ballistic deposition.
6. Secondary-crater lineage and bounded generation.
7. Geological damage, melt and persistent subsurface structure.
8. Atmospheric entry, blast and aerosol source terms.
9. Ocean/ice impact source terms and wave/hydrology coupling.
10. Hydrothermal heat-fluid-geochemistry coupling.
11. Ecological exposure, refugia, extinction and recovery.
12. Geological archive, scanning evidence and planetary chronology.
13. Risk estimation and observation/deflection gameplay, if desired.

This sequence is intentionally conservative. It creates trustworthy ownership and conservation contracts before expanding fidelity. A first playable impact can be a reduced, deterministic event archetype, provided the game labels its approximations honestly.

## 22. Research gaps and further domains exposed

The impact domain exposes additional research needs:
- Impactor population evolution, collisional cascades and orbital resonance migration.
- Atmospheric entry, fragmentation, ablation and airburst coupling across atmospheric compositions.
- High-pressure mineral physics, shock metamorphism and multiphase equations of state.
- Porous target compaction, granular ejecta and regolith mechanics.
- Crater scaling on icy, porous, layered, liquid and partially molten surfaces.
- Planetary ejecta transport, escape, temporary rings and satellite reaccretion.
- Impact-generated tsunami source physics and global ocean propagation.
- Impact-induced atmospheric chemistry, dust microphysics, soot and sulfate forcing.
- Fire regimes, ecological refugia and extinction selectivity.
- Hydrothermal reactive transport, mineral sealing and biosignature preservation.
- Impact chronology, crater-count statistics and resurfacing inversion.
- Gravity and magnetic anomaly preservation after crater degradation.
- Planetary defense orbit determination, uncertainty propagation and intervention dynamics.
- Giant-impact angular momentum, satellite formation and long-term orbital evolution.
- Coupled impact–volcanism–tectonics feedback and impact-triggered fault response.
- Impact-generated electrical discharge, lightning and atmospheric plasma.
- Impact effects on microbial dormancy, dispersal and evolutionary bottlenecks.
- Exoplanet impact environments and observational signatures of giant collisions.

## 23. Cross-domain integration map

| Domain | Impact contribution | Domain-owned response |
|---|---|---|
| Orbital dynamics and timekeeping | Encounter geometry, epoch, velocity | Orbit propagation, chronology and event timing |
| Planetary gravity/geodesy | Local gravity, curvature, reference position | Trajectories, coordinate transforms and gravity anomalies |
| Planetary interiors/geodynamics | Shock and thermal initial conditions | Melt evolution, mantle response and tectonic history |
| Geomorphology | Excavation, ejecta and fractured terrain | Erosion, sediment routing, burial and landscape recovery |
| Atmosphere/radiation | Gas, vapor, dust and aerosol source terms | Transport, chemistry, clouds and radiative forcing |
| Hydrology/ocean | Water displacement, heat and dissolved material | Waves, circulation, runoff, groundwater and chemistry |
| Cryosphere | Ice fracture, melting and ejecta | Ice flow, brines, refreezing and cryosphere feedbacks |
| Geochemistry | Melt, shocked minerals and volatile redistribution | Elemental reservoirs, reactions and mineral alteration |
| Biosphere | Exposure and habitat disturbance | Mortality, refugia, succession, food webs and evolution |
| Natural hazards | Primary event and secondary triggers | Blast, fire, tsunami, landslide and compound-risk orchestration |
| Remote sensing/scanning | Geological and atmospheric signatures | Observation, inference, uncertainty and scientific archives |
| Persistence/streaming | Event lineage and consequence records | Idempotent regional reconstruction and long-term memory |

## 24. Evidence base and selected references

1. NASA/JPL CNEOS, **Sentry: Earth Impact Monitoring**. Continuously updated impact-risk monitoring and explanation of how candidate objects enter and leave the risk table. https://cneos.jpl.nasa.gov/sentry/
2. Roche, M. J. et al. (2025), **Atmospheric Loss during Giant Impacts: Mechanisms and Scaling of Near- and Far-field Loss**, The Planetary Science Journal 6:149. https://doi.org/10.3847/PSJ/add929
3. Nakajima, M. & Wünnemann, K. (2023), **Planetary Impacts: Scaling of Crater Depth From Subsonic to Supersonic Conditions**, Journal of Geophysical Research: Planets. https://doi.org/10.1029/2023JE007823
4. Xu, R. et al. (2024), **Minimum velocity for impact ejecta to form secondaries on terrestrial bodies**, Communications Earth & Environment 5:641. https://www.nature.com/articles/s43247-024-01820-x
5. **Secondary craters and ejecta across the solar system: Populations and effects on impact-crater-based chronologies** (2018), Meteoritics & Planetary Science. https://doi.org/10.1111/maps.13057
6. **Advancing Current Understanding of Martian Impact-Generated Hydrothermal Systems Through Novel Coupled Modeling** (2025), Journal of Geophysical Research: Planets. https://doi.org/10.1029/2024JE008896
7. **Evolution of impact-generated hydrothermal systems in basaltic targets on Earth and implications for habitats on Mars** (2024), Icarus 417, 116140. https://doi.org/10.1016/j.icarus.2024.116140
8. Hardy, S. M. C. et al. (2026), **Impact Crater Hydrothermal Systems Support Rapid Microbial Enrichment and Diverse Metabolic Potential**, Geobiology 24(6), e70070. https://doi.org/10.1111/gbi.70070
9. **A long-lived impact-generated hydrothermal system at the Chicxulub impact structure** (2026), Communications Earth & Environment. https://www.nature.com/articles/s43247-026-03618-5
10. **Morphological Evolution of Impact Craters and Associated Gravity Anomalies: New Perspectives From Numerical Modeling** (2026), Earth and Space Science. https://doi.org/10.1029/2025EA004634
11. **Composition of Earth's initial atmosphere and fate of accreted volatiles set by core formation and magma ocean redox evolution** (2024), Earth and Planetary Science Letters 629, 118618. https://doi.org/10.1016/j.epsl.2024.118618
12. **The Origins and Evolution of Planetary Systems** (2023), Astrobiology, chapter including impact cratering and planetary-system evolution. https://doi.org/10.1089/ast.2021.0127

## 25. Seedrift-specific conclusions

Seedrift already has research foundations for planetary tectonics and interiors, geomorphology, natural hazards, atmospheric circulation and radiative transfer, ocean/hydrology, cryosphere, biogeochemistry, biosphere evolution, geodesy, gravity, timekeeping and planetary observation. Its current runtime has deterministic world sampling, regional simulation and some tectonic-relief signals, but this must not be mistaken for a physical impact engine. No impact population, hydrocode, crater chronology, ejecta transport, impact-generated hydrothermal system or global impact-risk model is verified as implemented by this research.

The correct future design is a deterministic, event-sourced impact framework with calibrated fidelity tiers, explicit energy and material partitions, causal lineage and strict domain ownership. It should generate geological history, not merely surface decoration. A crater is the visible trace of an event; the deeper simulation value lies in the altered crust, atmosphere, hydrosphere, chemistry, climate, ecology and archive that remain afterward.

**Research boundary:** This document is a research and architecture specification only. It does not assert that any proposed service, solver, physical process or gameplay feature has been implemented or validated in Seedrift.
