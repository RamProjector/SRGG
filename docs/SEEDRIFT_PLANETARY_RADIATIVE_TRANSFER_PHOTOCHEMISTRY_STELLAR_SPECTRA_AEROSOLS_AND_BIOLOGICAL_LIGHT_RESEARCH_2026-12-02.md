# Seedrift Planetary Radiation, Radiative Transfer, Photochemistry, Aerosols and Biological Light

**Date:** 2026-12-02  
**Project:** Seedrift (SRGG)  
**Status:** Research and proposed architecture; no runtime implementation claimed  
**Scope:** Stellar spectra, planetary energy budgets, atmospheric radiative transfer, gas spectroscopy, clouds, aerosols, photochemistry, UV exposure, surface optics, ocean optics, photosynthesis, biological photoreception, atmospheric escape and exoplanet generalization.

---

## 1. Executive synthesis

Radiation is the coupling mechanism connecting a star to a planet's atmosphere, surface, oceans, ice, chemistry and biosphere. It is not equivalent to temperature, sunlight intensity or a single “daylight” scalar. Incoming radiation is distributed across wavelength, direction, time and polarization. Matter absorbs, scatters, reflects, transmits, refracts, fluoresces and emits radiation. Absorbed energy changes material temperature and phase; photons can also drive chemical reactions without first becoming heat.

A planetary radiation model therefore needs at least two distinct but coupled pathways:

1. **Radiative energy transfer:** energy fluxes absorbed, scattered, reflected, transmitted and thermally emitted by the star, atmosphere, clouds, aerosols, surface and ocean.
2. **Photochemical photon transfer:** wavelength-dependent photon flux drives photolysis and photoexcitation, changing molecular composition, radical populations, biological damage and energy capture.

The radiative-transfer equation expresses the change in spectral radiance along a path as the balance of extinction and source terms. In a simplified form, absorption and scattering remove radiation from a beam, while thermal emission and scattering into the beam add radiation. The 2026 review of exoplanet atmospheric retrievals restates this governing structure and highlights the need to know spectral absorption and scattering properties. [1] Detailed line-by-line spectroscopy is accurate but expensive; correlated-k methods compress spectral absorption into computationally tractable distributions and are widely used in climate models. [2]

Atmospheric photochemistry is coupled to radiation, transport and multiphase chemistry. A 2026 open-access atmospheric chemistry synthesis explicitly connects gas-phase chemistry to particle phases, while a 2026 review documents nonlinear photochemical behavior and sensitivity to transport and illumination. [3][4] Organic haze is a planetary process, not merely a Titan-specific curiosity: a 2026 review finds that oxygen- and sulfur-bearing precursors can alter haze formation and particle properties, and that methane-rich Titan analogues are insufficient to represent all atmospheres. [5]

For Seedrift, the recommended architecture is a **spectral-band radiation service plus domain-owned optical and chemical properties**. It should calculate directional and spectral energy budgets at a resolution appropriate to each LOD, then expose derived products such as surface shortwave heating, longwave cooling, UV dose, PAR/PUR, photolysis rates and underwater light availability. Atmosphere, clouds, aerosols, surface materials, ocean water and organisms provide optical/chemical properties; no single radiation service should own their inventories.

## 2. Existing Seedrift foundations and limits

Known foundations from prior repository research:
- Seeded planetary climate, moisture, elevation and biome sampling.
- Weather and atmosphere approximations with gas composition, regional wind, clouds, precipitation and temperature.
- Atmospheric gas species including oxygen, carbon dioxide, methane, ammonia, hydrogen sulfide, sulfur dioxide, water vapor and spores.
- Simplified atmospheric reactions and vertical/horizontal transport.
- Surface terrain, snow/ice research, hydrology, ocean and ecological research.
- Photosynthesis and plant physiology research.
- Regional deterministic simulation and persistence.

These foundations do not establish a spectral radiative-transfer solver, wavelength-resolved gas absorption, cloud/aerosol optical properties, UV photochemistry, surface BRDF, ocean underwater light field, photobiology or a closed planetary energy budget. Existing temperature and atmosphere approximations must not be described as if they already model these mechanisms.

## 3. Radiation quantities and units

The system must distinguish related but non-interchangeable quantities.

- **Radiant energy:** joules (J).
- **Radiant power / radiant flux:** watts (W = J s⁻¹).
- **Irradiance:** watts per square metre (W m⁻²) incident on a surface.
- **Radiant exitance:** W m⁻² leaving a surface.
- **Radiance:** W m⁻² sr⁻¹ per wavelength or frequency interval.
- **Spectral irradiance:** irradiance per wavelength interval, e.g. W m⁻² nm⁻¹.
- **Photon flux:** photons m⁻² s⁻¹, often expressed as mol photons m⁻² s⁻¹.
- **Photon energy:** E = h c / λ.
- **Optical depth:** dimensionless integrated extinction along a path.
- **Albedo:** reflected fraction under a specified illumination and geometry.
- **Emissivity:** ratio of emitted thermal radiation to blackbody emission under defined conditions.
- **Absorptance, reflectance and transmittance:** energy fractions, with conservation requiring their sum to one for a passive boundary when all relevant channels are included.

Photon flux and energy flux are not interchangeable: equal watts at different wavelengths contain different photon counts and have different chemical effectiveness.

## 4. Stellar forcing and planetary orbital geometry

### 4.1 Stellar spectrum

A star emits a spectrum shaped by its effective temperature, surface gravity, metallicity, activity and spectral features. A blackbody is a useful first approximation, not a complete stellar spectrum. Real stellar spectra contain absorption lines, emission features, flares and time variability.

For a planet, the top-of-atmosphere spectral irradiance depends on stellar luminosity, star–planet distance and orbital position. For an ideal isotropic source, flux decreases with the square of distance. Eccentric orbits create seasonal forcing even without axial tilt.

### 4.2 Spectral classes and biological consequences

A hot star can provide proportionally more UV; a cool star shifts energy toward red and near-infrared wavelengths. This changes:
- Atmospheric photolysis rates and ozone-like shielding.
- Surface heating and snow/ice melt.
- Photosynthetic photon availability and pigment selection.
- Photochemical haze production.
- Upper-atmosphere heating and escape.

Do not scale all wavelengths by one luminosity multiplier when the stellar spectral shape changes.

### 4.3 Rotation, obliquity and seasons

Local solar incidence depends on latitude, longitude, axial tilt, rotation, orbital phase, terrain slope and horizon occlusion. Seasonal forcing also depends on orbital eccentricity and precession. A radiation system should receive geometry from planetary/orbital state rather than embedding it in biome code.

### 4.4 Stellar variability

Flares, spots, activity cycles and long-term stellar evolution alter total and spectral irradiance. For gameplay, these can be represented by deterministic event envelopes and climatological cycles rather than resolving stellar magnetohydrodynamics.

## 5. Planetary energy budget

At the top of atmosphere, incoming stellar energy is balanced over time by reflected shortwave radiation and outgoing thermal infrared radiation, with transient storage in atmosphere, land, ocean, ice and subsurface. At the surface, energy is partitioned among reflected shortwave, absorbed shortwave, net longwave, sensible heat, latent heat, ground/ocean heat storage and phase changes.

A simplified global balance is:

- Incoming stellar energy.
- Reflected shortwave by clouds, aerosols, atmosphere and surface.
- Absorbed shortwave by atmosphere and surface.
- Outgoing longwave emission to space.
- Energy storage and redistribution.

The surface balance must include radiation exchanged between surface and atmosphere; do not subtract atmospheric absorption twice. Atmospheric longwave emission is both downward to the surface and upward to space.

### 5.1 Energy ledger

Each radiation step should record:
- Source object or boundary.
- Wavelength band.
- Direction/angle or angular approximation.
- Incident energy.
- Absorbed energy by domain.
- Reflected/scattered energy.
- Transmitted energy.
- Emitted energy.
- Time interval and location.
- Numerical residual.

The global ledger should close within a configured numerical tolerance. Local cells can gain or lose energy through horizontal/vertical transport, but global energy should not appear or disappear.

### 5.2 Energy storage

Absorbed energy changes temperature according to heat capacity, phase and material properties. Water, soil, rock, vegetation, snow and ice have different heat capacities and conductivities. During melting/freezing, latent heat dominates temperature response near the phase transition.

## 6. Electromagnetic spectrum and practical bands

A game-scale model should use a small set of bands chosen for distinct physical and biological interactions. Example bands:
- UV-C and far UV: strongly absorbed by many atmospheres; relevant to upper-atmosphere chemistry.
- UV-B: biological damage and photochemistry; strongly affected by ozone-like absorbers.
- UV-A: penetrates more deeply and drives some photochemistry and fluorescence.
- Visible / PAR (roughly 400–700 nm): photosynthesis and visual ecology.
- Near infrared: significant stellar heating, water absorption and vegetation interactions.
- Shortwave infrared: water/ice/mineral/vegetation diagnostic absorption.
- Thermal infrared: planetary and atmospheric heat emission.

Band boundaries are an engineering approximation. Species-specific photolysis requires wavelength-resolved cross sections or fitted sub-bands. Do not assume a band-integrated value is adequate for every photochemical reaction.

## 7. Atmospheric radiative transfer

### 7.1 Governing equation

Along a ray, spectral radiance changes due to absorption, out-scattering, in-scattering and emission. In a simplified scalar form:

dIλ/ds = -(αλ + σλ) Iλ + jλ + scattering-in

where α is absorption coefficient, σ is scattering coefficient, and j is emission source. The full scattering term depends on incoming directions through a phase function. Polarization may matter for detailed remote sensing but can be omitted in the initial game model.

### 7.2 Optical depth

Optical depth integrates extinction along a path. Large optical depth means the direct beam is strongly attenuated; small optical depth means a more transparent path. Optical depth is wavelength-dependent and depends on gas abundance, pressure, temperature, particle size and path geometry.

### 7.3 Beer–Lambert attenuation

For a purely absorbing homogeneous path, transmitted intensity decreases exponentially with optical depth. This is a useful diagnostic, but it is not a complete atmosphere model because scattering can redirect photons and thermal emission adds radiation.

### 7.4 Direct and diffuse radiation

Direct beam arrives from the stellar disk; diffuse radiation has been scattered by molecules, aerosols and clouds. Diffuse light can illuminate shaded surfaces and plant understories. The ratio varies with solar elevation, cloud, haze and atmospheric composition.

### 7.5 Multiple scattering

Photons can scatter repeatedly between layers and surface. A single-scattering approximation can fail in optically thick clouds, dense haze, snow and bright surfaces. Two-stream approximations can be useful for climate-scale fluxes; local visual effects may use precomputed or approximate sky illumination.

## 8. Gas absorption and greenhouse behavior

Molecules absorb at specific rotational-vibrational bands and lines. The strongest greenhouse behavior depends on spectral overlap with planetary thermal emission, atmospheric abundance, pressure broadening, temperature, vertical profile and clouds.

### 8.1 Key absorbers

Potential gases include water vapor, carbon dioxide, methane, nitrous oxide, ozone, sulfur dioxide and other planet-specific species. Their spectral roles differ:
- Water vapor absorbs broadly in infrared and near-infrared bands.
- CO2 has strong infrared bands and pressure-dependent line behavior.
- Methane absorbs in multiple infrared/near-infrared regions.
- Ozone strongly absorbs UV and also has infrared bands.
- SO2 and other volcanic gases can affect UV and infrared radiative transfer.
- Hydrogen-rich atmospheres require collision-induced absorption and different opacity treatments.

### 8.2 Pressure broadening and atmospheric mass

Spectral line widths depend on pressure and temperature. Atmospheric pressure also affects column mass and scattering. A fixed gas fraction does not imply a fixed radiative effect if surface pressure changes.

### 8.3 Water-vapor feedback

Warming can increase atmospheric water vapor, which changes infrared opacity. The strength of the feedback depends on humidity, vertical temperature structure and cloud response. Do not add a separate arbitrary “humidity greenhouse bonus” on top of a radiation calculation that already includes water-vapor absorption.

### 8.4 Collision-induced absorption

Some gases absorb through transient collision-induced dipoles, important in dense hydrogen/helium atmospheres and certain pressure regimes. This is essential for generalized planetary atmospheres.

### 8.5 Window regions

Atmospheric windows allow portions of thermal radiation to escape more readily. Clouds, haze and gas composition can close or shift windows. A few broad bands can represent the dominant windows for a particular planetary profile.

## 9. Molecular and aerosol scattering

### 9.1 Rayleigh scattering

Molecules much smaller than wavelength scatter more strongly at shorter wavelengths, producing wavelength-dependent sky color and altering direct/diffuse light. Rayleigh scattering depends on molecular number density and refractive properties.

### 9.2 Mie and non-spherical particle scattering

Aerosols and cloud droplets with sizes comparable to wavelengths require particle-size-dependent scattering. Real particles may be irregular, absorbing, coated or aggregated. A single “haze opacity” misses the dependence on size, composition and spectral band.

### 9.3 Phase functions

Scattering is directional. Forward scattering is common for larger particles; Rayleigh scattering has a different angular pattern. A phase function or asymmetry parameter can approximate this in reduced models.

### 9.4 Aerosol optical properties

For each aerosol class, store:
- Size distribution.
- Refractive index or effective optical constants by band.
- Extinction coefficient.
- Single-scattering albedo.
- Scattering phase/asymmetry parameter.
- Vertical distribution and lifetime.
- Hygroscopic growth behavior.
- Chemical composition and source/sink.

A 2026 review of satellite aerosol single-scattering albedo retrievals reports that global retrievals remain limited and uncertain, reinforcing that aerosol absorption cannot be inferred from aerosol optical depth alone. [6]

## 10. Clouds and radiation

Clouds both reflect incoming shortwave radiation and absorb/emit longwave radiation. Net effect depends on altitude, optical thickness, particle size, phase, coverage, surface background, solar angle and atmospheric temperature.

### 10.1 Cloud optical thickness

Cloud water/ice path, droplet/crystal size and vertical structure determine optical behavior. A cloud fraction alone is not enough to infer radiative forcing.

### 10.2 Cloud phase and particle size

Liquid droplets, ice crystals and mixed-phase clouds have different optical and microphysical properties. Ice crystal shape influences scattering and longwave behavior.

### 10.3 Shortwave and longwave competition

Low thick clouds often strongly reflect sunlight while emitting longwave radiation at temperatures closer to the surface. High thin clouds can have weaker shortwave effects but significant longwave effects. This is not a universal simple sign rule; geometry and state matter.

### 10.4 Cloud overlap

Cloud layers can overlap vertically. Random, maximum or maximum-random overlap assumptions produce different column transmission. A coarse model should define its overlap approximation explicitly.

### 10.5 Cloud–aerosol interactions

Aerosols can act as cloud condensation or ice nuclei, modify droplet number and size, influence cloud lifetime and precipitation, and alter cloud optical depth. These are coupled microphysical pathways; avoid treating aerosols only as an independent visual haze.

## 11. Atmospheric aerosols, dust, smoke and volcanic haze

Aerosols originate from dust, sea spray, volcanic emissions, wildfire smoke, biological particles, industrial/biotic emissions and photochemical particle formation.

### 11.1 Sources and sinks

Aerosol mass changes through emission, nucleation, condensation, coagulation, chemical aging, wet deposition, dry deposition and sedimentation. The aerosol inventory must be conserved across these processes, with mass transferred to clouds, surface deposits or chemical products.

### 11.2 Direct radiative effects

Particles scatter and absorb solar and thermal radiation. Absorbing black carbon can heat the atmosphere while darkening snow/ice; scattering sulfate aerosols can cool the surface in some conditions.

### 11.3 Indirect effects

Aerosol particles alter cloud droplet/crystal formation and cloud properties. This can change cloud reflectance, precipitation and lifetime. Effects are highly state-dependent.

### 11.4 Volcanic aerosol

Large eruptions can inject sulfur gases that form sulfate aerosols, changing planetary reflectance and stratospheric heating. The effect depends on injection altitude, sulfur amount, particle growth, transport and removal. Volcanic ash and sulfate aerosol are distinct materials and should not share one lifetime or optical profile.

### 11.5 Organic haze

Photochemical haze can form from hydrocarbons and other precursors. Recent 2026 review literature indicates that oxygen- and sulfur-containing precursors can alter particle composition and production, so Titan-style methane-only recipes should not be generalized to every atmosphere. [5]

## 12. Surface optical properties

The surface reflects and absorbs radiation according to material, wavelength, roughness, moisture, grain size, biological cover and illumination/view geometry.

### 12.1 Spectral albedo

Albedo varies by wavelength. Snow and ice are generally bright in visible wavelengths but absorb more strongly in parts of the infrared; vegetation has characteristic visible absorption and near-infrared reflectance; water is strongly wavelength- and angle-dependent.

### 12.2 Bidirectional reflectance

A surface does not necessarily reflect equally in every direction. BRDF captures dependence on illumination and viewing geometry. Full BRDF is unnecessary for every gameplay calculation, but directional effects matter for water, ice, leaves and rough terrain.

### 12.3 Soil and rock

Mineral composition, grain size, weathering rind, moisture and surface roughness influence reflectance. Wet soil often darkens because water changes refractive interfaces and absorption.

### 12.4 Vegetation

Leaf pigments absorb visible wavelengths; internal leaf structure can strongly reflect near-infrared. Canopy architecture, leaf angle, shadowing and multiple scattering determine canopy reflectance. The optical signal should not be mistaken for direct photosynthetic productivity.

### 12.5 Snow and ice

Fresh snow, aged snow, dirty snow, glacier ice and melt ponds have different spectral reflectance. Soot, dust and biological pigments can lower albedo and accelerate melt. This should couple to the cryosphere system's snow/ice state rather than use a separate radiation-only snow inventory.

### 12.6 Surface emissivity

Thermal infrared emission depends on temperature and emissivity. Many natural surfaces are close to blackbody emitters in broad bands, but material-specific emissivity matters for remote sensing and precise surface energy balance.

## 13. Ocean optics and underwater radiation

Water strongly absorbs red and infrared wavelengths, while blue-green light can penetrate farther depending on dissolved and suspended material. Underwater irradiance is reduced by absorption and scattering by pure water, phytoplankton, detritus, suspended sediment and colored dissolved organic matter.

### 13.1 Inherent optical properties

Absorption and scattering coefficients describe the medium independently of illumination geometry. They vary with wavelength and constituents.

### 13.2 Apparent optical properties

Diffuse attenuation, reflectance and euphotic depth depend on both medium and light field. They should not be treated as fixed material constants.

### 13.3 Photic zones

PAR is conventionally defined around 400–700 nm. Photosynthetically usable radiation can be narrower and organism-specific because pigments absorb different wavelengths. The photic/euphotic depth varies with incident irradiance, chlorophyll, suspended particles and dissolved organic matter. [7]

### 13.4 Ocean darkening and spectral shifts

A 2025 global analysis of ocean color reported changes in diffuse attenuation and photic-zone depth across ocean regions. [8] A 2026 study projected regionally varying shifts in blue-to-green underwater light spectra and found consequences for phytoplankton pigment strategies. [9] Thus, light availability is not merely “sunlight decreases with depth”: spectral quality and ecosystem composition coevolve.

### 13.5 Underwater light field

A practical ocean model can compute band-specific irradiance by depth using attenuation coefficients and local surface forcing. Suspended sediment, blooms, river plumes, dissolved organic matter and mixing alter clarity and light penetration.

## 14. Photochemistry fundamentals

Photochemistry occurs when molecules absorb photons and enter excited states or dissociate. The rate depends on photon flux, absorption cross section, quantum yield and wavelength.

### 14.1 Photolysis rate

A photolysis rate coefficient can be expressed as an integral over wavelength of actinic photon flux multiplied by absorption cross section and quantum yield. It is not determined by total sunlight alone.

### 14.2 Actinic flux

Actinic flux counts photons arriving from all directions, not only the downward direct beam. Diffuse scattering can substantially affect photolysis, especially under clouds and haze.

### 14.3 Quantum yield

Only a fraction of absorbed photons may produce a specified reaction. Quantum yield can depend on wavelength, temperature, pressure and molecular state.

### 14.4 Excited-state pathways

Absorbed energy may lead to dissociation, isomerization, fluorescence, phosphorescence, internal conversion, collisional quenching or energy transfer. A simple game model should represent only reactions that affect persistent planetary state.

## 15. Atmospheric photochemical networks

Photochemistry drives ozone formation/destruction, radical cycles, methane oxidation, sulfur chemistry, organic haze and atmospheric oxidizing capacity.

### 15.1 Radical chemistry

Photolysis can produce radicals that react rapidly and propagate chains. Hydroxyl-like radicals can control lifetimes of methane and many trace gases. Radical abundance depends on light, water vapor, ozone-like precursors and transport.

### 15.2 Ozone-like shielding

Ozone forms and is destroyed through coupled photochemical reactions. It absorbs strongly in UV and can protect surface ecosystems. Catalytic cycles involving chlorine-, bromine- or other reactive species can accelerate destruction.

### 15.3 Methane oxidation

Methane oxidation depends on oxidant availability, temperature, water vapor, UV-driven radical production and transport. It influences CO2, water and organic intermediate abundance.

### 15.4 Sulfur chemistry

Volcanic SO2 can oxidize to sulfuric acid and sulfate aerosols. Gas-phase and aqueous/cloud chemistry both matter. Sulfur aerosol production links volcanic emissions, clouds, radiation and deposition.

### 15.5 Nitrogen chemistry

NOx and related species participate in ozone formation and destruction. Lightning, biology, combustion and photochemistry can supply nitrogen oxides. Reaction pathways depend strongly on atmospheric composition and stellar spectrum.

### 15.6 Organic chemistry and haze

Hydrocarbon photochemistry can produce complex organic molecules and aerosols. The chemistry depends on C/O ratio, hydrogen availability, sulfur and oxygen precursors, UV spectrum, temperature and pressure. [5]

## 16. Multiphase chemistry and cloud processing

Atmospheric chemistry does not occur only in the gas phase. Aerosol water, cloud droplets, ice particles and surface films provide reaction environments.

A 2026 open-access synthesis explicitly treats atmospheric chemistry as a gas-to-multiphase system. [3] Seedrift's chemistry model should distinguish:
- Gas-phase species.
- Aerosol-bound species.
- Dissolved cloud-water species.
- Ice/snow-associated species.
- Deposited surface species.

Partitioning depends on solubility, pH, temperature, ionic strength, particle surface chemistry and phase state. Wet deposition transfers material to surface water/soil; dry deposition transfers it to surfaces. Aerosol and cloud chemistry must not silently create or destroy elemental mass.

## 17. UV environment and biological exposure

UV exposure depends on stellar spectrum, atmospheric absorption, solar angle, altitude, cloud, aerosols, ozone-like shielding, surface reflectance and water depth.

### 17.1 UV dose

Biological effect depends on wavelength-weighted dose, not total UV energy alone. Action spectra weight wavelengths according to a biological endpoint such as DNA damage, photosynthesis inhibition or erythema. A game model can use separate weighted dose channels for DNA/protein damage and photoinhibition.

### 17.2 Repair and acclimation

Organisms may use photoreactivation, nucleotide excision repair, antioxidants, pigments, behavioral avoidance, protective structures and dormancy. Net biological stress depends on damage and repair over time.

### 17.3 Canopy and habitat shielding

Canopy, caves, soil, water, snow and rock overhangs attenuate UV. Habitat-level exposure should be calculated from local shielding, not only planetary latitude.

### 17.4 UV ecological selection

UV stress can favor pigmentation, protective compounds, life-cycle timing, depth distribution and nocturnal behavior. These are evolutionary/eco-physiological responses, not universal immediate damage multipliers.

## 18. Photosynthetically active radiation and biological light use

### 18.1 PAR versus total solar energy

Photosynthesis depends on usable photons, not simply watts of total sunlight. PAR is a practical range; actual usable spectrum depends on pigment absorption, photosystem properties and organism type.

### 18.2 Photosynthetic response curves

Photosynthesis often rises with photon flux at low light, then saturates; at high light, photoinhibition can occur. Temperature, CO2, water, nutrients and stomatal conductance also constrain carbon fixation.

### 18.3 Canopy light competition

Canopies partition light vertically and horizontally. Leaf angle, clumping, crown geometry, sunflecks and diffuse/direct ratio affect understory light. A canopy radiative model should feed plant photosynthesis rather than apply one biome productivity multiplier.

### 18.4 Pigment adaptation

Chlorophylls, carotenoids, phycobiliproteins and other pigments absorb different spectral bands. Organisms can acclimate pigment abundance and composition. The 2026 phytoplankton study indicates that spectral variability and pigment flexibility can influence relative fitness. [9]

### 18.5 Photoprotection

Non-photochemical quenching, xanthophyll cycles, carotenoids, antioxidant systems and dynamic antenna regulation protect photosystems under excess light. These mechanisms help distinguish high irradiance from high productivity.

### 18.6 C3, C4 and CAM coupling

Photosynthetic pathway changes carbon acquisition and water-use efficiency, but light absorption still depends on pigments and canopy optics. The radiation service supplies usable light; plant physiology owns assimilation and carbon allocation.

## 19. Biological photoreception and visual ecology

Light also carries information. Organisms use photoreceptors to detect day length, dawn/dusk, polarization, color, intensity and movement.

- Circadian entrainment depends on timing and spectral sensitivity.
- Seasonal photoperiod can trigger migration, flowering, reproduction and dormancy.
- Polarization sensitivity can support navigation in some taxa.
- Spectral sensitivity affects foraging, camouflage and predator detection.
- Bioluminescence is internally generated light and belongs to biological energy/communication systems, but its propagation uses the optical medium.

A unified optical field can provide environmental signals, but visual perception should remain species-specific.

## 20. Radiation and cryosphere coupling

Radiation drives snow and ice energy balance. Spectral albedo matters because snow/ice reflect visible wavelengths strongly but absorb more in near-infrared; impurities and biological pigments darken surfaces. Cloud longwave forcing can warm surfaces while shortwave reflection cools them. Sea-ice loss changes surface absorption and ocean heat storage. Permafrost temperature responds to surface radiation, snow insulation and vegetation shading.

The cryosphere module should consume net radiative and turbulent fluxes; it should not recalculate solar heating independently. Melt/refreeze transfers latent heat and water through the shared energy/hydrology ledgers.

## 21. Radiation and atmospheric escape

High-energy UV and X-ray radiation can heat upper atmospheres, drive ionization and photochemistry, and contribute to atmospheric escape. Escape depends on stellar activity, planetary gravity, upper-atmosphere composition, magnetic environment, cooling pathways and hydrodynamic response.

Photolysis can create light atoms/molecules that escape more readily. Ionization creates charged particles and changes conductivity and chemistry. For Seedrift, represent long-term atmospheric loss as a slow planetary budget process with high-energy stellar forcing, not as a per-frame particle simulation.

## 22. Radiation on worlds beyond Earth

A generalized planetary model must parameterize:
- Stellar spectral energy distribution and activity.
- Orbital distance, eccentricity and rotation.
- Atmospheric pressure and composition.
- Molecular absorption and collision-induced absorption.
- Aerosol/haze composition and particle size.
- Surface and ocean optical properties.
- Gravity and atmospheric scale height.
- Solvent/volatile phase behavior.
- Biological pigment/action spectra.

### 22.1 Thick CO2 atmospheres
Pressure broadening, collision-induced absorption, clouds and dust can strongly affect radiative balance. Simple Earth-derived greenhouse coefficients are unsafe.

### 22.2 Hydrogen-rich atmospheres
Collision-induced absorption and high-pressure chemistry become important; Earth-like gas band tables may fail.

### 22.3 Methane-rich worlds
Organic haze and methane photochemistry can dominate optical properties, with atmospheric haze altering both climate and surface UV/visible environment.

### 22.4 Ocean worlds
Ice cover, ocean salinity, hydrothermal energy and spectral penetration determine whether photosynthetic light reaches liquid water. Chemosynthesis may dominate below optically accessible depths.

### 22.5 Tidally locked planets
Permanent day/night geometry creates strong horizontal gradients. Atmospheric and ocean transport redistribute heat; cloud feedback may be highly location-dependent.

## 23. Computational radiative-transfer methods

### 23.1 Line-by-line
Resolves individual spectral lines at high spectral resolution. It is accurate and valuable for reference calculations but too expensive for every cell and timestep.

### 23.2 Correlated-k
Groups absorption coefficients into probability distributions within bands, retaining important spectral absorption behavior at lower cost. It is a strong candidate for offline table generation or selected high-fidelity columns. [2]

### 23.3 Band models
Use a small number of broad spectral intervals with precomputed gas optical properties. This is suitable for a game-scale planetary model if bands are chosen to preserve major greenhouse, UV and biological distinctions.

### 23.4 Two-stream approximations
Represent upward and downward fluxes using a small angular set. Useful for column energy budgets, but cannot resolve detailed angular sky radiance.

### 23.5 Discrete ordinates and Monte Carlo
Discrete ordinates resolve multiple directions; Monte Carlo traces photon packets statistically. These are useful for reference, specialized scenes and offline calibration, but expensive for full planetary simulation.

### 23.6 Lookup tables and reduced-order models
Precompute optical depth, transmission, heating rates and photolysis rates over pressure, temperature, composition, solar zenith and aerosol/cloud state. Interpolate at runtime with bounded extrapolation.

## 24. Proposed Seedrift architecture

### 24.1 RadiationForcing / RadiativeTransfer service
A proposed service computes band-resolved incident, absorbed, reflected, transmitted and emitted fluxes. It owns neither gas inventories nor surface materials; it reads their optical properties and writes energy transfer results to the energy ledger.

### 24.2 Domain ownership
- Star/orbit: stellar spectrum, luminosity, variability and orbital geometry.
- Atmosphere: gas concentrations, vertical profiles, pressure, temperature, chemistry.
- Cloud system: liquid/ice water, particle properties, cloud fraction and overlap.
- Aerosol system: particle mass, size, composition, optics and deposition.
- Surface materials: spectral reflectance/emissivity/roughness.
- Cryosphere: snow/ice mass, grain structure, impurities and melt state.
- Ocean: water optical properties, dissolved/particulate matter and underwater light.
- Vegetation/ecology: pigments, canopy structure, photosynthetic response and photodamage/repair.
- Photochemistry: reaction networks, cross sections, quantum yields and products.
- Radiation service: transport solution and energy/photon flux diagnostics only.

### 24.3 Data contracts
Each band result should include:
- Wavelength interval or spectral identifier.
- Direct and diffuse downwelling flux.
- Upwelling flux.
- Absorbed flux by layer/domain.
- Transmitted flux.
- Optical depth and single-scattering albedo.
- Solar zenith and geometry metadata.
- Timestep and region identity.
- Numerical energy residual.

Photolysis output should include reaction ID, wavelength-integrated rate coefficient, actinic flux source, quantum yield model and uncertainty metadata.

### 24.4 Energy and photon ledgers
Energy is conserved through absorption, scattering, transmission and emission. Photochemical reaction events consume photons but their energy must enter product internal energy, heat or emitted radiation. Do not count the same photon energy both as heat and chemical free energy.

### 24.5 Deterministic update order
1. Resolve stellar/orbital forcing for the interval.
2. Snapshot atmospheric composition, temperature and pressure.
3. Snapshot cloud/aerosol and surface optical properties.
4. Compute spectral-band radiation fluxes.
5. Commit absorbed energy to atmosphere/surface/ocean/ice.
6. Compute photolysis rates from actinic flux.
7. Advance chemical reaction networks with bounded substeps.
8. Transfer products between gas, aerosol, cloud and surface reservoirs.
9. Pass PAR/PUR and UV exposure to ecological systems.
10. Recompute optical properties only after domain state commits.
11. Persist forcing, diagnostics and deterministic event state.

Use operator splitting carefully: if chemistry changes opacity substantially, iterate radiation/chemistry or schedule a subsequent coupled step. Avoid order-dependent hidden updates.

## 25. Integration with current Seedrift systems

### 25.1 AtmosphereController
Existing gas and layer state can supply composition and vertical profiles. The radiation model should replace arbitrary temperature/greenhouse modifiers only after calibrated band optics exist. Do not overload the existing controller with photon transport, chemistry, cloud microphysics and planetary energy storage all at once.

### 25.2 WeatherController
Weather state can supply cloud cover and precipitation context, but the radiation solver needs actual optical thickness/phase/particle data or explicit approximations. Weather labels such as “Storm” are not radiative properties.

### 25.3 Cloud and hydrology
Cloud water and ice mass should be shared with microphysics/hydrology. Radiation reads cloud optical state; it must not create independent cloud water.

### 25.4 Cryosphere
Radiation supplies net radiative flux; cryosphere computes snow/ice temperature, melt/refreeze and mass change. Albedo changes from snow aging, dust or algae must feed back into subsequent radiation.

### 25.5 Vegetation
Radiation supplies PAR/PUR and thermal/UV exposure; plants compute carbon assimilation, photoprotection, stomatal regulation and growth. Canopy optical structure should be updated from plant state.

### 25.6 Ocean
Radiation supplies sea-surface spectral forcing; ocean optics compute depth-dependent underwater light. Phytoplankton and benthic communities consume usable light, while their pigments and biomass alter attenuation.

### 25.7 Biogeochemistry
Photochemistry and biological photosynthesis transfer carbon and other elements between reservoirs. Keep chemical stoichiometry and elemental ledgers authoritative in biogeochemistry.

## 26. Performance, LOD and streaming

### 26.1 Global scale
Use low-dimensional spectral bands and coarse atmospheric columns. Long-term climate can use climatological or accelerated timesteps.

### 26.2 Regional scale
Resolve cloud/aerosol optical depth, direct/diffuse flux, surface albedo and selected photochemical rates. Update at a slower cadence than visual lighting.

### 26.3 Local scale
Use detailed sun direction, terrain shadows, canopy light and underwater attenuation near the player. Visual lighting may use engine rendering, but simulation fluxes must remain consistent with the energy ledger.

### 26.4 Offline tables
Generate reference data for gas absorption, aerosol optics, surface materials and photolysis. Store versioned tables with planetary composition metadata.

### 26.5 Streaming boundaries
A region must persist optical state that affects future chemistry or energy (aerosol burden, cloud water if persistent, surface albedo state, snow impurities). Transient ray paths need not persist. On unload, aggregate energy/material budgets and deterministic forcing phase must remain coherent.

## 27. Calibration and observational evidence

Possible calibration data:
- Stellar spectral irradiance and activity spectra.
- Top-of-atmosphere shortwave and longwave flux.
- Surface broadband and spectral irradiance.
- Atmospheric temperature and heating-rate profiles.
- Gas absorption spectra and cross sections.
- Aerosol optical depth, single-scattering albedo and size distribution.
- Cloud optical depth, phase and particle size.
- Surface spectral reflectance and emissivity.
- UV index and wavelength-resolved UV measurements.
- PAR, canopy light profiles and photosynthetic response.
- Ocean color, diffuse attenuation and underwater spectral irradiance.
- Photolysis rate measurements and atmospheric composition.
- Planetary transmission/emission spectra for exoplanet analogues.

### 27.1 Observational uncertainty
Aerosol retrievals, cloud overlap, surface reflectance and atmospheric composition can be degenerate. The 2026 satellite optical remote-sensing review highlights challenges from particle scattering, gaseous absorption, nonspherical particles and inversion. [10] Do not treat retrieved optical properties as exact truth.

### 27.2 Calibration strategy
Start with clear-sky, cloud-free, single-column benchmarks. Add gas absorption, Rayleigh scattering, aerosols, clouds, surface reflection, multiple scattering and chemistry sequentially. Compare energy fluxes and heating rates against reference models, not only surface temperature.

## 28. Failure modes

1. Using one sunlight intensity for all wavelengths.
2. Treating watts and photon counts as interchangeable.
3. Treating all absorbed photons as heat.
4. Ignoring diffuse radiation and multiple scattering.
5. Treating scattering as absorption.
6. Using aerosol optical depth as a substitute for aerosol absorption.
7. Assigning fixed cloud radiative effects independent of altitude/phase/optical depth.
8. Double-counting greenhouse effects with independent temperature bonuses.
9. Ignoring pressure broadening and column mass.
10. Using Earth spectral coefficients on unrelated planetary atmospheres.
11. Treating total UV as a biological dose without action spectra.
12. Treating PAR as total solar energy.
13. Assuming underwater light decays identically in all waters.
14. Treating pigment absorption as direct productivity.
15. Omitting cloud/aerosol multiphase chemistry.
16. Creating or destroying aerosol mass during optical updates.
17. Failing to conserve energy across radiation and phase-change modules.
18. Updating chemistry and opacity in an uncontrolled order.
19. Using visual engine lighting as authoritative simulation irradiance.
20. Applying local high-resolution ray tracing to every planetary cell.
21. Ignoring surface BRDF and snow/ice spectral aging where they materially matter.
22. Claiming line-by-line accuracy from broad-band approximations.

## 29. Integrated radiation–chemistry–biosphere scenarios

### 29.1 Stellar flare → UV photolysis → ozone-like shielding change
A flare increases high-energy photon flux. Upper-atmosphere photolysis and ionization alter radical chemistry; shielding species change over time. Surface UV dose responds after transport and chemical adjustment, with biological damage balanced by repair and shelter.

### 29.2 Volcanic eruption → sulfur aerosol → planetary cooling and haze
Volcanic SO2 enters the atmosphere, oxidizes and forms sulfate aerosol. Aerosol scattering increases reflected shortwave radiation while stratospheric absorption changes temperature. Deposition changes snow/ice albedo and soil chemistry.

### 29.3 Wildfire smoke → direct absorption/scattering → cloud modification
Smoke increases aerosol optical depth and changes single-scattering albedo. It alters surface shortwave flux, atmospheric heating and cloud microphysics. Deposition can darken snow and alter plant/soil nutrient inputs.

### 29.4 Snow algae → lower albedo → melt acceleration
Biological pigments darken snow. Absorbed shortwave rises, melt increases and liquid water changes snowpack properties. The cryosphere returns altered albedo to the radiation service.

### 29.5 Ocean turbidity → shallower photic zone → pigment selection
River sediment and dissolved organic matter increase attenuation. Spectral light shifts with depth; phytoplankton composition and productivity change, feeding back to ocean color and carbon export.

### 29.6 Haze-rich methane atmosphere → altered surface spectrum
Photochemical haze absorbs and scatters stellar radiation, changes surface UV/visible exposure and modifies thermal balance. Haze production depends on C/O chemistry and sulfur/oxygen precursors, not methane abundance alone.

### 29.7 Dense atmosphere → pressure broadening → altered greenhouse windows
Increasing atmospheric mass broadens absorption lines and changes opacity. Thermal escape windows narrow or shift, altering radiative equilibrium and atmospheric temperature structure.

### 29.8 Canopy succession → understory spectral environment
Forest structure changes direct/diffuse ratios, PAR/PUR and UV exposure. Understory species composition changes; canopy optical properties then evolve with plant growth and mortality.

## 30. Staged research-to-implementation roadmap

1. Define planetary stellar spectrum and orbital irradiance inputs.
2. Define a versioned set of shortwave/longwave/UV/PAR spectral bands.
3. Implement clear-sky single-column absorption and emission lookup tables.
4. Close top-of-atmosphere and surface energy ledgers.
5. Add Rayleigh scattering and direct/diffuse partition.
6. Add surface spectral albedo/emissivity and slope/aspect geometry.
7. Add cloud optical depth, phase and overlap approximation.
8. Add aerosol classes with mass, optical properties and deposition.
9. Add photolysis for a small set of high-impact atmospheric reactions.
10. Add UV biological dose and repair as ecological exposures.
11. Couple PAR/PUR to plant and marine photosynthesis.
12. Add underwater spectral attenuation and ocean color.
13. Add multiphase cloud/aerosol chemistry and organic haze.
14. Add stellar activity and high-energy atmospheric escape.
15. Expand to planet-specific spectra, pressure regimes and volatile chemistry.

The first integration slice should be **stellar forcing → clear-sky band absorption → surface/atmosphere energy ledger → snow/soil/ocean heating**. It provides a testable energy foundation before adding complex chemistry. The second slice should add spectral photon flux and a few photolysis reactions; the third should add cloud/aerosol optical and multiphase behavior.

## 31. Further research topics exposed

- Planetary spectroscopy, inverse retrieval and uncertainty-aware observation.
- Lightning, electrical discharges, sprites and atmospheric plasma chemistry.
- Auroral particle precipitation and magnetosphere–ionosphere coupling.
- Stellar wind, flare statistics and long-term stellar evolution.
- Atmospheric escape, hydrodynamic outflow and volatile loss.
- Fire radiative transfer, smoke chemistry and plume dynamics.
- Polarization, fluorescence and bioluminescent optical ecology.
- Biological action spectra, photoreceptor evolution and visual systems.
- Mineral photochemistry, photocatalysis and surface redox.
- Planetary climate sensitivity, radiative forcing attribution and tipping elements.
- Spectral remote sensing of vegetation, soil moisture, snow, ice and ocean productivity.
- Radiation-driven prebiotic chemistry and origin-of-life environments.

---

## Selected scientific and institutional sources

1. “Computational challenges in exoplanet atmospheric retrieval” (2026). *Space Science Reviews*. https://doi.org/10.1007/s41115-026-00031-9
2. “A Tool for Generating Fast k-Distribution Gas-Optics Models for Weather and Climate Applications.” *Journal of Advances in Modeling Earth Systems* (2022). https://doi.org/10.1029/2022MS003033
3. Firak, D. S. et al. (2026). “Atmospheric chemistry: from the gas phase to the multiphase system.” *Environmental Chemistry Letters*, 12, 12. https://doi.org/10.1007/s40828-026-00226-w
4. Kulikov, M. Yu. et al. (2026). “Photochemistry of the Atmosphere: Multistability, Nonlinear Oscillations, and Waves (Review).” *Radiophysics and Quantum Electronics*, 68, 339–355. https://doi.org/10.1007/s11141-026-10464-0
5. Browne, E. C., Price, J. C. & Lewine, H. R. (2026). “Organic Haze Formation in Planetary Atmospheres.” *Annual Review of Physical Chemistry*. https://doi.org/10.1146/annurev-physchem-090425-023147
6. “Satellite remote sensing of aerosol single scattering albedo: Instruments, algorithms, and challenges.” *Journal of Quantitative Spectroscopy and Radiative Transfer*, 352 (2026), 109802. https://doi.org/10.1016/j.jqsrt.2025.109802
7. Davies, T. W. et al. (2025). “Redefining the photic zone: beyond the autotroph-centric view of light in the ocean.” *Communications Earth & Environment*, 6, 411. https://doi.org/10.1038/s43247-025-02374-2
8. “Darkening of the Global Ocean.” *Global Change Biology* (2025), e70227. https://doi.org/10.1111/gcb.70227
9. “Phytoplankton With Flexible Pigment Content Disadvantaged by Projected Future Decrease in Variability of the Ocean Light Spectrum.” *Global Change Biology* (2026), e70671. https://doi.org/10.1111/gcb.70671
10. “Satellite Optical Remote Sensing of Clouds and Aerosols: From Particle Single-Scattering and Gaseous Absorption Through Radiative Transfer to Retrieval Products.” NASA NTRS (2026). https://ntrs.nasa.gov/citations/20260004782
11. “Evolution and Observable Properties of Rocky Planet Atmospheres.” *Space Science Reviews* (2026). https://doi.org/10.1007/s11214-026-01308-4
12. Snellen, I. A. G. (2025). “Exoplanet Atmospheres at High Spectral Resolution.” *Annual Review of Astronomy and Astrophysics*, 63, 83–125. https://doi.org/10.1146/annurev-astro-052622-031342

*This document is research and architecture guidance. It does not claim that Seedrift currently implements spectral radiative transfer, wavelength-resolved photochemistry, aerosol/cloud optical physics, UV biological dose, underwater spectral light transport or a closed planetary energy budget.*
