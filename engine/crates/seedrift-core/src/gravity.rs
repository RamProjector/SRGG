//! Newtonian point-mass gravity in an explicitly named Cartesian frame.
//!
//! This module is a local weak-field, non-relativistic model. It is not a
//! general-relativistic field solver, a cosmological perturbation solver, or
//! a complete orbital integrator. Callers must establish that the regime is
//! appropriate and must supply a versioned, evidenced value of G.

use crate::{
    coordinates::{CoordinateError, Position3d},
    provenance::PhysicalParameter,
    units::Mass,
    Vec3d,
};

pub const GRAVITATIONAL_CONSTANT_ID: &str = "G";
pub const GRAVITATIONAL_CONSTANT_SI_UNIT: &str = "m^3 kg^-1 s^-2";

/// Result for one isolated pair of positive point masses.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct NewtonianGravityPair {
    pub acceleration_first_m_s2: Vec3d,
    pub acceleration_second_m_s2: Vec3d,
    pub force_on_first_newtons: Vec3d,
    pub potential_energy_joules: f64,
    pub separation_meters: f64,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum GravityError {
    InvalidMass,
    InvalidGravitationalConstant,
    InvalidGravitationalConstantMetadata,
    CoordinateFrameMismatch,
    CoincidentBodies,
    NonFiniteResult,
}

/// Computes the mutual Newtonian interaction of two point masses.
///
/// Positions are SI metres in the same coordinate frame; masses are SI
/// kilograms. G is supplied as a provenance-bearing physical parameter.
/// The caller must establish that Newtonian gravity is valid for the regime.
pub fn newtonian_two_body_interaction(
    first_mass: Mass,
    first_position: Position3d,
    second_mass: Mass,
    second_position: Position3d,
    gravitational_constant: &PhysicalParameter,
) -> Result<NewtonianGravityPair, GravityError> {
    let m1 = first_mass.kilograms();
    let m2 = second_mass.kilograms();
    if !m1.is_finite() || !m2.is_finite() || m1 <= 0.0 || m2 <= 0.0 {
        return Err(GravityError::InvalidMass);
    }
    if gravitational_constant.id != GRAVITATIONAL_CONSTANT_ID
        || gravitational_constant.si_unit != GRAVITATIONAL_CONSTANT_SI_UNIT
    {
        return Err(GravityError::InvalidGravitationalConstantMetadata);
    }
    let g = gravitational_constant.nominal_value;
    if !g.is_finite() || g <= 0.0 {
        return Err(GravityError::InvalidGravitationalConstant);
    }

    let displacement = second_position
        .displacement_from(first_position)
        .map_err(|error| match error {
            CoordinateError::FrameMismatch => GravityError::CoordinateFrameMismatch,
            CoordinateError::NonFinite | CoordinateError::ZeroDirection => {
                GravityError::NonFiniteResult
            }
        })?;
    let separation_vector = displacement.meters();
    let separation = separation_vector.length();
    if !separation.is_finite() {
        return Err(GravityError::NonFiniteResult);
    }
    if separation == 0.0 {
        return Err(GravityError::CoincidentBodies);
    }

    let direction = separation_vector
        .normalized()
        .ok_or(GravityError::NonFiniteResult)?;
    let inverse_r = 1.0 / separation;
    let inverse_r_squared = inverse_r * inverse_r;
    let acceleration_first_magnitude = (g * m2) * inverse_r_squared;
    let acceleration_second_magnitude = (g * m1) * inverse_r_squared;
    let force_magnitude = ((g * m1) * m2) * inverse_r_squared;
    let potential_energy_joules = -((g * m1) * m2) * inverse_r;

    let result = NewtonianGravityPair {
        acceleration_first_m_s2: direction * acceleration_first_magnitude,
        acceleration_second_m_s2: direction * -acceleration_second_magnitude,
        force_on_first_newtons: direction * force_magnitude,
        potential_energy_joules,
        separation_meters: separation,
    };
    if !result.acceleration_first_m_s2.is_finite()
        || !result.acceleration_second_m_s2.is_finite()
        || !result.force_on_first_newtons.is_finite()
        || !result.potential_energy_joules.is_finite()
    {
        return Err(GravityError::NonFiniteResult);
    }
    Ok(result)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        identity::CoordinateFrameId,
        provenance::{EvidenceKind, EvidenceRef, Uncertainty},
        Vec3d,
    };

    fn gravitational_constant() -> PhysicalParameter {
        PhysicalParameter::new(
            GRAVITATIONAL_CONSTANT_ID,
            6.67430e-11,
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

    fn position(frame: CoordinateFrameId, x: f64, y: f64, z: f64) -> Position3d {
        Position3d::from_meters(frame, Vec3d::new(x, y, z)).unwrap()
    }

    #[test]
    fn two_body_force_acceleration_and_potential_match_analytic_values() {
        let frame = CoordinateFrameId::new(1);
        let g = gravitational_constant();
        let m1 = Mass::from_kilograms(5.0).unwrap();
        let m2 = Mass::from_kilograms(7.0).unwrap();
        let result = newtonian_two_body_interaction(
            m1,
            position(frame, 0.0, 0.0, 0.0),
            m2,
            position(frame, 2.0, 0.0, 0.0),
            &g,
        )
        .unwrap();

        let expected_force = 6.67430e-11 * 5.0 * 7.0 / 4.0;
        assert!((result.force_on_first_newtons.x - expected_force).abs() < 1.0e-24);
        assert_eq!(result.force_on_first_newtons.y, 0.0);
        assert_eq!(result.force_on_first_newtons.z, 0.0);
        assert!((result.acceleration_first_m_s2.x - expected_force / 5.0).abs() < 1.0e-24);
        assert!((result.acceleration_second_m_s2.x + expected_force / 7.0).abs() < 1.0e-24);
        assert!((result.potential_energy_joules + 6.67430e-11 * 5.0 * 7.0 / 2.0).abs() < 1.0e-24);
        assert_eq!(result.separation_meters, 2.0);
    }

    #[test]
    fn pair_force_is_equal_and_opposite_when_arguments_are_reversed() {
        let frame = CoordinateFrameId::new(2);
        let g = gravitational_constant();
        let a = newtonian_two_body_interaction(
            Mass::from_kilograms(3.0).unwrap(),
            position(frame, -2.0, 1.0, 0.0),
            Mass::from_kilograms(8.0).unwrap(),
            position(frame, 4.0, 5.0, 0.0),
            &g,
        )
        .unwrap();
        let b = newtonian_two_body_interaction(
            Mass::from_kilograms(8.0).unwrap(),
            position(frame, 4.0, 5.0, 0.0),
            Mass::from_kilograms(3.0).unwrap(),
            position(frame, -2.0, 1.0, 0.0),
            &g,
        )
        .unwrap();
        assert_eq!(a.force_on_first_newtons, -b.force_on_first_newtons);
        assert_eq!(a.acceleration_first_m_s2, b.acceleration_second_m_s2);
        assert_eq!(a.acceleration_second_m_s2, b.acceleration_first_m_s2);
        assert_eq!(a.potential_energy_joules, b.potential_energy_joules);
    }

    #[test]
    fn pair_force_impulse_is_an_internal_momentum_exchange() {
        use crate::exchange::{
            ConservedQuantity, ConservationLedger, ReservoirId, TransferId, TransferRecord,
            TransferValue,
        };

        let frame = CoordinateFrameId::new(9);
        let interaction = newtonian_two_body_interaction(
            Mass::from_kilograms(5.0).unwrap(),
            position(frame, 0.0, 0.0, 0.0),
            Mass::from_kilograms(7.0).unwrap(),
            position(frame, 2.0, 0.0, 0.0),
            &gravitational_constant(),
        )
        .unwrap();
        let timestep_seconds = 0.25;
        let impulse = interaction.force_on_first_newtons * timestep_seconds;
        let first = ReservoirId::new("body-1").unwrap();
        let second = ReservoirId::new("body-2").unwrap();
        let transfer = TransferRecord::new(
            TransferId::new("gravity-pair-impulse-1").unwrap(),
            second.clone(),
            first.clone(),
            ConservedQuantity::LinearMomentum,
            TransferValue::Vector { value_si: impulse },
            Some(frame),
            0,
            1,
            "newtonian-two-body@1",
        )
        .unwrap();
        let mut ledger = ConservationLedger::new();
        ledger.record(transfer).unwrap();

        assert_eq!(
            ledger.net_change_across(
                &[first, second],
                &ConservedQuantity::LinearMomentum,
                Some(frame),
            ),
            Ok(TransferValue::Vector {
                value_si: Vec3d::ZERO
            })
        );
    }

    #[test]
    fn gravity_rejects_frame_mismatch_and_coincident_positions() {
        let g = gravitational_constant();
        let a = newtonian_two_body_interaction(
            Mass::from_kilograms(1.0).unwrap(),
            position(CoordinateFrameId::new(1), 0.0, 0.0, 0.0),
            Mass::from_kilograms(1.0).unwrap(),
            position(CoordinateFrameId::new(2), 1.0, 0.0, 0.0),
            &g,
        );
        assert_eq!(a, Err(GravityError::CoordinateFrameMismatch));

        let same = newtonian_two_body_interaction(
            Mass::from_kilograms(1.0).unwrap(),
            position(CoordinateFrameId::new(1), 0.0, 0.0, 0.0),
            Mass::from_kilograms(1.0).unwrap(),
            position(CoordinateFrameId::new(1), 0.0, 0.0, 0.0),
            &g,
        );
        assert_eq!(same, Err(GravityError::CoincidentBodies));
    }

    #[test]
    fn gravity_rejects_zero_mass_and_wrong_constant_metadata() {
        let frame = CoordinateFrameId::new(3);
        let g = gravitational_constant();
        let zero_mass = newtonian_two_body_interaction(
            Mass::from_kilograms(0.0).unwrap(),
            position(frame, 0.0, 0.0, 0.0),
            Mass::from_kilograms(1.0).unwrap(),
            position(frame, 1.0, 0.0, 0.0),
            &g,
        );
        assert_eq!(zero_mass, Err(GravityError::InvalidMass));

        let mut wrong_g = g;
        wrong_g.id = "g".to_owned();
        let wrong_metadata = newtonian_two_body_interaction(
            Mass::from_kilograms(1.0).unwrap(),
            position(frame, 0.0, 0.0, 0.0),
            Mass::from_kilograms(1.0).unwrap(),
            position(frame, 1.0, 0.0, 0.0),
            &wrong_g,
        );
        assert_eq!(
            wrong_metadata,
            Err(GravityError::InvalidGravitationalConstantMetadata)
        );
    }

    #[test]
    fn gravity_rejects_overflowing_results() {
        let frame = CoordinateFrameId::new(4);
        let g = gravitational_constant();
        let result = newtonian_two_body_interaction(
            Mass::from_kilograms(f64::MAX).unwrap(),
            position(frame, 0.0, 0.0, 0.0),
            Mass::from_kilograms(f64::MAX).unwrap(),
            position(frame, f64::MIN_POSITIVE, 0.0, 0.0),
            &g,
        );
        assert_eq!(result, Err(GravityError::NonFiniteResult));
    }
}
