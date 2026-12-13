//! Typed, exactly-once records for conservative transfers between physical reservoirs.
//!
//! This is an accounting contract, not a field solver or a complete thermodynamic
//! ledger. Quantities are expressed in SI units. Vector transfers require an
//! explicit coordinate frame; scalar transfers do not. The caller owns the
//! physical derivation of each transfer and must supply a stable transfer ID
//! and model/version provenance.

use std::collections::HashSet;

use crate::{identity::CoordinateFrameId, math::Vec3d};

/// Stable identity of a physical reservoir (for example, gas, radiation, or matter).
#[derive(Clone, Copy, Debug, Eq, Hash, PartialEq)]
pub enum ReservoirScope {
    Internal,
    ExternalBoundary,
}

#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub struct ReservoirId {
    value: String,
    scope: ReservoirScope,
}

impl ReservoirId {
    pub fn new(value: impl Into<String>) -> Result<Self, ExchangeError> {
        Self::with_scope(value, ReservoirScope::Internal)
    }

    pub fn external_boundary(value: impl Into<String>) -> Result<Self, ExchangeError> {
        Self::with_scope(value, ReservoirScope::ExternalBoundary)
    }

    fn with_scope(
        value: impl Into<String>,
        scope: ReservoirScope,
    ) -> Result<Self, ExchangeError> {
        let value = value.into();
        if value.trim().is_empty() {
            return Err(ExchangeError::MissingIdentityOrProvenance);
        }
        Ok(Self { value, scope })
    }

    pub fn as_str(&self) -> &str {
        &self.value
    }

    pub const fn scope(&self) -> ReservoirScope {
        self.scope
    }
}

/// Stable identity of one physical transfer event.
#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub struct TransferId(String);

impl TransferId {
    pub fn new(value: impl Into<String>) -> Result<Self, ExchangeError> {
        let value = value.into();
        if value.trim().is_empty() {
            return Err(ExchangeError::MissingIdentityOrProvenance);
        }
        Ok(Self(value))
    }
}

/// Conserved quantity and its canonical SI representation.
#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub enum ConservedQuantity {
    /// Kilograms.
    Mass,
    /// Joules. Energy form and ownership must be declared by the caller.
    Energy,
    /// Coulombs.
    ElectricCharge,
    /// Moles of the identified chemical/nuclear species.
    SpeciesAmount { species_id: String },
    /// Kilogram metres per second, expressed in a named frame.
    LinearMomentum,
    /// Kilogram metres squared per second, expressed in a named frame and origin convention.
    AngularMomentum,
}

impl ConservedQuantity {
    fn is_vector(&self) -> bool {
        matches!(self, Self::LinearMomentum | Self::AngularMomentum)
    }
}

/// Amount transferred in canonical SI units.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum TransferValue {
    Scalar { value_si: f64 },
    Vector { value_si: Vec3d },
}

impl TransferValue {
    fn validate(self) -> Result<Self, ExchangeError> {
        match self {
            Self::Scalar { value_si } if value_si.is_finite() && value_si >= 0.0 => Ok(self),
            Self::Vector { value_si } if value_si.is_finite() => Ok(self),
            Self::Scalar { .. } | Self::Vector { .. } => Err(ExchangeError::InvalidAmount),
        }
    }

    fn signed(self, sign: f64) -> Self {
        match self {
            Self::Scalar { value_si } => Self::Scalar {
                value_si: value_si * sign,
            },
            Self::Vector { value_si } => Self::Vector {
                value_si: value_si * sign,
            },
        }
    }

    fn checked_add(self, rhs: Self) -> Result<Self, ExchangeError> {
        let sum = match (self, rhs) {
            (Self::Scalar { value_si: a }, Self::Scalar { value_si: b }) => {
                Self::Scalar { value_si: a + b }
            }
            (Self::Vector { value_si: a }, Self::Vector { value_si: b }) => {
                Self::Vector { value_si: a + b }
            }
            _ => return Err(ExchangeError::QuantityValueMismatch),
        };
        match sum {
            Self::Scalar { value_si } if !value_si.is_finite() => {
                Err(ExchangeError::NonFiniteAccumulation)
            }
            Self::Vector { value_si } if !value_si.is_finite() => {
                Err(ExchangeError::NonFiniteAccumulation)
            }
            _ => Ok(sum),
        }
    }

    fn zero_for(quantity: &ConservedQuantity) -> Self {
        if quantity.is_vector() {
            Self::Vector {
                value_si: Vec3d::ZERO,
            }
        } else {
            Self::Scalar { value_si: 0.0 }
        }
    }
}

/// Immutable record of a transfer from one reservoir to another.
///
/// Positive amount means the source loses and the destination gains that amount.
/// The time interval is expressed in the owning simulation's integer tick domain;
/// it is not a physical unit by itself.
#[derive(Clone, Debug, PartialEq)]
pub struct TransferRecord {
    id: TransferId,
    source: ReservoirId,
    destination: ReservoirId,
    quantity: ConservedQuantity,
    amount: TransferValue,
    frame: Option<CoordinateFrameId>,
    start_tick: u64,
    end_tick: u64,
    model_provenance: String,
}

impl TransferRecord {
    #[allow(clippy::too_many_arguments)]
    pub fn new(
        id: TransferId,
        source: ReservoirId,
        destination: ReservoirId,
        quantity: ConservedQuantity,
        amount: TransferValue,
        frame: Option<CoordinateFrameId>,
        start_tick: u64,
        end_tick: u64,
        model_provenance: impl Into<String>,
    ) -> Result<Self, ExchangeError> {
        if source == destination {
            return Err(ExchangeError::SameReservoir);
        }
        if start_tick > end_tick {
            return Err(ExchangeError::InvalidTimeInterval);
        }
        let model_provenance = model_provenance.into();
        if model_provenance.trim().is_empty() {
            return Err(ExchangeError::MissingIdentityOrProvenance);
        }
        let amount = amount.validate()?;
        if quantity.is_vector() != matches!(amount, TransferValue::Vector { .. }) {
            return Err(ExchangeError::QuantityValueMismatch);
        }
        if quantity.is_vector() != frame.is_some() {
            return Err(ExchangeError::MissingOrUnexpectedFrame);
        }
        if let ConservedQuantity::SpeciesAmount { species_id } = &quantity {
            if species_id.trim().is_empty() {
                return Err(ExchangeError::MissingIdentityOrProvenance);
            }
        }
        Ok(Self {
            id,
            source,
            destination,
            quantity,
            amount,
            frame,
            start_tick,
            end_tick,
            model_provenance,
        })
    }

    pub fn id(&self) -> &TransferId {
        &self.id
    }
    pub fn source(&self) -> &ReservoirId {
        &self.source
    }
    pub fn destination(&self) -> &ReservoirId {
        &self.destination
    }
    pub fn quantity(&self) -> &ConservedQuantity {
        &self.quantity
    }
    pub const fn amount(&self) -> TransferValue {
        self.amount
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
}

/// Errors raised by conservative transfer construction and accounting.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ExchangeError {
    MissingIdentityOrProvenance,
    SameReservoir,
    InvalidTimeInterval,
    InvalidAmount,
    QuantityValueMismatch,
    MissingOrUnexpectedFrame,
    DuplicateTransfer,
    DuplicateReservoir,
    EmptyReservoirSet,
    FrameMismatch,
    NonFiniteAccumulation,
}

/// Append-only in-memory transfer ledger with duplicate-event rejection.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct ConservationLedger {
    transfers: Vec<TransferRecord>,
    transfer_ids: HashSet<TransferId>,
}

impl ConservationLedger {
    pub fn new() -> Self {
        Self::default()
    }

    /// Records an event once. Replayed IDs are rejected rather than double-applied.
    pub fn record(&mut self, transfer: TransferRecord) -> Result<(), ExchangeError> {
        if self.transfer_ids.contains(transfer.id()) {
            return Err(ExchangeError::DuplicateTransfer);
        }
        self.transfer_ids.insert(transfer.id().clone());
        self.transfers.push(transfer);
        Ok(())
    }

    pub fn transfers(&self) -> &[TransferRecord] {
        &self.transfers
    }

    /// Net amount gained by a reservoir: incoming transfers are positive and
    /// outgoing transfers are negative. Unrelated quantities are ignored.
    pub fn net_change(
        &self,
        reservoir: &ReservoirId,
        quantity: &ConservedQuantity,
        frame: Option<CoordinateFrameId>,
    ) -> Result<TransferValue, ExchangeError> {
        if quantity.is_vector() != frame.is_some() {
            return Err(ExchangeError::MissingOrUnexpectedFrame);
        }
        let mut net = TransferValue::zero_for(quantity);
        for transfer in &self.transfers {
            if &transfer.quantity != quantity {
                continue;
            }
            if &transfer.destination == reservoir || &transfer.source == reservoir {
                if transfer.frame != frame {
                    return Err(ExchangeError::FrameMismatch);
                }
                if &transfer.destination == reservoir {
                    net = net.checked_add(transfer.amount)?;
                } else {
                    net = net.checked_add(transfer.amount.signed(-1.0))?;
                }
            }
        }
        Ok(net)
    }

    /// Net change summed over all reservoirs of one scope. The internal and
    /// external-boundary totals should be equal and opposite when every transfer
    /// endpoint is represented and no accounting term is missing.
    pub fn net_change_for_scope(
        &self,
        scope: ReservoirScope,
        quantity: &ConservedQuantity,
        frame: Option<CoordinateFrameId>,
    ) -> Result<TransferValue, ExchangeError> {
        if quantity.is_vector() != frame.is_some() {
            return Err(ExchangeError::MissingOrUnexpectedFrame);
        }
        let mut total = TransferValue::zero_for(quantity);
        for transfer in &self.transfers {
            if &transfer.quantity != quantity {
                continue;
            }
            if transfer.source.scope() == scope {
                if transfer.frame != frame {
                    return Err(ExchangeError::FrameMismatch);
                }
                total = total.checked_add(transfer.amount.signed(-1.0))?;
            }
            if transfer.destination.scope() == scope {
                if transfer.frame != frame {
                    return Err(ExchangeError::FrameMismatch);
                }
                total = total.checked_add(transfer.amount)?;
            }
        }
        Ok(total)
    }

    /// Sum of net changes across the named reservoirs. For a closed set that
    /// includes every endpoint, internal transfers cancel up to floating-point
    /// accumulation error. Vector quantities are never combined across frames.
    pub fn net_change_across(
        &self,
        reservoirs: &[ReservoirId],
        quantity: &ConservedQuantity,
        frame: Option<CoordinateFrameId>,
    ) -> Result<TransferValue, ExchangeError> {
        if reservoirs.is_empty() {
            return Err(ExchangeError::EmptyReservoirSet);
        }
        for (index, reservoir) in reservoirs.iter().enumerate() {
            if reservoirs[..index].contains(reservoir) {
                return Err(ExchangeError::DuplicateReservoir);
            }
        }
        let mut total = TransferValue::zero_for(quantity);
        for reservoir in reservoirs {
            total = total.checked_add(self.net_change(reservoir, quantity, frame)?)?;
        }
        Ok(total)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn reservoir(name: &str) -> ReservoirId {
        ReservoirId::new(name).expect("valid reservoir")
    }

    fn scalar_transfer(id: &str, source: &str, destination: &str, value: f64) -> TransferRecord {
        TransferRecord::new(
            TransferId::new(id).unwrap(),
            reservoir(source),
            reservoir(destination),
            ConservedQuantity::Mass,
            TransferValue::Scalar { value_si: value },
            None,
            4,
            5,
            "test-model@1",
        )
        .unwrap()
    }

    #[test]
    fn internal_transfer_debits_and_credits_equal_amounts() {
        let mut ledger = ConservationLedger::new();
        ledger
            .record(scalar_transfer("t1", "gas", "star", 2.5))
            .unwrap();
        assert_eq!(
            ledger.net_change(&reservoir("gas"), &ConservedQuantity::Mass, None),
            Ok(TransferValue::Scalar { value_si: -2.5 })
        );
        assert_eq!(
            ledger.net_change(&reservoir("star"), &ConservedQuantity::Mass, None),
            Ok(TransferValue::Scalar { value_si: 2.5 })
        );
        assert_eq!(
            ledger.net_change_across(
                &[reservoir("gas"), reservoir("star")],
                &ConservedQuantity::Mass,
                None
            ),
            Ok(TransferValue::Scalar { value_si: 0.0 })
        );
    }

    #[test]
    fn external_boundary_flux_is_explicit_and_balances_internal_change() {
        let mut ledger = ConservationLedger::new();
        let boundary = ReservoirId::external_boundary("cosmic_inflow").unwrap();
        let gas = reservoir("gas");
        ledger
            .record(
                TransferRecord::new(
                    TransferId::new("inflow-1").unwrap(),
                    boundary.clone(),
                    gas.clone(),
                    ConservedQuantity::Mass,
                    TransferValue::Scalar { value_si: 4.0 },
                    None,
                    10,
                    11,
                    "accretion-model@1",
                )
                .unwrap(),
            )
            .unwrap();
        assert_eq!(
            ledger.net_change_for_scope(
                ReservoirScope::Internal,
                &ConservedQuantity::Mass,
                None
            ),
            Ok(TransferValue::Scalar { value_si: 4.0 })
        );
        assert_eq!(
            ledger.net_change_for_scope(
                ReservoirScope::ExternalBoundary,
                &ConservedQuantity::Mass,
                None
            ),
            Ok(TransferValue::Scalar { value_si: -4.0 })
        );
    }

    #[test]
    fn empty_or_duplicate_reservoir_sets_are_rejected() {
        let ledger = ConservationLedger::new();
        assert_eq!(
            ledger.net_change_across(&[], &ConservedQuantity::Mass, None),
            Err(ExchangeError::EmptyReservoirSet)
        );
        let same = reservoir("gas");
        assert_eq!(
            ledger.net_change_across(
                &[same.clone(), same],
                &ConservedQuantity::Mass,
                None
            ),
            Err(ExchangeError::DuplicateReservoir)
        );
    }

    #[test]
    fn duplicate_transfer_id_cannot_be_applied_twice() {
        let mut ledger = ConservationLedger::new();
        let transfer = scalar_transfer("same-event", "gas", "star", 1.0);
        ledger.record(transfer.clone()).unwrap();
        assert_eq!(
            ledger.record(transfer),
            Err(ExchangeError::DuplicateTransfer)
        );
        assert_eq!(ledger.transfers().len(), 1);
    }

    #[test]
    fn invalid_transfer_metadata_and_amounts_are_rejected() {
        assert_eq!(
            ReservoirId::new(" "),
            Err(ExchangeError::MissingIdentityOrProvenance)
        );
        assert_eq!(
            TransferRecord::new(
                TransferId::new("bad").unwrap(),
                reservoir("gas"),
                reservoir("gas"),
                ConservedQuantity::Mass,
                TransferValue::Scalar { value_si: 1.0 },
                None,
                0,
                1,
                "model@1"
            ),
            Err(ExchangeError::SameReservoir)
        );
        assert_eq!(
            TransferRecord::new(
                TransferId::new("bad-amount").unwrap(),
                reservoir("gas"),
                reservoir("star"),
                ConservedQuantity::Mass,
                TransferValue::Scalar { value_si: -1.0 },
                None,
                0,
                1,
                "model@1"
            ),
            Err(ExchangeError::InvalidAmount)
        );
        assert_eq!(
            TransferRecord::new(
                TransferId::new("bad-kind").unwrap(),
                reservoir("gas"),
                reservoir("star"),
                ConservedQuantity::LinearMomentum,
                TransferValue::Scalar { value_si: 1.0 },
                None,
                0,
                1,
                "model@1"
            ),
            Err(ExchangeError::QuantityValueMismatch)
        );
    }

    #[test]
    fn vector_transfer_requires_a_frame_and_conserves_components() {
        let frame = CoordinateFrameId::new(7);
        let transfer = TransferRecord::new(
            TransferId::new("momentum").unwrap(),
            reservoir("body-a"),
            reservoir("body-b"),
            ConservedQuantity::LinearMomentum,
            TransferValue::Vector {
                value_si: Vec3d::new(1.0, -2.0, 3.0),
            },
            Some(frame),
            8,
            8,
            "collision-model@2",
        )
        .unwrap();
        let mut ledger = ConservationLedger::new();
        ledger.record(transfer).unwrap();
        assert_eq!(
            ledger.net_change_across(
                &[reservoir("body-a"), reservoir("body-b")],
                &ConservedQuantity::LinearMomentum,
                Some(frame)
            ),
            Ok(TransferValue::Vector {
                value_si: Vec3d::ZERO
            })
        );
    }

    #[test]
    fn non_finite_time_or_provenance_and_vector_values_are_rejected() {
        assert_eq!(
            TransferRecord::new(
                TransferId::new("bad-time").unwrap(),
                reservoir("a"),
                reservoir("b"),
                ConservedQuantity::Mass,
                TransferValue::Scalar { value_si: 1.0 },
                None,
                5,
                4,
                "model@1"
            ),
            Err(ExchangeError::InvalidTimeInterval)
        );
        assert_eq!(
            TransferRecord::new(
                TransferId::new("bad-frame").unwrap(),
                reservoir("a"),
                reservoir("b"),
                ConservedQuantity::LinearMomentum,
                TransferValue::Vector { value_si: Vec3d::X },
                None,
                0,
                1,
                "model@1"
            ),
            Err(ExchangeError::MissingOrUnexpectedFrame)
        );
        assert_eq!(
            TransferRecord::new(
                TransferId::new("bad-vector").unwrap(),
                reservoir("a"),
                reservoir("b"),
                ConservedQuantity::AngularMomentum,
                TransferValue::Vector {
                    value_si: Vec3d::new(f64::NAN, 0.0, 0.0)
                },
                Some(CoordinateFrameId::new(1)),
                0,
                1,
                "model@1"
            ),
            Err(ExchangeError::InvalidAmount)
        );
    }

    #[test]
    fn species_transfers_are_identity_specific() {
        let mut ledger = ConservationLedger::new();
        let nitrogen = ConservedQuantity::SpeciesAmount {
            species_id: "N2".into(),
        };
        ledger
            .record(
                TransferRecord::new(
                    TransferId::new("nitrogen").unwrap(),
                    reservoir("gas"),
                    reservoir("cloud"),
                    nitrogen.clone(),
                    TransferValue::Scalar { value_si: 3.0 },
                    None,
                    1,
                    2,
                    "chemistry@1",
                )
                .unwrap(),
            )
            .unwrap();
        assert_eq!(
            ledger.net_change(&reservoir("cloud"), &nitrogen, None),
            Ok(TransferValue::Scalar { value_si: 3.0 })
        );
        assert_eq!(
            ledger.net_change(
                &reservoir("cloud"),
                &ConservedQuantity::SpeciesAmount {
                    species_id: "O2".into()
                },
                None
            ),
            Ok(TransferValue::Scalar { value_si: 0.0 })
        );
    }
}
