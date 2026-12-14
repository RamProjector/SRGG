//! Classical osculating Keplerian elements for an isolated Newtonian two-body state.
//!
//! The state is reduced to relative position and velocity in its shared,
//! caller-selected inertial Cartesian frame. Angular elements are referenced to
//! that frame's +X/+Y/+Z axes and are undefined for circular/equatorial
//! degeneracies; those cases are represented by Option values rather than
//! invented orientation values.

use crate::{
    gravity::{newtonian_two_body_interaction, GravityError},
    gravity_integrator::TwoBodyGravityState,
    provenance::PhysicalParameter,
    Vec3d,
};

/// Conic regime classified from the specific orbital energy.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum OrbitalRegime {
    Elliptic,
    Parabolic,
    Hyperbolic,
}

/// Classical osculating elements derived from one instantaneous two-body state.
///
/// The values describe the Keplerian conic tangent to the current phase-space
/// state under the supplied nominal G. They are not long-term averaged elements
/// and do not include perturbations, finite-size multipoles, relativity, or
/// uncertainty propagation.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct OsculatingOrbitalElements {
    /// Nominal gravitational parameter G(m1 + m2), in m^3/s^2.
    pub gravitational_parameter_m3_s2: f64,
    pub regime: OrbitalRegime,
    /// Relative specific mechanical energy, in J/kg.
    pub specific_orbital_energy_j_per_kg: f64,
    /// Positive for elliptic, negative for hyperbolic, and absent for parabolic motion.
    pub semi_major_axis_meters: Option<f64>,
    /// Eccentricity vector in the state's inertial Cartesian frame.
    pub eccentricity_vector: Vec3d,
    pub eccentricity: f64,
    /// Specific relative angular momentum r x v, in m^2/s.
    pub specific_angular_momentum_m2_s: Vec3d,
    /// Inclination from the frame's +Z axis, in [0, pi].
    pub inclination_radians: f64,
    /// Right ascension of the ascending node in [0, 2pi); absent for equatorial orbits.
    pub longitude_of_ascending_node_radians: Option<f64>,
    /// Argument of periapsis in [0, 2pi); absent for circular or equatorial orbits.
    pub argument_of_periapsis_radians: Option<f64>,
    /// True anomaly in [0, 2pi); absent for circular orbits.
    pub true_anomaly_radians: Option<f64>,
    /// Semi-latus rectum p = h^2/mu, in metres.
    pub semi_latus_rectum_meters: f64,
    pub periapsis_distance_meters: f64,
    /// Finite only for elliptic orbits.
    pub apoapsis_distance_meters: Option<f64>,
    /// Keplerian period; present only for elliptic orbits.
    pub orbital_period_seconds: Option<f64>,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum OrbitalElementsError {
    Gravity(GravityError),
    DegenerateRadialOrbit,
    NonFiniteResult,
}

const ANGLE_DEGENERACY_TOLERANCE: f64 = 64.0 * f64::EPSILON;
const PARABOLIC_ENERGY_TOLERANCE: f64 = 64.0 * f64::EPSILON;

/// Derives osculating Keplerian elements for the supplied two-body Newtonian state.
///
/// The frame must be inertial, right-handed, and have the conventional Cartesian
/// axes used for inclination and node angles. The frame ID guarantees consistency
/// among state vectors but cannot certify those physical properties. The supplied
/// physical parameter must carry the expected G identity and SI unit; its nominal
/// value is used without propagating its uncertainty.
pub fn osculating_orbital_elements(
    state: &TwoBodyGravityState,
    gravitational_constant: &PhysicalParameter,
) -> Result<OsculatingOrbitalElements, OrbitalElementsError> {
    // Reuse the force kernel's validation for mass, G metadata, frame identity,
    // positive separation, and finite pair-interaction results.
    let interaction = newtonian_two_body_interaction(
        state.first_mass(),
        state.first_position(),
        state.second_mass(),
        state.second_position(),
        gravitational_constant,
    )
    .map_err(OrbitalElementsError::Gravity)?;

    let relative_position = state
        .second_position()
        .displacement_from(state.first_position())
        .map_err(|_| OrbitalElementsError::NonFiniteResult)?
        .meters();
    let relative_velocity =
        state.second_velocity().meters_per_second() - state.first_velocity().meters_per_second();

    let separation = interaction.separation_meters;
    let speed_squared = relative_velocity.dot(relative_velocity);
    if !relative_position.is_finite()
        || !relative_velocity.is_finite()
        || !speed_squared.is_finite()
        || speed_squared < 0.0
    {
        return Err(OrbitalElementsError::NonFiniteResult);
    }

    let total_mass = state.first_mass().kilograms() + state.second_mass().kilograms();
    let gravitational_parameter = gravitational_constant.nominal_value * total_mass;
    if !gravitational_parameter.is_finite() || gravitational_parameter <= 0.0 {
        return Err(OrbitalElementsError::NonFiniteResult);
    }

    let specific_angular_momentum = relative_position.cross(relative_velocity);
    let angular_momentum_magnitude = specific_angular_momentum.length();
    let speed = relative_velocity.length();
    let angular_momentum_scale = separation * speed;
    if !specific_angular_momentum.is_finite()
        || !angular_momentum_magnitude.is_finite()
        || !speed.is_finite()
        || !angular_momentum_scale.is_finite()
    {
        return Err(OrbitalElementsError::NonFiniteResult);
    }
    if angular_momentum_magnitude <= ANGLE_DEGENERACY_TOLERANCE * angular_momentum_scale {
        return Err(OrbitalElementsError::DegenerateRadialOrbit);
    }

    let inverse_radius = separation.recip();
    let potential_scale = gravitational_parameter * inverse_radius;
    let specific_energy = 0.5 * speed_squared - potential_scale;
    let energy_scale = 0.5 * speed_squared + potential_scale;
    if !specific_energy.is_finite() || !energy_scale.is_finite() {
        return Err(OrbitalElementsError::NonFiniteResult);
    }

    let eccentricity_vector = relative_velocity.cross(specific_angular_momentum)
        / gravitational_parameter
        - relative_position / separation;
    let eccentricity = eccentricity_vector.length();
    if !eccentricity_vector.is_finite() || !eccentricity.is_finite() {
        return Err(OrbitalElementsError::NonFiniteResult);
    }

    let regime = if specific_energy.abs()
        <= PARABOLIC_ENERGY_TOLERANCE * energy_scale.max(f64::MIN_POSITIVE)
    {
        OrbitalRegime::Parabolic
    } else if specific_energy < 0.0 {
        OrbitalRegime::Elliptic
    } else {
        OrbitalRegime::Hyperbolic
    };

    let semi_major_axis = match regime {
        OrbitalRegime::Parabolic => None,
        OrbitalRegime::Elliptic | OrbitalRegime::Hyperbolic => {
            let axis = -gravitational_parameter / (2.0 * specific_energy);
            if !axis.is_finite() || axis == 0.0 {
                return Err(OrbitalElementsError::NonFiniteResult);
            }
            Some(axis)
        }
    };

    let semi_latus_rectum =
        angular_momentum_magnitude * (angular_momentum_magnitude / gravitational_parameter);
    let periapsis_distance = semi_latus_rectum / (1.0 + eccentricity);
    if !semi_latus_rectum.is_finite()
        || !periapsis_distance.is_finite()
        || semi_latus_rectum <= 0.0
        || periapsis_distance <= 0.0
    {
        return Err(OrbitalElementsError::NonFiniteResult);
    }

    let (apoapsis_distance, orbital_period) = match (regime, semi_major_axis) {
        (OrbitalRegime::Elliptic, Some(axis)) => {
            let apoapsis = axis * (1.0 + eccentricity);
            let period = std::f64::consts::TAU * axis * (axis / gravitational_parameter).sqrt();
            if !apoapsis.is_finite() || !period.is_finite() || apoapsis <= 0.0 || period <= 0.0 {
                return Err(OrbitalElementsError::NonFiniteResult);
            }
            (Some(apoapsis), Some(period))
        }
        _ => (None, None),
    };

    let cosine_inclination =
        (specific_angular_momentum.z / angular_momentum_magnitude).clamp(-1.0, 1.0);
    let inclination = cosine_inclination.acos();
    let node_vector = Vec3d::new(
        -specific_angular_momentum.y,
        specific_angular_momentum.x,
        0.0,
    );
    let node_magnitude = node_vector.length();
    if !inclination.is_finite() || !node_magnitude.is_finite() {
        return Err(OrbitalElementsError::NonFiniteResult);
    }

    let node_is_defined = node_magnitude > ANGLE_DEGENERACY_TOLERANCE * angular_momentum_magnitude;
    let eccentricity_is_defined = eccentricity > ANGLE_DEGENERACY_TOLERANCE;

    let longitude_of_ascending_node = if node_is_defined {
        Some(
            node_vector
                .y
                .atan2(node_vector.x)
                .rem_euclid(std::f64::consts::TAU),
        )
    } else {
        None
    };

    let argument_of_periapsis = if node_is_defined && eccentricity_is_defined {
        let cosine = (node_vector.dot(eccentricity_vector) / (node_magnitude * eccentricity))
            .clamp(-1.0, 1.0);
        let angle = cosine.acos();
        Some(if eccentricity_vector.z < 0.0 {
            std::f64::consts::TAU - angle
        } else {
            angle
        })
    } else {
        None
    };

    let true_anomaly = if eccentricity_is_defined {
        let cosine = (eccentricity_vector.dot(relative_position) / (eccentricity * separation))
            .clamp(-1.0, 1.0);
        let angle = cosine.acos();
        Some(if relative_position.dot(relative_velocity) < 0.0 {
            std::f64::consts::TAU - angle
        } else {
            angle
        })
    } else {
        None
    };

    let result = OsculatingOrbitalElements {
        gravitational_parameter_m3_s2: gravitational_parameter,
        regime,
        specific_orbital_energy_j_per_kg: specific_energy,
        semi_major_axis_meters: semi_major_axis,
        eccentricity_vector,
        eccentricity,
        specific_angular_momentum_m2_s: specific_angular_momentum,
        inclination_radians: inclination,
        longitude_of_ascending_node_radians: longitude_of_ascending_node,
        argument_of_periapsis_radians: argument_of_periapsis,
        true_anomaly_radians: true_anomaly,
        semi_latus_rectum_meters: semi_latus_rectum,
        periapsis_distance_meters: periapsis_distance,
        apoapsis_distance_meters: apoapsis_distance,
        orbital_period_seconds: orbital_period,
    };

    if !result.gravitational_parameter_m3_s2.is_finite()
        || !result.specific_orbital_energy_j_per_kg.is_finite()
        || !result.eccentricity.is_finite()
        || !result.inclination_radians.is_finite()
    {
        return Err(OrbitalElementsError::NonFiniteResult);
    }
    Ok(result)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        coordinates::{Position3d, Velocity3d},
        identity::CoordinateFrameId,
        provenance::{EvidenceKind, EvidenceRef, Uncertainty},
        units::Mass,
        GRAVITATIONAL_CONSTANT_ID, GRAVITATIONAL_CONSTANT_SI_UNIT,
    };

    const G_SI: f64 = 6.67430e-11;
    const FIRST_MASS_KG: f64 = 1.0e20;
    const SECOND_MASS_KG: f64 = 2.0e20;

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

    fn state_at_periapsis(
        eccentricity: f64,
        periapsis_radius: f64,
        inclination: f64,
        ascending_node: f64,
        argument_of_periapsis: f64,
    ) -> TwoBodyGravityState {
        let frame = CoordinateFrameId::new(201);
        let total_mass = FIRST_MASS_KG + SECOND_MASS_KG;
        let mu = G_SI * total_mass;
        let cos_node = ascending_node.cos();
        let sin_node = ascending_node.sin();
        let cos_argument = argument_of_periapsis.cos();
        let sin_argument = argument_of_periapsis.sin();
        let cos_inclination = inclination.cos();
        let sin_inclination = inclination.sin();

        let periapsis_direction = Vec3d::new(
            cos_node * cos_argument - sin_node * sin_argument * cos_inclination,
            sin_node * cos_argument + cos_node * sin_argument * cos_inclination,
            sin_argument * sin_inclination,
        );
        let transverse_direction = Vec3d::new(
            -cos_node * sin_argument - sin_node * cos_argument * cos_inclination,
            -sin_node * sin_argument + cos_node * cos_argument * cos_inclination,
            cos_argument * sin_inclination,
        );
        let relative_position = periapsis_direction * periapsis_radius;
        let relative_speed = (mu * (1.0 + eccentricity) / periapsis_radius).sqrt();
        let relative_velocity = transverse_direction * relative_speed;

        let first_share = SECOND_MASS_KG / total_mass;
        let second_share = FIRST_MASS_KG / total_mass;
        let first_mass = Mass::from_kilograms(FIRST_MASS_KG).unwrap();
        let second_mass = Mass::from_kilograms(SECOND_MASS_KG).unwrap();
        let first_position =
            Position3d::from_meters(frame, relative_position * -first_share).unwrap();
        let second_position =
            Position3d::from_meters(frame, relative_position * second_share).unwrap();
        let first_velocity =
            Velocity3d::from_meters_per_second(frame, relative_velocity * -first_share).unwrap();
        let second_velocity =
            Velocity3d::from_meters_per_second(frame, relative_velocity * second_share).unwrap();

        TwoBodyGravityState::new(
            first_mass,
            first_position,
            first_velocity,
            second_mass,
            second_position,
            second_velocity,
        )
        .unwrap()
    }

    fn assert_near(actual: f64, expected: f64, tolerance: f64, label: &str) {
        assert!(
            (actual - expected).abs() <= tolerance,
            "{label}: expected {expected}, got {actual}"
        );
    }

    #[test]
    fn inclined_eccentric_ellipse_recovers_analytic_keplerian_elements() {
        let eccentricity = 0.6;
        let periapsis = 2.5e7;
        let inclination = 0.7;
        let ascending_node = 1.1;
        let argument = 0.4;
        let state = state_at_periapsis(
            eccentricity,
            periapsis,
            inclination,
            ascending_node,
            argument,
        );
        let elements = osculating_orbital_elements(&state, &gravitational_constant()).unwrap();

        assert_eq!(elements.regime, OrbitalRegime::Elliptic);
        assert_near(elements.eccentricity, eccentricity, 2.0e-14, "eccentricity");
        assert_near(
            elements.semi_major_axis_meters.unwrap(),
            periapsis / (1.0 - eccentricity),
            2.0e-7,
            "semi-major axis",
        );
        assert_near(
            elements.periapsis_distance_meters,
            periapsis,
            2.0e-7,
            "periapsis",
        );
        assert_near(
            elements.apoapsis_distance_meters.unwrap(),
            periapsis * (1.0 + eccentricity) / (1.0 - eccentricity),
            4.0e-7,
            "apoapsis",
        );
        assert_near(
            elements.inclination_radians,
            inclination,
            2.0e-14,
            "inclination",
        );
        assert_near(
            elements.longitude_of_ascending_node_radians.unwrap(),
            ascending_node,
            2.0e-14,
            "ascending node",
        );
        assert_near(
            elements.argument_of_periapsis_radians.unwrap(),
            argument,
            2.0e-14,
            "argument of periapsis",
        );
        assert_near(
            elements.true_anomaly_radians.unwrap(),
            0.0,
            2.0e-7,
            "true anomaly",
        );
        assert!(elements.orbital_period_seconds.unwrap().is_finite());
    }

    #[test]
    fn circular_equatorial_orbit_reports_undefined_angles_as_absent() {
        let state = state_at_periapsis(0.0, 1.0e7, 0.0, 0.0, 0.0);
        let elements = osculating_orbital_elements(&state, &gravitational_constant()).unwrap();

        assert_eq!(elements.regime, OrbitalRegime::Elliptic);
        assert!(elements.eccentricity < 2.0e-14);
        assert_near(
            elements.semi_major_axis_meters.unwrap(),
            1.0e7,
            2.0e-7,
            "semi-major axis",
        );
        assert!(elements.longitude_of_ascending_node_radians.is_none());
        assert!(elements.argument_of_periapsis_radians.is_none());
        assert!(elements.true_anomaly_radians.is_none());
        assert!(elements.orbital_period_seconds.is_some());
    }

    #[test]
    fn hyperbolic_and_parabolic_orbits_have_no_elliptic_period_or_apoapsis() {
        let periapsis = 3.0e7;
        let hyperbolic = osculating_orbital_elements(
            &state_at_periapsis(1.4, periapsis, 0.2, 0.8, 0.3),
            &gravitational_constant(),
        )
        .unwrap();
        assert_eq!(hyperbolic.regime, OrbitalRegime::Hyperbolic);
        assert_near(
            hyperbolic.eccentricity,
            1.4,
            2.0e-14,
            "hyperbolic eccentricity",
        );
        assert_near(
            hyperbolic.semi_major_axis_meters.unwrap(),
            -periapsis / 0.4,
            3.0e-7,
            "hyperbolic semi-major axis",
        );
        assert!(hyperbolic.orbital_period_seconds.is_none());
        assert!(hyperbolic.apoapsis_distance_meters.is_none());
        assert_near(
            hyperbolic.true_anomaly_radians.unwrap(),
            0.0,
            2.0e-7,
            "hyperbolic periapsis anomaly",
        );

        let parabolic = osculating_orbital_elements(
            &state_at_periapsis(1.0, periapsis, 0.2, 0.8, 0.3),
            &gravitational_constant(),
        )
        .unwrap();
        assert_eq!(parabolic.regime, OrbitalRegime::Parabolic);
        assert_near(
            parabolic.eccentricity,
            1.0,
            3.0e-14,
            "parabolic eccentricity",
        );
        assert!(parabolic.semi_major_axis_meters.is_none());
        assert!(parabolic.orbital_period_seconds.is_none());
        assert!(parabolic.apoapsis_distance_meters.is_none());
    }

    #[test]
    fn true_anomaly_tracks_inbound_and_outbound_eccentric_states() {
        let eccentricity = 0.45;
        let periapsis = 2.0e7;
        let total_mass = FIRST_MASS_KG + SECOND_MASS_KG;
        let mu = G_SI * total_mass;
        let semi_latus_rectum = periapsis * (1.0 + eccentricity);
        let specific_angular_momentum = (mu * semi_latus_rectum).sqrt();
        let frame = CoordinateFrameId::new(203);
        let first_mass = Mass::from_kilograms(FIRST_MASS_KG).unwrap();
        let second_mass = Mass::from_kilograms(SECOND_MASS_KG).unwrap();

        for true_anomaly in [0.8, std::f64::consts::TAU - 0.8] {
            let radius =
                semi_latus_rectum / (1.0 + eccentricity * true_anomaly.cos());
            let radial_speed =
                mu / specific_angular_momentum * eccentricity * true_anomaly.sin();
            let transverse_speed = specific_angular_momentum / radius;
            let radial_direction =
                Vec3d::new(true_anomaly.cos(), true_anomaly.sin(), 0.0);
            let transverse_direction =
                Vec3d::new(-true_anomaly.sin(), true_anomaly.cos(), 0.0);
            let relative_position = radial_direction * radius;
            let relative_velocity =
                radial_direction * radial_speed + transverse_direction * transverse_speed;
            let first_share = SECOND_MASS_KG / total_mass;
            let second_share = FIRST_MASS_KG / total_mass;

            let state = TwoBodyGravityState::new(
                first_mass,
                Position3d::from_meters(frame, relative_position * -first_share).unwrap(),
                Velocity3d::from_meters_per_second(
                    frame,
                    relative_velocity * -first_share,
                )
                .unwrap(),
                second_mass,
                Position3d::from_meters(frame, relative_position * second_share).unwrap(),
                Velocity3d::from_meters_per_second(
                    frame,
                    relative_velocity * second_share,
                )
                .unwrap(),
            )
            .unwrap();

            let elements = osculating_orbital_elements(&state, &gravitational_constant()).unwrap();
            assert_eq!(elements.regime, OrbitalRegime::Elliptic);
            assert_near(
                elements.eccentricity,
                eccentricity,
                3.0e-14,
                "inbound/outbound eccentricity",
            );
            assert_near(
                elements.true_anomaly_radians.unwrap(),
                true_anomaly,
                3.0e-14,
                "inbound/outbound true anomaly",
            );
        }
    }

    #[test]
    fn purely_radial_state_is_rejected_as_degenerate_for_classical_elements() {
        let frame = CoordinateFrameId::new(202);
        let first_mass = Mass::from_kilograms(FIRST_MASS_KG).unwrap();
        let second_mass = Mass::from_kilograms(SECOND_MASS_KG).unwrap();
        let first_position = Position3d::from_meters(frame, Vec3d::new(-5.0e6, 0.0, 0.0)).unwrap();
        let second_position = Position3d::from_meters(frame, Vec3d::new(5.0e6, 0.0, 0.0)).unwrap();
        let first_velocity =
            Velocity3d::from_meters_per_second(frame, Vec3d::new(-10.0, 0.0, 0.0)).unwrap();
        let second_velocity =
            Velocity3d::from_meters_per_second(frame, Vec3d::new(10.0, 0.0, 0.0)).unwrap();
        let state = TwoBodyGravityState::new(
            first_mass,
            first_position,
            first_velocity,
            second_mass,
            second_position,
            second_velocity,
        )
        .unwrap();

        assert_eq!(
            osculating_orbital_elements(&state, &gravitational_constant()),
            Err(OrbitalElementsError::DegenerateRadialOrbit)
        );
    }

    #[test]
    fn wrong_gravitational_constant_metadata_is_rejected() {
        let state = state_at_periapsis(0.2, 1.0e7, 0.3, 0.4, 0.5);
        let mut wrong_g = gravitational_constant();
        wrong_g.id = "g".to_owned();
        assert_eq!(
            osculating_orbital_elements(&state, &wrong_g),
            Err(OrbitalElementsError::Gravity(
                GravityError::InvalidGravitationalConstantMetadata
            ))
        );
    }
}
