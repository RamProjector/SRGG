//! Fixed-step velocity-Verlet propagation for an isolated Newtonian two-body system.
//!
//! This module deliberately sits beside, rather than inside, the analytic force
//! kernel. It assumes the caller has selected a shared inertial Cartesian frame
//! and established that weak-field, non-relativistic Newtonian gravity applies.
//! A frame ID prevents accidental mixing; it does not certify inertiality.

use crate::{
    conservation_diagnostics::{
        AngularMomentumOrigin, ConservationDiagnosticError, ConservationDiagnosticId,
        ConservationQuantityContext, ConservationResidual, ConservationTimeIntervalSeconds,
        ConservationTolerance,
        ControlVolumeId, SignedConservationValue,
    },
    coordinates::{CoordinateError, Displacement3d, Position3d, Velocity3d},
    exchange::ConservedQuantity,
    gravity::{newtonian_two_body_interaction, GravityError},
    provenance::PhysicalParameter,
    units::Mass,
    Vec3d,
};

/// Immutable phase-space state for two positive point masses.
///
/// Positions are metres and velocities are metres per second. Both bodies and
/// both velocity vectors must use the same coordinate frame. The frame must be
/// inertial for the Newtonian equations; that physical property is not inferred
/// from the frame identifier.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct TwoBodyGravityState {
    first_mass: Mass,
    first_position: Position3d,
    first_velocity: Velocity3d,
    second_mass: Mass,
    second_position: Position3d,
    second_velocity: Velocity3d,
    elapsed_seconds: f64,
}

impl TwoBodyGravityState {
    pub fn new(
        first_mass: Mass,
        first_position: Position3d,
        first_velocity: Velocity3d,
        second_mass: Mass,
        second_position: Position3d,
        second_velocity: Velocity3d,
    ) -> Result<Self, GravityIntegratorError> {
        if !valid_mass(first_mass) || !valid_mass(second_mass) {
            return Err(GravityIntegratorError::InvalidMass);
        }
        let frame = first_position.frame();
        if second_position.frame() != frame
            || first_velocity.frame() != frame
            || second_velocity.frame() != frame
        {
            return Err(GravityIntegratorError::CoordinateFrameMismatch);
        }
        Ok(Self {
            first_mass,
            first_position,
            first_velocity,
            second_mass,
            second_position,
            second_velocity,
            elapsed_seconds: 0.0,
        })
    }

    pub const fn first_mass(self) -> Mass {
        self.first_mass
    }

    pub const fn second_mass(self) -> Mass {
        self.second_mass
    }

    pub const fn first_position(self) -> Position3d {
        self.first_position
    }

    pub const fn second_position(self) -> Position3d {
        self.second_position
    }

    pub const fn first_velocity(self) -> Velocity3d {
        self.first_velocity
    }

    pub const fn second_velocity(self) -> Velocity3d {
        self.second_velocity
    }

    /// Elapsed simulation time since this state was constructed, in seconds.
    pub const fn elapsed_seconds(self) -> f64 {
        self.elapsed_seconds
    }

    pub const fn coordinate_frame(self) -> crate::identity::CoordinateFrameId {
        self.first_position.frame()
    }
}

/// Physical invariants evaluated from one accepted phase-space state.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct TwoBodyInvariants {
    pub kinetic_energy_joules: f64,
    pub potential_energy_joules: f64,
    pub total_energy_joules: f64,
    pub linear_momentum_kg_m_s: Vec3d,
    /// Total orbital angular momentum about the system centre of mass.
    pub angular_momentum_about_center_of_mass_kg_m2_s: Vec3d,
    pub separation_meters: f64,
}

/// One successful, immutable velocity-Verlet step and its endpoint diagnostics.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct TwoBodyVerletStep {
    pub state: TwoBodyGravityState,
    pub initial_invariants: TwoBodyInvariants,
    pub final_invariants: TwoBodyInvariants,
    /// Physical start time of this step, in SI seconds.
    pub start_elapsed_seconds: f64,
    /// Physical end time of this step, in SI seconds.
    pub end_elapsed_seconds: f64,
}

/// Independent caller-declared absolute tolerances for the three isolated
/// two-body Newtonian invariants. No universal solver threshold is implied.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct TwoBodyConservationTolerances {
    pub total_mechanical_energy_joules: f64,
    pub total_linear_momentum_kg_m_s: Vec3d,
    pub orbital_angular_momentum_kg_m2_s: Vec3d,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum GravityIntegratorError {
    InvalidMass,
    InvalidTimeStep,
    TimeStepBelowClockResolution,
    CoordinateFrameMismatch,
    NonFiniteState,
    Gravity(GravityError),
}

fn valid_mass(mass: Mass) -> bool {
    mass.kilograms().is_finite() && mass.kilograms() > 0.0
}

fn map_coordinate_error(error: CoordinateError) -> GravityIntegratorError {
    match error {
        CoordinateError::FrameMismatch => GravityIntegratorError::CoordinateFrameMismatch,
        CoordinateError::NonFinite | CoordinateError::ZeroDirection => {
            GravityIntegratorError::NonFiniteState
        }
    }
}

fn invariants_with_interaction(
    state: &TwoBodyGravityState,
    interaction: crate::gravity::NewtonianGravityPair,
) -> Result<TwoBodyInvariants, GravityIntegratorError> {
    let m1 = state.first_mass.kilograms();
    let m2 = state.second_mass.kilograms();
    let v1 = state.first_velocity.meters_per_second();
    let v2 = state.second_velocity.meters_per_second();

    let kinetic_energy_joules = 0.5 * m1 * v1.dot(v1) + 0.5 * m2 * v2.dot(v2);
    let total_energy_joules = kinetic_energy_joules + interaction.potential_energy_joules;
    let linear_momentum_kg_m_s = v1 * m1 + v2 * m2;
    let relative_position = state
        .second_position
        .displacement_from(state.first_position)
        .map_err(map_coordinate_error)?
        .meters();
    let relative_velocity = v2 - v1;
    let reduced_mass_kg = (m1 * m2) / (m1 + m2);
    let angular_momentum_about_center_of_mass_kg_m2_s =
        relative_position.cross(relative_velocity) * reduced_mass_kg;

    if !kinetic_energy_joules.is_finite()
        || !total_energy_joules.is_finite()
        || !linear_momentum_kg_m_s.is_finite()
        || !angular_momentum_about_center_of_mass_kg_m2_s.is_finite()
    {
        return Err(GravityIntegratorError::NonFiniteState);
    }

    Ok(TwoBodyInvariants {
        kinetic_energy_joules,
        potential_energy_joules: interaction.potential_energy_joules,
        total_energy_joules,
        linear_momentum_kg_m_s,
        angular_momentum_about_center_of_mass_kg_m2_s,
        separation_meters: interaction.separation_meters,
    })
}

/// Computes mechanical energy, total linear momentum, and centre-of-mass
/// angular momentum for the supplied Newtonian two-body state.
pub fn two_body_gravity_invariants(
    state: &TwoBodyGravityState,
    gravitational_constant: &PhysicalParameter,
) -> Result<TwoBodyInvariants, GravityIntegratorError> {
    let interaction = newtonian_two_body_interaction(
        state.first_mass,
        state.first_position,
        state.second_mass,
        state.second_position,
        gravitational_constant,
    )
    .map_err(GravityIntegratorError::Gravity)?;
    invariants_with_interaction(state, interaction)
}

/// Advances one fixed positive timestep with the velocity-Verlet scheme.
///
/// For each body, the method performs a kick, a drift, and a final kick. The
/// force kernel is evaluated at both endpoints. The input state is borrowed
/// and never mutated; an error returns without exposing a partially advanced
/// state.
///
/// The caller is responsible for selecting a timestep that resolves the
/// shortest dynamical timescale and close approaches. This routine does not
/// adapt the timestep, regularize collisions, or localize encounter events.
pub fn velocity_verlet_two_body_step(
    state: &TwoBodyGravityState,
    timestep_seconds: f64,
    gravitational_constant: &PhysicalParameter,
) -> Result<TwoBodyVerletStep, GravityIntegratorError> {
    if !timestep_seconds.is_finite() || timestep_seconds <= 0.0 {
        return Err(GravityIntegratorError::InvalidTimeStep);
    }

    let initial_interaction = newtonian_two_body_interaction(
        state.first_mass,
        state.first_position,
        state.second_mass,
        state.second_position,
        gravitational_constant,
    )
    .map_err(GravityIntegratorError::Gravity)?;
    let initial_invariants = invariants_with_interaction(state, initial_interaction)?;
    let half_timestep = 0.5 * timestep_seconds;

    let first_half_velocity = state.first_velocity.meters_per_second()
        + initial_interaction.acceleration_first_m_s2 * half_timestep;
    let second_half_velocity = state.second_velocity.meters_per_second()
        + initial_interaction.acceleration_second_m_s2 * half_timestep;
    if !first_half_velocity.is_finite() || !second_half_velocity.is_finite() {
        return Err(GravityIntegratorError::NonFiniteState);
    }

    let first_displacement = Displacement3d::from_meters(
        state.coordinate_frame(),
        first_half_velocity * timestep_seconds,
    )
    .map_err(map_coordinate_error)?;
    let second_displacement = Displacement3d::from_meters(
        state.coordinate_frame(),
        second_half_velocity * timestep_seconds,
    )
    .map_err(map_coordinate_error)?;
    let first_position = state
        .first_position
        .translated(first_displacement)
        .map_err(map_coordinate_error)?;
    let second_position = state
        .second_position
        .translated(second_displacement)
        .map_err(map_coordinate_error)?;

    let final_interaction = newtonian_two_body_interaction(
        state.first_mass,
        first_position,
        state.second_mass,
        second_position,
        gravitational_constant,
    )
    .map_err(GravityIntegratorError::Gravity)?;

    let first_velocity = Velocity3d::from_meters_per_second(
        state.coordinate_frame(),
        first_half_velocity + final_interaction.acceleration_first_m_s2 * half_timestep,
    )
    .map_err(map_coordinate_error)?;
    let second_velocity = Velocity3d::from_meters_per_second(
        state.coordinate_frame(),
        second_half_velocity + final_interaction.acceleration_second_m_s2 * half_timestep,
    )
    .map_err(map_coordinate_error)?;

    let elapsed_seconds = state.elapsed_seconds + timestep_seconds;
    if !elapsed_seconds.is_finite() {
        return Err(GravityIntegratorError::NonFiniteState);
    }
    if elapsed_seconds <= state.elapsed_seconds {
        return Err(GravityIntegratorError::TimeStepBelowClockResolution);
    }

    let next_state = TwoBodyGravityState {
        first_mass: state.first_mass,
        first_position,
        first_velocity,
        second_mass: state.second_mass,
        second_position,
        second_velocity,
        elapsed_seconds,
    };
    let final_invariants = invariants_with_interaction(&next_state, final_interaction)?;

    Ok(TwoBodyVerletStep {
        state: next_state,
        initial_invariants,
        final_invariants,
        start_elapsed_seconds: state.elapsed_seconds,
        end_elapsed_seconds: elapsed_seconds,
    })
}

/// Builds one conservation diagnostic for each invariant exposed by a
/// successful isolated Newtonian two-body velocity-Verlet step.
///
/// The kernel is an isolated pair with no external forces, physical sources,
/// sinks, or boundary flux, so the accounted physical change is explicitly
/// zero for each invariant. The energy context describes whole-system
/// mechanical energy \(K_1+K_2+U_{12}\); both vector quantities use the step's
/// shared inertial Cartesian frame. Angular momentum is specifically about
/// the centre of mass. Caller tolerances remain independent and explicit.
pub fn two_body_step_conservation_residuals(
    step: &TwoBodyVerletStep,
    diagnostic_id_prefix: &str,
    control_volume: ControlVolumeId,
    tolerances: TwoBodyConservationTolerances,
    model_provenance: impl Into<String>,
) -> Result<Vec<ConservationResidual>, ConservationDiagnosticError> {
    if diagnostic_id_prefix.trim().is_empty() {
        return Err(ConservationDiagnosticError::MissingIdentityOrProvenance);
    }

    let time_interval =
        ConservationTimeIntervalSeconds::new(step.start_elapsed_seconds, step.end_elapsed_seconds)?;
    let model_provenance = model_provenance.into();

    let energy = ConservationResidual::new(
        ConservationDiagnosticId::new(format!("{diagnostic_id_prefix}:mechanical-energy"))?,
        control_volume.clone(),
        ConservedQuantity::Energy,
        ConservationQuantityContext::EnergyScope {
            description: "whole isolated Newtonian two-body mechanical energy (K1 + K2 + U12)"
                .into(),
        },
        SignedConservationValue::Scalar {
            value_si: step.final_invariants.total_energy_joules
                - step.initial_invariants.total_energy_joules,
        },
        SignedConservationValue::Scalar { value_si: 0.0 },
        ConservationTolerance::Scalar {
            value_si: tolerances.total_mechanical_energy_joules,
        },
        None,
        time_interval,
        model_provenance.clone(),
    )?;

    let linear_momentum = ConservationResidual::new(
        ConservationDiagnosticId::new(format!("{diagnostic_id_prefix}:linear-momentum"))?,
        control_volume.clone(),
        ConservedQuantity::LinearMomentum,
        ConservationQuantityContext::LinearMomentumScope {
            description:
                "total linear momentum of both bodies in the shared inertial Cartesian frame".into(),
        },
        SignedConservationValue::Vector {
            value_si: step.final_invariants.linear_momentum_kg_m_s
                - step.initial_invariants.linear_momentum_kg_m_s,
        },
        SignedConservationValue::Vector {
            value_si: Vec3d::ZERO,
        },
        ConservationTolerance::Vector {
            value_si: tolerances.total_linear_momentum_kg_m_s,
        },
        Some(step.state.coordinate_frame()),
        time_interval,
        model_provenance.clone(),
    )?;

    let angular_momentum = ConservationResidual::new(
        ConservationDiagnosticId::new(format!("{diagnostic_id_prefix}:angular-momentum"))?,
        control_volume,
        ConservedQuantity::AngularMomentum,
        ConservationQuantityContext::AngularMomentumOrigin {
            origin: AngularMomentumOrigin::CenterOfMass,
        },
        SignedConservationValue::Vector {
            value_si: step
                .final_invariants
                .angular_momentum_about_center_of_mass_kg_m2_s
                - step
                    .initial_invariants
                    .angular_momentum_about_center_of_mass_kg_m2_s,
        },
        SignedConservationValue::Vector {
            value_si: Vec3d::ZERO,
        },
        ConservationTolerance::Vector {
            value_si: tolerances.orbital_angular_momentum_kg_m2_s,
        },
        Some(step.state.coordinate_frame()),
        time_interval,
        model_provenance,
    )?;

    Ok(vec![energy, linear_momentum, angular_momentum])
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        conservation_diagnostics::{ConservationDiagnosticLedger, ConservationResidualStatus},
        coordinates::Velocity3d,
        identity::CoordinateFrameId,
        provenance::{EvidenceKind, EvidenceRef, Uncertainty},
        Vec3d, GRAVITATIONAL_CONSTANT_ID, GRAVITATIONAL_CONSTANT_SI_UNIT,
    };

    const G_SI: f64 = 6.67430e-11;
    const FIRST_MASS_KG: f64 = 1.0e20;
    const SECOND_MASS_KG: f64 = 2.0e20;
    const ORBIT_RADIUS_M: f64 = 1.0e7;

    fn gravitational_constant() -> PhysicalParameter {
        PhysicalParameter::new(
            GRAVITATIONAL_CONSTANT_ID,
            G_SI,
            GRAVITATIONAL_CONSTANT_SI_UNIT,
            EvidenceKind::Measured,
            Uncertainty::StandardUncertainty { sigma: 0.00015e-11 },
            EvidenceRef::new(
                "https://physics.nist.gov/cuu/Constants/",
                "CODATA 2022",
                "Newtonian constant of gravitation",
                None,
            )
            .unwrap(),
            None,
        )
        .unwrap()
    }

    fn circular_orbit_state() -> (TwoBodyGravityState, f64) {
        let frame = CoordinateFrameId::new(71);
        let total_mass = FIRST_MASS_KG + SECOND_MASS_KG;
        let relative_speed = (G_SI * total_mass / ORBIT_RADIUS_M).sqrt();
        let period_seconds =
            2.0 * std::f64::consts::PI * (ORBIT_RADIUS_M.powi(3) / (G_SI * total_mass)).sqrt();
        let first_mass = Mass::from_kilograms(FIRST_MASS_KG).unwrap();
        let second_mass = Mass::from_kilograms(SECOND_MASS_KG).unwrap();
        let first_position = Position3d::from_meters(
            frame,
            Vec3d::new(-SECOND_MASS_KG / total_mass * ORBIT_RADIUS_M, 0.0, 0.0),
        )
        .unwrap();
        let second_position = Position3d::from_meters(
            frame,
            Vec3d::new(FIRST_MASS_KG / total_mass * ORBIT_RADIUS_M, 0.0, 0.0),
        )
        .unwrap();
        let first_velocity = Velocity3d::from_meters_per_second(
            frame,
            Vec3d::new(0.0, -SECOND_MASS_KG / total_mass * relative_speed, 0.0),
        )
        .unwrap();
        let second_velocity = Velocity3d::from_meters_per_second(
            frame,
            Vec3d::new(0.0, FIRST_MASS_KG / total_mass * relative_speed, 0.0),
        )
        .unwrap();
        (
            TwoBodyGravityState::new(
                first_mass,
                first_position,
                first_velocity,
                second_mass,
                second_position,
                second_velocity,
            )
            .unwrap(),
            period_seconds,
        )
    }

    fn relative_position(state: &TwoBodyGravityState) -> Vec3d {
        state
            .second_position()
            .displacement_from(state.first_position())
            .unwrap()
            .meters()
    }

    fn refinement_metrics(steps_per_orbit: usize) -> (f64, f64, f64) {
        let (mut state, period_seconds) = circular_orbit_state();
        let g = gravitational_constant();
        let initial =
            two_body_gravity_invariants(&state, &g).expect("initial analytic orbit state");
        let initial_energy_scale = initial.total_energy_joules.abs();
        let initial_angular_momentum = initial.angular_momentum_about_center_of_mass_kg_m2_s;
        let initial_momentum = initial.linear_momentum_kg_m_s;
        let relative_speed = (G_SI * (FIRST_MASS_KG + SECOND_MASS_KG) / ORBIT_RADIUS_M).sqrt();
        let momentum_scale = (FIRST_MASS_KG + SECOND_MASS_KG) * relative_speed;
        let timestep = period_seconds / steps_per_orbit as f64;
        let mut maximum_energy_drift = 0.0_f64;
        let mut maximum_angular_momentum_drift = 0.0_f64;
        let mut maximum_linear_momentum_drift = 0.0_f64;

        for _ in 0..(3 * steps_per_orbit) {
            let step = velocity_verlet_two_body_step(&state, timestep, &g)
                .expect("valid Newtonian velocity-Verlet step");
            state = step.state;
            let current = step.final_invariants;
            maximum_energy_drift = maximum_energy_drift.max(
                (current.total_energy_joules - initial.total_energy_joules).abs()
                    / initial_energy_scale,
            );
            maximum_angular_momentum_drift = maximum_angular_momentum_drift.max(
                (current.angular_momentum_about_center_of_mass_kg_m2_s - initial_angular_momentum)
                    .length()
                    / initial_angular_momentum.length(),
            );
            maximum_linear_momentum_drift = maximum_linear_momentum_drift
                .max((current.linear_momentum_kg_m_s - initial_momentum).length() / momentum_scale);
        }
        println!(
            "two-body VV: {steps_per_orbit} steps/orbit, 3 orbits; max relative energy drift={maximum_energy_drift:.6e}, angular-momentum drift={maximum_angular_momentum_drift:.6e}, linear-momentum drift={maximum_linear_momentum_drift:.6e}"
        );
        (
            maximum_energy_drift,
            maximum_angular_momentum_drift,
            maximum_linear_momentum_drift,
        )
    }

    fn orbit_closure_error(steps_per_orbit: usize) -> f64 {
        let (mut state, period_seconds) = circular_orbit_state();
        let initial_relative_position = relative_position(&state);
        let timestep = period_seconds / steps_per_orbit as f64;
        let g = gravitational_constant();
        for _ in 0..steps_per_orbit {
            state = velocity_verlet_two_body_step(&state, timestep, &g)
                .expect("valid orbit propagation")
                .state;
        }
        (relative_position(&state) - initial_relative_position).length() / ORBIT_RADIUS_M
    }

    #[test]
    fn circular_binary_orbit_converges_under_timestep_refinement() {
        let coarse = refinement_metrics(64);
        let medium = refinement_metrics(128);
        let fine = refinement_metrics(256);
        assert!(
            medium.0 < coarse.0 * 0.35,
            "energy drift did not refine: {coarse:?} -> {medium:?}"
        );
        assert!(
            fine.0 < medium.0 * 0.35,
            "energy drift did not refine: {medium:?} -> {fine:?}"
        );
        assert!(
            coarse.1 < 5.0e-12,
            "coarse angular momentum drift: {coarse:?}"
        );
        assert!(
            medium.1 < 5.0e-12,
            "medium angular momentum drift: {medium:?}"
        );
        assert!(fine.1 < 5.0e-12, "fine angular momentum drift: {fine:?}");
        assert!(
            coarse.2 < 1.0e-13,
            "coarse linear momentum drift: {coarse:?}"
        );
        assert!(
            medium.2 < 1.0e-13,
            "medium linear momentum drift: {medium:?}"
        );
        assert!(fine.2 < 1.0e-13, "fine linear momentum drift: {fine:?}");

        let coarse_closure = orbit_closure_error(64);
        let medium_closure = orbit_closure_error(128);
        let fine_closure = orbit_closure_error(256);
        println!(
            "analytic circular-orbit closure error: N=64 {coarse_closure:.6e}, N=128 {medium_closure:.6e}, N=256 {fine_closure:.6e}"
        );
        assert!(medium_closure < coarse_closure * 0.35);
        assert!(fine_closure < medium_closure * 0.35);
    }

    #[test]
    fn velocity_verlet_is_time_reversible_for_a_circular_binary() {
        let (initial, period_seconds) = circular_orbit_state();
        let timestep = period_seconds / 128.0;
        let g = gravitational_constant();
        let mut forward = initial;
        for _ in 0..128 {
            forward = velocity_verlet_two_body_step(&forward, timestep, &g)
                .expect("forward step")
                .state;
        }

        let reversed = TwoBodyGravityState::new(
            forward.first_mass(),
            forward.first_position(),
            Velocity3d::from_meters_per_second(
                forward.coordinate_frame(),
                -forward.first_velocity().meters_per_second(),
            )
            .unwrap(),
            forward.second_mass(),
            forward.second_position(),
            Velocity3d::from_meters_per_second(
                forward.coordinate_frame(),
                -forward.second_velocity().meters_per_second(),
            )
            .unwrap(),
        )
        .unwrap();
        let mut returned = reversed;
        for _ in 0..128 {
            returned = velocity_verlet_two_body_step(&returned, timestep, &g)
                .expect("reverse-time step")
                .state;
        }

        let position_scale = ORBIT_RADIUS_M;
        let velocity_scale = (G_SI * (FIRST_MASS_KG + SECOND_MASS_KG) / ORBIT_RADIUS_M).sqrt();
        assert!(
            (returned.first_position().meters() - initial.first_position().meters()).length()
                / position_scale
                < 1.0e-12
        );
        assert!(
            (returned.second_position().meters() - initial.second_position().meters()).length()
                / position_scale
                < 1.0e-12
        );
        assert!(
            (returned.first_velocity().meters_per_second()
                + initial.first_velocity().meters_per_second())
            .length()
                / velocity_scale
                < 1.0e-12
        );
        assert!(
            (returned.second_velocity().meters_per_second()
                + initial.second_velocity().meters_per_second())
            .length()
                / velocity_scale
                < 1.0e-12
        );
    }

    #[test]
    fn circular_binary_keeps_bounded_energy_and_angular_momentum_over_100_orbits() {
        let (mut state, period_seconds) = circular_orbit_state();
        let g = gravitational_constant();
        let initial = two_body_gravity_invariants(&state, &g).expect("initial circular state");
        let initial_energy_scale = initial.total_energy_joules.abs();
        let initial_angular_momentum = initial.angular_momentum_about_center_of_mass_kg_m2_s;
        let relative_speed = (G_SI * (FIRST_MASS_KG + SECOND_MASS_KG) / ORBIT_RADIUS_M).sqrt();
        let momentum_scale = (FIRST_MASS_KG + SECOND_MASS_KG) * relative_speed;
        let timestep = period_seconds / 128.0;
        let mut maximum_energy_drift = 0.0_f64;
        let mut maximum_angular_momentum_drift = 0.0_f64;
        let mut maximum_linear_momentum_drift = 0.0_f64;

        for _ in 0..(100 * 128) {
            let step = velocity_verlet_two_body_step(&state, timestep, &g)
                .expect("valid long-duration orbit step");
            state = step.state;
            maximum_energy_drift = maximum_energy_drift.max(
                (step.final_invariants.total_energy_joules - initial.total_energy_joules).abs()
                    / initial_energy_scale,
            );
            maximum_angular_momentum_drift = maximum_angular_momentum_drift.max(
                (step
                    .final_invariants
                    .angular_momentum_about_center_of_mass_kg_m2_s
                    - initial_angular_momentum)
                    .length()
                    / initial_angular_momentum.length(),
            );
            maximum_linear_momentum_drift = maximum_linear_momentum_drift
                .max(step.final_invariants.linear_momentum_kg_m_s.length() / momentum_scale);
        }

        println!(
            "100-orbit VV: max relative energy drift={maximum_energy_drift:.6e}, angular-momentum drift={maximum_angular_momentum_drift:.6e}, linear-momentum drift={maximum_linear_momentum_drift:.6e}"
        );
        assert!(
            maximum_energy_drift < 2.0e-6,
            "energy drift {maximum_energy_drift}"
        );
        assert!(maximum_angular_momentum_drift < 5.0e-12);
        assert!(maximum_linear_momentum_drift < 1.0e-13);
    }

    #[test]
    fn state_and_velocity_require_one_shared_coordinate_frame() {
        let frame_a = CoordinateFrameId::new(1);
        let frame_b = CoordinateFrameId::new(2);
        let position_a = Position3d::from_meters(frame_a, Vec3d::ZERO).unwrap();
        let position_b = Position3d::from_meters(frame_b, Vec3d::X).unwrap();
        let velocity_a = Velocity3d::from_meters_per_second(frame_a, Vec3d::ZERO).unwrap();
        let velocity_b = Velocity3d::from_meters_per_second(frame_b, Vec3d::ZERO).unwrap();
        let mass = Mass::from_kilograms(1.0).unwrap();

        assert_eq!(
            TwoBodyGravityState::new(mass, position_a, velocity_a, mass, position_b, velocity_a),
            Err(GravityIntegratorError::CoordinateFrameMismatch)
        );
        assert_eq!(
            TwoBodyGravityState::new(mass, position_a, velocity_b, mass, position_a, velocity_a),
            Err(GravityIntegratorError::CoordinateFrameMismatch)
        );
    }

    #[test]
    fn invalid_timestep_is_rejected_without_mutating_the_input_state() {
        let (state, _) = circular_orbit_state();
        let original = state;
        let g = gravitational_constant();
        assert_eq!(
            velocity_verlet_two_body_step(&state, 0.0, &g),
            Err(GravityIntegratorError::InvalidTimeStep)
        );
        assert_eq!(
            velocity_verlet_two_body_step(&state, f64::NAN, &g),
            Err(GravityIntegratorError::InvalidTimeStep)
        );
        assert_eq!(state, original);
    }

    #[test]
    fn velocity_verlet_step_emits_scoped_physical_time_conservation_diagnostics() {
        let (state, period_seconds) = circular_orbit_state();
        let step = velocity_verlet_two_body_step(
            &state,
            period_seconds / 128.0,
            &gravitational_constant(),
        )
        .unwrap();
        let frame = step.state.coordinate_frame();
        let records = two_body_step_conservation_residuals(
            &step,
            "binary-001-step-001",
            ControlVolumeId::new("isolated-binary-001").unwrap(),
            TwoBodyConservationTolerances {
                total_mechanical_energy_joules: 1.0e14,
                total_linear_momentum_kg_m_s: Vec3d::new(1.0e8, 1.0e8, 1.0e8),
                orbital_angular_momentum_kg_m2_s: Vec3d::new(1.0e25, 1.0e25, 1.0e25),
            },
            "seedrift-two-body-velocity-verlet@1",
        )
        .unwrap();

        assert_eq!(records.len(), 3);
        assert_eq!(records[0].quantity(), &ConservedQuantity::Energy);
        assert_eq!(
            records[0].context(),
            &ConservationQuantityContext::EnergyScope {
                description: "whole isolated Newtonian two-body mechanical energy (K1 + K2 + U12)"
                    .into(),
            }
        );
        assert_eq!(records[1].quantity(), &ConservedQuantity::LinearMomentum);
        assert_eq!(records[1].frame(), Some(frame));
        assert_eq!(
            records[2].context(),
            &ConservationQuantityContext::AngularMomentumOrigin {
                origin: AngularMomentumOrigin::CenterOfMass,
            }
        );
        assert_eq!(records[2].frame(), Some(frame));
        assert_eq!(
            records[0].time_interval().start_seconds(),
            state.elapsed_seconds()
        );
        assert_eq!(
            records[0].time_interval().end_seconds(),
            step.state.elapsed_seconds()
        );
        assert_eq!(
            records[0].accounted_change(),
            SignedConservationValue::Scalar { value_si: 0.0 }
        );
        assert!(records
            .iter()
            .all(|record| record.status() == ConservationResidualStatus::WithinTolerance));
    }

    #[test]
    fn out_of_tolerance_energy_diagnostic_is_kept_with_other_step_invariants() {
        let (state, period_seconds) = circular_orbit_state();
        let mut step = velocity_verlet_two_body_step(
            &state,
            period_seconds / 128.0,
            &gravitational_constant(),
        )
        .unwrap();
        step.final_invariants.total_energy_joules += 1.0e8;

        let records = two_body_step_conservation_residuals(
            &step,
            "binary-001-corrupt-energy",
            ControlVolumeId::new("isolated-binary-001").unwrap(),
            TwoBodyConservationTolerances {
                total_mechanical_energy_joules: 1.0,
                total_linear_momentum_kg_m_s: Vec3d::new(1.0e8, 1.0e8, 1.0e8),
                orbital_angular_momentum_kg_m2_s: Vec3d::new(1.0e25, 1.0e25, 1.0e25),
            },
            "seedrift-two-body-velocity-verlet@1",
        )
        .unwrap();

        assert_eq!(
            records[0].status(),
            ConservationResidualStatus::ExceedsTolerance
        );
        let mut ledger = ConservationDiagnosticLedger::new();
        ledger.record_batch(records).unwrap();
        assert_eq!(ledger.residuals().len(), 3);
    }

    #[test]
    fn solver_diagnostic_batch_rejects_duplicate_without_partial_append() {
        let (state, period_seconds) = circular_orbit_state();
        let step = velocity_verlet_two_body_step(
            &state,
            period_seconds / 128.0,
            &gravitational_constant(),
        )
        .unwrap();
        let tolerances = TwoBodyConservationTolerances {
            total_mechanical_energy_joules: 1.0e12,
            total_linear_momentum_kg_m_s: Vec3d::new(1.0e8, 1.0e8, 1.0e8),
            orbital_angular_momentum_kg_m2_s: Vec3d::new(1.0e25, 1.0e25, 1.0e25),
        };
        let records = two_body_step_conservation_residuals(
            &step,
            "binary-001-step-001",
            ControlVolumeId::new("isolated-binary-001").unwrap(),
            tolerances,
            "seedrift-two-body-velocity-verlet@1",
        )
        .unwrap();
        let mut ledger = ConservationDiagnosticLedger::new();
        ledger.record_batch(records.clone()).unwrap();
        assert_eq!(ledger.residuals().len(), 3);

        let mut conflicting_batch = two_body_step_conservation_residuals(
            &step,
            "binary-001-step-002",
            ControlVolumeId::new("isolated-binary-001").unwrap(),
            tolerances,
            "seedrift-two-body-velocity-verlet@1",
        )
        .unwrap();
        conflicting_batch.push(records[0].clone());
        assert_eq!(
            ledger.record_batch(conflicting_batch),
            Err(ConservationDiagnosticError::DuplicateDiagnostic)
        );
        assert_eq!(ledger.residuals().len(), 3);
    }

    #[test]
    fn a_step_that_reaches_the_point_mass_singularity_is_rejected_transactionally() {
        let frame = CoordinateFrameId::new(90);
        let mass = Mass::from_kilograms(1.0e-300).unwrap();
        let state = TwoBodyGravityState::new(
            mass,
            Position3d::from_meters(frame, Vec3d::new(-1.0, 0.0, 0.0)).unwrap(),
            Velocity3d::from_meters_per_second(frame, Vec3d::new(1.0e4, 0.0, 0.0)).unwrap(),
            mass,
            Position3d::from_meters(frame, Vec3d::new(1.0, 0.0, 0.0)).unwrap(),
            Velocity3d::from_meters_per_second(frame, Vec3d::new(-1.0e4, 0.0, 0.0)).unwrap(),
        )
        .unwrap();
        let original = state;
        let result = velocity_verlet_two_body_step(&state, 1.0e-4, &gravitational_constant());
        assert_eq!(
            result,
            Err(GravityIntegratorError::Gravity(
                GravityError::CoincidentBodies
            ))
        );
        assert_eq!(state, original);
    }
}
