# Seedrift Cosmic Radiation, Radiolysis and Isotope Production Research — 2026-12-01

**Scope:** Galactic cosmic rays (GCR), solar energetic particles (SEP/SPE), atmospheric and regolith particle cascades, secondary radiation, depth-dependent shielding, cosmogenic isotope production, radiolysis, sputtering, radiation-driven surface chemistry, and long-term radiation records.

**Status:** Research and architecture guidance only. This document does not claim that Seedrift implements a particle-transport solver, isotope-production model, radiolysis chemistry, or calibrated radiation dosimetry.

## 1. Radiation environment: separate source populations

A planetary radiation environment is not a single flux. At minimum, distinguish:
- **Galactic cosmic rays:** high-energy nuclei arriving from outside the solar system; their intensity and spectrum are modulated by the heliosphere and stellar magnetic activity.
- **Solar energetic particles:** episodic energetic protons and heavier ions associated with solar eruptions and other acceleration processes; event spectra and composition vary.
- **Stellar energetic particles:** the analogous population for other stars, whose activity history can differ substantially from the present Sun.
- **Trapped magnetospheric particles:** electrons and ions stored and transported in planetary magnetic fields.
- **Secondary particles:** neutrons, protons, ions, electrons, positrons, photons, and other products created when primaries interact with atmosphere, surface, or structures.

The source spectra, angular distributions, time profiles, and particle species differ. A quiet-time GCR background and a short intense solar-particle event should not be merged into one scalar radiation level.

## 2. Particle cascades through atmospheres and solid material

Energetic particles lose energy through electromagnetic interactions, nuclear collisions, ionization, excitation, fragmentation, and secondary-particle production. The resulting field changes with atmospheric column, material composition, density, and depth.

In an atmosphere, the cascade can produce altitude-dependent ionization and secondary particle maxima. In regolith or rock, nuclear spallation and scattering generate neutrons and other secondaries. The dose or particle fluence can therefore be non-monotonic with depth: an initial layer may reduce primaries while producing secondaries, before deeper material attenuates the cascade.

A useful conceptual chain is:
1. Specify the incident species/energy/angular spectrum.
2. Transport primaries through layered atmosphere or material.
3. Generate secondary particles according to interaction channels.
4. Transport secondaries and account for decay/absorption.
5. Score particle fluence, deposited energy, ionization, and material changes by layer.
6. Convert to biological/material effect only with an explicitly selected response model.

This is why Monte Carlo transport tools such as Geant4 and AtRIS are used in research. They resolve detailed particle interactions and are not reasonable to reproduce as a general per-frame Godot simulation.

## 3. Shielding is composition- and spectrum-dependent

Atmospheric column and material areal density are often more useful first-order shielding descriptors than geometric thickness alone. A low-density metre and a high-density metre do not present the same target mass. Material composition also affects nuclear fragmentation and secondary production.

Shielding can reduce some primary components while generating secondary neutrons, photons, and charged particles. High-energy heavy ions fragment; neutron fields can become important behind or within shielding. Consequently:
- do not assume dose decreases exponentially with every added centimetre;
- do not assume all materials with equal mass thickness are equivalent;
- distinguish absorbed dose from equivalent/effective dose;
- specify particle species and energy range;
- account for geometry and directionality;
- avoid transferring a Mars or lunar dose number to a different atmosphere or material.

A Seedrift approximation should use a small set of calibrated shielding classes and depth bands, with separate primary attenuation and secondary-generation terms. It should expose uncertainty rather than pretending to be a transport calculation.

## 4. Atmospheric ionization and chemistry coupling

Ionization creates ions, electrons, excited species, and reactive radicals. These can alter atmospheric chemistry, including production and loss pathways for nitrogen oxides, hydrogen oxides, and other species depending on composition and altitude. The chemistry depends on particle energy deposition, neutral density, sunlight, temperature, and reaction kinetics.

A practical interface to a future upper-atmosphere chemistry service is an altitude-resolved ion-pair production rate, split by event/source class. Chemistry then consumes that forcing using species-specific reactions. Avoid turning radiation dose directly into arbitrary atmospheric toxicity; chemical products and lifetimes should mediate the effect.

AtRIS demonstrates a research architecture in which particle transport produces altitude-dependent ionization and dose fields that can feed atmospheric chemistry. It is a useful reference for the separation of transport and chemistry modules.

## 5. Radiolysis in ice, water and mineral matrices

Radiolysis is chemical change driven by ionizing radiation. Energy deposition can break molecular bonds and create radicals, ions, and molecular products. In water ice, irradiation can produce hydrogen and oxygen-bearing products; some products escape, while others remain trapped in pores or defects. Temperature, porosity, grain structure, radiation type, energy, and dose rate affect retention and reaction pathways.

Silicate/ice interfaces can undergo chemistry that differs from pure ice or pure mineral. Recent laboratory work reports electron-induced bond breaking and oxidation at irradiated ice-coated silicon interfaces under cryogenic conditions. Other experiments show that perchlorate radiolysis depends strongly on the surrounding matrix; silica and water can change reaction efficiency and products.

For Seedrift, model radiation chemistry as a material transformation with:
- material/phase and composition;
- absorbed-energy or dose proxy;
- temperature and porosity;
- product yields and uncertainty ranges;
- trapped versus released product fractions;
- reaction/annealing lifetime;
- explicit mass and charge balance.

Do not assume one universal radiolysis yield for all ices, salts, organics, and silicates. Laboratory analogs are highly condition-dependent.

## 6. Sputtering, desorption and volatile redistribution

Energetic ions and electrons can eject surface atoms or molecules. Photon-stimulated desorption, thermal desorption, sputtering, and radiolysis-driven release are distinct mechanisms, even if all contribute to a tenuous exosphere.

The yield depends on incident particle species and energy, surface composition, temperature, incidence angle, and binding environment. Ejected species may escape, fall back, migrate, become ionized, or be trapped in cold regions.

A reduced surface model should keep separate ledgers for:
- material removed from the surface;
- species released into a transient exosphere;
- species that escape;
- species redeposited elsewhere;
- chemically transformed residue.

This is particularly relevant for airless bodies and icy surfaces, where local time and temperature can control whether released volatiles persist or recondense.

## 7. Cosmogenic nuclide production and exposure history

Energetic particles and secondary neutrons can induce nuclear reactions in surface and near-surface materials, producing cosmogenic nuclides. Their abundance depends on exposure duration, incident spectrum, target elemental composition, shielding depth, geometry, and pre-exposure history.

Cosmogenic nuclides provide a record of irradiation and surface exposure. Different nuclides have different production channels, depth dependencies, and half-lives. Multiple nuclides can help constrain shielding and exposure history; a single concentration is generally ambiguous without assumptions about geometry and prior history.

For a game world, exact nuclear reaction networks are unnecessary unless isotope analysis is a core gameplay system. A better abstraction is a persistent exposure-history signature per geological sample:
- cumulative GCR exposure proxy;
- cumulative stellar-particle event proxy;
- shielding/depth history;
- target composition class;
- selected stable/radioactive isotope markers;
- uncertainty and reset/erosion history.

The record should change when material is buried, excavated, transported, or exposed. Erosion and sediment deposition can therefore reset or mix the exposure history.

## 8. Radiation effects on organics and habitability

Radiation can damage or transform organic molecules, but outcomes depend on molecule, matrix, temperature, shielding, dose rate, and whether reactive products recombine or escape. Radiation may destroy biosignatures, create new compounds, cross-link polymers, or drive synthesis in some environments. It should not be represented as a universal “life damage” coefficient.

A biological model should distinguish:
- acute high-dose events;
- chronic low-dose exposure;
- repair/recovery or turnover;
- shielding by water, rock, atmosphere, or tissue;
- species-specific tolerance and life-stage sensitivity;
- indirect effects through food, water, and habitat chemistry.

For microbial or subsurface habitats, even modest burial can substantially alter exposure compared with an exposed surface. But secondary particle production and local material composition mean that depth alone is not a complete predictor.

## 9. Space-weather event forcing and timescales

A flare-associated energetic-particle event can have a rapid onset and finite duration, while GCR background changes more slowly with stellar modulation. Atmospheric chemistry may respond and recover on yet another timescale; cosmogenic isotope records integrate exposure over much longer periods.

Keep at least four clocks:
- source event: seconds to days;
- particle transport and energy deposition: event-resolved or aggregated intervals;
- chemical/radiolytic relaxation: minutes to geological intervals, depending on process;
- isotope accumulation/decay and exposure history: years to millions of years.

Offline simulation should integrate bounded exposure and chemical increments rather than replay every particle or every second.

## 10. Seedrift architecture proposal

Keep the following responsibilities separate:
- **RadiationForcing:** source spectra/event envelopes for GCR, stellar energetic particles, and trapped populations.
- **ColumnTransportApproximation:** atmosphere/material shielding bands and approximate primary/secondary flux transfer.
- **EnergyDeposition:** absorbed energy and ionization forcing by layer.
- **RadiationChemistry:** atmospheric ion chemistry and solid/ice radiolysis.
- **SurfaceVolatileExchange:** sputtering, desorption, escape, and redeposition.
- **ExposureHistory:** persistent geological sample records and shielding changes.
- **BiologicalResponse:** species/material-specific damage, repair, and indirect ecological consequences.

A shared event descriptor should carry source class, duration, particle bands, angular/latitude dependence, affected columns, and integrated energy/fluence. It must not imply a full particle spectrum when only a coarse proxy is available.

## 11. Conservation, units and numerical safeguards

- Track particle fluence separately from absorbed energy; they are not interchangeable.
- Distinguish absorbed dose (energy per mass) from equivalent/effective dose, which includes radiation weighting and reference assumptions.
- Keep particle species and energy bands explicit.
- Do not add ionization energy and absorbed energy as independent inputs if they describe the same deposited energy.
- Conserve elemental inventories across radiolysis products, trapped species, released species, and escape sinks.
- Preserve charge balance in reaction networks.
- Keep every production/removal rate bounded by available reactants and source inventory.
- Account for secondary-particle production when approximating shielding.
- Label empirical yields and dose-response coefficients with their experimental conditions and uncertainty.
- Record mass/energy residuals and avoid double-counting event energy across atmospheric, surface, and biological systems.

## 12. Recommended Seedrift implementation tiers

**Tier 0 — exposure metadata:** store stellar event history, GCR background proxy, atmospheric column, surface material class, and sample shielding history. No transport solver.

**Tier 1 — gameplay exposure:** derive separate surface/upper-atmosphere exposure indices for quiet GCR and transient energetic-particle events; allow terrain/structure/water shielding classes.

**Tier 2 — secondary/chemistry proxy:** add altitude/depth bands, approximate secondary production, ionization forcing, and selected atmospheric/ice radiolysis reactions with explicit product ledgers.

**Tier 3 — geology and ecology history:** expose isotope/exposure signatures on samples; couple material transformations and biological stress to dose history, shielding, and recovery.

**Tier 4 — offline scientific experiments:** compare reduced models with Geant4/AtRIS or published transport results for selected compositions and planetary profiles. Do not run a full Monte Carlo particle shower per gameplay frame.

## 13. Validation scenarios

When implementation is explicitly approved, compare:
- identical incident GCR spectra across thin, dense, and absent atmospheres;
- same areal density with different material compositions;
- dose/fluence versus depth where secondary buildup may create non-monotonic behavior;
- quiet background versus finite SEP event;
- different solar modulation states;
- exposed versus buried regolith samples;
- water ice, porous ice, silica-rich matrix, and perchlorate-bearing analogs;
- radiolysis product retention at different temperatures and porosities;
- surface sputtering with escape versus redeposition;
- isotope accumulation under changing burial/exposure/erosion history.

Check that all species and energy ledgers balance and that the approximation reproduces qualitative trends rather than claiming exact dosimetry.

## 14. Source notes

- Banjac et al. (2019), *The Atmospheric Radiation Interaction Simulator (AtRIS): Description and Validation*, Journal of Geophysical Research: Space Physics — Geant4-based planetary atmospheric particle transport and ion-pair production.
- *Benchmarking Geant4 for Simulating Galactic Cosmic Ray Interactions Within Planetary Bodies* (2018), Earth and Space Science — comparison with Apollo 17 lunar neutron measurements and sensitivity to physics-list assumptions.
- *Radiation Transport Through the Martian Atmosphere as a Function of the Zenith Angle* (2025), Journal of Geophysical Research: Planets — atmospheric geometry, secondary particle transport, and particle-angle dependence.
- *Modelling of the dose-rate variations with depth in the Martian regolith using GEANT4* (2007) — depth-dependent dose and secondary particle buildup.
- *Cosmogenic Nuclides* (Oxford Research Encyclopedia, 2021) — production by GCR/SCR and secondary particles, exposure ages, shielding dependence, and depth effects.
- Hidaka (2026), *Isotopic variations of solar planetary materials caused by neutron capture reactions in space*, Radiation Protection Dosimetry — neutron-capture isotope signatures in meteorites and lunar materials.
- *Electron-Induced Radiolysis of Water Ice and the Buildup of Oxygen* (2024), Journal of Geophysical Research: Planets — laboratory measurements of water-ice radiolysis products and trapping.
- *Detection of Simulated Space Weathering on Electron Irradiated Water-Ice Coated Silicon* (2026), ACS Earth and Space Chemistry — electron-induced oxidation at cryogenic ice/mineral interfaces.
- *Perchlorate radiolysis in silicate matrices and ice on Mars and Europa* (2026), Icarus — matrix-dependent radiolysis efficiency and products.
- *Cosmic ray effects on the isotope composition of hydrogen and noble gases in lunar samples* (2020), Earth and Planetary Science Letters — isotope production and dependence on flux, composition, geometry, and shielding.

## 15. Limits and interpretation

Particle transport, nuclear reaction cross-sections, biological weighting, and radiolysis yields are specialized domains. Published values depend on incident spectra, target geometry, material composition, temperature, and the selected dosimetric quantity. A Seedrift reduced-order model should preserve the separation of source, transport, energy deposition, chemistry, and biological response. It must not present game-scale indices as clinical dose, validated dosimetry, or predictive radiation transport.
