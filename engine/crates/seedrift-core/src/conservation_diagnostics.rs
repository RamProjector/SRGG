//! Signed conservation residuals, kept separate from physical transfers.

use crate::{exchange::ConservedQuantity, identity::CoordinateFrameId, math::Vec3d};
use std::collections::HashSet;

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
            (Self::Scalar { value_si: residual }, ConservationTolerance::Scalar { value_si: limit }) => {
                residual.abs() <= limit
            }
            (Self::Vector { value_si: residual }, ConservationTolerance::Vector { value_si: limit }) => {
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
/// The caller supplies the net accounted physical change. Exceeding tolerance
/// remains a finding and never clips or mutates simulation state.
#[derive(Clone, Debug, PartialEq)]
pub struct ConservationResidual {
    id: ConservationDiagnosticId,
    control_volume: ControlVolumeId,
    quantity: ConservedQuantity,
    observed_change: SignedConservationValue,
    accounted_change: SignedConservationValue,
    residual: SignedConservationValue,
    tolerance: ConservationTolerance,
    frame: Option<CoordinateFrameId>,
    start_tick: u64,
    end_tick: u64,
    model_provenance: String,
    status: ConservationResidualStatus,
}

impl ConservationResidual {
    #[allow(clippy::too_many_arguments)]
    pub fn new(
        id: ConservationDiagnosticId,
        control_volume: ControlVolumeId,
        quantity: ConservedQuantity,
        observed_change: SignedConservationValue,
        accounted_change: SignedConservationValue,
        tolerance: ConservationTolerance,
        frame: Option<CoordinateFrameId>,
        start_tick: u64,
        end_tick: u64,
        model_provenance: impl Into<String>,
    ) -> Result<Self, ConservationDiagnosticError> {
        if start_tick > end_tick {
            return Err(ConservationDiagnosticError::InvalidTimeInterval);
        }

        let model_provenance = model_provenance.into();
        if model_provenance.trim().is_empty() {
            return Err(ConservationDiagnosticError::MissingIdentityOrProvenance);
        }

        if let ConservedQuantity::SpeciesAmount { species_id } = &quantity {
            if species_id.trim().is_empty() {
                return Err(ConservationDiagnosticError::MissingIdentityOrProvenance);
            }
        }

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
            observed_change,
            accounted_change,
            residual,
            tolerance,
            frame,
            start_tick,
            end_tick,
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

    pub const fn time_interval(&self) -> (u64, u64) {
        (self.start_tick, self.end_tick)
    }

    pub fn model_provenance(&self) -> &str {
        &self.model_provenance
    }

    pub const fn status(&self) -> ConservationResidualStatus {
        self.status
    }
}

/// Append-only in-memory exact-once log. Out-of-tolerance records remain stored.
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
        let id = residual.id().clone();
        if self.diagnostic_ids.contains(&id) {
            return Err(ConservationDiagnosticError::DuplicateDiagnostic);
        }

        if self.residuals.try_reserve(1).is_err() || self.diagnostic_ids.try_reserve(1).is_err() {
            return Err(ConservationDiagnosticError::CapacityReservationFailed);
        }

        self.diagnostic_ids.insert(id);
        self.residuals.push(residual);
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
    NonFiniteValue,
    NonFiniteResidual,
    QuantityValueMismatch,
    MissingOrUnexpectedFrame,
    InvalidTolerance,
    ToleranceShapeMismatch,
    DuplicateDiagnostic,
    CapacityReservationFailed,
}

#[cfg(test)]
mod tests {
    use super::*;

    fn scalar(
        id: &str,
        observed: f64,
        accounted: f64,
        tolerance: f64,
    ) -> ConservationResidual {
        ConservationResidual::new(
            ConservationDiagnosticId::new(id).unwrap(),
            ControlVolumeId::new("closed-box").unwrap(),
            ConservedQuantity::Mass,
            SignedConservationValue::Scalar {
                value_si: observed,
            },
            SignedConservationValue::Scalar {
                value_si: accounted,
            },
            ConservationTolerance::Scalar {
                value_si: tolerance,
            },
            None,
            10,
            20,
            "finite-volume@3",
        )
        .unwrap()
    }

    #[test]
    fn scalar_balance_is_classified_and_keeps_signed_value() {
        let inside = scalar("inside", 10.25, 10.0, 0.25);
        assert_eq!(
            inside.residual(),
            SignedConservationValue::Scalar { value_si: 0.25 }
        );
        assert_eq!(
            inside.status(),
            ConservationResidualStatus::WithinTolerance
        );

        let outside = scalar("outside", 9.5, 10.0, 0.125);
        assert_eq!(
            outside.residual(),
            SignedConservationValue::Scalar { value_si: -0.5 }
        );
        assert_eq!(
            outside.status(),
            ConservationResidualStatus::ExceedsTolerance
        );

        let mut ledger = ConservationDiagnosticLedger::new();
        ledger.record(outside).unwrap();
        assert_eq!(ledger.residuals().len(), 1);
    }

    #[test]
    fn vector_balance_uses_frame_and_componentwise_absolute_tolerance() {
        let frame = CoordinateFrameId::new(42);
        let record = ConservationResidual::new(
            ConservationDiagnosticId::new("momentum").unwrap(),
            ControlVolumeId::new("collision").unwrap(),
            ConservedQuantity::LinearMomentum,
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
            4,
            5,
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
        assert_eq!(
            record.status(),
            ConservationResidualStatus::WithinTolerance
        );
    }

    #[test]
    fn any_vector_component_can_exceed_tolerance() {
        let record = ConservationResidual::new(
            ConservationDiagnosticId::new("angular").unwrap(),
            ControlVolumeId::new("rotation").unwrap(),
            ConservedQuantity::AngularMomentum,
            SignedConservationValue::Vector {
                value_si: Vec3d::new(0.0, 0.0, 1.0),
            },
            SignedConservationValue::Vector {
                value_si: Vec3d::ZERO,
            },
            ConservationTolerance::Vector {
                value_si: Vec3d::new(0.1, 0.1, 0.1),
            },
            Some(CoordinateFrameId::new(3)),
            0,
            1,
            "rotation@1",
        )
        .unwrap();

        assert_eq!(
            record.status(),
            ConservationResidualStatus::ExceedsTolerance
        );
    }

    #[test]
    fn mismatched_shapes_and_frames_are_rejected() {
        let id = ConservationDiagnosticId::new("bad").unwrap();
        let domain = ControlVolumeId::new("box").unwrap();
        let value = SignedConservationValue::Scalar { value_si: 1.0 };

        assert_eq!(
            ConservationResidual::new(
                id.clone(),
                domain.clone(),
                ConservedQuantity::LinearMomentum,
                value,
                value,
                ConservationTolerance::Scalar { value_si: 0.1 },
                Some(CoordinateFrameId::new(1)),
                0,
                1,
                "m@1",
            ),
            Err(ConservationDiagnosticError::QuantityValueMismatch)
        );
        assert_eq!(
            ConservationResidual::new(
                id.clone(),
                domain.clone(),
                ConservedQuantity::Mass,
                value,
                value,
                ConservationTolerance::Vector {
                    value_si: Vec3d::ZERO,
                },
                None,
                0,
                1,
                "m@1",
            ),
            Err(ConservationDiagnosticError::ToleranceShapeMismatch)
        );
        assert_eq!(
            ConservationResidual::new(
                id,
                domain,
                ConservedQuantity::LinearMomentum,
                SignedConservationValue::Vector {
                    value_si: Vec3d::ZERO,
                },
                SignedConservationValue::Vector {
                    value_si: Vec3d::ZERO,
                },
                ConservationTolerance::Vector {
                    value_si: Vec3d::ZERO,
                },
                None,
                0,
                1,
                "m@1",
            ),
            Err(ConservationDiagnosticError::MissingOrUnexpectedFrame)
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
                value_si: Vec3d::new(0.0, f64::NAN, 0.0)
            }
            .validate(),
            Err(ConservationDiagnosticError::InvalidTolerance)
        );

        let id = ConservationDiagnosticId::new("id").unwrap();
        let domain = ControlVolumeId::new("box").unwrap();
        assert_eq!(
            ConservationResidual::new(
                id.clone(),
                domain.clone(),
                ConservedQuantity::Mass,
                SignedConservationValue::Scalar { value_si: f64::NAN },
                SignedConservationValue::Scalar { value_si: 0.0 },
                ConservationTolerance::Scalar { value_si: 1.0 },
                None,
                0,
                1,
                "m@1",
            ),
            Err(ConservationDiagnosticError::NonFiniteValue)
        );
        assert_eq!(
            ConservationResidual::new(
                id,
                domain,
                ConservedQuantity::Mass,
                SignedConservationValue::Scalar { value_si: f64::MAX },
                SignedConservationValue::Scalar {
                    value_si: -f64::MAX
                },
                ConservationTolerance::Scalar { value_si: f64::MAX },
                None,
                0,
                1,
                "m@1",
            ),
            Err(ConservationDiagnosticError::NonFiniteResidual)
        );
    }

    #[test]
    fn identity_time_provenance_and_species_are_validated() {
        assert_eq!(
            ConservationDiagnosticId::new(" "),
            Err(ConservationDiagnosticError::MissingIdentityOrProvenance)
        );
        assert_eq!(
            ControlVolumeId::new(" "),
            Err(ConservationDiagnosticError::MissingIdentityOrProvenance)
        );

        let domain = ControlVolumeId::new("box").unwrap();
        let value = SignedConservationValue::Scalar { value_si: 0.0 };
        let tolerance = ConservationTolerance::Scalar { value_si: 0.0 };

        assert_eq!(
            ConservationResidual::new(
                ConservationDiagnosticId::new("time").unwrap(),
                domain.clone(),
                ConservedQuantity::Mass,
                value,
                value,
                tolerance,
                None,
                2,
                1,
                "m@1",
            ),
            Err(ConservationDiagnosticError::InvalidTimeInterval)
        );
        assert_eq!(
            ConservationResidual::new(
                ConservationDiagnosticId::new("provenance").unwrap(),
                domain.clone(),
                ConservedQuantity::Mass,
                value,
                value,
                tolerance,
                None,
                0,
                1,
                " ",
            ),
            Err(ConservationDiagnosticError::MissingIdentityOrProvenance)
        );
        assert_eq!(
            ConservationResidual::new(
                ConservationDiagnosticId::new("species").unwrap(),
                domain,
                ConservedQuantity::SpeciesAmount {
                    species_id: " ".into(),
                },
                value,
                value,
                tolerance,
                None,
                0,
                1,
                "m@1",
            ),
            Err(ConservationDiagnosticError::MissingIdentityOrProvenance)
        );
    }

    #[test]
    fn diagnostic_ledger_rejects_duplicate_ids() {
        let record = scalar("same", 1.25, 1.0, 0.5);
        let mut ledger = ConservationDiagnosticLedger::new();
        ledger.record(record.clone()).unwrap();

        assert_eq!(
            ledger.record(record),
            Err(ConservationDiagnosticError::DuplicateDiagnostic)
        );
        assert_eq!(ledger.residuals().len(), 1);
    }
}
