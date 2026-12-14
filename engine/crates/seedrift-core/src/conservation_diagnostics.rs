//! Signed conservation residuals, kept separate from physical transfers.

use std::collections::HashSet;

use crate::{exchange::ConservedQuantity, identity::CoordinateFrameId, math::Vec3d};

#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub struct ConservationDiagnosticId(String);

impl ConservationDiagnosticId {
    pub fn new(value: impl Into<String>) -> Result<Self, ConservationDiagnosticError> {
        let value = value.into();
        if value.trim().is_empty() {
            return Err(ConservationDiagnosticError::MissingIdentityOrProvenance);
        }
        Ok(Self(value))
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }
}

#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub struct ControlVolumeId(String);

impl ControlVolumeId {
    pub fn new(value: impl Into<String>) -> Result<Self, ConservationDiagnosticError> {
        let value = value.into();
        if value.trim().is_empty() {
            return Err(ConservationDiagnosticError::MissingIdentityOrProvenance);
        }
        Ok(Self(value))
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }
}

/// The physical interpretation and scope of a diagnostic quantity.
#[derive(Clone, Debug, Eq, PartialEq)]
pub enum ConservationQuantityContext {
    /// Caller-declared form and system ownership, such as total mechanical energy.
    EnergyScope { description: String },
    /// Caller-declared set of bodies and frame for the total linear momentum.
    LinearMomentumScope { description: String },
    /// Explicit origin convention for angular momentum.
    AngularMomentumOrigin { origin: AngularMomentumOrigin },
    /// Caller-declared meaning for scalar conserved quantities.
    ScalarScope { description: String },
}

/// Supported angular-momentum origins. Additional origins require explicit
/// typed conventions rather than an unqualified vector label.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum AngularMomentumOrigin {
    CenterOfMass,
}

impl ConservationQuantityContext {
    fn validate_for(
        &self,
        quantity: &ConservedQuantity,
    ) -> Result<(), ConservationDiagnosticError> {
        let valid = match (self, quantity) {
            (Self::EnergyScope { description }, ConservedQuantity::Energy) => {
                !description.trim().is_empty()
            }
            (Self::LinearMomentumScope { description }, ConservedQuantity::LinearMomentum) => {
                !description.trim().is_empty()
            }
            (Self::AngularMomentumOrigin { .. }, ConservedQuantity::AngularMomentum) => true,
            (Self::ScalarScope { description }, ConservedQuantity::Mass)
            | (Self::ScalarScope { description }, ConservedQuantity::ElectricCharge)
            | (Self::ScalarScope { description }, ConservedQuantity::SpeciesAmount { .. }) => {
                !description.trim().is_empty()
            }
            _ => false,
        };

        if valid {
            Ok(())
        } else {
            Err(ConservationDiagnosticError::InvalidQuantityContext)
        }
    }
}

/// Explicit physical time interval for a diagnostic, expressed in SI seconds.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct ConservationTimeIntervalSeconds {
    start_seconds: f64,
    end_seconds: f64,
}

impl ConservationTimeIntervalSeconds {
    pub fn new(start_seconds: f64, end_seconds: f64) -> Result<Self, ConservationDiagnosticError> {
        if !start_seconds.is_finite() || !end_seconds.is_finite() || end_seconds <= start_seconds {
            return Err(ConservationDiagnosticError::InvalidTimeInterval);
        }

        Ok(Self {
            start_seconds,
            end_seconds,
        })
    }

    pub const fn start_seconds(self) -> f64 {
        self.start_seconds
    }

    pub const fn end_seconds(self) -> f64 {
        self.end_seconds
    }

    pub const fn duration_seconds(self) -> f64 {
        self.end_seconds - self.start_seconds
    }
}

/// Signed change in the canonical SI unit; unlike a transfer amount, this can be negative.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum SignedConservationValue {
    Scalar { value_si: f64 },
    Vector { value_si: Vec3d },
}

impl SignedConservationValue {
    fn is_finite(self) -> bool {
        match self {
            Self::Scalar { value_si } => value_si.is_finite(),
            Self::Vector { value_si } => value_si.is_finite(),
        }
    }

    fn checked_sub(self, rhs: Self) -> Result<Self, ConservationDiagnosticError> {
        let result = match (self, rhs) {
            (Self::Scalar { value_si: a }, Self::Scalar { value_si: b }) => {
                Self::Scalar { value_si: a - b }
            }
            (Self::Vector { value_si: a }, Self::Vector { value_si: b }) => {
                Self::Vector { value_si: a - b }
            }
            _ => return Err(ConservationDiagnosticError::QuantityValueMismatch),
        };

        if result.is_finite() {
            Ok(result)
        } else {
            Err(ConservationDiagnosticError::NonFiniteResidual)
        }
    }

    fn within(self, tolerance: ConservationTolerance) -> bool {
        match (self, tolerance) {
            (
                Self::Scalar { value_si: residual },
                ConservationTolerance::Scalar { value_si: limit },
            ) => residual.abs() <= limit,
            (
                Self::Vector { value_si: residual },
                ConservationTolerance::Vector { value_si: limit },
            ) => {
                residual.x.abs() <= limit.x
                    && residual.y.abs() <= limit.y
                    && residual.z.abs() <= limit.z
            }
            _ => false,
        }
    }
}

/// Caller-declared absolute tolerance in the quantity's SI unit and frame.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum ConservationTolerance {
    Scalar { value_si: f64 },
    Vector { value_si: Vec3d },
}

impl ConservationTolerance {
    fn validate(self) -> Result<Self, ConservationDiagnosticError> {
        match self {
            Self::Scalar { value_si } if value_si.is_finite() && value_si >= 0.0 => Ok(self),
            Self::Vector { value_si }
                if value_si.is_finite()
                    && value_si.x >= 0.0
                    && value_si.y >= 0.0
                    && value_si.z >= 0.0 =>
            {
                Ok(self)
            }
            _ => Err(ConservationDiagnosticError::InvalidTolerance),
        }
    }

    fn matches(self, value: SignedConservationValue) -> bool {
        matches!(
            (self, value),
            (Self::Scalar { .. }, SignedConservationValue::Scalar { .. })
                | (Self::Vector { .. }, SignedConservationValue::Vector { .. })
        )
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ConservationResidualStatus {
    WithinTolerance,
    ExceedsTolerance,
}

/// residual = observed change - (inflow - outflow + sources - sinks).
///
/// The caller supplies the net accounted physical change. Quantity context,
/// physical time interval, frame, and provenance are retained with the result.
/// Exceeding tolerance remains a finding and never clips or mutates simulation state.
#[derive(Clone, Debug, PartialEq)]
pub struct ConservationResidual {
    id: ConservationDiagnosticId,
    control_volume: ControlVolumeId,
    quantity: ConservedQuantity,
    context: ConservationQuantityContext,
    observed_change: SignedConservationValue,
    accounted_change: SignedConservationValue,
    residual: SignedConservationValue,
    tolerance: ConservationTolerance,
    frame: Option<CoordinateFrameId>,
    time_interval: ConservationTimeIntervalSeconds,
    model_provenance: String,
    status: ConservationResidualStatus,
}

impl ConservationResidual {
    #[allow(clippy::too_many_arguments)]
    pub fn new(
        id: ConservationDiagnosticId,
        control_volume: ControlVolumeId,
        quantity: ConservedQuantity,
        context: ConservationQuantityContext,
        observed_change: SignedConservationValue,
        accounted_change: SignedConservationValue,
        tolerance: ConservationTolerance,
        frame: Option<CoordinateFrameId>,
        time_interval: ConservationTimeIntervalSeconds,
        model_provenance: impl Into<String>,
    ) -> Result<Self, ConservationDiagnosticError> {
        let model_provenance = model_provenance.into();
        if model_provenance.trim().is_empty() {
            return Err(ConservationDiagnosticError::MissingIdentityOrProvenance);
        }

        if let ConservedQuantity::SpeciesAmount { species_id } = &quantity {
            if species_id.trim().is_empty() {
                return Err(ConservationDiagnosticError::MissingIdentityOrProvenance);
            }
        }

        context.validate_for(&quantity)?;

        if !observed_change.is_finite() || !accounted_change.is_finite() {
            return Err(ConservationDiagnosticError::NonFiniteValue);
        }

        let quantity_is_vector = matches!(
            &quantity,
            ConservedQuantity::LinearMomentum | ConservedQuantity::AngularMomentum
        );
        let value_is_vector = matches!(observed_change, SignedConservationValue::Vector { .. });
        let same_shape = matches!(
            (observed_change, accounted_change),
            (
                SignedConservationValue::Scalar { .. },
                SignedConservationValue::Scalar { .. }
            ) | (
                SignedConservationValue::Vector { .. },
                SignedConservationValue::Vector { .. }
            )
        );

        if quantity_is_vector != value_is_vector || !same_shape {
            return Err(ConservationDiagnosticError::QuantityValueMismatch);
        }
        if quantity_is_vector != frame.is_some() {
            return Err(ConservationDiagnosticError::MissingOrUnexpectedFrame);
        }

        let tolerance = tolerance.validate()?;
        if !tolerance.matches(observed_change) {
            return Err(ConservationDiagnosticError::ToleranceShapeMismatch);
        }

        let residual = observed_change.checked_sub(accounted_change)?;
        let status = if residual.within(tolerance) {
            ConservationResidualStatus::WithinTolerance
        } else {
            ConservationResidualStatus::ExceedsTolerance
        };

        Ok(Self {
            id,
            control_volume,
            quantity,
            context,
            observed_change,
            accounted_change,
            residual,
            tolerance,
            frame,
            time_interval,
            model_provenance,
            status,
        })
    }

    pub fn id(&self) -> &ConservationDiagnosticId {
        &self.id
    }

    pub fn control_volume(&self) -> &ControlVolumeId {
        &self.control_volume
    }

    pub fn quantity(&self) -> &ConservedQuantity {
        &self.quantity
    }

    pub fn context(&self) -> &ConservationQuantityContext {
        &self.context
    }

    pub const fn observed_change(&self) -> SignedConservationValue {
        self.observed_change
    }

    pub const fn accounted_change(&self) -> SignedConservationValue {
        self.accounted_change
    }

    pub const fn residual(&self) -> SignedConservationValue {
        self.residual
    }

    pub const fn tolerance(&self) -> ConservationTolerance {
        self.tolerance
    }

    pub const fn frame(&self) -> Option<CoordinateFrameId> {
        self.frame
    }

    pub const fn time_interval(&self) -> ConservationTimeIntervalSeconds {
        self.time_interval
    }

    pub fn model_provenance(&self) -> &str {
        &self.model_provenance
    }

    pub const fn status(&self) -> ConservationResidualStatus {
        self.status
    }
}

/// Append-only in-memory exact-once log. Batch insertion is all-or-nothing
/// for validation failures and reserves capacity before changing stored records.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct ConservationDiagnosticLedger {
    residuals: Vec<ConservationResidual>,
    diagnostic_ids: HashSet<ConservationDiagnosticId>,
}

impl ConservationDiagnosticLedger {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn record(
        &mut self,
        residual: ConservationResidual,
    ) -> Result<(), ConservationDiagnosticError> {
        self.record_batch(vec![residual])
    }

    /// Records a complete group atomically with respect to duplicate-ID and
    /// capacity-validation failures. Empty batches are rejected.
    pub fn record_batch(
        &mut self,
        residuals: Vec<ConservationResidual>,
    ) -> Result<(), ConservationDiagnosticError> {
        if residuals.is_empty() {
            return Err(ConservationDiagnosticError::EmptyBatch);
        }

        let mut staged_ids = HashSet::new();
        staged_ids
            .try_reserve(residuals.len())
            .map_err(|_| ConservationDiagnosticError::CapacityReservationFailed)?;

        for residual in &residuals {
            let id = residual.id().clone();
            if self.diagnostic_ids.contains(&id) || !staged_ids.insert(id) {
                return Err(ConservationDiagnosticError::DuplicateDiagnostic);
            }
        }

        self.residuals
            .try_reserve(residuals.len())
            .map_err(|_| ConservationDiagnosticError::CapacityReservationFailed)?;
        self.diagnostic_ids
            .try_reserve(residuals.len())
            .map_err(|_| ConservationDiagnosticError::CapacityReservationFailed)?;

        for residual in residuals {
            self.diagnostic_ids.insert(residual.id().clone());
            self.residuals.push(residual);
        }

        Ok(())
    }

    pub fn residuals(&self) -> &[ConservationResidual] {
        &self.residuals
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ConservationDiagnosticError {
    MissingIdentityOrProvenance,
    InvalidTimeInterval,
    InvalidQuantityContext,
    NonFiniteValue,
    NonFiniteResidual,
    QuantityValueMismatch,
    MissingOrUnexpectedFrame,
    InvalidTolerance,
    ToleranceShapeMismatch,
    DuplicateDiagnostic,
    EmptyBatch,
    CapacityReservationFailed,
}

#[cfg(test)]
mod tests {
    use super::*;

    fn scalar_residual(
        id: &str,
        observed: f64,
        accounted: f64,
        tolerance: f64,
    ) -> ConservationResidual {
        ConservationResidual::new(
            ConservationDiagnosticId::new(id).unwrap(),
            ControlVolumeId::new("closed-box").unwrap(),
            ConservedQuantity::Mass,
            ConservationQuantityContext::ScalarScope {
                description: "total mass in the closed box".into(),
            },
            SignedConservationValue::Scalar { value_si: observed },
            SignedConservationValue::Scalar {
                value_si: accounted,
            },
            ConservationTolerance::Scalar {
                value_si: tolerance,
            },
            None,
            ConservationTimeIntervalSeconds::new(10.0, 20.0).unwrap(),
            "finite-volume@3",
        )
        .unwrap()
    }

    #[test]
    fn scalar_balance_is_classified_and_keeps_signed_value() {
        let inside = scalar_residual("inside", 10.25, 10.0, 0.25);
        assert_eq!(
            inside.residual(),
            SignedConservationValue::Scalar { value_si: 0.25 }
        );
        assert_eq!(inside.status(), ConservationResidualStatus::WithinTolerance);
        assert_eq!(inside.time_interval().duration_seconds(), 10.0);

        let outside = scalar_residual("outside", 9.5, 10.0, 0.125);
        assert_eq!(
            outside.residual(),
            SignedConservationValue::Scalar { value_si: -0.5 }
        );
        assert_eq!(
            outside.status(),
            ConservationResidualStatus::ExceedsTolerance
        );
    }

    #[test]
    fn time_interval_and_quantity_context_are_explicit_and_validated() {
        assert_eq!(
            ConservationTimeIntervalSeconds::new(1.0, 1.0),
            Err(ConservationDiagnosticError::InvalidTimeInterval)
        );
        assert_eq!(
            ConservationTimeIntervalSeconds::new(0.0, f64::INFINITY),
            Err(ConservationDiagnosticError::InvalidTimeInterval)
        );

        let result = ConservationResidual::new(
            ConservationDiagnosticId::new("wrong-context").unwrap(),
            ControlVolumeId::new("domain").unwrap(),
            ConservedQuantity::Energy,
            ConservationQuantityContext::ScalarScope {
                description: "scalar".into(),
            },
            SignedConservationValue::Scalar { value_si: 0.0 },
            SignedConservationValue::Scalar { value_si: 0.0 },
            ConservationTolerance::Scalar { value_si: 0.0 },
            None,
            ConservationTimeIntervalSeconds::new(0.0, 1.0).unwrap(),
            "model@1",
        );
        assert_eq!(
            result,
            Err(ConservationDiagnosticError::InvalidQuantityContext)
        );
    }

    #[test]
    fn vector_residual_uses_componentwise_absolute_tolerance_and_frame() {
        let frame = CoordinateFrameId::new(42);
        let record = ConservationResidual::new(
            ConservationDiagnosticId::new("momentum").unwrap(),
            ControlVolumeId::new("collision").unwrap(),
            ConservedQuantity::LinearMomentum,
            ConservationQuantityContext::LinearMomentumScope {
                description: "total momentum of the isolated pair".into(),
            },
            SignedConservationValue::Vector {
                value_si: Vec3d::new(1.5, 1.75, 3.125),
            },
            SignedConservationValue::Vector {
                value_si: Vec3d::new(1.0, 2.0, 3.0),
            },
            ConservationTolerance::Vector {
                value_si: Vec3d::new(0.5, 0.25, 0.125),
            },
            Some(frame),
            ConservationTimeIntervalSeconds::new(4.0, 5.0).unwrap(),
            "collision-solver@2",
        )
        .unwrap();

        assert_eq!(
            record.residual(),
            SignedConservationValue::Vector {
                value_si: Vec3d::new(0.5, -0.25, 0.125),
            }
        );
        assert_eq!(record.frame(), Some(frame));
        assert_eq!(record.status(), ConservationResidualStatus::WithinTolerance);
    }

    #[test]
    fn angular_momentum_requires_explicit_origin_context() {
        let record = ConservationResidual::new(
            ConservationDiagnosticId::new("angular").unwrap(),
            ControlVolumeId::new("rotation").unwrap(),
            ConservedQuantity::AngularMomentum,
            ConservationQuantityContext::AngularMomentumOrigin {
                origin: AngularMomentumOrigin::CenterOfMass,
            },
            SignedConservationValue::Vector {
                value_si: Vec3d::ZERO,
            },
            SignedConservationValue::Vector {
                value_si: Vec3d::ZERO,
            },
            ConservationTolerance::Vector {
                value_si: Vec3d::ZERO,
            },
            Some(CoordinateFrameId::new(3)),
            ConservationTimeIntervalSeconds::new(0.0, 1.0).unwrap(),
            "rotation@1",
        )
        .unwrap();

        assert_eq!(
            record.context(),
            &ConservationQuantityContext::AngularMomentumOrigin {
                origin: AngularMomentumOrigin::CenterOfMass,
            }
        );
    }

    #[test]
    fn invalid_tolerance_non_finite_values_and_overflow_are_rejected() {
        assert_eq!(
            ConservationTolerance::Scalar { value_si: -1.0 }.validate(),
            Err(ConservationDiagnosticError::InvalidTolerance)
        );
        assert_eq!(
            ConservationTolerance::Vector {
                value_si: Vec3d::new(0.0, f64::NAN, 0.0),
            }
            .validate(),
            Err(ConservationDiagnosticError::InvalidTolerance)
        );

        assert_eq!(
            ConservationResidual::new(
                ConservationDiagnosticId::new("bad-input").unwrap(),
                ControlVolumeId::new("closed-box").unwrap(),
                ConservedQuantity::Mass,
                ConservationQuantityContext::ScalarScope {
                    description: "total mass in the closed box".into(),
                },
                SignedConservationValue::Scalar { value_si: f64::NAN },
                SignedConservationValue::Scalar { value_si: 0.0 },
                ConservationTolerance::Scalar { value_si: 1.0 },
                None,
                ConservationTimeIntervalSeconds::new(10.0, 20.0).unwrap(),
                "finite-volume@3",
            ),
            Err(ConservationDiagnosticError::NonFiniteValue)
        );
    }

    #[test]
    fn ledger_batch_rejects_duplicates_without_partial_append() {
        let first = scalar_residual("first", 1.1, 1.0, 0.2);
        let second = scalar_residual("second", 2.1, 2.0, 0.2);
        let duplicate = first.clone();
        let mut ledger = ConservationDiagnosticLedger::new();

        assert_eq!(
            ledger.record_batch(vec![first.clone(), duplicate]),
            Err(ConservationDiagnosticError::DuplicateDiagnostic)
        );
        assert!(ledger.residuals().is_empty());

        ledger.record_batch(vec![first.clone(), second]).unwrap();
        assert_eq!(ledger.residuals().len(), 2);

        assert_eq!(
            ledger.record_batch(vec![scalar_residual("third", 3.1, 3.0, 0.2), first]),
            Err(ConservationDiagnosticError::DuplicateDiagnostic)
        );
        assert_eq!(ledger.residuals().len(), 2);
        assert_eq!(
            ledger.record_batch(Vec::new()),
            Err(ConservationDiagnosticError::EmptyBatch)
        );
    }
}
