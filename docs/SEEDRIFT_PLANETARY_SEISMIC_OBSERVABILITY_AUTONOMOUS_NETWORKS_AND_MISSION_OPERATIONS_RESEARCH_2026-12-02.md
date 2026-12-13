# Planetary Seismic Observability, Autonomous Networks and Geophysical Mission Operations
**Research date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Status:** Research and architecture guidance only; no runtime implementation.

## Executive synthesis

Planetary observatories are not just sensors placed at coordinates. They are long-lived cyber-physical systems that must survive hostile environments, acquire calibrated measurements, manage energy and thermal state, preserve rare events, coordinate distributed nodes, recover from faults and return scientifically useful data through delayed and constrained communications.

The operational problem is coupled to the science problem. A sensor that is powered off during a cold interval cannot observe an event; a sensor that remains warm may exhaust its energy reserve; a recorder that overwrites its buffer before an event is selected loses the most valuable waveform; a clock that drifts silently corrupts array timing; a node that transmits raw data continuously may saturate the relay; and an autonomous detector that misses an unusual source can discard the evidence needed to discover it.

Seedrift should therefore treat observatory operations as a first-class simulation domain with explicit power, thermal, storage, clock, communication, calibration, health, deployment, autonomy and science-priority state. The recommended design is hierarchical and fault-tolerant: independent sensor nodes retain local authority and raw evidence; regional relays coordinate data movement; mission-level planning assigns resources and science priorities; ground control supervises but is never assumed to be continuously available. Autonomy must be bounded, auditable, reversible where possible and uncertainty-aware.

## 1. Scope and relationship to prior research

This domain extends the existing research on seismic noise, arrays, rotational sensing, ambient-noise interferometry, source localization, tomography, coupled seismo-acoustics and instrument response. It addresses the operational life cycle of distributed geophysical observatories: deployment, commissioning, continuous operation, event response, data triage, communication, maintenance, fault recovery, end-of-life and long-term archive stewardship.

It includes autonomous surface stations, landers, rovers, penetrators, balloons, orbiting relays, ocean/ice packages and distributed sensor networks. It does not assume any particular mission concept is already approved or deployed. Mission proposals and technology demonstrations must be distinguished from flight heritage.

## 2. Operational architecture and authority

Use a hierarchy of control:
- **Sensor node:** samples, timestamps, performs health checks, buffers raw data, runs bounded first-pass detection and protects local safety limits.
- **Local observatory controller:** coordinates sensors on one platform, power/thermal scheduling, calibration windows and platform activity telemetry.
- **Regional network coordinator:** exchanges event metadata, schedules relay windows, coordinates adaptive sampling and detects correlated station faults.
- **Orbiter/relay layer:** provides store-and-forward communication, time transfer and optional command relay.
- **Mission operations layer:** allocates energy, bandwidth, storage, science priority and planned activities.
- **Ground science/engineering teams:** review products, update models and issue commands when communication permits.

No upper layer should be required for a node to maintain safe operation or preserve raw measurements. A sensor node must continue its safe baseline schedule during communication outages. Higher layers can change plans but cannot silently rewrite raw data or erase event evidence.

## 3. Mission phases and operational state machine

Represent mission phases explicitly:
1. pre-deployment survey and site qualification;
2. deployment and mechanical settling;
3. commissioning and sensor characterization;
4. initial calibration and baseline noise survey;
5. nominal science operations;
6. event-triggered high-rate acquisition;
7. maintenance, recalibration or reconfiguration;
8. degraded operations under power, thermal, storage or communication stress;
9. safe mode and recovery;
10. end-of-life shutdown or passive survival.

State transitions require explicit guards, recorded reasons and event timestamps. A deployment success flag must not imply that the sensor is calibrated, coupled or scientifically usable. Commissioning should verify orientation, leveling, coupling, timing, response, noise floor, environmental channels and communication path separately.

## 4. Site selection and deployment constraints

Scientific station placement must balance expected source sensitivity, network geometry, geological diversity, thermal environment, illumination, communication visibility, terrain safety, dust/ice exposure, mechanical stability and power availability. A site optimal for seismic sensitivity may be poor for thermal survival or relay access.

For a lunar global network, broad geographic distribution and complementary seismic, geodetic, heat-flow and electromagnetic observations can improve interior constraints. NASA/USGS Lunar Geophysical Network studies illustrate how site choice must simultaneously satisfy scientific and operational objectives. Proposed multi-station deployments are not equivalent to existing networks.

Deployment metadata should include exact location and uncertainty, local slope, substrate class, contact footprint, orientation, leveling state, burial/cover state, nearby rocks/rims, thermal environment, horizon mask, solar illumination, relay visibility and deployment mechanism state. A sensor package on a lander deck has different noise and coupling from a surface-deployed instrument. InSight on-deck measurements and later surface deployment show the large influence of installation and shielding on noise.

## 5. Commissioning and calibration lifecycle

Calibration is not a one-time boolean. Maintain calibration epochs and explicit procedures:
- factory/preflight calibration;
- post-deployment orientation and leveling check;
- sensor response verification;
- timing synchronization and drift estimate;
- environmental sensor cross-check;
- coupling/noise characterization;
- periodic health checks;
- event-triggered diagnostic calibration;
- post-fault or post-movement recalibration.

Calibration activities may require known stimuli, internal actuators, thermal stabilization or quiet periods. Calibration can itself contaminate science data. Schedule and tag it rather than silently removing affected intervals. Store raw calibration records and response model versions.

A calibration state should include validity interval, method, reference, uncertainty, temperature and power context, sensor configuration, operator/autonomy identity and quality assessment. If the sensor moves, tilts, settles or experiences a shock, invalidate only the affected calibration dimensions rather than assuming all channels remain valid.

## 6. Power architecture and energy accounting

Model power as a constrained energy budget, not a single battery percentage. Components include generation, storage, conversion losses, distribution, standby loads, sensing, processing, communication, heaters, actuators and reserve margins. Solar generation depends on geometry, terrain horizon, season, dust/frost/contamination and degradation. Radio transmission can be a high transient load; heaters may dominate survival consumption during cold periods.

Each node should declare:
- available generation forecast and uncertainty;
- battery/storage capacity, state of charge, health and temperature;
- minimum safe reserve;
- load priorities and startup surges;
- component duty cycles;
- conversion efficiency and thermal coupling;
- degradation and aging state.

Use an explicit priority hierarchy: survival and fault containment; timekeeping and minimal health telemetry; baseline science needed to detect events; event preservation; high-rate science; optional experiments and nonessential communications. The order is mission-configurable, but safety limits cannot be overridden by science priority.

Avoid unrealistic instantaneous power switching. Include startup time, warm-up, inrush, battery temperature effects and minimum off/on intervals where appropriate.

## 7. Thermal survival and environmental control

Thermal state affects electronics, battery capacity, oscillator stability, sensor response, mechanical coupling and noise. Thermal control may be passive (insulation, radiators, thermal mass, orientation) or active (heaters, louvers, fluid loops). Thermal control has a power cost and can generate mechanical or thermal transients in nearby instruments.

Represent each critical subsystem with temperature range, thermal inertia, heat capacity, conductance to neighbors/environment, internal dissipation and control policy. A node may enter reduced operation before it reaches a hard survival limit. Sensor thermal gradients and thermal transients should be stored as ancillary observations because they can explain drift and noise.

Lunar polar darkness, long lunar nights, Martian dust storms and seasonal conditions create very different operational envelopes. Do not use one generic “cold planet” mode. RTG-powered, solar/battery, primary-battery and hybrid designs have different constraints and lifetimes.

## 8. Storage, ring buffers and event preservation

InSight provides a concrete operational pattern: lower-rate continuous data are downlinked regularly, while high-rate event data are selected, extracted and returned under a limited data volume. The high-rate data are retained onboard only for a finite period before buffer overwrite, so science teams prioritize retrieval.

Seedrift should model storage explicitly:
- raw circular buffers with defined overwrite policy;
- protected event windows and pre-trigger history;
- post-trigger capture windows;
- metadata and health logs;
- calibration records;
- derived quick-look products;
- priority queues for downlink;
- immutable preservation state once selected.

An event trigger should reserve both pre-event and post-event samples. Concurrent events may overlap; buffers must deduplicate shared sample ranges without losing event association. If storage pressure requires eviction, evict only data eligible under a declared policy and record exactly what was lost, why and when. Never silently overwrite a protected event.

## 9. Data reduction and scientific knowledge compression

Classical compression reduces bits while preserving a signal representation. Science autonomy can also transmit compact summaries—event time, channel, amplitude, frequency content, candidate phase picks, noise statistics, quality flags and uncertainty—while retaining raw data locally for later retrieval. This is useful when full data return is infeasible.

But summary products are lossy scientific decisions. Preserve raw data until retention expiry or an explicit resource policy; include detector/model version and the exact raw time range represented by each summary. Summaries must not become the only surviving record of rare or anomalous events unless mission policy explicitly accepts that risk.

Use multiple representations: continuous low-rate context; event metadata; compressed high-rate waveform; selected uncompressed calibration/reference segments; health and environmental telemetry. This allows science teams to revisit thresholds and algorithms after the mission.

## 10. Onboard science autonomy

Autonomy should be a ladder rather than a single AI agent:
- deterministic safety and health logic;
- signal-quality and threshold detectors;
- compact event classifiers;
- cross-sensor coincidence checks;
- regional network event association;
- adaptive sampling and resource scheduling;
- supervised model updates after ground review.

The 2025 distributed planetary instrument study describes onboard science autonomy, knowledge compression and reactive sampling as ways to manage bandwidth and communications delay. It notes that a distributed network may need to react locally when event duration is shorter than the round-trip communication cycle. The 2026 edge seismic phase-picking study similarly motivates first-pass inference near sensors and compact metadata transmission rather than continuous raw streams.

Autonomy must report its confidence, thresholds, model version, known domain limits and reason for each action. Preserve candidate events below threshold in a low-cost summary stream to support later audit and threshold revision. Do not allow an opaque classifier to delete raw evidence or permanently suppress a sensor.

## 11. Event-triggered adaptive sampling

A useful strategy is low-power, low-rate baseline acquisition followed by local high-rate capture when an event detector fires. A distributed array can then request nearby nodes to increase sample rate or preserve buffers, allowing spatial and temporal characterization. This requires node-to-node or relay-mediated communication, a common event identifier, synchronized trigger windows and a bounded duration.

Trigger logic should combine:
- local amplitude and spectral change;
- waveform coherence and polarization;
- multiple sensor families;
- neighboring station reports;
- environmental context;
- source-class prior probability;
- detector uncertainty and health state.

Avoid a single amplitude threshold. It creates false triggers from wind, machinery, thermal transients and local impacts, and misses low-amplitude but coherent events. Adaptive sampling should have hysteresis, minimum dwell times and a maximum high-rate duty cycle to avoid oscillation and energy collapse.

## 12. Distributed coordination and network protocols

Nodes should exchange compact, versioned messages: health state, clock quality, event candidates, trigger requests, resource availability, relay opportunity and acknowledgement. Full waveform transfer is exceptional and scheduled.

A distributed protocol needs:
- node identity and boot/session epoch;
- message sequence numbers and expiry;
- idempotent event identifiers;
- store-and-forward queue;
- duplicate suppression;
- authentication/integrity appropriate to mission risk;
- delivery acknowledgement and retry policy;
- priority and deadline;
- clock uncertainty;
- partial partition behavior.

When a node is isolated, it continues local acquisition and stores messages. When connectivity returns, it reconciles event metadata without assuming all clocks or station state were synchronized. Avoid distributed consensus protocols whose availability/latency cost is unjustified for a small mission network; deterministic leader/lease or opportunistic relay patterns may be simpler.

## 13. Communications, relay scheduling and delay tolerance

Interplanetary communications have long and variable delays, limited contact windows and constrained data volume. A node cannot rely on interactive ground control for rapid event response. Use delay-tolerant networking concepts: persistent storage, custody transfer, scheduled contacts, priority queues, message expiration, fragmentation/reassembly and end-to-end integrity checks.

Separate command traffic, health telemetry, science summaries, event waveforms and bulk archive transfer. Commands should carry creation time, expiry, target node, preconditions, expected state transition and acknowledgement requirement. Expired or incompatible commands must be rejected safely.

Orbiter relays can provide store-and-forward and network reachability for farside or obstructed stations. NASA's Lunar Geophysical Network concept illustrates an orbiter relay supporting landers, including farside operations and redundancy. The relay itself is a constrained node with power, thermal, pointing, storage and contact scheduling.

## 14. Timekeeping and synchronization

Array science depends on timing. Each node should maintain monotonic local time and a mapping to mission time, with estimated offset, drift, uncertainty, last synchronization epoch and oscillator health. Do not equate UTC labels with a physically perfect common clock.

Use periodic time transfer when a relay or reference is available; estimate drift between contacts; timestamp raw samples at acquisition; preserve both original local time and corrected time mapping. Clock resets, leap-second handling, reboot and oscillator temperature dependence must be explicit. If synchronization uncertainty exceeds the target arrival-time resolution, degrade array products rather than inventing precision.

## 15. Fault detection, isolation and recovery

Faults include sensor saturation, stuck values, timing loss, memory corruption, storage exhaustion, battery degradation, heater failure, actuator jam, communication loss, antenna mispointing, dust/ice contamination, thermal excursions and software watchdog reset.

Use a fault management lifecycle:
1. detect anomaly;
2. classify severity and affected subsystem;
3. isolate where safe;
4. preserve pre-fault and post-fault evidence;
5. enter degraded mode or safe mode;
6. attempt bounded recovery;
7. verify recovery state;
8. recalibrate affected channels;
9. report root-cause hypotheses and remaining uncertainty.

A reset is not proof of recovery. A channel that resumes producing numbers may still be misoriented, saturated or thermally unstable. Keep fault counters, recovery attempts, state snapshots and diagnostic telemetry.

## 16. Redundancy and graceful degradation

Redundancy can be at sensor, power, clock, storage, processor, radio, relay or network level. Full duplication is expensive; choose redundancy based on failure consequence and mission science value. A second sensor with independent power and mounting may provide more resilience than a second channel sharing the same failure path.

Graceful degradation modes might include:
- full multi-sensor/high-rate science;
- normal baseline science with event capture;
- reduced duty-cycle science;
- minimal survival telemetry and local buffering;
- safe thermal/power survival;
- passive recording with delayed recovery.

A degraded node should retain enough state to explain its reduced capability. Network-level science objectives should be recalculated when stations fail; do not silently treat a reduced network as equivalent to the original design.

## 17. Health monitoring and predictive maintenance

Monitor battery voltage/current/temperature, generation, load, memory, processor resets, sensor noise floor, calibration drift, clock offset, radio link quality, antenna state, thermal control duty cycle and environmental contamination. Correlate health telemetry with science channels to distinguish instrument faults from physical events.

Predictive maintenance should report remaining-life distributions or risk bands, not exact failure dates. Models require historical data and must account for sparse planetary mission experience. Do not autonomously perform high-risk mechanical interventions based solely on an uncertain forecast.

## 18. Data integrity, provenance and archive strategy

Every observation and derived product should carry stable identifiers, station/sensor/channel identity, raw sample reference, timebase and uncertainty, calibration epoch, instrument response, firmware/software/model versions, environmental context, quality flags and processing lineage.

Use checksums and end-to-end integrity verification across local storage, relay custody transfer and ground archive. Preserve packet-loss and retransmission metadata. Data compression must be reversible where possible for raw science products; lossy products must declare algorithm, settings and error bounds.

Maintain an append-only event log for autonomous decisions: trigger, sampling-rate change, data protection, eviction, power shedding, calibration, fault isolation, recovery, command acceptance/rejection and model update. This is necessary to reconstruct why an event was or was not captured.

## 19. Security, command safety and update governance

Space observatories are cyber-physical systems. Command authentication, integrity, replay protection, least privilege, secure boot/update strategy and rollback matter because malicious or corrupted commands can disable science or survival functions. Security controls must be proportionate to mission threat model and hardware constraints.

Separate safety-critical firmware from science autonomy. Science model updates should be signed, versioned, staged and reversible. Validate an updated model against a fixed onboard reference set and resource envelope before activation; retain previous known-good version. Never allow model updates to change survival thresholds without an explicit approved procedure.

## 20. Planetary operational regimes

**Moon:** long day/night thermal cycles, polar illumination extremes, dust, terrain and farside communication constraints. Solar/battery systems need survival strategies; relay orbiters can provide connectivity. A long-lived lunar geophysical network is a proposed mission direction, not a deployed global network.

**Mars:** dust storms and seasonal energy variability can reduce solar generation; cold conditions increase heater demand. InSight operations demonstrate prioritized event data retrieval and onboard buffering. Thermal shielding, surface deployment and wind effects influence seismic quality.

**Venus:** extreme surface temperature and pressure make long-lived surface electronics and conventional batteries difficult. Aerial platforms may offer alternative thermal regimes but add motion, altitude and acoustic/structural noise. Treat mission architecture as a separate platform class.

**Titan:** low temperatures, dense atmosphere, haze, long seasonal cycles and limited solar energy motivate radioisotope or carefully sized energy storage concepts. Surface liquids and weather affect package survivability and sensor coupling.

**Europa/Enceladus:** radiation, cryogenic conditions, ice penetration/deployment, uncertain ocean access and communication relay constraints dominate. Passive listening and short-lived packages may be more feasible than Earth-like continuously serviced stations, but remain mission concepts.

**Airless asteroids/small bodies:** low gravity complicates anchoring and coupling; thermal cycling and spacecraft motion may dominate. Instrument contact state must be modeled explicitly.

## 21. Operational metrics and service-level objectives

Measure science and engineering performance separately:
- uptime and usable observation fraction;
- calibrated-data fraction;
- event detection probability and false-trigger rate;
- raw event retention and successful retrieval rate;
- timing uncertainty and synchronization availability;
- energy reserve margin and thermal survival margin;
- storage headroom and protected-buffer occupancy;
- communication delivery latency and backlog age;
- sensor health and calibration drift;
- autonomous decision audit completeness;
- network geometry availability and science-information loss;
- recovery time and unrecoverable data loss.

Targets are mission-specific. A high uptime with poor calibration or missed rare events is not a successful observatory. A high event count with excessive false triggers is not necessarily good science.

## 22. Proposed Seedrift architecture

Proposed design names, not existing runtime services:
- **ObservatoryMissionStateService:** mission phase, node state and operational timeline.
- **ObservatoryDeploymentPlanner:** site constraints, deployment sequence and commissioning.
- **ObservatoryPowerBudgetService:** generation, storage, load priorities and reserve.
- **ObservatoryThermalControlService:** thermal network, survival limits and heater scheduling.
- **ObservatoryStorageManager:** ring buffers, protected windows, retention and eviction.
- **ScienceAutonomyController:** bounded detectors, confidence and action audit.
- **AdaptiveSamplingCoordinator:** local and network-triggered acquisition modes.
- **ObservatoryNetworkProtocol:** message identity, retries, expiry and partition handling.
- **DelayTolerantRelayService:** custody transfer, contact scheduling and queues.
- **ObservatoryClockService:** timebase, drift, synchronization and uncertainty.
- **SensorCalibrationManager:** calibration epochs, procedures and invalidation.
- **ObservatoryHealthMonitor:** telemetry, fault detection and predictive indicators.
- **FaultIsolationRecoveryManager:** safe state transitions and recovery verification.
- **ObservatoryRedundancyPlanner:** failure tolerance and degraded network science.
- **ScienceDataPrioritizer:** transparent event ranking and downlink scheduling.
- **ObservatoryProvenanceArchive:** raw/derived data and autonomous decision history.
- **MissionCommandSafetyService:** authenticated commands, preconditions and rollback.
- **ObservatoryOperationsDashboardModel:** mission-wide state and science/engineering metrics.

Domain ownership: power service owns energy inventory; thermal service owns temperatures; storage service owns buffer and retention state; sensor services own raw acquisition; autonomy proposes bounded actions; mission policy authorizes priority and safety envelope; archive owns provenance.

## 23. Data contracts

**Node state:** node_id, boot_epoch, mission_phase, operational_mode, health_state, location, orientation, deployment_state, power_state_ref, thermal_state_ref, storage_state_ref, clock_state_ref, firmware_version.

**Power telemetry:** timestamp, generation, battery_energy, state_of_health, voltage/current, temperature, load_by_subsystem, reserve_margin, forecast_horizon, uncertainty.

**Event candidate:** candidate_id, node_id, time_interval_local, time_mapping_version, detector_version, sensor_channels, feature_summary, confidence, trigger_reason, raw_buffer_reference, retention_deadline, neighbor_reports.

**Data product:** product_id, raw_or_derived, source_sample_range, compression, calibration_epoch, processing_version, checksum, quality_flags, scientific_priority, storage_location, custody_state.

**Autonomy action:** action_id, triggering_evidence, policy_version, action_type, preconditions, resource_cost_estimate, expected_duration, result, rollback_or_recovery, audit_reference.

**Command:** command_id, issuer, target, created_time, expiry, preconditions, priority, authentication_reference, expected_state_transition, acknowledgement_state.

Every contract needs units, timebase, coordinate frame, schema version and provenance. Never use an unversioned status string as a substitute for a state machine.

## 24. Safeguards and failure modes

1. Never assume ground control is available for immediate event response.
2. Never allow autonomy to delete raw event evidence.
3. Never treat event classification as proof of source identity.
4. Never power down survival-critical systems to meet optional science targets.
5. Never equate power percentage with available energy under cold/aged battery conditions.
6. Never assume a deployed sensor is calibrated or well coupled.
7. Never overwrite protected event windows without explicit logged policy.
8. Never silently evict data under storage pressure.
9. Never merge unsynchronized time series as if clocks were exact.
10. Never accept expired or replayed commands.
11. Never treat a successful reboot as verified recovery.
12. Never apply calibration from an invalid epoch.
13. Never let a single sensor failure masquerade as a planetary event.
14. Never let a single detector miss permanently suppress all later analysis.
15. Never assume a relay is always visible or available.
16. Never treat summary products as equivalent to raw data.
17. Never update safety-critical autonomy without staged rollback.
18. Never assume a solar-powered polar station survives long darkness without an explicit energy/thermal design.
19. Never let high-rate sampling continue without bounded duty-cycle and storage policy.
20. Never claim predictive maintenance certainty from sparse mission history.
21. Never assume low-gravity packages have stable mechanical coupling.
22. Never discard fault and decision logs during recovery.
23. Never let a network coordinator become a single point of failure.
24. Never hide reduced science capability during degraded operation.

## 25. Integrated scenarios

1. **Lunar polar winter:** station forecasts low generation, enters reduced science duty cycle, preserves thermal reserve and continues event metadata.
2. **Mars dust storm:** solar input falls; heaters and survival loads take priority; high-rate capture becomes conditional on reserve.
3. **Rare impact event:** low-rate trigger detects a candidate, protects pre/post-event raw buffers and requests nearby stations to raise sample rate.
4. **False wind trigger:** local pressure and platform channels identify likely environmental contamination; candidate remains archived for review.
5. **Orbiter contact delay:** event data remain locally stored until a scheduled relay pass; no raw data are discarded before custody confirmation.
6. **Farside station:** local node operates autonomously and uses orbiter store-and-forward for delayed commands and downlink.
7. **Clock drift:** array synchronization uncertainty rises; network avoids overconfident source location and schedules time transfer.
8. **Battery aging:** forecast reserve falls; mission planner reduces optional loads and records the lost science opportunity.
9. **Heater fault:** node enters thermal-safe mode, preserves sensor and battery telemetry and isolates unsafe loads.
10. **Memory nearing capacity:** protected event buffers remain; eligible low-priority continuous data are evicted under a logged retention policy.
11. **Classifier update regression:** new model produces excessive false triggers; staged rollout rolls back to known-good version.
12. **Sensor settles after deployment:** coupling and orientation change; affected calibration is invalidated and commissioning repeats.
13. **Network partition:** nodes continue local buffering; event candidates reconcile after reconnection with duplicate suppression.
14. **Lander deck contamination:** platform accelerometer and actuator telemetry explain coherent vibration; science channel remains raw and flagged.
15. **Two simultaneous events:** storage reservations and priority queues preserve both candidate windows without collision.
16. **End-of-life:** node enters planned low-power archive mode, transmits final state and protects last calibration and health history.

## 26. Performance and resource policy

Autonomy must have a fixed compute budget, bounded memory, bounded message queues and deterministic timeout behavior. Event detectors run at a cadence matched to sensor bandwidth; complex classifiers run only on candidate windows. Network coordination should exchange metadata rather than continuous raw streams by default.

Power, thermal, storage and communication planners should share one versioned resource forecast but retain separate authoritative inventories. A scheduling decision is valid only against a known resource-state version. If forecasts become stale, choose conservative safe operation and record the degraded decision.

## 27. Implementation dependency order

1. Define node identity, mission time, schema versioning and append-only provenance.
2. Add explicit node operational state machine and mission phases.
3. Model power generation/storage/load and thermal survival envelope.
4. Add local raw buffers, protected event windows and retention policy.
5. Add sensor calibration epochs, deployment/coupling state and clock drift.
6. Implement baseline event detection and transparent candidate metadata.
7. Add bounded adaptive sampling and multi-node trigger messages.
8. Add delay-tolerant store-and-forward and relay scheduling.
9. Add fault detection, isolation, recovery and degraded modes.
10. Add science prioritization and auditable knowledge-compression products.
11. Add predictive health and mission-level resource planning.
12. Integrate higher-level source inference only after raw provenance, timing and calibration are dependable.

## 28. Selected research references

1. *In situ, Surface-deployed Distributed Instruments for Planetary Science: Scientific Opportunities and Technology Feasibility* (2025), The Planetary Science Journal. https://doi.org/10.3847/psj/ada9ec
2. *An autonomous lunar geophysical experiment package (ALGEP) for future space missions* (2022), Experimental Astronomy. https://doi.org/10.1007/s10686-022-09857-6
3. *On-Deck Seismology: Lessons from InSight for Future Planetary Seismology* (2020), Journal of Geophysical Research: Planets. https://doi.org/10.1029/2019JE006353
4. *Impact-Seismic Investigations of the InSight Mission* (2020), Space Science Reviews. https://doi.org/10.1007/s11214-020-00754-4
5. NASA Planetary Data System, InSight SEIS instrument description and data archive. https://pds.nasa.gov/
6. *The Lunar Geophysical Network landing site science rationale* (2022), USGS. https://www.usgs.gov/publications/lunar-geophysical-network-landing-site-science-rationale
7. NASA, *The Lunar Geophysical Network* mission concept and relay architecture. https://science.nasa.gov/solar-system/moon/
8. *Edge seismic phase picking: Model distillation for multimodal early-warning systems* (2026), PNAS Nexus. https://doi.org/10.1093/pnasnexus/pgag322
9. *From “blind acquisition” to “intelligent acquisition”: a 5G-powered seismic data acquisition system* (2025), Journal of Geophysics and Engineering. https://doi.org/10.1093/jge/gxaf145
10. *PROMETEO: Infrastructure Remote-Control and Geophysical Monitoring System of the INGV Osservatorio Vesuviano* (2026), Sensors. https://doi.org/10.3390/s26185914
11. NASA/JPL, InSight mission operations and SEIS instrument operations documentation.
12. NASA/JPL, Delay/Disruption Tolerant Networking (DTN) technology and space communications references.

## 29. Evidence interpretation and limitations

InSight is a real operational heritage case for onboard buffering, decimated continuous data, selective high-rate event retrieval, autonomous instrument operation and severe power/data constraints. The distributed planetary instrument study is a forward-looking architecture analysis, not proof that a multi-node planetary seismic network has flown. ALGEP and the Lunar Geophysical Network are concepts/proposals and should be represented as such. The 2026 edge-picking work is a recent terrestrial edge-computing research result, not a flight-qualified planetary autonomy package. Operational policies must therefore be parameterized by mission design and evidence level.

This is a research synthesis and proposed architecture. It does not assert that the proposed services exist in the current Seedrift runtime. No runtime code, tests, parser checks, gameplay checks, audits or validation were performed.
