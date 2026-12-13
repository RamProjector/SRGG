//! Traceable physical-parameter metadata and validity-domain checks.
//!
//! This module deliberately does not provide a global constants database or
//! perform uncertainty propagation. It establishes a small, immutable contract
//! that future domain solvers can validate before using physical inputs.

/// How the parameter's value entered the model.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum EvidenceKind {
    /// Exact within a stated definition or unit convention.
    Defined,
    /// Directly measured, with the measurement context recorded by the source.
    Measured,
    /// Critically evaluated from multiple evidence sources.
    Evaluated,
    /// Estimated by fitting/inference under a declared model.
    Inferred,
    /// Chosen as an explicit scenario assumption.
    Assumed,
}

/// What is known about uncertainty in the nominal value.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Uncertainty {
    /// Exact by definition; not an empirical estimate.
    ExactByDefinition,
    /// One standard uncertainty. Correlation metadata is not represented yet.
    StandardUncertainty { sigma: f64 },
    /// A documented lower and upper bound, not necessarily a confidence interval.
    Interval { lower: f64, upper: f64 },
    /// No defensible uncertainty representation is currently available.
    Unknown,
}

/// Immutable reference to the evidence used to define or estimate a parameter.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct EvidenceRef {
    pub source_uri: String,
    pub source_version: String,
    pub record_locator: String,
    pub content_hash: Option<String>,
}

impl EvidenceRef {
    pub fn new(
        source_uri: impl Into<String>,
        source_version: impl Into<String>,
        record_locator: impl Into<String>,
        content_hash: Option<String>,
    ) -> Result<Self, ParameterError> {
        let evidence = Self {
            source_uri: source_uri.into(),
            source_version: source_version.into(),
            record_locator: record_locator.into(),
            content_hash,
        };
        if evidence.source_uri.trim().is_empty()
            || evidence.source_version.trim().is_empty()
            || evidence.record_locator.trim().is_empty()
        {
            return Err(ParameterError::MissingProvenance);
        }
        Ok(evidence)
    }
}

/// Closed interval over one independent variable, in the declared SI unit.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct ValidityDomain {
    lower: f64,
    upper: f64,
    near_boundary_fraction: f64,
}

impl ValidityDomain {
    pub fn new(
        lower: f64,
        upper: f64,
        near_boundary_fraction: f64,
    ) -> Result<Self, ParameterError> {
        if !lower.is_finite() || !upper.is_finite() || !near_boundary_fraction.is_finite() {
            return Err(ParameterError::NonFinite);
        }
        if lower >= upper {
            return Err(ParameterError::InvalidValidityDomain);
        }
        if !(0.0..=0.5).contains(&near_boundary_fraction) {
            return Err(ParameterError::InvalidBoundaryFraction);
        }
        Ok(Self {
            lower,
            upper,
            near_boundary_fraction,
        })
    }

    pub fn classify(self, value: f64) -> DomainStatus {
        if !value.is_finite() {
            return DomainStatus::OutOfDomain;
        }
        if value < self.lower || value > self.upper {
            return DomainStatus::OutOfDomain;
        }
        let margin = (self.upper - self.lower) * self.near_boundary_fraction;
        if value - self.lower <= margin || self.upper - value <= margin {
            DomainStatus::NearBoundary
        } else {
            DomainStatus::InDomain
        }
    }

    pub const fn bounds(self) -> (f64, f64) {
        (self.lower, self.upper)
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum DomainStatus {
    InDomain,
    NearBoundary,
    OutOfDomain,
    UnknownDomain,
}

/// One independent state variable used to delimit a model's validity.
#[derive(Clone, Debug, PartialEq)]
pub struct DomainAxis {
    pub state_variable: String,
    pub si_unit: String,
    pub range: ValidityDomain,
}

impl DomainAxis {
    pub fn new(
        state_variable: impl Into<String>,
        si_unit: impl Into<String>,
        range: ValidityDomain,
    ) -> Result<Self, ParameterError> {
        let state_variable = state_variable.into();
        let si_unit = si_unit.into();
        if state_variable.trim().is_empty() || si_unit.trim().is_empty() {
            return Err(ParameterError::MissingIdentityOrUnit);
        }
        Ok(Self {
            state_variable,
            si_unit,
            range,
        })
    }
}

/// A state coordinate supplied when checking a multidimensional validity domain.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct StateCoordinate<'a> {
    pub state_variable: &'a str,
    pub value: f64,
    pub si_unit: &'a str,
}

/// A rectangular validity region in a declared set of independent variables.
///
/// This first implementation intentionally uses axis-aligned ranges. It does
/// not represent coupled constraints, phase boundaries, or non-rectangular
/// regions; those require a richer model-specific predicate.
#[derive(Clone, Debug, PartialEq)]
pub struct MultiValidityDomain {
    axes: Vec<DomainAxis>,
}

impl MultiValidityDomain {
    pub fn new(axes: Vec<DomainAxis>) -> Result<Self, ParameterError> {
        if axes.is_empty() {
            return Err(ParameterError::EmptyValidityDomain);
        }
        for (index, axis) in axes.iter().enumerate() {
            if axes[..index]
                .iter()
                .any(|previous| previous.state_variable == axis.state_variable)
            {
                return Err(ParameterError::DuplicateDomainAxis);
            }
        }
        Ok(Self { axes })
    }

    pub fn classify(&self, state: &[StateCoordinate<'_>]) -> DomainStatus {
        let mut near_boundary = false;
        for axis in &self.axes {
            let mut matching = state
                .iter()
                .filter(|coordinate| coordinate.state_variable == axis.state_variable);
            let Some(coordinate) = matching.next() else {
                return DomainStatus::UnknownDomain;
            };
            // Ambiguous duplicate inputs must never be resolved by input order.
            if matching.next().is_some() || coordinate.si_unit != axis.si_unit {
                return DomainStatus::UnknownDomain;
            }
            match axis.range.classify(coordinate.value) {
                DomainStatus::OutOfDomain => return DomainStatus::OutOfDomain,
                DomainStatus::NearBoundary => near_boundary = true,
                DomainStatus::InDomain => {}
                DomainStatus::UnknownDomain => return DomainStatus::UnknownDomain,
            }
        }
        if near_boundary {
            DomainStatus::NearBoundary
        } else {
            DomainStatus::InDomain
        }
    }

    pub fn axes(&self) -> &[DomainAxis] {
        &self.axes
    }
}

/// A named physical input with units, evidence, uncertainty and validity.
#[derive(Clone, Debug, PartialEq)]
pub struct PhysicalParameter {
    pub id: String,
    pub nominal_value: f64,
    pub si_unit: String,
    pub evidence_kind: EvidenceKind,
    pub uncertainty: Uncertainty,
    pub evidence: EvidenceRef,
    pub validity: Option<ValidityDomain>,
    pub multidimensional_validity: Option<MultiValidityDomain>,
}

impl PhysicalParameter {
    #[allow(clippy::too_many_arguments)]
    pub fn new(
        id: impl Into<String>,
        nominal_value: f64,
        si_unit: impl Into<String>,
        evidence_kind: EvidenceKind,
        uncertainty: Uncertainty,
        evidence: EvidenceRef,
        validity: Option<ValidityDomain>,
    ) -> Result<Self, ParameterError> {
        let id = id.into();
        let si_unit = si_unit.into();
        if id.trim().is_empty() || si_unit.trim().is_empty() {
            return Err(ParameterError::MissingIdentityOrUnit);
        }
        if !nominal_value.is_finite() {
            return Err(ParameterError::NonFinite);
        }
        match uncertainty {
            Uncertainty::ExactByDefinition if evidence_kind != EvidenceKind::Defined => {
                return Err(ParameterError::InconsistentEvidenceAndUncertainty);
            }
            Uncertainty::StandardUncertainty { sigma } if !sigma.is_finite() || sigma < 0.0 => {
                return Err(ParameterError::InvalidUncertainty);
            }
            Uncertainty::Interval { lower, upper }
                if !lower.is_finite()
                    || !upper.is_finite()
                    || lower > upper
                    || nominal_value < lower
                    || nominal_value > upper =>
            {
                return Err(ParameterError::InvalidUncertainty);
            }
            _ => {}
        }
        Ok(Self {
            id,
            nominal_value,
            si_unit,
            evidence_kind,
            uncertainty,
            evidence,
            validity,
            multidimensional_validity: None,
        })
    }

    /// Attach an axis-aligned multidimensional validity domain.
    ///
    /// Axis units must use the same canonical SI unit strings as supplied
    /// state coordinates. This builder does not perform unit conversion or
    /// encode coupled constraints such as phase boundaries.
    pub fn with_multidimensional_validity(mut self, domain: MultiValidityDomain) -> Self {
        self.multidimensional_validity = Some(domain);
        self
    }

    pub fn multidimensional_domain_status(&self, state: &[StateCoordinate<'_>]) -> DomainStatus {
        self.multidimensional_validity
            .as_ref()
            .map(|domain| domain.classify(state))
            .unwrap_or(DomainStatus::UnknownDomain)
    }

    pub fn domain_status(&self, state_value: f64) -> DomainStatus {
        self.validity
            .map(|domain| domain.classify(state_value))
            .unwrap_or(DomainStatus::UnknownDomain)
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ParameterError {
    MissingProvenance,
    MissingIdentityOrUnit,
    NonFinite,
    InvalidValidityDomain,
    InvalidBoundaryFraction,
    InvalidUncertainty,
    InconsistentEvidenceAndUncertainty,
    EmptyValidityDomain,
    DuplicateDomainAxis,
}

#[cfg(test)]
mod tests {
    use super::*;

    fn evidence() -> EvidenceRef {
        EvidenceRef::new(
            "https://example.org/reference",
            "v1",
            "table-2/row-4",
            Some("sha256:abc123".to_owned()),
        )
        .expect("valid evidence reference")
    }

    #[test]
    fn evidence_requires_source_version_and_record_locator() {
        assert_eq!(
            EvidenceRef::new(" ", "v1", "row-1", None),
            Err(ParameterError::MissingProvenance)
        );
    }

    #[test]
    fn validity_domain_distinguishes_interior_boundary_and_outside() {
        let domain = ValidityDomain::new(100.0, 200.0, 0.1).expect("valid domain");
        assert_eq!(domain.classify(150.0), DomainStatus::InDomain);
        assert_eq!(domain.classify(105.0), DomainStatus::NearBoundary);
        assert_eq!(domain.classify(200.0), DomainStatus::NearBoundary);
        assert_eq!(domain.classify(99.9), DomainStatus::OutOfDomain);
        assert_eq!(domain.classify(f64::NAN), DomainStatus::OutOfDomain);
    }

    #[test]
    fn invalid_domains_and_boundary_fractions_are_rejected() {
        assert_eq!(
            ValidityDomain::new(2.0, 2.0, 0.1),
            Err(ParameterError::InvalidValidityDomain)
        );
        assert_eq!(
            ValidityDomain::new(0.0, 1.0, 0.6),
            Err(ParameterError::InvalidBoundaryFraction)
        );
    }

    #[test]
    fn parameter_requires_finite_value_identity_and_unit() {
        assert_eq!(
            PhysicalParameter::new(
                "g",
                f64::INFINITY,
                "m/s^2",
                EvidenceKind::Measured,
                Uncertainty::Unknown,
                evidence(),
                None,
            ),
            Err(ParameterError::NonFinite)
        );
        assert_eq!(
            PhysicalParameter::new(
                "",
                9.81,
                "m/s^2",
                EvidenceKind::Measured,
                Uncertainty::Unknown,
                evidence(),
                None,
            ),
            Err(ParameterError::MissingIdentityOrUnit)
        );
    }

    #[test]
    fn exact_by_definition_cannot_be_attached_to_measured_data() {
        assert_eq!(
            PhysicalParameter::new(
                "g",
                9.81,
                "m/s^2",
                EvidenceKind::Measured,
                Uncertainty::ExactByDefinition,
                evidence(),
                None,
            ),
            Err(ParameterError::InconsistentEvidenceAndUncertainty)
        );
    }

    #[test]
    fn uncertainty_bounds_must_be_valid_and_contain_nominal_value() {
        assert_eq!(
            PhysicalParameter::new(
                "rate",
                2.0,
                "s^-1",
                EvidenceKind::Inferred,
                Uncertainty::Interval {
                    lower: 3.0,
                    upper: 4.0
                },
                evidence(),
                None,
            ),
            Err(ParameterError::InvalidUncertainty)
        );
    }

    #[test]
    fn missing_validity_is_explicitly_unknown_not_unbounded() {
        let parameter = PhysicalParameter::new(
            "G",
            6.67430e-11,
            "m^3 kg^-1 s^-2",
            EvidenceKind::Measured,
            Uncertainty::StandardUncertainty { sigma: 0.00015e-11 },
            evidence(),
            None,
        )
        .expect("valid parameter");
        assert_eq!(parameter.domain_status(1.0e30), DomainStatus::UnknownDomain);
    }
    #[test]
    fn multidimensional_domain_requires_every_axis_and_matching_units() {
        let temperature = DomainAxis::new(
            "temperature",
            "K",
            ValidityDomain::new(250.0, 400.0, 0.05).expect("temperature range"),
        )
        .expect("temperature axis");
        let pressure = DomainAxis::new(
            "pressure",
            "Pa",
            ValidityDomain::new(1.0e5, 5.0e5, 0.05).expect("pressure range"),
        )
        .expect("pressure axis");
        let domain =
            MultiValidityDomain::new(vec![temperature, pressure]).expect("multidimensional domain");

        let interior = [
            StateCoordinate {
                state_variable: "temperature",
                value: 300.0,
                si_unit: "K",
            },
            StateCoordinate {
                state_variable: "pressure",
                value: 2.0e5,
                si_unit: "Pa",
            },
        ];
        assert_eq!(domain.classify(&interior), DomainStatus::InDomain);

        let missing_pressure = [interior[0]];
        assert_eq!(
            domain.classify(&missing_pressure),
            DomainStatus::UnknownDomain
        );

        let wrong_unit = [
            interior[0],
            StateCoordinate {
                state_variable: "pressure",
                value: 2.0,
                si_unit: "bar",
            },
        ];
        assert_eq!(domain.classify(&wrong_unit), DomainStatus::UnknownDomain);

        let pressure_outside = [
            interior[0],
            StateCoordinate {
                state_variable: "pressure",
                value: 6.0e5,
                si_unit: "Pa",
            },
        ];
        assert_eq!(
            domain.classify(&pressure_outside),
            DomainStatus::OutOfDomain
        );
    }

    #[test]
    fn physical_parameter_builder_attaches_multidimensional_validity() {
        let domain = MultiValidityDomain::new(vec![
            DomainAxis::new(
                "temperature",
                "K",
                ValidityDomain::new(250.0, 400.0, 0.05).expect("temperature range"),
            )
            .expect("temperature axis"),
            DomainAxis::new(
                "pressure",
                "Pa",
                ValidityDomain::new(1.0e5, 5.0e5, 0.05).expect("pressure range"),
            )
            .expect("pressure axis"),
        ])
        .expect("multidimensional domain");
        let parameter = PhysicalParameter::new(
            "reaction_rate",
            1.0,
            "s^-1",
            EvidenceKind::Evaluated,
            Uncertainty::Unknown,
            evidence(),
            None,
        )
        .expect("valid parameter")
        .with_multidimensional_validity(domain);
        let state = [
            StateCoordinate {
                state_variable: "temperature",
                value: 300.0,
                si_unit: "K",
            },
            StateCoordinate {
                state_variable: "pressure",
                value: 2.0e5,
                si_unit: "Pa",
            },
        ];
        assert_eq!(
            parameter.multidimensional_domain_status(&state),
            DomainStatus::InDomain
        );
    }

    #[test]
    fn multidimensional_domain_rejects_duplicate_state_coordinates_as_unknown() {
        let domain = MultiValidityDomain::new(vec![
            DomainAxis::new(
                "temperature",
                "K",
                ValidityDomain::new(250.0, 400.0, 0.05).expect("temperature range"),
            )
            .expect("temperature axis"),
        ])
        .expect("multidimensional domain");
        let duplicate = [
            StateCoordinate {
                state_variable: "temperature",
                value: 300.0,
                si_unit: "K",
            },
            StateCoordinate {
                state_variable: "temperature",
                value: 310.0,
                si_unit: "K",
            },
        ];
        assert_eq!(domain.classify(&duplicate), DomainStatus::UnknownDomain);
    }

    #[test]
    fn multidimensional_domain_rejects_empty_and_duplicate_axes() {
        assert_eq!(
            MultiValidityDomain::new(vec![]),
            Err(ParameterError::EmptyValidityDomain)
        );
        let axis = DomainAxis::new(
            "temperature",
            "K",
            ValidityDomain::new(1.0, 2.0, 0.1).expect("range"),
        )
        .expect("axis");
        assert_eq!(
            MultiValidityDomain::new(vec![axis.clone(), axis]),
            Err(ParameterError::DuplicateDomainAxis)
        );
    }

    #[test]
    fn multidimensional_domain_marks_any_near_axis_as_near_boundary() {
        let domain = MultiValidityDomain::new(vec![
            DomainAxis::new(
                "temperature",
                "K",
                ValidityDomain::new(100.0, 200.0, 0.1).expect("range"),
            )
            .expect("axis"),
            DomainAxis::new(
                "density",
                "kg/m^3",
                ValidityDomain::new(1.0, 10.0, 0.1).expect("range"),
            )
            .expect("axis"),
        ])
        .expect("domain");
        let state = [
            StateCoordinate {
                state_variable: "temperature",
                value: 105.0,
                si_unit: "K",
            },
            StateCoordinate {
                state_variable: "density",
                value: 5.0,
                si_unit: "kg/m^3",
            },
        ];
        assert_eq!(domain.classify(&state), DomainStatus::NearBoundary);
    }

    #[test]
    fn parameter_reports_validity_without_silent_extrapolation() {
        let domain = ValidityDomain::new(1.0, 10.0, 0.05).expect("valid domain");
        let parameter = PhysicalParameter::new(
            "density",
            5.0,
            "kg/m^3",
            EvidenceKind::Evaluated,
            Uncertainty::Interval {
                lower: 4.8,
                upper: 5.2,
            },
            evidence(),
            Some(domain),
        )
        .expect("valid parameter");
        assert_eq!(parameter.domain_status(5.0), DomainStatus::InDomain);
        assert_eq!(parameter.domain_status(1.1), DomainStatus::NearBoundary);
        assert_eq!(parameter.domain_status(10.1), DomainStatus::OutOfDomain);
    }
}
