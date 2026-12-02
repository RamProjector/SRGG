# Seedrift Planetary Timekeeping, Ephemerides, Orbital Cycles and Chronometry Research

**Date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Status:** Comprehensive scientific research and proposed architecture. No runtime implementation or validation is claimed.

## 1. Executive synthesis

Seedrift needs a single monotonic simulation timeline, but it does not need a single universal clock representation. Astronomical dynamics, planetary rotation, local solar time, civil calendars, biological rhythms, tides and game-time scheduling answer different questions. They must be connected through explicit conversions and causal models rather than collapsed into one “day” counter.

The recommended design is a versioned Planetary Time Service with:
- one authoritative monotonic simulation time measured in fixed-duration ticks or high-precision elapsed seconds;
- a declared astronomical epoch and time scale for orbital calculations;
- time-dependent body orientation and ephemeris models;
- derived local solar time, solar altitude, day length, seasons, lunar phase and eclipse geometry;
- separate domain-owned tidal, climate, ecological and biological responses;
- deterministic event scheduling and persistence that do not depend on frame rate or wall-clock time.

A crucial distinction: a planet's sidereal rotation period is not generally its solar day. A solar day depends on both rotation and orbital motion. For a prograde planet in a near-circular orbit, the mean solar day is longer than the sidereal day; retrograde rotation reverses the relationship. Eccentric orbits produce variable apparent solar-day length (equation of time). The exact relation should be derived from the body's orientation and the star's apparent direction, not approximated by a universal 24-hour clock.

The astronomical foundation should remain separate from the simulation's presentation calendar. A fictional calendar can use convenient months and named seasons, while solar illumination, eclipses and tides are derived from physical geometry.

## 2. Scope and system boundaries

This study covers:
- time scales, epochs, clocks and calendars;
- planetary rotation, sidereal/solar days and local solar time;
- orbital periods, Keplerian elements and ephemerides;
- axial tilt, seasons, insolation and long-term orbital cycles;
- moons, phases, eclipses, tides and resonances;
- biological circadian and seasonal timing;
- solar variability and space-weather timing;
- simulation time acceleration, deterministic scheduling and persistence;
- proposed Seedrift service boundaries, data contracts and fidelity tiers.

It does not attempt to prescribe a single real-world civil time standard for every fictional planet. It does not claim Seedrift currently has an astronomical ephemeris or full orbital model.

## 3. Time is not one thing

Distinguish at least six concepts:

1. **Elapsed simulation time:** monotonic duration advanced by the simulation.
2. **Dynamical/ephemeris time:** independent variable used by orbital and celestial mechanics.
3. **Rotational time:** angle or phase of a body's spin relative to a defined frame.
4. **Local solar time:** time inferred from the apparent position of the star at a location.
5. **Calendar time:** a human-readable partition into days, months, years and named periods.
6. **Biological time:** internal oscillators and seasonal timing states in organisms.

A seventh concept, **wall-clock time**, is the user's real-world device clock. It should not advance the authoritative world when the application is paused or offline unless an explicit real-time mode is designed.

## 4. SI seconds and astronomical time scales

Modern dynamical models require uniform time arguments. Civil time labels are not automatically uniform.

- **TAI (International Atomic Time):** continuous atomic time scale.
- **UTC:** civil time scale based on atomic seconds with leap-second adjustments; it is a time representation and civil convention, not a uniform elapsed-time coordinate.
- **UT1:** time related to Earth's actual rotation angle; irregular because Earth rotation varies.
- **TT (Terrestrial Time):** uniform time scale used for geocentric astronomical applications.
- **TDB (Barycentric Dynamical Time):** coordinate time scale used by JPL ephemerides and SPICE as the dynamical independent variable in the solar-system barycentric frame.
- **TCB/TCG:** barycentric/geocentric coordinate time scales used in relativistic reference-system formulations.
- **Julian Date (JD):** continuous day count representation whose meaning depends on the associated time scale (e.g., JD(TDB), JD(TT)); it is not itself a time scale.

The US Naval Observatory's Astronomical Almanac material distinguishes SI-second-based scales from Earth-rotation-based scales. NAIF SPICE explains conversions among UTC, TAI, TT and TDB and cautions that UTC has leap-second complications. [1][2]

Seedrift should not implement leap seconds for a fictional planet's internal simulation clock. It should, however, preserve explicit time-scale labels for imported ephemerides and scientific datasets.

## 5. Epochs and time representations

An epoch is a declared origin for measuring time. J2000.0 is a widely used astronomical reference epoch. A timestamp should specify:
- numeric value and unit;
- epoch;
- time scale;
- precision/representation;
- model or kernel version when used for ephemerides.

Use elapsed seconds from a fixed simulation epoch internally. Use a high/low split, integer tick counter plus sub-tick fraction, or equivalent robust representation for long-running simulations. Avoid storing all world time as a 32-bit float or repeatedly adding rounded frame delta.

For external scientific data, preserve original timestamp and scale rather than converting destructively and discarding provenance.

## 6. Julian dates and calendar conversions

Julian Date is useful for astronomical computation because it provides a continuous day count. Modified Julian Date shifts the origin for convenience. Calendar dates (Gregorian, Julian or fictional calendars) are human-facing representations.

Conversions must identify the time scale. A calendar date in UTC and a Julian Date in TDB are not directly interchangeable without a conversion. Calendar rules must be versioned if historical or fictional calendars are supported.

A fictional calendar can define year length, leap rules, months, weeks and day labels independently of orbital truth. The display layer should derive calendar labels from absolute simulation time and calendar configuration.

## 7. Sidereal day, solar day and synodic periods

A **sidereal day** is the body's rotation period relative to distant stars. A **solar day** is the interval between successive local apparent solar meridian passages (or a defined mean equivalent). A **synodic period** is the recurrence of a configuration as seen from a moving observer, such as lunar phases or conjunctions.

For a prograde planet on a near-circular orbit:
1 / P_solar = 1 / P_sidereal - 1 / P_orbit

For retrograde rotation, the sign relationship changes. This simplified formula uses periods and assumes aligned reference conventions; robust systems should calculate relative angular rates.

A planet in synchronous rotation with its star has a fixed hemisphere facing the star (ignoring libration), so it has no ordinary sunrise/sunset cycle at a fixed surface location. It can still experience terminator movement from libration, orbital eccentricity, obliquity or atmospheric/oceanic redistribution.

Mars illustrates why planetary day/year need not match Earth's: NASA describes a Martian solar day (sol) of about 24.7 Earth hours and a Martian year of about 668 sols. [3]

## 8. Mean solar time and apparent solar time

Mean solar time uses a fictitious mean Sun moving uniformly along the celestial equator/ecliptic construction. Apparent solar time follows the true apparent Sun. Their difference is the **equation of time**, which varies through the year due to orbital eccentricity and axial obliquity.

A sundial and a uniform mechanical clock can therefore disagree by a seasonal amount. Seedrift should distinguish:
- local apparent solar time (useful for sunrise/noon/sunset and biological cues);
- local mean solar time (uniform local clock derived from longitude);
- regional/civil clock (optional social convention);
- simulation elapsed time (authoritative).

NAIF SPICE includes routines for converting ephemeris time to local true solar time and solar longitude for planetary bodies, illustrating that local solar time is derived from ephemeris and planetary geometry. [2]

## 9. Local solar geometry

For each surface location, local solar conditions depend on:
- body-fixed position and local vertical;
- body orientation at the current epoch;
- star position/direction;
- atmospheric refraction if apparent horizon is required;
- terrain horizon and topographic obstruction.

The system should derive solar zenith angle, azimuth, elevation, sunrise/sunset crossing, day length, twilight and polar-day/night state. A local solar day is not the same everywhere at one instant. Longitude shifts local solar phase; latitude and axial tilt determine solar altitude and day length.

Terrain horizons matter: sunrise on a ridge or crater rim can differ from a flat reference horizon. Atmosphere can refract light near the horizon. Visual sunrise and threshold-based biological light onset should therefore be distinct derived events.

## 10. Planetary rotation models

A simple constant-rate rotation model uses:
- prime-meridian angle at epoch;
- angular velocity;
- rotation direction;
- reference frame and epoch.

More advanced models include pole right ascension/declination, precession, nutation, forced/free libration, tidal deformation and irregular rotation. NAIF PCK documentation describes body orientation through time-dependent pole right ascension, declination and prime-meridian angle, with time arguments in TDB. [4]

The 2021 IAU resolution on improving Earth rotation theories and models reinforces that rotation is a measured/modelled quantity rather than an immutable exact clock. [5]

Seedrift should represent body rotation as a model interface. It can begin with a constant angular velocity but must allow future model replacement without changing the simulation time API.

## 11. Orbital periods and Keplerian elements

A two-body Keplerian orbit is described by:
- semi-major axis;
- eccentricity;
- inclination;
- longitude of ascending node;
- argument of periapsis;
- mean anomaly or epoch of periapsis;
- gravitational parameter of the central body.

Kepler's laws provide an efficient baseline. Mean motion n = sqrt(mu/a^3), and orbital period P = 2π sqrt(a^3/mu) for an ideal two-body orbit.

An orbit's true anomaly and star distance vary with time. Solar flux at top of atmosphere scales approximately as 1/r² for a point-like star and unobstructed geometry. This is only one forcing component; stellar luminosity and spectral variability also matter.

Keplerian elements are not permanent constants in a multi-body system. They are osculating elements at a stated epoch and reference frame.

## 12. Ephemerides

An ephemeris provides the position and often velocity/orientation of a celestial object as a function of time. It can be:
- analytic approximation;
- Keplerian propagation;
- numerically integrated N-body trajectory;
- tabulated interpolation;
- kernel-based state and orientation data.

JPL Horizons generates customizable ephemerides and visibility/lighting information as a function of time and observer location. JPL describes ephemerides as trajectories over time and provides planetary, satellite and small-body products. [6][7]

For Seedrift, use analytic models for ordinary world simulation, and precomputed tables or kernels only where high-fidelity mission/orbital behavior is required. Do not query a live external service during deterministic gameplay.

## 13. N-body dynamics and orbital perturbations

In multi-body systems, each body accelerates under the gravitational influence of other bodies. Numerical integration is needed for precise long-term trajectories, resonances, close encounters and dynamically evolving satellite systems.

Integrator families include:
- fixed-step explicit methods for simple gameplay approximations;
- adaptive Runge–Kutta for general high-accuracy integration;
- symplectic methods for long-term Hamiltonian dynamics where energy behavior matters;
- specialized regularized methods for close encounters and high eccentricity;
- precomputed ephemeris interpolation for runtime consumption.

No integrator is universally best. Symplectic methods preserve geometric structure but may require fixed steps and careful treatment of close encounters. Adaptive methods control local error but can exhibit long-term energy drift.

For a stable planet with a few moons, Seedrift can use analytically defined orbits with secular perturbations added only when gameplay/science demands them.

## 14. Orbital resonance and spin-orbit coupling

Mean-motion resonance occurs when orbital periods have ratios near small integers, creating repeated gravitational configurations. Resonances can stabilize or destabilize orbital architectures and drive tidal heating.

Spin-orbit resonance couples rotation and orbital motion. Mercury's 3:2 spin-orbit resonance is a well-known example. Synchronous rotation is the 1:1 case. Capture and evolution depend on tidal dissipation, eccentricity, internal structure and past dynamics.

A resonance should not be implemented as an arbitrary synchronized animation. It affects orbital phase, rotation rate, libration, tidal forcing and potentially interior heating.

## 15. Axial tilt, seasons and solar declination

Seasons arise primarily from axial obliquity: as a planet orbits its star, each hemisphere alternately tilts toward and away from the star. Seasonal contrast depends on obliquity, latitude, orbit shape, atmospheric/oceanic heat transport and surface properties.

A low-obliquity world has weak astronomical seasons but can still have climate variability. A high-obliquity world can have extreme polar summers/winters. A retrograde or unusual axial orientation changes calendar conventions but not the geometry.

NASA's 2026 overview compares Earth and Mars seasons and notes that Mars' orbital eccentricity creates unequal seasonal lengths and hemispheric seasonal intensity differences. [3]

## 16. Eccentricity and seasonal asymmetry

Eccentricity changes star distance and orbital speed. Equal angular intervals do not correspond to equal elapsed time along an eccentric orbit. Kepler's second law means the planet moves faster near periapsis and slower near apoapsis.

Consequences:
- unequal seasonal lengths;
- changing stellar flux across the year;
- asymmetric hemispheric seasonal intensity depending on periapsis relative to solstices;
- stronger climate seasonality for some combinations of eccentricity and obliquity.

Do not assume four equal seasons or a symmetric calendar. Derive equinoxes and solstices from solar declination and orbital geometry.

## 17. Precession, nutation and long-term orbital cycles

Axial precession changes the direction of the spin axis relative to inertial space. Orbital precession changes the orientation of the orbit. Nutation and libration add shorter-period oscillations.

The Milankovitch framework combines eccentricity, obliquity and precession to explain long-term redistribution of insolation and glacial/interglacial pacing. NASA describes these three orbital variations and their effects on latitude/seasonal insolation. [8]

For Earth, characteristic components span tens to hundreds of thousands of years. These periods are not universal constants for every planet: they depend on masses, orbital architecture, spin state and gravitational perturbations.

In Seedrift, long-term cycles can be represented with analytic secular functions or precomputed forcing curves. Do not integrate billions of years of full N-body dynamics each gameplay frame.

## 18. Insolation and climate coupling

Astronomical geometry provides top-of-atmosphere forcing:
- stellar luminosity and spectrum;
- star–planet distance;
- solar zenith angle;
- day/night geometry;
- eclipses and occultations;
- obliquity and seasonal declination;
- orbital variability and stellar activity.

The radiative-transfer service already proposed in the preceding study should consume this forcing and compute spectral flux. Climate/atmosphere systems own temperature, circulation, clouds and energy storage.

Avoid directly changing biome temperature from calendar season labels. The causal chain is geometry → spectral irradiance → absorption/reflection/transport → thermal state → ecological response.

## 19. Lunar and satellite orbital periods

A moon has sidereal orbital period relative to inertial space and synodic phase period relative to the star-observer geometry. These differ because the planet also orbits the star.

Moon systems may include:
- eccentric and inclined orbits;
- resonant multiple moons;
- synchronous rotation;
- libration;
- orbital nodes and apsides;
- mutual eclipses and occultations;
- tidal migration and heating.

A moon's apparent phase is determined by the geometry of star, moon and observer, not simply a modulo counter. For multiple moons, calculate each independently.

## 20. Lunar phases and illumination

Phase angle determines illuminated fraction for a spherical moon. The visible illuminated fraction is a geometric function of the angle between directions to the star and observer. Surface albedo, roughness, topography and opposition effects modify appearance but not the basic phase geometry.

A full moon is not equivalent to a solar eclipse; phase and alignment are different constraints. For a moon with synchronous rotation, the near side remains broadly oriented toward its planet, but libration reveals changing fractions of the surface.

Moonlight is reflected stellar light. The radiative system should compute spectral illumination from phase, distance, reflectance and eclipses, not use a fixed night brightness.

## 21. Eclipse and occultation geometry

Eclipses occur when one body enters another body's shadow or blocks a luminous source from an observer. Relevant concepts:
- umbra: full shadow;
- penumbra: partial shadow;
- antumbra: region beyond the umbra where an apparent annular eclipse may occur;
- occultation: one apparent body covers another;
- transit: smaller apparent body crosses a larger luminous disk.

NASA explains that eclipse visibility depends on precise alignment and orbital inclination; a new moon alone does not guarantee an eclipse because the lunar orbit is inclined to the ecliptic. [9]

For Seedrift, derive eclipse windows from body positions and radii. Use finite angular disk geometry for partial obscuration. A simple point-source model cannot reproduce partial solar dimming or annular events.

## 22. Tides and tidal forcing

Tidal forcing is caused by spatial differences in gravitational acceleration across an extended body, not merely the absolute gravitational pull. It deforms oceans, solid crusts and interiors.

The astronomical tide-generating potential depends on the relative positions and masses of external bodies. Actual ocean tide response also depends on basin geometry, depth, resonance, rotation, friction, coastline and bathymetry.

NASA describes lunar and solar contributions, spring/neap cycles and the fact that real coastal tides are not a direct simple alignment output; geography and ocean dynamics matter. [10][11]

Architecture:
- ephemeris service supplies positions and gravitational forcing;
- geophysics owns solid-body deformation and tidal dissipation;
- ocean model owns dynamic sea-level and currents;
- cryosphere/interior models own tidal heating and ice/interior response.

Do not drive local tide height directly from moon phase alone.

## 23. Tidal dissipation, heating and orbital evolution

Tidal deformation dissipates energy through friction and internal lag. Consequences can include:
- internal heating and volcanism;
- ocean/ice-shell heating;
- orbital migration;
- eccentricity damping or maintenance through resonances;
- spin synchronization and obliquity evolution.

Tidal dissipation depends on frequency, rheology, temperature, structure and forcing. A constant-Q or constant-time-lag model can be useful as a first-order approximation but is not universally accurate.

This links orbital mechanics to mantle/volcanic physics, cryospheres, ocean worlds and planetary habitability.

## 24. Calendar systems for fictional planets

Calendar design is a presentation and culture layer, not the physical clock.

Possible conventions:
- solar calendar tied to tropical year;
- sidereal year calendar;
- lunar calendar tied to synodic phase;
- lunisolar calendar with intercalation;
- orbital-season calendar tied to equinox/solstice;
- civil administrative calendar independent of sky;
- ecological calendar using migrations, flowering or rainfall events.

A calendar definition should include epoch, year rule, day boundary, month/week scheme, leap/intercalation rules, naming, time zone/longitude convention and version. Different cultures may use different calendars while sharing one absolute timeline.

A planet's tropical year (season cycle) and sidereal year (orbit relative to inertial stars) differ because of precession. Calendar systems intended to track seasons generally need tropical-year alignment.

## 25. Time zones and local clocks

Earth-style time zones are social constructs, not physical requirements. A fictional world may use:
- local mean solar time by longitude;
- one planetary standard time;
- regional time zones;
- settlement-specific time;
- mission elapsed time;
- local solar clocks for fieldwork.

Store absolute time and derive local clock labels. Do not store every entity's timestamp as a local wall-clock string. Daylight-saving rules and civil clock changes belong to presentation/culture data.

## 26. Polar day, polar night and twilight

At high latitudes, solar altitude may remain above or below the horizon for extended intervals. Twilight duration depends on latitude, axial tilt and solar depression angle. Atmospheric refraction and scattering affect visible twilight, while biological photoperiod may respond to spectral intensity thresholds.

A robust system should output continuous solar elevation and irradiance plus derived threshold events. It should not force a sunrise and sunset every local day.

## 27. Stellar variability and solar cycles

Stars vary on multiple timescales:
- rotation and active-region evolution;
- magnetic activity cycles;
- flares and coronal mass ejections;
- pulsation;
- long-term luminosity evolution;
- stellar evolution across billions of years.

The time service provides cycle phase and event timing; stellar physics owns luminosity/spectrum and particle output; magnetosphere/atmosphere own responses. The 11-year solar cycle is an Earth-Sun example, not a universal stellar clock.

For Seedrift, use deterministic periodic/quasi-periodic models or seeded event processes with persistent phase and event IDs. Avoid unseeded random flare timing.

## 28. Biological circadian clocks

Circadian systems are endogenous oscillators entrained by environmental cues, particularly light-dark cycles. Organisms can maintain rhythms even when external cues are absent, and internal clocks can differ in period and phase.

Photoperiodic systems interpret day length and seasonal light patterns to regulate flowering, dormancy, reproduction, migration, molt, diapause and hibernation. Temperature, food, moisture and social cues can modify responses.

Reviews describe how circadian phase and oscillator properties encode photoperiod and influence seasonal responses in plants and animals. [12][13]

Seedrift should not simply make every creature active during daytime and inactive at night. Species traits should define activity phase, flexibility, entrainment strength, photoperiod thresholds, temperature interactions and free-running behavior.

## 29. Ecological calendars and phenology

Phenology is the timing of recurring biological events such as leaf-out, flowering, breeding, migration, emergence and senescence. These events respond to combinations of photoperiod, accumulated temperature (degree-days), chilling, rainfall, soil moisture, food availability and internal state.

Astronomical season labels are not enough. Two years with the same calendar date may have different biological conditions after unusual weather. Species-specific cue integration produces mismatches and trophic cascades.

Plant development and animal life histories should consume continuous environmental cues and accumulated state, not a universal “season changed” event alone.

## 30. Time perception across organisms

Different organisms experience and process time at different scales. Small ectotherms, large mammals, plants, microbes and dormant organisms have different metabolic rates, sensory sampling, circadian periods and life-history schedules.

Simulation should model relevant rates and event thresholds rather than literally simulate every molecular oscillator for every organism. Coarse-grained phase variables can represent circadian state; high-detail organisms can use richer oscillator models near the player.

Dormancy does not imply that biological time stops. Dormant entities may accumulate thermal exposure, photoperiod, resource depletion and developmental progress at a reduced/coarse update cadence.

## 31. Geological and deep-time clocks

Geological processes span seconds (earthquakes), years (erosion/vegetation), thousands of years (landscape adjustment), millions of years (tectonics/climate transitions) and billions of years (planetary evolution).

Do not advance every subsystem at one uniform physical resolution. Use multirate integration and event-driven updates while maintaining a common absolute timeline. Geological history may be represented by age distributions, cumulative exposure, stratigraphic chronology and event sequences.

Cross-domain chronology must preserve causality: an eruption precedes ash deposition; deposition affects soils; soil state changes plant establishment; ecological succession follows.

## 32. Simulation time acceleration and pause semantics

Separate:
- wall-clock delta;
- frame delta;
- simulation time scale;
- fixed simulation timestep;
- domain update cadence;
- paused/frozen state;
- offline catch-up policy.

Time acceleration changes how quickly simulation time advances relative to wall time. It must not change physical constants or the meaning of one simulated second.

When time scale increases, use bounded catch-up and domain-specific aggregation. A 1000x time jump should not require 1000 times more per-frame updates. Some domains can integrate aggregated fluxes; discrete hazards and life events require event resolution.

Pause should stop authoritative simulation time. UI animations/audio may continue on a separate presentation clock if desired.

## 33. Deterministic scheduling and event queues

Use an absolute simulation timestamp plus stable event ID and deterministic ordering key. Events should declare:
- event type;
- scheduled time;
- owner/domain;
- target entity/region;
- priority or causal phase;
- deterministic seed/state;
- cancellation/version token;
- idempotency key.

Do not schedule events using operating-system timers. Do not let frame order determine whether dawn, weather, migration or reproduction occurs first. Define deterministic phase ordering for astronomical forcing, climate integration, hydrology, ecology and presentation.

For recurring events, compute next occurrence from absolute phase rather than repeatedly adding rounded intervals.

## 34. Long time jumps and analytical advancement

For large offline or accelerated jumps:
- integrate periodic forcing analytically where possible;
- accumulate degree-days and photoperiod exposure;
- integrate water/carbon/energy fluxes with stable coarse methods;
- resolve discrete threshold crossings and events;
- preserve ordering of causal transitions;
- record skipped/aggregated intervals and approximation quality.

A sleeping region may not need minute-by-minute daylight updates, but it does need integrated light exposure and day-length history if its organisms depend on them.

## 35. Save/load and time persistence

Persist:
- absolute simulation time;
- simulation tick and sub-tick fraction;
- calendar configuration/version;
- planetary rotation model/version and phase;
- orbital model/ephemeris version;
- phase state for moons and periodic forcing;
- event queue with stable IDs and owner versions;
- biological oscillator phase/state where required;
- last integrated timestamp for each dormant region;
- time-scale metadata for imported scientific observations.

Do not persist derived values such as current local solar time if they can be recomputed. Persist authoritative phases and model versions. A changed orbital model may require migration or explicit epoch remapping.

## 36. Proposed Seedrift architecture

### PlanetaryTimeService
Owns monotonic simulation time, epoch, fixed-step progression, pause/time-scale policy, absolute timestamp conversion and time model versioning. It does not own astronomical positions or domain physics.

### EphemerisService
Provides time-dependent positions/velocities for star, planet, moons and relevant bodies; supports analytic or tabulated models; reports validity and uncertainty. It does not own climate or tide response.

### PlanetaryOrientationService
Provides body-fixed/inertial transforms from time-dependent pole and prime-meridian models; consumes spatial reference definitions and ephemeris time.

### SolarGeometryService
Computes star direction, solar elevation/azimuth, local solar time, day length, twilight and eclipses from position and orientation. It does not own atmospheric optical effects.

### CalendarService
Maps absolute time to configurable civil/cultural calendar labels and local clock conventions. Calendar changes must not alter physical time.

### AstronomicalForcingService
Provides orbital insolation, tidal potential inputs, eclipse attenuation, lunar illumination and stellar cycle forcing to domain owners.

### BiologicalClockModel
Provides coarse-grained endogenous oscillator phase and photoperiodic cue integration for organisms. Species and organism systems own behavior and life-history consequences.

### SimulationEventScheduler
Schedules deterministic, idempotent events against absolute simulation time and domain phases.

## 37. Proposed data contracts

**SimulationInstant:** epoch ID, integer tick, sub-tick fraction or elapsed seconds, monotonic sequence.

**TimeScaleDefinition:** ID, uniform/nonuniform classification, epoch, conversion model/version, valid interval, provenance.

**BodyRotationModel:** body ID, reference frame, epoch, pole orientation coefficients/model, prime-meridian phase/rate, optional periodic terms, version.

**OrbitModel:** body ID, central body/system, epoch, reference frame, model type, elements/state vectors, gravitational parameter, validity and uncertainty.

**EphemerisSample:** target ID, observer/center ID, epoch/time scale, position, velocity, frame, source kernel/model version, interpolation quality.

**SolarGeometrySample:** location, instant, star ID, elevation, azimuth, zenith, apparent/true flag, local solar phase, daylight fraction, horizon model.

**CalendarDefinition:** ID, epoch, day length convention, year definition, month/week scheme, intercalation rules, local time convention and version.

**ScheduledSimulationEvent:** stable ID, absolute due time, domain phase, owner, target, payload, deterministic seed, version/idempotency key.

**BiologicalClockState:** organism ID, oscillator phase, intrinsic period, entrainment state, photoperiod history, temperature cue state, dormancy modifier.

## 38. Cross-domain integration

**Atmosphere and radiation:** solar geometry supplies top-of-atmosphere direction and spectral forcing; atmosphere/radiative transfer compute absorption, scattering and heat.

**Hydrology and cryosphere:** solar elevation and duration influence energy balance and melt; actual melt is computed by energy balance, not calendar month.

**Ocean:** lunar/solar forcing enters tide models; basin hydrodynamics determine local water levels and currents.

**Geology/interior:** tidal dissipation can drive heating; geological systems own deformation, volcanism and material movement.

**Ecology:** photoperiod, temperature and moisture histories regulate flowering, dormancy, migration and reproduction.

**Navigation:** body orientation and ephemerides provide reference frames and celestial observations.

**Hazards:** eclipse/illumination, seasonal forcing and long-term orbital changes alter exposure and background conditions; hazards remain owned by their domains.

## 39. Fidelity tiers

- **Tier 0 — Gameplay clock:** monotonic simulation time, day/night phase and simple fixed calendar.
- **Tier 1 — Physical local day:** sidereal rotation plus orbital correction, local solar time, solar elevation and day length.
- **Tier 2 — Seasonal astronomy:** axial tilt, eccentric orbit, equinox/solstice, variable season lengths and insolation.
- **Tier 3 — Satellite system:** moon phases, eclipses, simple tides and multiple orbital periods.
- **Tier 4 — Scientific ephemerides:** time scales, orientation models, tabulated ephemerides, perturbations and uncertainty.
- **Tier 5 — Deep-time dynamics:** secular orbital cycles, resonances, tidal evolution, stellar evolution and geological chronology.

These are fidelity choices. Tier 1–2 provide large gains without requiring full N-body simulation.

## 40. Calibration and evaluation plan (future implementation only)

When authorized, evaluate:
- monotonicity and precision over long simulated durations;
- fixed-step determinism across frame rates;
- sidereal/solar day relation for prograde, retrograde and synchronous cases;
- local solar phase at multiple longitudes and latitudes;
- sunrise/sunset and polar-day/night transitions;
- season timing and unequal seasonal lengths on eccentric orbits;
- eclipse geometry including penumbra/umbra/antumbra;
- moon phase recurrence and synodic/sidereal differences;
- tide forcing against a reference analytic model;
- time-scale conversion round trips and leap-second edge cases for imported UTC;
- long-time integration and event ordering;
- save/load and dormant-region catch-up;
- biological phase entrainment and seasonal cue integration.

This is a proposed evaluation plan, not a claim that tests have been run.

## 41. Failure modes and anti-patterns

1. Treating one day as both sidereal and solar day.
2. Treating UTC as a uniform internal simulation clock.
3. Using wall-clock time to advance offline world state without an explicit policy.
4. Deriving all seasons from four calendar labels.
5. Assuming equal season lengths on eccentric orbits.
6. Using moon phase alone to calculate tides.
7. Assuming every new moon produces an eclipse.
8. Treating lunar phase as a simple modulo timer.
9. Storing only local calendar timestamps.
10. Losing ephemeris epoch, frame or kernel provenance.
11. Using low-precision float accumulators for centuries of simulation time.
12. Letting time acceleration alter physics or event ordering.
13. Running every dormant organism at full tick frequency.
14. Skipping threshold events during large time jumps.
15. Using unseeded random event scheduling.
16. Mixing calendar changes with physical model changes.
17. Hard-coding Earth-specific day/year assumptions into planetary systems.
18. Letting the time service own climate, tides, ecology or geological response.

## 42. Existing Seedrift foundations versus proposed mechanisms

Known project context includes deterministic regional fixed-step simulation, a one-second regional step, bounded catch-up, weather/atmosphere update cadences, dormant ecological state and save/restore snapshots. Those are useful foundations for a common monotonic simulation timeline and multirate scheduling.

This does not establish that Seedrift already has a planetary epoch, sidereal/solar day distinction, orbital ephemeris, time-scale conversion, local solar time, eclipse solver, lunar tidal forcing, biological circadian model or long-term orbital cycles.

Those are proposals. Existing time accumulation and update call paths should be inspected before implementation. No runtime behavior beyond the known project context is asserted.

## 43. Research priorities and implementation sequence

1. Inventory current time sources, timers, fixed steps and save fields.
2. Define a monotonic absolute simulation instant and fixed-step contract.
3. Separate simulation time from wall-clock/presentation time.
4. Add body rotation and star direction as explicit models.
5. Derive local solar time and illumination from geometry.
6. Add obliquity/eccentricity and seasonal insolation.
7. Add moon ephemerides and phase geometry.
8. Add eclipse calculations.
9. Expose tidal forcing to ocean/interior owners.
10. Add biological clock/phenology interfaces.
11. Add long-time aggregation and deterministic event scheduling.
12. Add imported ephemeris kernels and advanced time scales only where required.

Do not begin by implementing a complete N-body solver or replacing all current timers at once.

## 44. Further research topics exposed

- Planetary interior tidal dissipation and orbital evolution.
- Multi-moon systems, resonant chains and satellite migration.
- Stellar evolution, flare statistics and variable-star habitability.
- Exoplanet climates under synchronous rotation and high obliquity.
- Planetary illumination, albedo feedbacks and eclipse climate effects.
- Chronobiology, circannual rhythms, diapause and biological clocks.
- Phenology, degree-day models and ecological mismatch.
- Deep-time geochronology, radiometric clocks and stratigraphic correlation.
- Spacecraft navigation, clock synchronization and relativistic timing.
- Calendar anthropology and cultural time systems.
- Time-aware world streaming and deterministic offline simulation.
- Multi-rate numerical integration and event-driven simulation.
- Tidal heating in ocean worlds and icy moons.
- Orbital stability, chaotic diffusion and long-term habitability.

## 45. Conclusion

Seedrift should use one authoritative monotonic simulation timeline and multiple explicitly defined derived clocks. Astronomical geometry determines rotation, orbital phase, local solar time, seasons, eclipses and tidal forcing. Domain systems then determine how radiation, water, climate, geology and organisms respond.

This separation makes the world physically coherent, deterministic, scalable and suitable for fictional calendars without compromising the underlying astronomy. It also provides a clean bridge from the geodesy/navigation study to radiation, climate, ocean tides, ecology and deep-time planetary evolution.

## References

1. U.S. Naval Observatory, The Astronomical Almanac Online, Chapter 2: Time Scales: https://aa.usno.navy.mil/downloads/Circular_179.pdf
2. NASA/JPL NAIF, SPICE Time Subsystem: https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/IDL/req/time.html
3. NASA Science, Helio and You: Seasons on Earth, Mars, and Beyond (2026): https://science.nasa.gov/helio-and-you-seasons-on-earth-mars-and-beyond/
4. NASA PDS/NAIF, Planetary Constants Kernel (PCK) orientation models: https://pds.nasa.gov/data/go-j-pos-6-moon-traj-jup-coords-v1.0/gomw_5001/document/spice/pck.htm
5. International Astronomical Union, 2021 Resolution B2 on improvement of Earth's rotation theories and models: https://www.iau.org/static/resolutions/IAU2021_English.pdf
6. JPL Solar System Dynamics, Horizons System Manual: https://ssd.jpl.nasa.gov/horizons/manual.html
7. JPL Solar System Dynamics, Orbits and Ephemerides: https://ssd.jpl.nasa.gov/orbits.html
8. NASA Science, Milankovitch (Orbital) Cycles and Their Role in Earth's Climate: https://science.nasa.gov/science-research/earth-science/milankovitch-orbital-cycles-and-their-role-in-earths-climate/
9. NASA Science, Why Do Eclipses Happen? Geometry: https://science.nasa.gov/eclipses/geometry/
10. NASA Science, Tides: https://science.nasa.gov/moon/tides/
11. NOAA Ocean Service, Spring and Neap Tides: https://oceanservice.noaa.gov/facts/springtide.html
12. Schmal (2024), The seasons within: a theoretical perspective on photoperiodic entrainment and encoding. Journal of Comparative Physiology A: https://link.springer.com/article/10.1007/s00359-023-01669-z
13. Hidalgo & Chiu (2024), Integration of photoperiodic and temperature cues by the circadian clock to regulate insect seasonal adaptations: https://link.springer.com/article/10.1007/s00359-023-01667-1
14. International Astronomical Union, 2024 General Assembly Resolutions II and III establishing a standard lunar celestial reference system, lunar coordinate time and coordinated lunar time: https://www.iau.org/static/resolutions/IAU2024_English.pdf
15. International Astronomical Union, List of Resolutions (including 2024 lunar time resolutions): https://iau.org/Iau/Publications/List-of-Resolutions
16. JPL NAIF, SPICE documentation and kernel resources: https://naif.jpl.nasa.gov/naif/

**Research-only status:** no runtime code changes, tests, parser checks, audits, gameplay validation or implementation claims are included.
