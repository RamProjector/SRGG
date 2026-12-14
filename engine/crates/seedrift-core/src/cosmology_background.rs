//! Homogeneous FLRW background constraint in SI units.
//!
//! This evaluates the instantaneous Friedmann constraint only. It is not a
//! background time integrator, perturbation solver, or universe initializer.
//! Every dimensional input is a provenance-bearing PhysicalParameter.

use crate::provenance::PhysicalParameter;

pub const COSMOLOGICAL_ENERGY_DENSITY_ID: &str = "epsilon_total";
pub const COSMOLOGICAL_ENERGY_DENSITY_UNIT: &str = "J m^-3";
pub const SPATIAL_CURVATURE_ID: &str = "k";
pub const SPATIAL_CURVATURE_UNIT: &str = "m^-2";
pub const COSMOLOGICAL_CONSTANT_ID: &str = "Lambda";
pub const COSMOLOGICAL_CONSTANT_UNIT: &str = "m^-2";
pub const SPEED_OF_LIGHT_ID: &str = "c";
pub const SPEED_OF_LIGHT_UNIT: &str = "m s^-1";

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum FlrwConstraintError {
    InvalidScaleFactor,
    NonFiniteHubbleParameter,
    InvalidParameterIdentityOrUnit,
    InvalidGravitationalConstant,
    InvalidSpeedOfLight,
    InvalidEnergyDensity,
    NonFiniteConstraint,
}

/// One homogeneous/isotropic FLRW state and its Friedmann-constraint residual.
///
/// The scale factor is dimensionless and H is in s^-1. Energy density is the
/// total energy density in J m^-3. The curvature convention uses K in m^-2,
/// so the curvature contribution is -K c^2/a^2. Positive H denotes expansion;
/// negative H denotes contraction. No branch is selected by this type.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct FlrwBackgroundState {
    scale_factor: f64,
    hubble_parameter_s_inv: f64,
    density_term_s_inv2: f64,
    cosmological_constant_term_s_inv2: f64,
    curvature_term_s_inv2: f64,
    friedmann_rhs_s_inv2: f64,
    constraint_residual_s_inv2: f64,
}

impl FlrwBackgroundState {
    #[allow(clippy::too_many_arguments)]
    pub fn evaluate(
        scale_factor: f64,
        hubble_parameter_s_inv: f64,
        energy_density: &PhysicalParameter,
        spatial_curvature: &PhysicalParameter,
        cosmological_constant: &PhysicalParameter,
        gravitational_constant: &PhysicalParameter,
        speed_of_light: &PhysicalParameter,
    ) -> Result<Self, FlrwConstraintError> {
        if !scale_factor.is_finite() || scale_factor <= 0.0 {
            return Err(FlrwConstraintError::InvalidScaleFactor);
        }
        if !hubble_parameter_s_inv.is_finite() {
            return Err(FlrwConstraintError::NonFiniteHubbleParameter);
        }
        require_parameter(
            energy_density,
            COSMOLOGICAL_ENERGY_DENSITY_ID,
            COSMOLOGICAL_ENERGY_DENSITY_UNIT,
        )?;
        require_parameter(
            spatial_curvature,
            SPATIAL_CURVATURE_ID,
            SPATIAL_CURVATURE_UNIT,
        )?;
        require_parameter(
            cosmological_constant,
            COSMOLOGICAL_CONSTANT_ID,
            COSMOLOGICAL_CONSTANT_UNIT,
        )?;
        require_parameter(
            gravitational_constant,
            crate::gravity::GRAVITATIONAL_CONSTANT_ID,
            crate::gravity::GRAVITATIONAL_CONSTANT_SI_UNIT,
        )?;
        require_parameter(speed_of_light, SPEED_OF_LIGHT_ID, SPEED_OF_LIGHT_UNIT)?;

        let epsilon = energy_density.nominal_value;
        if epsilon < 0.0 {
            return Err(FlrwConstraintError::InvalidEnergyDensity);
        }
        let g = gravitational_constant.nominal_value;
        if g <= 0.0 {
            return Err(FlrwConstraintError::InvalidGravitationalConstant);
        }
        let c = speed_of_light.nominal_value;
        if c <= 0.0 {
            return Err(FlrwConstraintError::InvalidSpeedOfLight);
        }

        let density_term_s_inv2 = 8.0 * std::f64::consts::PI * g * epsilon / (3.0 * c * c);
        let cosmological_constant_term_s_inv2 = cosmological_constant.nominal_value * c * c / 3.0;
        let curvature_term_s_inv2 =
            -spatial_curvature.nominal_value * c * c / (scale_factor * scale_factor);
        let friedmann_rhs_s_inv2 =
            density_term_s_inv2 + cosmological_constant_term_s_inv2 + curvature_term_s_inv2;
        let constraint_residual_s_inv2 =
            hubble_parameter_s_inv * hubble_parameter_s_inv - friedmann_rhs_s_inv2;

        if [
            density_term_s_inv2,
            cosmological_constant_term_s_inv2,
            curvature_term_s_inv2,
            friedmann_rhs_s_inv2,
            constraint_residual_s_inv2,
        ]
        .iter()
        .any(|value| !value.is_finite())
        {
            return Err(FlrwConstraintError::NonFiniteConstraint);
        }

        Ok(Self {
            scale_factor,
            hubble_parameter_s_inv,
            density_term_s_inv2,
            cosmological_constant_term_s_inv2,
            curvature_term_s_inv2,
            friedmann_rhs_s_inv2,
            constraint_residual_s_inv2,
        })
    }

    pub const fn scale_factor(self) -> f64 {
        self.scale_factor
    }

    pub const fn hubble_parameter_s_inv(self) -> f64 {
        self.hubble_parameter_s_inv
    }

    pub const fn density_term_s_inv2(self) -> f64 {
        self.density_term_s_inv2
    }

    pub const fn cosmological_constant_term_s_inv2(self) -> f64 {
        self.cosmological_constant_term_s_inv2
    }

    pub const fn curvature_term_s_inv2(self) -> f64 {
        self.curvature_term_s_inv2
    }

    pub const fn friedmann_rhs_s_inv2(self) -> f64 {
        self.friedmann_rhs_s_inv2
    }

    /// H^2 - RHS. Its magnitude is the absolute constraint mismatch.
    pub const fn constraint_residual_s_inv2(self) -> f64 {
        self.constraint_residual_s_inv2
    }
}

fn require_parameter(
    parameter: &PhysicalParameter,
    expected_id: &str,
    expected_unit: &str,
) -> Result<(), FlrwConstraintError> {
    if parameter.id != expected_id
        || parameter.si_unit != expected_unit
        || !parameter.nominal_value.is_finite()
    {
        return Err(FlrwConstraintError::InvalidParameterIdentityOrUnit);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::provenance::{EvidenceKind, EvidenceRef, Uncertainty};

    fn parameter(id: &str, value: f64, unit: &str) -> PhysicalParameter {
        PhysicalParameter::new(
            id,
            value,
            unit,
            EvidenceKind::Assumed,
            Uncertainty::Unknown,
            EvidenceRef::new("https://example.org/scenario", "v1", id, None)
                .expect("valid scenario evidence reference"),
            None,
        )
        .expect("valid explicitly assumed scenario parameter")
    }

    fn inputs() -> (
        PhysicalParameter,
        PhysicalParameter,
        PhysicalParameter,
        PhysicalParameter,
        PhysicalParameter,
    ) {
        (
            parameter(
                COSMOLOGICAL_ENERGY_DENSITY_ID,
                8.0e-10,
                COSMOLOGICAL_ENERGY_DENSITY_UNIT,
            ),
            parameter(SPATIAL_CURVATURE_ID, 0.0, SPATIAL_CURVATURE_UNIT),
            parameter(COSMOLOGICAL_CONSTANT_ID, 0.0, COSMOLOGICAL_CONSTANT_UNIT),
            parameter("G", 6.67430e-11, "m^3 kg^-1 s^-2"),
            parameter(SPEED_OF_LIGHT_ID, 299_792_458.0, SPEED_OF_LIGHT_UNIT),
        )
    }

    #[test]
    fn flat_matter_energy_density_constraint_closes_at_declared_hubble_rate() {
        let (epsilon, curvature, lambda, g, c) = inputs();
        let rhs = 8.0 * std::f64::consts::PI * g.nominal_value * epsilon.nominal_value
            / (3.0 * c.nominal_value * c.nominal_value);
        let h = rhs.sqrt();
        let state = FlrwBackgroundState::evaluate(1.0, h, &epsilon, &curvature, &lambda, &g, &c)
            .expect("valid flat FLRW constraint");
        assert!(state.constraint_residual_s_inv2().abs() <= rhs.abs() * 1.0e-14);
        assert_eq!(state.curvature_term_s_inv2(), 0.0);
    }

    #[test]
    fn curvature_and_lambda_terms_follow_the_declared_sign_convention() {
        let (epsilon, _, _, g, c) = inputs();
        let curvature = parameter(SPATIAL_CURVATURE_ID, 1.0e-52, SPATIAL_CURVATURE_UNIT);
        let lambda = parameter(
            COSMOLOGICAL_CONSTANT_ID,
            2.0e-52,
            COSMOLOGICAL_CONSTANT_UNIT,
        );
        let state = FlrwBackgroundState::evaluate(0.5, 0.0, &epsilon, &curvature, &lambda, &g, &c)
            .expect("finite curved FLRW constraint");
        assert!(state.curvature_term_s_inv2() < 0.0);
        assert!(state.cosmological_constant_term_s_inv2() > 0.0);
    }

    #[test]
    fn rejects_parameter_unit_mismatch_and_nonpositive_scale_factor() {
        let (epsilon, curvature, lambda, g, c) = inputs();
        let wrong_g = parameter("G", 6.67430e-11, "m^2 kg^-1 s^-2");
        assert_eq!(
            FlrwBackgroundState::evaluate(
                1.0, 1.0e-18, &epsilon, &curvature, &lambda, &wrong_g, &c
            ),
            Err(FlrwConstraintError::InvalidParameterIdentityOrUnit)
        );
        assert_eq!(
            FlrwBackgroundState::evaluate(0.0, 1.0e-18, &epsilon, &curvature, &lambda, &g, &c),
            Err(FlrwConstraintError::InvalidScaleFactor)
        );
    }
}
