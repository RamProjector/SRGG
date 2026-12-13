//! Versioned contracts for the physical models that consume scientific inputs.
//!
//! This module joins the existing provenance and conservative-exchange contracts.
//! It records equations/revisions, assumptions, exact SI parameter requirements,
//! caller-declared validity, solver identity, and accounted conserved quantities.
//! It does not evaluate equations, infer physical thresholds, or claim a signature.

use crate::{
    exchange::{ConservedQuantity, TransferRecord},
    provenance::{
        DomainStatus, MultiValidityDomain, PhysicalParameter, StateCoordinate, Uncertainty,
    },
};

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum TimeStepPolicy {
    Fixed,
    Adaptive,
    EventDriven,
    NotApplicable,
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct SolverIdentity {
    id: String,
    version: u32,
    method: String,
    time_step_policy: TimeStepPolicy,
    integrator_order: Option<u8>,
}

impl SolverIdentity {
    pub fn new(
        id: impl Into<String>,
        version: u32,
        method: impl Into<String>,
        time_step_policy: TimeStepPolicy,
        integrator_order: Option<u8>,
    ) -> Result<Self, ModelManifestError> {
        let id = id.into();
        let method = method.into();
        if !valid_identifier(&id) || method.trim().is_empty() {
            return Err(ModelManifestError::InvalidSolverIdentity);
        }
        if version == 0 || integrator_order == Some(0) {
            return Err(ModelManifestError::InvalidSolverVersionOrOrder);
        }
        Ok(Self {
            id,
            version,
            method,
            time_step_policy,
            integrator_order,
        })
    }

    pub fn id(&self) -> &str {
        &self.id
    }
    pub const fn version(&self) -> u32 {
        self.version
    }
    pub fn method(&self) -> &str {
        &self.method
    }
    pub const fn time_step_policy(&self) -> TimeStepPolicy {
        self.time_step_policy
    }
    pub const fn integrator_order(&self) -> Option<u8> {
        self.integrator_order
    }
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct EquationSpec {
    id: String,
    revision: u32,
    expression: String,
}

impl EquationSpec {
    pub fn new(
        id: impl Into<String>,
        revision: u32,
        expression: impl Into<String>,
    ) -> Result<Self, ModelManifestError> {
        let id = id.into();
        let expression = expression.into();
        if !valid_identifier(&id) || expression.trim().is_empty() {
            return Err(ModelManifestError::InvalidEquation);
        }
        if revision == 0 {
            return Err(ModelManifestError::InvalidEquationRevision);
        }
        Ok(Self {
            id,
            revision,
            expression,
        })
    }

    pub fn id(&self) -> &str {
        &self.id
    }
    pub const fn revision(&self) -> u32 {
        self.revision
    }
    pub fn expression(&self) -> &str {
        &self.expression
    }
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ValidityAxisBinding {
    state_variable: String,
    si_unit: String,
}

impl ValidityAxisBinding {
    pub fn new(
        state_variable: impl Into<String>,
        si_unit: impl Into<String>,
    ) -> Result<Self, ModelManifestError> {
        let state_variable = state_variable.into();
        let si_unit = si_unit.into();
        if state_variable.trim().is_empty() || si_unit.trim().is_empty() {
            return Err(ModelManifestError::InvalidValidityAxisBinding);
        }
        Ok(Self {
            state_variable,
            si_unit,
        })
    }

    pub fn state_variable(&self) -> &str {
        &self.state_variable
    }
    pub fn si_unit(&self) -> &str {
        &self.si_unit
    }
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ParameterRequirement {
    id: String,
    si_unit: String,
    required: bool,
    validity_axis: Option<ValidityAxisBinding>,
}

impl ParameterRequirement {
    pub fn new(
        id: impl Into<String>,
        si_unit: impl Into<String>,
        required: bool,
        validity_axis: Option<ValidityAxisBinding>,
    ) -> Result<Self, ModelManifestError> {
        let id = id.into();
        let si_unit = si_unit.into();
        if !valid_identifier(&id) || si_unit.trim().is_empty() {
            return Err(ModelManifestError::InvalidParameterRequirement);
        }
        Ok(Self {
            id,
            si_unit,
            required,
            validity_axis,
        })
    }

    pub fn id(&self) -> &str {
        &self.id
    }
    pub fn si_unit(&self) -> &str {
        &self.si_unit
    }
    pub const fn required(&self) -> bool {
        self.required
    }
    pub fn validity_axis(&self) -> Option<&ValidityAxisBinding> {
        self.validity_axis.as_ref()
    }
}

/// Immutable, versioned declaration of one physical model and its numerical contract.
#[derive(Clone, Debug, PartialEq)]
pub struct PhysicalModelManifest {
    id: String,
    version: u32,
    name: String,
    equations: Vec<EquationSpec>,
    assumptions: Vec<String>,
    parameter_requirements: Vec<ParameterRequirement>,
    validity_conditions: Vec<String>,
    validity_domain: MultiValidityDomain,
    solver: SolverIdentity,
    accounted_quantities: Vec<ConservedQuantity>,
}

impl PhysicalModelManifest {
    #[allow(clippy::too_many_arguments)]
    pub fn new(
        id: impl Into<String>,
        version: u32,
        name: impl Into<String>,
        equations: Vec<EquationSpec>,
        assumptions: Vec<String>,
        parameter_requirements: Vec<ParameterRequirement>,
        validity_conditions: Vec<String>,
        validity_domain: MultiValidityDomain,
        solver: SolverIdentity,
        accounted_quantities: Vec<ConservedQuantity>,
    ) -> Result<Self, ModelManifestError> {
        let id = id.into();
        let name = name.into();
        if !valid_identifier(&id) || name.trim().is_empty() {
            return Err(ModelManifestError::InvalidManifestIdentity);
        }
        if version == 0 {
            return Err(ModelManifestError::InvalidManifestVersion);
        }
        if equations.is_empty() {
            return Err(ModelManifestError::EmptyEquationSet);
        }
        if assumptions.is_empty() || assumptions.iter().any(|item| item.trim().is_empty()) {
            return Err(ModelManifestError::MissingAssumptions);
        }
        if validity_conditions.is_empty()
            || validity_conditions
                .iter()
                .any(|item| item.trim().is_empty())
        {
            return Err(ModelManifestError::MissingValidityConditions);
        }
        if parameter_requirements.is_empty() {
            return Err(ModelManifestError::EmptyParameterRequirements);
        }
        if accounted_quantities.is_empty() {
            return Err(ModelManifestError::EmptyAccountedQuantities);
        }

        for (index, equation) in equations.iter().enumerate() {
            if equations[..index]
                .iter()
                .any(|previous| previous.id == equation.id)
            {
                return Err(ModelManifestError::DuplicateEquation);
            }
        }
        for (index, requirement) in parameter_requirements.iter().enumerate() {
            if parameter_requirements[..index]
                .iter()
                .any(|previous| previous.id == requirement.id)
            {
                return Err(ModelManifestError::DuplicateParameterRequirement);
            }
            if let Some(binding) = &requirement.validity_axis {
                let Some(axis) = validity_domain
                    .axes()
                    .iter()
                    .find(|axis| axis.state_variable == binding.state_variable)
                else {
                    return Err(ModelManifestError::UnknownValidityAxisBinding);
                };
                if axis.si_unit != binding.si_unit {
                    return Err(ModelManifestError::ValidityAxisUnitMismatch);
                }
            }
        }
        for (index, quantity) in accounted_quantities.iter().enumerate() {
            if accounted_quantities[..index].contains(quantity) {
                return Err(ModelManifestError::DuplicateAccountedQuantity);
            }
            if let ConservedQuantity::SpeciesAmount { species_id } = quantity {
                if species_id.trim().is_empty() {
                    return Err(ModelManifestError::InvalidAccountedSpecies);
                }
            }
        }

        Ok(Self {
            id,
            version,
            name,
            equations,
            assumptions,
            parameter_requirements,
            validity_conditions,
            validity_domain,
            solver,
            accounted_quantities,
        })
    }

    pub fn id(&self) -> &str {
        &self.id
    }
    pub const fn version(&self) -> u32 {
        self.version
    }
    pub fn name(&self) -> &str {
        &self.name
    }
    pub fn versioned_identifier(&self) -> String {
        format!("{}@{}", self.id, self.version)
    }
    pub fn equations(&self) -> &[EquationSpec] {
        &self.equations
    }
    pub fn assumptions(&self) -> &[String] {
        &self.assumptions
    }
    pub fn parameter_requirements(&self) -> &[ParameterRequirement] {
        &self.parameter_requirements
    }
    pub fn validity_conditions(&self) -> &[String] {
        &self.validity_conditions
    }
    pub fn validity_domain(&self) -> &MultiValidityDomain {
        &self.validity_domain
    }
    pub fn solver(&self) -> &SolverIdentity {
        &self.solver
    }
    pub fn accounted_quantities(&self) -> &[ConservedQuantity] {
        &self.accounted_quantities
    }

    /// Validates exact parameter bindings, solver identity, and model validity.
    /// Unknown and out-of-domain state fail closed; near-boundary status is explicit.
    pub fn validate_inputs(
        &self,
        parameters: &[PhysicalParameter],
        state: &[StateCoordinate<'_>],
        solver: &SolverIdentity,
    ) -> Result<DomainStatus, ModelManifestError> {
        if solver != &self.solver {
            return Err(ModelManifestError::SolverMismatch);
        }
        self.validate_state(state)?;
        let mut near_boundary = false;

        for (index, parameter) in parameters.iter().enumerate() {
            if parameters[..index]
                .iter()
                .any(|previous| previous.id == parameter.id)
            {
                return Err(ModelManifestError::DuplicateParameter);
            }
            if !self
                .parameter_requirements
                .iter()
                .any(|item| item.id == parameter.id)
            {
                return Err(ModelManifestError::UnexpectedParameter);
            }
            validate_parameter_integrity(parameter)?;
        }

        for requirement in &self.parameter_requirements {
            let Some(parameter) = parameters.iter().find(|item| item.id == requirement.id) else {
                if requirement.required {
                    return Err(ModelManifestError::MissingRequiredParameter);
                }
                continue;
            };
            if parameter.si_unit != requirement.si_unit {
                return Err(ModelManifestError::ParameterUnitMismatch);
            }
            if parameter.validity.is_some() {
                let Some(binding) = &requirement.validity_axis else {
                    return Err(ModelManifestError::UnboundParameterValidity);
                };
                let coordinate = state
                    .iter()
                    .find(|item| item.state_variable == binding.state_variable)
                    .ok_or(ModelManifestError::MissingStateAxis)?;
                if coordinate.si_unit != binding.si_unit {
                    return Err(ModelManifestError::ValidityAxisUnitMismatch);
                }
                match parameter.domain_status(coordinate.value) {
                    DomainStatus::InDomain => {}
                    DomainStatus::NearBoundary => near_boundary = true,
                    DomainStatus::OutOfDomain => {
                        return Err(ModelManifestError::ParameterOutOfDomain)
                    }
                    DomainStatus::UnknownDomain => {
                        return Err(ModelManifestError::UnknownParameterValidity)
                    }
                }
            }
            if let Some(parameter_domain) = &parameter.multidimensional_validity {
                for axis in parameter_domain.axes() {
                    let Some(model_axis) = self
                        .validity_domain
                        .axes()
                        .iter()
                        .find(|item| item.state_variable == axis.state_variable)
                    else {
                        return Err(ModelManifestError::UnsupportedParameterValidity);
                    };
                    if model_axis.si_unit != axis.si_unit {
                        return Err(ModelManifestError::ValidityAxisUnitMismatch);
                    }
                }
                match parameter_domain.classify(state) {
                    DomainStatus::InDomain => {}
                    DomainStatus::NearBoundary => near_boundary = true,
                    DomainStatus::OutOfDomain => {
                        return Err(ModelManifestError::ParameterOutOfDomain)
                    }
                    DomainStatus::UnknownDomain => {
                        return Err(ModelManifestError::UnknownParameterValidity)
                    }
                }
            }
        }

        match self.validity_domain.classify(state) {
            DomainStatus::InDomain => {}
            DomainStatus::NearBoundary => near_boundary = true,
            DomainStatus::OutOfDomain => return Err(ModelManifestError::OutOfDomain),
            DomainStatus::UnknownDomain => return Err(ModelManifestError::UnknownDomain),
        }
        Ok(if near_boundary {
            DomainStatus::NearBoundary
        } else {
            DomainStatus::InDomain
        })
    }

    /// Requires exact model-version provenance and an explicitly accounted quantity.
    pub fn validate_transfer(&self, transfer: &TransferRecord) -> Result<(), ModelManifestError> {
        if transfer.model_provenance() != self.versioned_identifier() {
            return Err(ModelManifestError::TransferModelVersionMismatch);
        }
        if !self
            .accounted_quantities
            .iter()
            .any(|item| item == transfer.quantity())
        {
            return Err(ModelManifestError::UnaccountedTransferQuantity);
        }
        Ok(())
    }

    fn validate_state(&self, state: &[StateCoordinate<'_>]) -> Result<(), ModelManifestError> {
        for (index, coordinate) in state.iter().enumerate() {
            if !coordinate.value.is_finite() {
                return Err(ModelManifestError::NonFiniteStateCoordinate);
            }
            if state[..index]
                .iter()
                .any(|item| item.state_variable == coordinate.state_variable)
            {
                return Err(ModelManifestError::DuplicateStateCoordinate);
            }
            let Some(axis) = self
                .validity_domain
                .axes()
                .iter()
                .find(|item| item.state_variable == coordinate.state_variable)
            else {
                return Err(ModelManifestError::UnknownStateAxis);
            };
            if axis.si_unit != coordinate.si_unit {
                return Err(ModelManifestError::StateAxisUnitMismatch);
            }
        }
        for axis in self.validity_domain.axes() {
            if !state
                .iter()
                .any(|item| item.state_variable == axis.state_variable)
            {
                return Err(ModelManifestError::MissingStateAxis);
            }
        }
        if state.len() != self.validity_domain.axes().len() {
            return Err(ModelManifestError::UnknownStateAxis);
        }
        Ok(())
    }
}

fn valid_identifier(value: &str) -> bool {
    !value.trim().is_empty()
        && value == value.trim()
        && !value.contains('@')
        && !value.chars().any(|character| character.is_whitespace())
}

fn validate_parameter_integrity(parameter: &PhysicalParameter) -> Result<(), ModelManifestError> {
    if !valid_identifier(&parameter.id) || parameter.si_unit.trim().is_empty() {
        return Err(ModelManifestError::InvalidParameterIdentity);
    }
    if !parameter.nominal_value.is_finite() {
        return Err(ModelManifestError::NonFiniteParameter);
    }
    if parameter.evidence.source_uri.trim().is_empty()
        || parameter.evidence.source_version.trim().is_empty()
        || parameter.evidence.record_locator.trim().is_empty()
    {
        return Err(ModelManifestError::InvalidParameterProvenance);
    }
    match parameter.uncertainty {
        Uncertainty::ExactByDefinition
            if parameter.evidence_kind != crate::provenance::EvidenceKind::Defined =>
        {
            return Err(ModelManifestError::InvalidParameterUncertainty);
        }
        Uncertainty::StandardUncertainty { sigma } if !sigma.is_finite() || sigma < 0.0 => {
            return Err(ModelManifestError::InvalidParameterUncertainty);
        }
        Uncertainty::Interval { lower, upper }
            if !lower.is_finite()
                || !upper.is_finite()
                || lower > upper
                || parameter.nominal_value < lower
                || parameter.nominal_value > upper =>
        {
            return Err(ModelManifestError::InvalidParameterUncertainty);
        }
        _ => {}
    }
    Ok(())
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ModelManifestError {
    InvalidSolverIdentity,
    InvalidSolverVersionOrOrder,
    InvalidEquation,
    InvalidEquationRevision,
    InvalidValidityAxisBinding,
    InvalidParameterRequirement,
    InvalidManifestIdentity,
    InvalidManifestVersion,
    EmptyEquationSet,
    MissingAssumptions,
    MissingValidityConditions,
    EmptyParameterRequirements,
    EmptyAccountedQuantities,
    DuplicateEquation,
    DuplicateParameterRequirement,
    UnknownValidityAxisBinding,
    ValidityAxisUnitMismatch,
    DuplicateAccountedQuantity,
    InvalidAccountedSpecies,
    SolverMismatch,
    DuplicateParameter,
    UnexpectedParameter,
    MissingRequiredParameter,
    ParameterUnitMismatch,
    UnboundParameterValidity,
    MissingStateAxis,
    ParameterOutOfDomain,
    UnknownParameterValidity,
    UnsupportedParameterValidity,
    OutOfDomain,
    UnknownDomain,
    NonFiniteStateCoordinate,
    DuplicateStateCoordinate,
    UnknownStateAxis,
    StateAxisUnitMismatch,
    InvalidParameterIdentity,
    NonFiniteParameter,
    InvalidParameterProvenance,
    InvalidParameterUncertainty,
    TransferModelVersionMismatch,
    UnaccountedTransferQuantity,
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        coordinates::Position3d,
        exchange::{ReservoirId, TransferId, TransferValue},
        gravity::newtonian_two_body_interaction,
        identity::CoordinateFrameId,
        provenance::{DomainAxis, EvidenceKind, EvidenceRef, ValidityDomain},
        units::Mass,
        Vec3d, GRAVITATIONAL_CONSTANT_ID, GRAVITATIONAL_CONSTANT_SI_UNIT,
    };

    fn solver() -> SolverIdentity {
        SolverIdentity::new(
            "velocity-verlet",
            1,
            "velocity-Verlet",
            TimeStepPolicy::Fixed,
            Some(2),
        )
        .unwrap()
    }

    fn parameter(
        id: &str,
        value: f64,
        unit: &str,
        validity: Option<ValidityDomain>,
    ) -> PhysicalParameter {
        PhysicalParameter::new(
            id,
            value,
            unit,
            EvidenceKind::Measured,
            Uncertainty::StandardUncertainty { sigma: 0.0 },
            EvidenceRef::new(
                "https://physics.nist.gov/cuu/Constants/",
                "CODATA 2022",
                "Newtonian constant of gravitation",
                None,
            )
            .unwrap(),
            validity,
        )
        .unwrap()
    }

    fn g_parameter() -> PhysicalParameter {
        parameter(
            GRAVITATIONAL_CONSTANT_ID,
            6.67430e-11,
            GRAVITATIONAL_CONSTANT_SI_UNIT,
            None,
        )
    }

    fn domain() -> MultiValidityDomain {
        MultiValidityDomain::new(vec![DomainAxis::new(
            "separation",
            "m",
            ValidityDomain::new(1.0, 10.0, 0.1).unwrap(),
        )
        .unwrap()])
        .unwrap()
    }

    fn state(value: f64) -> [StateCoordinate<'static>; 1] {
        [StateCoordinate {
            state_variable: "separation",
            value,
            si_unit: "m",
        }]
    }

    fn required_g() -> ParameterRequirement {
        ParameterRequirement::new(
            GRAVITATIONAL_CONSTANT_ID,
            GRAVITATIONAL_CONSTANT_SI_UNIT,
            true,
            None,
        )
        .unwrap()
    }

    fn manifest(
        parameters: Vec<ParameterRequirement>,
        quantities: Vec<ConservedQuantity>,
    ) -> PhysicalModelManifest {
        PhysicalModelManifest::new(
            "newtonian-two-body",
            1,
            "Newtonian two-body point-mass model",
            vec![EquationSpec::new("newtonian-gravity", 1, "F = G m1 m2 / r^2").unwrap()],
            vec!["Isolated point masses in a common inertial frame.".to_owned()],
            parameters,
            vec![
                "Weak-field, non-relativistic regime; caller supplies the validity envelope."
                    .to_owned(),
            ],
            domain(),
            solver(),
            quantities,
        )
        .unwrap()
    }

    #[test]
    fn validates_model_solver_parameters_and_near_boundary_status() {
        let model = manifest(
            vec![required_g()],
            vec![ConservedQuantity::Energy, ConservedQuantity::LinearMomentum],
        );
        assert_eq!(model.versioned_identifier(), "newtonian-two-body@1");
        assert_eq!(
            model.validate_inputs(&[g_parameter()], &state(5.0), &solver()),
            Ok(DomainStatus::InDomain)
        );
        assert_eq!(
            model.validate_inputs(&[g_parameter()], &state(1.2), &solver()),
            Ok(DomainStatus::NearBoundary)
        );
    }

    #[test]
    fn rejects_missing_unexpected_duplicate_and_wrong_unit_parameters() {
        let model = manifest(vec![required_g()], vec![ConservedQuantity::Energy]);
        assert_eq!(
            model.validate_inputs(&[], &state(5.0), &solver()),
            Err(ModelManifestError::MissingRequiredParameter)
        );
        assert_eq!(
            model.validate_inputs(
                &[parameter("not-G", 1.0, "1", None)],
                &state(5.0),
                &solver()
            ),
            Err(ModelManifestError::UnexpectedParameter)
        );
        let value = g_parameter();
        assert_eq!(
            model.validate_inputs(&[value.clone(), value], &state(5.0), &solver()),
            Err(ModelManifestError::DuplicateParameter)
        );
        assert_eq!(
            model.validate_inputs(
                &[parameter(GRAVITATIONAL_CONSTANT_ID, 1.0, "m", None)],
                &state(5.0),
                &solver()
            ),
            Err(ModelManifestError::ParameterUnitMismatch)
        );
    }

    #[test]
    fn rejects_unknown_duplicate_missing_nonfinite_and_wrong_unit_state_axes() {
        let model = manifest(vec![required_g()], vec![ConservedQuantity::Energy]);
        let unknown = [StateCoordinate {
            state_variable: "temperature",
            value: 5.0,
            si_unit: "K",
        }];
        assert_eq!(
            model.validate_inputs(&[g_parameter()], &unknown, &solver()),
            Err(ModelManifestError::UnknownStateAxis)
        );
        let duplicate = [
            StateCoordinate {
                state_variable: "separation",
                value: 5.0,
                si_unit: "m",
            },
            StateCoordinate {
                state_variable: "separation",
                value: 6.0,
                si_unit: "m",
            },
        ];
        assert_eq!(
            model.validate_inputs(&[g_parameter()], &duplicate, &solver()),
            Err(ModelManifestError::DuplicateStateCoordinate)
        );
        let bad_unit = [StateCoordinate {
            state_variable: "separation",
            value: 5.0,
            si_unit: "km",
        }];
        assert_eq!(
            model.validate_inputs(&[g_parameter()], &bad_unit, &solver()),
            Err(ModelManifestError::StateAxisUnitMismatch)
        );
        let nonfinite = [StateCoordinate {
            state_variable: "separation",
            value: f64::NAN,
            si_unit: "m",
        }];
        assert_eq!(
            model.validate_inputs(&[g_parameter()], &nonfinite, &solver()),
            Err(ModelManifestError::NonFiniteStateCoordinate)
        );
        assert_eq!(
            model.validate_inputs(&[g_parameter()], &[], &solver()),
            Err(ModelManifestError::MissingStateAxis)
        );
    }

    #[test]
    fn enforces_solver_and_scalar_parameter_validity_binding() {
        let model = manifest(vec![required_g()], vec![ConservedQuantity::Energy]);
        let wrong =
            SolverIdentity::new("euler", 1, "explicit Euler", TimeStepPolicy::Fixed, Some(1))
                .unwrap();
        assert_eq!(
            model.validate_inputs(&[g_parameter()], &state(5.0), &wrong),
            Err(ModelManifestError::SolverMismatch)
        );
        let validity = ValidityDomain::new(2.0, 8.0, 0.05).unwrap();
        assert_eq!(
            model.validate_inputs(
                &[parameter(
                    GRAVITATIONAL_CONSTANT_ID,
                    6.67430e-11,
                    GRAVITATIONAL_CONSTANT_SI_UNIT,
                    Some(validity)
                )],
                &state(5.0),
                &solver()
            ),
            Err(ModelManifestError::UnboundParameterValidity)
        );
        let requirement = ParameterRequirement::new(
            GRAVITATIONAL_CONSTANT_ID,
            GRAVITATIONAL_CONSTANT_SI_UNIT,
            true,
            Some(ValidityAxisBinding::new("separation", "m").unwrap()),
        )
        .unwrap();
        let bound = manifest(vec![requirement], vec![ConservedQuantity::Energy]);
        assert_eq!(
            bound.validate_inputs(
                &[parameter(
                    GRAVITATIONAL_CONSTANT_ID,
                    6.67430e-11,
                    GRAVITATIONAL_CONSTANT_SI_UNIT,
                    Some(validity)
                )],
                &state(5.0),
                &solver()
            ),
            Ok(DomainStatus::InDomain)
        );
        assert_eq!(
            bound.validate_inputs(
                &[parameter(
                    GRAVITATIONAL_CONSTANT_ID,
                    6.67430e-11,
                    GRAVITATIONAL_CONSTANT_SI_UNIT,
                    Some(validity)
                )],
                &state(2.2),
                &solver()
            ),
            Ok(DomainStatus::NearBoundary)
        );
        assert_eq!(
            bound.validate_inputs(
                &[parameter(
                    GRAVITATIONAL_CONSTANT_ID,
                    6.67430e-11,
                    GRAVITATIONAL_CONSTANT_SI_UNIT,
                    Some(validity)
                )],
                &state(9.0),
                &solver()
            ),
            Err(ModelManifestError::ParameterOutOfDomain)
        );
    }

    #[test]
    fn enforces_parameter_multidimensional_and_model_validity_domains() {
        let parameter_domain = MultiValidityDomain::new(vec![DomainAxis::new(
            "separation",
            "m",
            ValidityDomain::new(2.0, 8.0, 0.05).unwrap(),
        )
        .unwrap()])
        .unwrap();
        let constrained = g_parameter().with_multidimensional_validity(parameter_domain);
        let model = manifest(vec![required_g()], vec![ConservedQuantity::Energy]);
        assert_eq!(
            model.validate_inputs(std::slice::from_ref(&constrained), &state(5.0), &solver()),
            Ok(DomainStatus::InDomain)
        );
        assert_eq!(
            model.validate_inputs(std::slice::from_ref(&constrained), &state(2.2), &solver()),
            Ok(DomainStatus::NearBoundary)
        );
        assert_eq!(
            model.validate_inputs(&[constrained], &state(9.0), &solver()),
            Err(ModelManifestError::ParameterOutOfDomain)
        );
        assert_eq!(
            model.validate_inputs(&[g_parameter()], &state(11.0), &solver()),
            Err(ModelManifestError::OutOfDomain)
        );
    }

    #[test]
    fn transfer_requires_exact_model_version_and_accounted_quantity() {
        let model = manifest(
            vec![required_g()],
            vec![ConservedQuantity::Mass, ConservedQuantity::Energy],
        );
        let transfer = TransferRecord::new(
            TransferId::new("mass-transfer-1").unwrap(),
            ReservoirId::new("body-a").unwrap(),
            ReservoirId::new("body-b").unwrap(),
            ConservedQuantity::Mass,
            TransferValue::Scalar { value_si: 1.0 },
            None,
            0,
            1,
            model.versioned_identifier(),
        )
        .unwrap();
        assert!(model.validate_transfer(&transfer).is_ok());
        let wrong_version = TransferRecord::new(
            TransferId::new("mass-transfer-2").unwrap(),
            ReservoirId::new("body-a").unwrap(),
            ReservoirId::new("body-b").unwrap(),
            ConservedQuantity::Mass,
            TransferValue::Scalar { value_si: 1.0 },
            None,
            0,
            1,
            "newtonian-two-body@2",
        )
        .unwrap();
        assert_eq!(
            model.validate_transfer(&wrong_version),
            Err(ModelManifestError::TransferModelVersionMismatch)
        );
        let unaccounted = TransferRecord::new(
            TransferId::new("charge-transfer-1").unwrap(),
            ReservoirId::new("body-a").unwrap(),
            ReservoirId::new("body-b").unwrap(),
            ConservedQuantity::ElectricCharge,
            TransferValue::Scalar { value_si: 1.0 },
            None,
            0,
            1,
            model.versioned_identifier(),
        )
        .unwrap();
        assert_eq!(
            model.validate_transfer(&unaccounted),
            Err(ModelManifestError::UnaccountedTransferQuantity)
        );
    }

    #[test]
    fn manifest_validation_gates_the_newtonian_two_body_kernel() {
        let gravitational_constant = g_parameter();
        let model = manifest(
            vec![required_g()],
            vec![
                ConservedQuantity::Energy,
                ConservedQuantity::LinearMomentum,
                ConservedQuantity::AngularMomentum,
            ],
        );
        model
            .validate_inputs(
                std::slice::from_ref(&gravitational_constant),
                &state(2.0),
                &solver(),
            )
            .expect("manifest must validate before the physical kernel call");
        let frame = CoordinateFrameId::new(17);
        let first = Position3d::from_meters(frame, Vec3d::ZERO).unwrap();
        let second = Position3d::from_meters(frame, Vec3d::new(2.0, 0.0, 0.0)).unwrap();
        let interaction = newtonian_two_body_interaction(
            Mass::from_kilograms(5.0).unwrap(),
            first,
            Mass::from_kilograms(7.0).unwrap(),
            second,
            &gravitational_constant,
        )
        .unwrap();
        assert_eq!(interaction.separation_meters, 2.0);
    }

    #[test]
    fn rejects_invalid_manifest_version_and_duplicate_equations() {
        let equation = EquationSpec::new("force-law", 1, "F = ma").unwrap();
        let build = |version, equations| {
            PhysicalModelManifest::new(
                "model",
                version,
                "A model",
                equations,
                vec!["Assumption".to_owned()],
                vec![required_g()],
                vec!["Condition".to_owned()],
                domain(),
                solver(),
                vec![ConservedQuantity::Energy],
            )
        };
        assert_eq!(
            build(0, vec![equation.clone()]).unwrap_err(),
            ModelManifestError::InvalidManifestVersion
        );
        assert_eq!(
            build(1, vec![equation.clone(), equation]).unwrap_err(),
            ModelManifestError::DuplicateEquation
        );
    }
}
