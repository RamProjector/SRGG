//! Foundational, platform-independent primitives for ISOVYRA Engine.
//!
//! This crate intentionally has no third-party runtime dependencies. It does
//! not own rendering, operating-system integration, or gameplay policy.

pub mod ame2026;
pub mod ame_covariance2026;
pub mod ame_covariance_block2026;
pub mod ame_reactions2026;
pub mod conservation_diagnostics;
pub mod coordinates;
pub mod cosmological_fourier;
pub mod cosmological_initial_conditions;
pub mod cosmological_particle_mesh;
pub mod cosmological_run;
pub mod cosmological_snapshot;
pub mod cosmological_spectrum;
pub mod cosmology_background;
pub mod decay_integrator;
pub mod decay_network;
pub mod decay_scheme;
pub mod exchange;
pub mod gravity;
pub mod gravity_integrator;
pub mod identity;
pub mod mass;
pub mod math;
pub mod model_manifest;
pub mod nubase2026;
pub mod nuclear;
pub mod orbital_elements;
pub mod particle_mesh;
pub mod provenance;
pub mod random;
pub mod runtime;
pub mod solver_attempt;
pub mod state_transaction;
pub mod time;
pub mod transform;
pub mod units;
pub mod world;

pub use ame2026::{parse_ame2026_mass_table, Ame2026MassEntry, Ame2026ParseError};
pub use ame_covariance2026::{
    parse_ame2026_covariance_line, Ame2026CovarianceCode, Ame2026CovarianceEntry,
    Ame2026CovarianceParseError,
};
pub use ame_covariance_block2026::{
    Ame2026CovarianceBlock, Ame2026CovarianceBlockError, Ame2026CovarianceBlockReadError,
};
pub use ame_reactions2026::{
    parse_ame2026_reaction_table, Ame2026ReactionEntry, Ame2026ReactionParseError,
    Ame2026ReactionTable, Ame2026ReactionValue, Ame2026ReactionValueStatus,
};
pub use conservation_diagnostics::{
    AngularMomentumOrigin, ConservationDiagnosticError, ConservationDiagnosticId,
    ConservationDiagnosticLedger, ConservationQuantityContext, ConservationResidual,
    ConservationResidualStatus, ConservationTimeIntervalSeconds, ConservationTolerance,
    ControlVolumeId, SignedConservationValue,
};
pub use coordinates::{CoordinateError, Direction3d, Displacement3d, Position3d, Velocity3d};
pub use cosmological_fourier::{
    apply_reference_displacement_to_lattice, compare_overlapping_shells,
    diagnose_periodic_lattice_mass, diagnose_reference_density_particle_load, DiscretePowerBin,
    DisplacementMode, FourierCoefficient, FourierFieldError, PeriodicFourierField,
    PeriodicLatticeMassReport, PeriodicLoadDiagnostic, PowerConvergenceReport,
};
pub use cosmological_initial_conditions::{
    generate_zeldovich, DensityMode, InitialConditionError, ZelDovichOptions,
};
pub use cosmological_particle_mesh::{
    hubble_rate_at_scale_factor, initial_scale_factor, ComovingParticle, CosmologicalParticleMesh,
    CosmologicalParticleMeshError, CosmologicalStepReport, CosmologicalTimeStep,
    CosmologicalTimestepDiagnostics, CosmologicalTimestepLimits,
};
pub use cosmological_run::{
    CosmologicalParameters, CosmologicalRunError, CosmologicalRunManifest, InitialConditionMethod,
    InitialConditionStream, PeriodicBoxSpec, SourceRevision, COSMOLOGICAL_RUN_FORMAT_VERSION,
    COSMOLOGICAL_STREAM_DOMAIN_VERSION,
};
pub use cosmological_snapshot::{
    CosmologicalParticleSnapshot, CosmologicalSnapshotError, COSMOLOGICAL_SNAPSHOT_FORMAT_VERSION,
};
pub use cosmological_spectrum::{
    CosmologicalSpectrumError, LinearPowerSpectrumSpec, SampledTransferFunction,
    SpectrumRealizationError, TransferFunctionInputContract, TransferFunctionNormalization,
    TransferFunctionSpecies, COSMOLOGICAL_SPECTRUM_FORMAT_VERSION,
};
pub use cosmology_background::{
    FlrwBackgroundState, FlrwConstraintError, COSMOLOGICAL_CONSTANT_ID, COSMOLOGICAL_CONSTANT_UNIT,
    COSMOLOGICAL_ENERGY_DENSITY_ID, COSMOLOGICAL_ENERGY_DENSITY_UNIT, SPATIAL_CURVATURE_ID,
    SPATIAL_CURVATURE_UNIT, SPEED_OF_LIGHT_ID, SPEED_OF_LIGHT_UNIT,
};
pub use decay_integrator::{
    DecayIntegrationError, DecayIntegrationOptions, DecayIntegrationResult,
};
pub use decay_network::{DecayNetwork, DecayNetworkError, DecayNetworkNode, DecayNetworkNodeError};
pub use decay_scheme::{
    decay_product_quantum_numbers, BranchSchemeCompleteness, DecayBranch, DecayBranchError,
    DecayBranchScheme, DecayBranchSchemeError, DecayConservationError, DecayParticle, DecayProduct,
    DecayQuantumNumbers, NuclearState, NuclearStateId, BRANCH_PROBABILITY_TOLERANCE,
};
pub use exchange::{
    ConservationLedger, ConservationTransaction, ConservedQuantity, ExchangeError, ReservoirId,
    ReservoirScope, TransferId, TransferRecord, TransferUncertaintyComponent,
    TransferUncertaintyEstimate, TransferUncertaintyMagnitude, TransferUncertaintyMetadata,
    TransferValue,
};
pub use gravity::{
    newtonian_two_body_interaction, GravityError, NewtonianGravityPair, GRAVITATIONAL_CONSTANT_ID,
    GRAVITATIONAL_CONSTANT_SI_UNIT,
};
pub use gravity_integrator::{
    two_body_gravity_invariants, two_body_step_conservation_residuals,
    velocity_verlet_two_body_step, GravityIntegratorError, TwoBodyConservationTolerances,
    TwoBodyGravityState, TwoBodyInvariants, TwoBodyVerletStep,
};
pub use identity::{CoordinateFrameId, EntityId, WorldId};
pub use mass::{
    alpha_decay_q_value, beta_minus_q_value, beta_plus_q_value, electron_capture_q_value,
    neutron_separation_energy, proton_separation_energy, MassConvention, MassCovariance3,
    MassDataStatus, MassEvaluation, MassRecord, MassRecordError, QValueError, QValueResult,
    QValueUncertaintyStatus, ELECTRON_REST_ENERGY_MEV_CODATA_2022, U_C2_MEV_CODATA_2022,
};
pub use math::Vec3d;
pub use model_manifest::{
    EquationSpec, ModelManifestError, ParameterRequirement, PhysicalModelManifest, SolverIdentity,
    TimeStepPolicy, ValidityAxisBinding,
};
pub use nubase2026::{
    parse_nubase2026_table, Nubase2026Entry, Nubase2026ParseError, NubaseDecayConstant,
    NubaseDecayDatum, NubaseDecayDatumKind, NubaseDecayIntensity, NubaseHalfLife,
    NubaseNumericField, NubaseTimeUnit,
};
pub use nuclear::{
    two_member_decay_chain, BatemanError, DecayError, NuclearReaction, Nuclide, NuclideError,
    RadioactiveDecay, ReactionError, ReactionTerm, ReactionTermError,
};
pub use orbital_elements::{
    osculating_orbital_elements, OrbitalElementsError, OrbitalRegime, OsculatingOrbitalElements,
};
pub use particle_mesh::{
    MeshParticle, ParticleMeshError, ParticleMeshSolveReport, PeriodicParticleMesh,
};
pub use random::{SeededRng, RNG_ALGORITHM_VERSION};
pub use runtime::{EngineConfig, EngineRuntime, TickBatch};
pub use solver_attempt::{
    SolverAttemptError, SolverAttemptId, SolverAttemptLedger, SolverAttemptOutcome,
    SolverAttemptRecord, SolverFailure, SolverFailureKind, SolverRunId, StateRevision,
};
pub use state_transaction::{StateTransition, StateTransitionError, VersionedState};
pub use time::{FixedStepAdvance, FixedStepClock};
pub use transform::{FrameTransform3d, TransformError};
pub use units::{Length, Mass, Pressure, Temperature, UnitError, Velocity};
pub use world::{
    WorldDefinition, WorldDefinitionError, WORLD_DEFINITION_ENCODED_LEN,
    WORLD_DEFINITION_FORMAT_VERSION,
};

/// Current public API version. This is not the save-file schema version.
#[cfg(test)]
mod ame2026_benchmarks;

pub const ENGINE_CORE_API_VERSION: u32 = 1;
const _: () = assert!(ENGINE_CORE_API_VERSION > 0);

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn engine_advances_in_fixed_steps_and_retains_backlog() {
        let config = EngineConfig::new(std::time::Duration::from_millis(10), 2)
            .expect("valid configuration");
        let mut runtime = EngineRuntime::new(config);

        let first = runtime.advance(std::time::Duration::from_millis(35));
        assert_eq!(first.steps, 2);
        assert_eq!(runtime.tick_index(), 2);
        assert!(first.remaining_debt >= std::time::Duration::from_millis(10));

        let second = runtime.advance(std::time::Duration::ZERO);
        assert_eq!(second.steps, 1);
        assert_eq!(runtime.tick_index(), 3);
        assert_eq!(second.remaining_debt, std::time::Duration::from_millis(5));
    }

    #[test]
    fn deterministic_rng_replays_and_respects_half_open_float_range() {
        let mut rng = SeededRng::new(123);
        let first = rng.next_u64();
        let state = rng.state();
        let next = rng.next_u64();
        let mut restored = SeededRng::from_state(state);
        assert_eq!(restored.next_u64(), next);
        assert_ne!(first, next);

        let sample = rng.next_f64();
        assert!((0.0..1.0).contains(&sample));
    }

    #[test]
    fn typed_units_reject_invalid_values() {
        assert!(Length::from_meters(-1.0).is_err());
        assert!(Mass::from_kilograms(f64::NAN).is_err());
        assert!(Pressure::from_pascals(0.0).is_ok());
        assert!(Temperature::from_kelvin(0.0).is_ok());
        assert!(Velocity::from_meters_per_second(f64::INFINITY).is_err());
    }

    #[test]
    fn vector_math_handles_normalization_safely() {
        let vector = Vec3d::new(3.0, 0.0, 4.0);
        assert!((vector.length() - 5.0).abs() < 1.0e-12);
        let unit = vector.normalized().expect("non-zero vector");
        assert!((unit.length() - 1.0).abs() < 1.0e-12);
        assert!(Vec3d::ZERO.normalized().is_none());
    }

    #[test]
    fn identifiers_are_typed_and_stable_values() {
        let world = WorldId::new(42);
        let entity = EntityId::new(7);
        assert_eq!(world.get(), 42);
        assert_eq!(entity.get(), 7);
    }
}
