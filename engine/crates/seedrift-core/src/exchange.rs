//! Typed, exactly-once records for conservative transfers between physical reservoirs.
//!
//! This is an accounting contract, not a field solver or a complete thermodynamic
//! ledger. Quantities are expressed in SI units. Vector transfers require an
//! explicit coordinate frame; scalar transfers do not. The caller owns the
//! physical derivation of each transfer and must supply a stable transfer ID
//! and model/version provenance.

use std::collections::HashSet;

use crate::{identity::CoordinateFrameId, math::Vec3d, provenance::EvidenceRef};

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

    fn with_scope(value: impl Into<String>, scope: ReservoirScope) -> Result<Self, ExchangeError> {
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
    fn is_finite(self) -> bool {
        match self {
            Self::Scalar { value_si } => value_si.is_finite(),
            Self::Vector { value_si } => value_si.is_finite(),
        }
    }

    fn same_shape(self, other: Self) -> bool {
        matches!(
            (self, other),
            (Self::Scalar { .. }, Self::Scalar { .. }) | (Self::Vector { .. }, Self::Vector { .. })
        )
    }

    fn componentwise_between(self, lower: Self, upper: Self) -> bool {
        match (self, lower, upper) {
            (
                Self::Scalar { value_si: value },
                Self::Scalar { value_si: lower },
                Self::Scalar { value_si: upper },
            ) => value >= lower && value <= upper,
            (
                Self::Vector { value_si: value },
                Self::Vector { value_si: lower },
                Self::Vector { value_si: upper },
            ) => {
                value.x >= lower.x
                    && value.x <= upper.x
                    && value.y >= lower.y
                    && value.y <= upper.y
                    && value.z >= lower.z
                    && value.z <= upper.z
            }
            _ => false,
        }
    }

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

/// Non-negative uncertainty magnitude in the same SI unit as a transfer.
///
/// Vector magnitudes are componentwise marginal standard uncertainties in the
/// transfer's coordinate frame. They do not encode cross-component covariance.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum TransferUncertaintyMagnitude {
    Scalar { value_si: f64 },
    Vector { value_si: Vec3d },
}

impl TransferUncertaintyMagnitude {
    fn validate(self) -> Result<Self, ExchangeError> {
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
            _ => Err(ExchangeError::InvalidUncertaintyMagnitude),
        }
    }

    fn matches(self, value: TransferValue) -> bool {
        matches!(
            (self, value),
            (Self::Scalar { .. }, TransferValue::Scalar { .. })
                | (Self::Vector { .. }, TransferValue::Vector { .. })
        )
    }
}

/// One uncertainty channel attached to a transfer.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum TransferUncertaintyEstimate {
    /// The transfer amount is exact under the cited definition.
    ExactByDefinition,
    /// One-standard-uncertainty magnitude in the transfer's SI unit.
    StandardUncertainty { sigma: TransferUncertaintyMagnitude },
    /// Documented componentwise bounds; not necessarily a confidence interval.
    Interval {
        lower: TransferValue,
        upper: TransferValue,
    },
    /// An uncertainty estimate is not available.
    Unknown,
    /// This source of uncertainty does not apply to the transfer.
    NotApplicable,
}

/// An uncertainty estimate with the evidence supporting it.
///
/// Stated estimates require an evidence reference. Unknown and not-applicable
/// channels must not carry a misleading source reference.
#[derive(Clone, Debug, PartialEq)]
pub struct TransferUncertaintyComponent {
    estimate: TransferUncertaintyEstimate,
    evidence: Option<EvidenceRef>,
}

impl TransferUncertaintyComponent {
    pub fn new(
        estimate: TransferUncertaintyEstimate,
        evidence: Option<EvidenceRef>,
    ) -> Result<Self, ExchangeError> {
        match estimate {
            TransferUncertaintyEstimate::ExactByDefinition
            | TransferUncertaintyEstimate::StandardUncertainty { .. }
            | TransferUncertaintyEstimate::Interval { .. } => {
                let reference = evidence
                    .as_ref()
                    .ok_or(ExchangeError::MissingUncertaintyEvidence)?;
                if reference.source_uri.trim().is_empty()
                    || reference.source_version.trim().is_empty()
                    || reference.record_locator.trim().is_empty()
                {
                    return Err(ExchangeError::InvalidUncertaintyEvidence);
                }
            }
            TransferUncertaintyEstimate::Unknown | TransferUncertaintyEstimate::NotApplicable => {
                if evidence.is_some() {
                    return Err(ExchangeError::UnexpectedUncertaintyEvidence);
                }
            }
        }

        if let TransferUncertaintyEstimate::StandardUncertainty { sigma } = estimate {
            sigma.validate()?;
        }
        if let TransferUncertaintyEstimate::Interval { lower, upper } = estimate {
            if !lower.is_finite()
                || !upper.is_finite()
                || !lower.same_shape(upper)
                || !lower.componentwise_between(lower, upper)
                || matches!(lower, TransferValue::Scalar { value_si } if value_si < 0.0)
            {
                return Err(ExchangeError::InvalidUncertaintyInterval);
            }
        }

        Ok(Self { estimate, evidence })
    }

    pub fn unknown() -> Self {
        Self {
            estimate: TransferUncertaintyEstimate::Unknown,
            evidence: None,
        }
    }

    pub fn not_applicable() -> Self {
        Self {
            estimate: TransferUncertaintyEstimate::NotApplicable,
            evidence: None,
        }
    }

    pub const fn estimate(&self) -> TransferUncertaintyEstimate {
        self.estimate
    }

    pub fn evidence(&self) -> Option<&EvidenceRef> {
        self.evidence.as_ref()
    }

    fn validate_for(&self, amount: TransferValue) -> Result<(), ExchangeError> {
        match self.estimate {
            TransferUncertaintyEstimate::ExactByDefinition
            | TransferUncertaintyEstimate::Unknown
            | TransferUncertaintyEstimate::NotApplicable => Ok(()),
            TransferUncertaintyEstimate::StandardUncertainty { sigma } => {
                if sigma.matches(amount) {
                    Ok(())
                } else {
                    Err(ExchangeError::UncertaintyShapeMismatch)
                }
            }
            TransferUncertaintyEstimate::Interval { lower, upper } => {
                if !amount.same_shape(lower) || !amount.same_shape(upper) {
                    return Err(ExchangeError::UncertaintyShapeMismatch);
                }
                if !amount.componentwise_between(lower, upper) {
                    return Err(ExchangeError::NominalOutsideUncertaintyInterval);
                }
                Ok(())
            }
        }
    }
}

/// Independent uncertainty channels for a transfer.
///
/// The channels remain separate. No root-sum-square, independence assumption,
/// covariance construction, or numerical-residual bookkeeping is performed.
#[derive(Clone, Debug, PartialEq)]
pub struct TransferUncertaintyMetadata {
    measurement: TransferUncertaintyComponent,
    parameter: TransferUncertaintyComponent,
    model_form: TransferUncertaintyComponent,
    numerical: TransferUncertaintyComponent,
}

impl TransferUncertaintyMetadata {
    pub fn new(
        measurement: TransferUncertaintyComponent,
        parameter: TransferUncertaintyComponent,
        model_form: TransferUncertaintyComponent,
        numerical: TransferUncertaintyComponent,
    ) -> Self {
        Self {
            measurement,
            parameter,
            model_form,
            numerical,
        }
    }

    /// Explicitly marks all uncertainty channels unknown.
    pub fn unknown() -> Self {
        Self {
            measurement: TransferUncertaintyComponent::unknown(),
            parameter: TransferUncertaintyComponent::unknown(),
            model_form: TransferUncertaintyComponent::unknown(),
            numerical: TransferUncertaintyComponent::unknown(),
        }
    }

    pub fn measurement(&self) -> &TransferUncertaintyComponent {
        &self.measurement
    }

    pub fn parameter(&self) -> &TransferUncertaintyComponent {
        &self.parameter
    }

    pub fn model_form(&self) -> &TransferUncertaintyComponent {
        &self.model_form
    }

    pub fn numerical(&self) -> &TransferUncertaintyComponent {
        &self.numerical
    }

    fn validate_for(&self, amount: TransferValue) -> Result<(), ExchangeError> {
        self.measurement.validate_for(amount)?;
        self.parameter.validate_for(amount)?;
        self.model_form.validate_for(amount)?;
        self.numerical.validate_for(amount)
    }
}

impl Default for TransferUncertaintyMetadata {
    fn default() -> Self {
        Self::unknown()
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
    uncertainty: TransferUncertaintyMetadata,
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
        Self::new_with_uncertainty(
            id,
            source,
            destination,
            quantity,
            amount,
            frame,
            start_tick,
            end_tick,
            model_provenance,
            TransferUncertaintyMetadata::unknown(),
        )
    }

    /// Constructs a transfer with separately evidenced uncertainty channels.
    #[allow(clippy::too_many_arguments)]
    pub fn new_with_uncertainty(
        id: TransferId,
        source: ReservoirId,
        destination: ReservoirId,
        quantity: ConservedQuantity,
        amount: TransferValue,
        frame: Option<CoordinateFrameId>,
        start_tick: u64,
        end_tick: u64,
        model_provenance: impl Into<String>,
        uncertainty: TransferUncertaintyMetadata,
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
        uncertainty.validate_for(amount)?;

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
            uncertainty,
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
    pub fn uncertainty(&self) -> &TransferUncertaintyMetadata {
        &self.uncertainty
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
    EmptyTransaction,
    CapacityReservationFailed,
    InvalidUncertaintyMagnitude,
    InvalidUncertaintyInterval,
    UncertaintyShapeMismatch,
    NominalOutsideUncertaintyInterval,
    MissingUncertaintyEvidence,
    UnexpectedUncertaintyEvidence,
    InvalidUncertaintyEvidence,
}

/// Append-only in-memory transfer ledger with duplicate-event rejection.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct ConservationLedger {
    transfers: Vec<TransferRecord>,
    transfer_ids: HashSet<TransferId>,
}

/// A staged batch of transfer records targeting one conservation ledger.
///
/// Staging does not mutate the ledger. A successful commit appends the entire
/// batch after duplicate checks and capacity reservations succeed. Dropping an
/// uncommitted transaction discards its staged records. This is an in-memory
/// ledger transaction only; callers must not mutate physical state until the
/// transfer batch has committed successfully.
#[derive(Debug)]
pub struct ConservationTransaction<'a> {
    ledger: &'a mut ConservationLedger,
    staged_transfers: Vec<TransferRecord>,
    staged_ids: HashSet<TransferId>,
    failure: Option<ExchangeError>,
}

impl ConservationTransaction<'_> {
    /// Stages one already-validated transfer without changing the ledger.
    ///
    /// A duplicate event poisons the transaction. Even if the caller ignores
    /// this error, commit will fail and none of the batch will be recorded.
    pub fn stage(&mut self, transfer: TransferRecord) -> Result<(), ExchangeError> {
        if let Some(error) = self.failure {
            return Err(error);
        }

        let id = transfer.id().clone();
        if self.ledger.transfer_ids.contains(&id) || self.staged_ids.contains(&id) {
            self.failure = Some(ExchangeError::DuplicateTransfer);
            return Err(ExchangeError::DuplicateTransfer);
        }

        if self.staged_transfers.try_reserve(1).is_err() || self.staged_ids.try_reserve(1).is_err()
        {
            self.failure = Some(ExchangeError::CapacityReservationFailed);
            return Err(ExchangeError::CapacityReservationFailed);
        }

        self.staged_ids.insert(id);
        self.staged_transfers.push(transfer);
        Ok(())
    }

    /// Appends every staged transfer, or appends none of them.
    pub fn commit(mut self) -> Result<(), ExchangeError> {
        if let Some(error) = self.failure {
            return Err(error);
        }
        if self.staged_transfers.is_empty() {
            return Err(ExchangeError::EmptyTransaction);
        }

        // Reserve both backing stores before making any semantic mutation.
        // If either reservation fails, dropping self leaves ledger contents
        // and event identities unchanged.
        if self
            .ledger
            .transfers
            .try_reserve(self.staged_transfers.len())
            .is_err()
            || self
                .ledger
                .transfer_ids
                .try_reserve(self.staged_ids.len())
                .is_err()
        {
            return Err(ExchangeError::CapacityReservationFailed);
        }

        self.ledger.transfer_ids.extend(self.staged_ids.drain());
        self.ledger.transfers.append(&mut self.staged_transfers);
        Ok(())
    }

    /// Number of records currently staged in this transaction.
    pub fn staged_len(&self) -> usize {
        self.staged_transfers.len()
    }

    pub fn is_empty(&self) -> bool {
        self.staged_transfers.is_empty()
    }
}

impl ConservationLedger {
    pub fn new() -> Self {
        Self::default()
    }

    /// Starts an all-or-nothing batch of transfer records.
    pub fn begin_transaction(&mut self) -> ConservationTransaction<'_> {
        ConservationTransaction {
            ledger: self,
            staged_transfers: Vec::new(),
            staged_ids: HashSet::new(),
            failure: None,
        }
    }

    /// Records one event through the same transactional exact-once path.
    pub fn record(&mut self, transfer: TransferRecord) -> Result<(), ExchangeError> {
        let mut transaction = self.begin_transaction();
        transaction.stage(transfer)?;
        transaction.commit()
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
    fn transaction_commits_a_complete_batch_and_preserves_internal_balance() {
        let mut ledger = ConservationLedger::new();
        let mut transaction = ledger.begin_transaction();
        transaction
            .stage(scalar_transfer("batch-1", "gas", "star", 2.0))
            .unwrap();
        transaction
            .stage(scalar_transfer("batch-2", "star", "disk", 0.5))
            .unwrap();

        assert_eq!(transaction.staged_len(), 2);
        assert!(!transaction.is_empty());
        assert_eq!(transaction.staged_len(), 2);
        transaction.commit().unwrap();

        assert_eq!(ledger.transfers().len(), 2);
        assert_eq!(
            ledger.net_change_across(
                &[reservoir("gas"), reservoir("star"), reservoir("disk")],
                &ConservedQuantity::Mass,
                None,
            ),
            Ok(TransferValue::Scalar { value_si: 0.0 })
        );
    }

    #[test]
    fn dropping_uncommitted_transaction_leaves_ledger_unchanged() {
        let mut ledger = ConservationLedger::new();
        {
            let mut transaction = ledger.begin_transaction();
            transaction
                .stage(scalar_transfer("dropped-1", "gas", "star", 3.0))
                .unwrap();
            transaction
                .stage(scalar_transfer("dropped-2", "gas", "disk", 1.0))
                .unwrap();
        }

        assert!(ledger.transfers().is_empty());
        assert_eq!(
            ledger.net_change(&reservoir("gas"), &ConservedQuantity::Mass, None),
            Ok(TransferValue::Scalar { value_si: 0.0 })
        );
        // A dropped staged ID is not reserved permanently and can be committed later.
        ledger
            .record(scalar_transfer("dropped-1", "gas", "star", 3.0))
            .unwrap();
        assert_eq!(ledger.transfers().len(), 1);
    }

    #[test]
    fn duplicate_against_committed_ledger_poisons_entire_batch() {
        let mut ledger = ConservationLedger::new();
        ledger
            .record(scalar_transfer("already-committed", "gas", "star", 1.0))
            .unwrap();

        let mut transaction = ledger.begin_transaction();
        transaction
            .stage(scalar_transfer("new-before-error", "gas", "disk", 2.0))
            .unwrap();
        assert_eq!(
            transaction.stage(scalar_transfer("already-committed", "gas", "disk", 9.0)),
            Err(ExchangeError::DuplicateTransfer)
        );
        // Ignoring the stage error cannot accidentally commit the earlier item.
        assert_eq!(transaction.commit(), Err(ExchangeError::DuplicateTransfer));
        assert_eq!(ledger.transfers().len(), 1);
        assert_eq!(
            ledger.net_change(&reservoir("disk"), &ConservedQuantity::Mass, None),
            Ok(TransferValue::Scalar { value_si: 0.0 })
        );
    }

    #[test]
    fn duplicate_inside_batch_poisons_transaction_and_commits_nothing() {
        let mut ledger = ConservationLedger::new();
        let first = scalar_transfer("same-staged-id", "gas", "star", 1.0);
        let mut transaction = ledger.begin_transaction();
        transaction.stage(first.clone()).unwrap();
        assert_eq!(
            transaction.stage(first),
            Err(ExchangeError::DuplicateTransfer)
        );
        assert_eq!(transaction.commit(), Err(ExchangeError::DuplicateTransfer));
        assert!(ledger.transfers().is_empty());
    }

    #[test]
    fn empty_transaction_cannot_commit() {
        let mut ledger = ConservationLedger::new();
        assert_eq!(
            ledger.begin_transaction().commit(),
            Err(ExchangeError::EmptyTransaction)
        );
        assert!(ledger.transfers().is_empty());
    }

    fn uncertainty_evidence(locator: &str) -> EvidenceRef {
        EvidenceRef::new(
            "https://example.invalid/transfer-uncertainty",
            "test-evidence-v1",
            locator,
            None,
        )
        .unwrap()
    }

    fn component(
        estimate: TransferUncertaintyEstimate,
        locator: &str,
    ) -> TransferUncertaintyComponent {
        TransferUncertaintyComponent::new(estimate, Some(uncertainty_evidence(locator))).unwrap()
    }

    #[test]
    fn legacy_constructor_marks_all_uncertainty_channels_unknown() {
        let transfer = scalar_transfer("legacy-unknown", "gas", "star", 1.0);
        assert_eq!(
            transfer.uncertainty().measurement().estimate(),
            TransferUncertaintyEstimate::Unknown
        );
        assert_eq!(
            transfer.uncertainty().parameter().estimate(),
            TransferUncertaintyEstimate::Unknown
        );
        assert_eq!(
            transfer.uncertainty().model_form().estimate(),
            TransferUncertaintyEstimate::Unknown
        );
        assert_eq!(
            transfer.uncertainty().numerical().estimate(),
            TransferUncertaintyEstimate::Unknown
        );
    }

    #[test]
    fn scalar_transfer_keeps_all_four_evidenced_uncertainty_channels_separate() {
        let uncertainty = TransferUncertaintyMetadata::new(
            component(
                TransferUncertaintyEstimate::StandardUncertainty {
                    sigma: TransferUncertaintyMagnitude::Scalar { value_si: 0.05 },
                },
                "measurement",
            ),
            component(
                TransferUncertaintyEstimate::StandardUncertainty {
                    sigma: TransferUncertaintyMagnitude::Scalar { value_si: 0.02 },
                },
                "parameter",
            ),
            component(
                TransferUncertaintyEstimate::Interval {
                    lower: TransferValue::Scalar { value_si: 1.8 },
                    upper: TransferValue::Scalar { value_si: 2.2 },
                },
                "model-form",
            ),
            component(
                TransferUncertaintyEstimate::StandardUncertainty {
                    sigma: TransferUncertaintyMagnitude::Scalar { value_si: 0.001 },
                },
                "numerical",
            ),
        );
        let transfer = TransferRecord::new_with_uncertainty(
            TransferId::new("uncertainty-scalar").unwrap(),
            reservoir("gas"),
            reservoir("star"),
            ConservedQuantity::Mass,
            TransferValue::Scalar { value_si: 2.0 },
            None,
            0,
            1,
            "mass-transfer-model@1",
            uncertainty,
        )
        .unwrap();

        assert_eq!(
            transfer.uncertainty().measurement().estimate(),
            TransferUncertaintyEstimate::StandardUncertainty {
                sigma: TransferUncertaintyMagnitude::Scalar { value_si: 0.05 }
            }
        );
        assert_eq!(
            transfer.uncertainty().parameter().estimate(),
            TransferUncertaintyEstimate::StandardUncertainty {
                sigma: TransferUncertaintyMagnitude::Scalar { value_si: 0.02 }
            }
        );
        assert_eq!(
            transfer.uncertainty().model_form().estimate(),
            TransferUncertaintyEstimate::Interval {
                lower: TransferValue::Scalar { value_si: 1.8 },
                upper: TransferValue::Scalar { value_si: 2.2 },
            }
        );
        assert_eq!(
            transfer.uncertainty().numerical().estimate(),
            TransferUncertaintyEstimate::StandardUncertainty {
                sigma: TransferUncertaintyMagnitude::Scalar { value_si: 0.001 }
            }
        );
        assert!(transfer.uncertainty().measurement().evidence().is_some());
    }

    #[test]
    fn stated_uncertainty_requires_evidence_and_unknown_channels_reject_evidence() {
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::StandardUncertainty {
                    sigma: TransferUncertaintyMagnitude::Scalar { value_si: 0.1 },
                },
                None,
            ),
            Err(ExchangeError::MissingUncertaintyEvidence)
        );
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::Unknown,
                Some(uncertainty_evidence("not-an-estimate")),
            ),
            Err(ExchangeError::UnexpectedUncertaintyEvidence)
        );
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::NotApplicable,
                Some(uncertainty_evidence("not-applicable")),
            ),
            Err(ExchangeError::UnexpectedUncertaintyEvidence)
        );
        let invalid_evidence = EvidenceRef {
            source_uri: " ".to_owned(),
            source_version: "v1".to_owned(),
            record_locator: "record".to_owned(),
            content_hash: None,
        };
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::ExactByDefinition,
                Some(invalid_evidence),
            ),
            Err(ExchangeError::InvalidUncertaintyEvidence)
        );
    }

    #[test]
    fn standard_uncertainty_rejects_invalid_and_mismatched_magnitudes() {
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::StandardUncertainty {
                    sigma: TransferUncertaintyMagnitude::Scalar { value_si: -0.1 },
                },
                Some(uncertainty_evidence("negative-sigma")),
            ),
            Err(ExchangeError::InvalidUncertaintyMagnitude)
        );
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::StandardUncertainty {
                    sigma: TransferUncertaintyMagnitude::Vector {
                        value_si: Vec3d::new(0.1, -0.2, 0.3),
                    },
                },
                Some(uncertainty_evidence("negative-vector-sigma")),
            ),
            Err(ExchangeError::InvalidUncertaintyMagnitude)
        );
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::StandardUncertainty {
                    sigma: TransferUncertaintyMagnitude::Scalar { value_si: f64::NAN },
                },
                Some(uncertainty_evidence("nan-sigma")),
            ),
            Err(ExchangeError::InvalidUncertaintyMagnitude)
        );

        let vector_sigma = component(
            TransferUncertaintyEstimate::StandardUncertainty {
                sigma: TransferUncertaintyMagnitude::Vector {
                    value_si: Vec3d::new(0.1, 0.2, 0.3),
                },
            },
            "vector-sigma",
        );
        let metadata = TransferUncertaintyMetadata::new(
            vector_sigma,
            TransferUncertaintyComponent::unknown(),
            TransferUncertaintyComponent::unknown(),
            TransferUncertaintyComponent::not_applicable(),
        );
        assert_eq!(
            TransferRecord::new_with_uncertainty(
                TransferId::new("vector-sigma-mismatch").unwrap(),
                reservoir("a"),
                reservoir("b"),
                ConservedQuantity::Mass,
                TransferValue::Scalar { value_si: 1.0 },
                None,
                0,
                1,
                "vector-transfer@1",
                metadata,
            ),
            Err(ExchangeError::UncertaintyShapeMismatch)
        );
    }

    #[test]
    fn interval_uncertainty_rejects_bad_bounds_shape_and_nominal_outside() {
        let evidence = || Some(uncertainty_evidence("interval"));
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::Interval {
                    lower: TransferValue::Scalar { value_si: 2.0 },
                    upper: TransferValue::Scalar { value_si: 1.0 },
                },
                evidence(),
            ),
            Err(ExchangeError::InvalidUncertaintyInterval)
        );
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::Interval {
                    lower: TransferValue::Scalar { value_si: 0.5 },
                    upper: TransferValue::Vector {
                        value_si: Vec3d::new(1.5, 1.5, 1.5)
                    },
                },
                evidence(),
            ),
            Err(ExchangeError::InvalidUncertaintyInterval)
        );
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::Interval {
                    lower: TransferValue::Scalar { value_si: 1.5 },
                    upper: TransferValue::Scalar { value_si: 2.5 },
                },
                evidence(),
            )
            .unwrap()
            .validate_for(TransferValue::Scalar { value_si: 3.0 }),
            Err(ExchangeError::NominalOutsideUncertaintyInterval)
        );
        assert_eq!(
            TransferUncertaintyComponent::new(
                TransferUncertaintyEstimate::Interval {
                    lower: TransferValue::Scalar { value_si: 1.5 },
                    upper: TransferValue::Scalar { value_si: 2.5 },
                },
                evidence(),
            )
            .unwrap()
            .validate_for(TransferValue::Vector {
                value_si: Vec3d::new(2.0, 2.0, 2.0),
            }),
            Err(ExchangeError::UncertaintyShapeMismatch)
        );
    }

    #[test]
    fn vector_uncertainty_is_componentwise_and_inherits_the_transfer_frame() {
        let frame = CoordinateFrameId::new(23);
        let uncertainty = TransferUncertaintyMetadata::new(
            component(
                TransferUncertaintyEstimate::StandardUncertainty {
                    sigma: TransferUncertaintyMagnitude::Vector {
                        value_si: Vec3d::new(0.1, 0.2, 0.3),
                    },
                },
                "vector-measurement",
            ),
            TransferUncertaintyComponent::unknown(),
            component(
                TransferUncertaintyEstimate::Interval {
                    lower: TransferValue::Vector {
                        value_si: Vec3d::new(0.8, -2.2, 2.7),
                    },
                    upper: TransferValue::Vector {
                        value_si: Vec3d::new(1.2, -1.8, 3.3),
                    },
                },
                "vector-model-range",
            ),
            TransferUncertaintyComponent::unknown(),
        );
        let transfer = TransferRecord::new_with_uncertainty(
            TransferId::new("vector-uncertainty").unwrap(),
            reservoir("body-a"),
            reservoir("body-b"),
            ConservedQuantity::LinearMomentum,
            TransferValue::Vector {
                value_si: Vec3d::new(1.0, -2.0, 3.0),
            },
            Some(frame),
            1,
            2,
            "momentum-transfer@1",
            uncertainty,
        )
        .unwrap();

        assert_eq!(transfer.frame(), Some(frame));
        assert_eq!(
            transfer.uncertainty().measurement().estimate(),
            TransferUncertaintyEstimate::StandardUncertainty {
                sigma: TransferUncertaintyMagnitude::Vector {
                    value_si: Vec3d::new(0.1, 0.2, 0.3),
                }
            }
        );
        assert_eq!(
            transfer.uncertainty().model_form().estimate(),
            TransferUncertaintyEstimate::Interval {
                lower: TransferValue::Vector {
                    value_si: Vec3d::new(0.8, -2.2, 2.7),
                },
                upper: TransferValue::Vector {
                    value_si: Vec3d::new(1.2, -1.8, 3.3),
                },
            }
        );
    }

    #[test]
    fn ledger_write_preserves_transfer_uncertainty_metadata() {
        let metadata = TransferUncertaintyMetadata::new(
            component(
                TransferUncertaintyEstimate::StandardUncertainty {
                    sigma: TransferUncertaintyMagnitude::Scalar { value_si: 0.1 },
                },
                "ledger-measurement",
            ),
            TransferUncertaintyComponent::unknown(),
            TransferUncertaintyComponent::unknown(),
            TransferUncertaintyComponent::unknown(),
        );
        let transfer = TransferRecord::new_with_uncertainty(
            TransferId::new("metadata-preservation").unwrap(),
            reservoir("gas"),
            reservoir("star"),
            ConservedQuantity::Mass,
            TransferValue::Scalar { value_si: 1.0 },
            None,
            0,
            1,
            "mass-transfer@1",
            metadata,
        )
        .unwrap();
        let expected = transfer.uncertainty().clone();
        let mut ledger = ConservationLedger::new();
        ledger.record(transfer).unwrap();
        assert_eq!(ledger.transfers()[0].uncertainty(), &expected);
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
            ledger.net_change_for_scope(ReservoirScope::Internal, &ConservedQuantity::Mass, None),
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
            ledger.net_change_across(&[same.clone(), same], &ConservedQuantity::Mass, None),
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
