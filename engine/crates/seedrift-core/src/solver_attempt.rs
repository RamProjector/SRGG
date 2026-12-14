//! Immutable solver-attempt records, separate from authoritative state mutation.
//!
//! This module records a solver's declared outcome against a versioned physical
//! model, input state revision, and physical time interval. It does not execute
//! the solver, commit state, roll back state, or decide acceptance thresholds.

use std::collections::HashSet;

use crate::{
    conservation_diagnostics::ConservationTimeIntervalSeconds,
    model_manifest::{PhysicalModelManifest, SolverIdentity},
};

/// Stable identity for one simulation run.
#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub struct SolverRunId(String);

impl SolverRunId {
    pub fn new(value: impl Into<String>) -> Result<Self, SolverAttemptError> {
        let value = value.into();
        if value.trim().is_empty() {
            return Err(SolverAttemptError::MissingIdentityOrDescription);
        }
        Ok(Self(value))
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }
}

/// Stable identity for one attempt within a simulation run.
#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub struct SolverAttemptId(String);

impl SolverAttemptId {
    pub fn new(value: impl Into<String>) -> Result<Self, SolverAttemptError> {
        let value = value.into();
        if value.trim().is_empty() {
            return Err(SolverAttemptError::MissingIdentityOrDescription);
        }
        Ok(Self(value))
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }
}

/// Monotonic caller-owned revision of the authoritative input/output state.
#[derive(Clone, Copy, Debug, Eq, Hash, Ord, PartialEq, PartialOrd)]
pub struct StateRevision(u64);

impl StateRevision {
    pub const fn new(value: u64) -> Self {
        Self(value)
    }

    pub const fn get(self) -> u64 {
        self.0
    }
}

/// Typed class for a solver attempt that cannot be accepted at the requested
/// fidelity. Domain-specific numerical evidence remains in its own diagnostics.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum SolverFailureKind {
    TimeStepRejected,
    LinearConvergenceFailure,
    NonlinearConvergenceFailure,
    PhysicalAdmissibilityViolation,
    ConservationFailure,
    InvalidModelRegime,
    MissingInput,
    ExpiredInput,
    ResourceBudgetExhausted,
    UnresolvedUncertainty,
}

/// Structured failure classification plus non-empty explanation and evidence
/// locators. Numerical values and detailed residuals belong in their own typed
/// solver/conservation diagnostics; this type does not flatten them into prose.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct SolverFailure {
    kind: SolverFailureKind,
    code: String,
    description: String,
    evidence_ids: Vec<String>,
}

impl SolverFailure {
    pub fn new(
        kind: SolverFailureKind,
        code: impl Into<String>,
        description: impl Into<String>,
        evidence_ids: Vec<String>,
    ) -> Result<Self, SolverAttemptError> {
        let code = code.into();
        let description = description.into();
        if code.trim().is_empty() || description.trim().is_empty() {
            return Err(SolverAttemptError::MissingIdentityOrDescription);
        }
        for (index, evidence_id) in evidence_ids.iter().enumerate() {
            if evidence_id.trim().is_empty() {
                return Err(SolverAttemptError::MissingIdentityOrDescription);
            }
            if evidence_ids[..index].contains(evidence_id) {
                return Err(SolverAttemptError::DuplicateEvidenceId);
            }
        }
        Ok(Self {
            kind,
            code,
            description,
            evidence_ids,
        })
    }

    pub const fn kind(&self) -> SolverFailureKind {
        self.kind
    }

    pub fn code(&self) -> &str {
        &self.code
    }

    pub fn description(&self) -> &str {
        &self.description
    }

    pub fn evidence_ids(&self) -> &[String] {
        &self.evidence_ids
    }
}

/// Declared result of one solver attempt.
///
/// Accepted and degraded outcomes must point at a newer output-state revision.
/// Rejected attempts have no output revision: the caller must not treat a
/// tentative solver state as authoritative merely because an attempt ran.
#[derive(Clone, Debug, Eq, PartialEq)]
pub enum SolverAttemptOutcome {
    Accepted {
        output_state_revision: StateRevision,
    },
    AcceptedDegraded {
        output_state_revision: StateRevision,
        fidelity_declaration_id: String,
        reason: String,
    },
    Rejected {
        failure: SolverFailure,
    },
}

impl SolverAttemptOutcome {
    pub const fn output_state_revision(&self) -> Option<StateRevision> {
        match self {
            Self::Accepted {
                output_state_revision,
            }
            | Self::AcceptedDegraded {
                output_state_revision,
                ..
            } => Some(*output_state_revision),
            Self::Rejected { .. } => None,
        }
    }
}

/// Immutable provenance record for one attempted solver interval.
#[derive(Clone, Debug, PartialEq)]
pub struct SolverAttemptRecord {
    run_id: SolverRunId,
    attempt_id: SolverAttemptId,
    attempt_index: u64,
    model_manifest_id: String,
    solver_identity: SolverIdentity,
    input_state_revision: StateRevision,
    time_interval: ConservationTimeIntervalSeconds,
    outcome: SolverAttemptOutcome,
}

impl SolverAttemptRecord {
    #[allow(clippy::too_many_arguments)]
    pub fn new(
        run_id: SolverRunId,
        attempt_id: SolverAttemptId,
        attempt_index: u64,
        model: &PhysicalModelManifest,
        input_state_revision: StateRevision,
        time_interval: ConservationTimeIntervalSeconds,
        outcome: SolverAttemptOutcome,
    ) -> Result<Self, SolverAttemptError> {
        if attempt_index == 0 {
            return Err(SolverAttemptError::InvalidAttemptIndex);
        }

        match &outcome {
            SolverAttemptOutcome::Accepted {
                output_state_revision,
            } => {
                if *output_state_revision <= input_state_revision {
                    return Err(SolverAttemptError::InvalidStateRevisionTransition);
                }
            }
            SolverAttemptOutcome::AcceptedDegraded {
                output_state_revision,
                fidelity_declaration_id,
                reason,
            } => {
                if *output_state_revision <= input_state_revision {
                    return Err(SolverAttemptError::InvalidStateRevisionTransition);
                }
                if fidelity_declaration_id.trim().is_empty() || reason.trim().is_empty() {
                    return Err(SolverAttemptError::InvalidDegradationDeclaration);
                }
            }
            SolverAttemptOutcome::Rejected { .. } => {}
        }

        Ok(Self {
            run_id,
            attempt_id,
            attempt_index,
            model_manifest_id: model.versioned_identifier(),
            solver_identity: model.solver().clone(),
            input_state_revision,
            time_interval,
            outcome,
        })
    }

    pub fn run_id(&self) -> &SolverRunId {
        &self.run_id
    }

    pub fn attempt_id(&self) -> &SolverAttemptId {
        &self.attempt_id
    }

    pub const fn attempt_index(&self) -> u64 {
        self.attempt_index
    }

    pub fn model_manifest_id(&self) -> &str {
        &self.model_manifest_id
    }

    pub fn solver_identity(&self) -> &SolverIdentity {
        &self.solver_identity
    }

    pub const fn input_state_revision(&self) -> StateRevision {
        self.input_state_revision
    }

    pub const fn output_state_revision(&self) -> Option<StateRevision> {
        self.outcome.output_state_revision()
    }

    pub const fn time_interval(&self) -> ConservationTimeIntervalSeconds {
        self.time_interval
    }

    pub fn outcome(&self) -> &SolverAttemptOutcome {
        &self.outcome
    }
}

/// Append-only in-memory record of solver attempts.
///
/// It enforces unique attempt IDs and unique (run ID, attempt index) pairs.
/// It does not mutate or version the authoritative simulation state.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct SolverAttemptLedger {
    attempts: Vec<SolverAttemptRecord>,
    attempt_ids: HashSet<SolverAttemptId>,
    run_attempt_indexes: HashSet<(SolverRunId, u64)>,
}

impl SolverAttemptLedger {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn record(&mut self, attempt: SolverAttemptRecord) -> Result<(), SolverAttemptError> {
        self.record_batch(vec![attempt])
    }

    /// Records a batch atomically with respect to duplicate-ID and capacity
    /// validation. Distinct retry indexes may refer to the same physical interval.
    pub fn record_batch(
        &mut self,
        attempts: Vec<SolverAttemptRecord>,
    ) -> Result<(), SolverAttemptError> {
        if attempts.is_empty() {
            return Err(SolverAttemptError::EmptyBatch);
        }

        let mut staged_ids = HashSet::new();
        let mut staged_run_indexes = HashSet::new();
        staged_ids
            .try_reserve(attempts.len())
            .map_err(|_| SolverAttemptError::CapacityReservationFailed)?;
        staged_run_indexes
            .try_reserve(attempts.len())
            .map_err(|_| SolverAttemptError::CapacityReservationFailed)?;

        for attempt in &attempts {
            let id = attempt.attempt_id().clone();
            let run_index = (attempt.run_id().clone(), attempt.attempt_index());
            if self.attempt_ids.contains(&id) || !staged_ids.insert(id) {
                return Err(SolverAttemptError::DuplicateAttemptId);
            }
            if self.run_attempt_indexes.contains(&run_index)
                || !staged_run_indexes.insert(run_index)
            {
                return Err(SolverAttemptError::DuplicateRunAttemptIndex);
            }
        }

        self.attempts
            .try_reserve(attempts.len())
            .map_err(|_| SolverAttemptError::CapacityReservationFailed)?;
        self.attempt_ids
            .try_reserve(staged_ids.len())
            .map_err(|_| SolverAttemptError::CapacityReservationFailed)?;
        self.run_attempt_indexes
            .try_reserve(staged_run_indexes.len())
            .map_err(|_| SolverAttemptError::CapacityReservationFailed)?;

        for attempt in attempts {
            self.attempt_ids.insert(attempt.attempt_id().clone());
            self.run_attempt_indexes
                .insert((attempt.run_id().clone(), attempt.attempt_index()));
            self.attempts.push(attempt);
        }
        Ok(())
    }

    pub fn attempts(&self) -> &[SolverAttemptRecord] {
        &self.attempts
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum SolverAttemptError {
    MissingIdentityOrDescription,
    DuplicateEvidenceId,
    InvalidAttemptIndex,
    InvalidStateRevisionTransition,
    InvalidDegradationDeclaration,
    DuplicateAttemptId,
    DuplicateRunAttemptIndex,
    EmptyBatch,
    CapacityReservationFailed,
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        exchange::ConservedQuantity,
        model_manifest::{EquationSpec, ParameterRequirement, TimeStepPolicy},
        provenance::{DomainAxis, MultiValidityDomain, ValidityDomain},
    };

    fn manifest() -> PhysicalModelManifest {
        let validity_domain = MultiValidityDomain::new(vec![DomainAxis::new(
            "separation",
            "m",
            ValidityDomain::new(1.0, 10.0, 0.1).unwrap(),
        )
        .unwrap()])
        .unwrap();
        let solver = SolverIdentity::new(
            "two-body-vv",
            1,
            "velocity-verlet",
            TimeStepPolicy::Fixed,
            Some(2),
        )
        .unwrap();
        PhysicalModelManifest::new(
            "newtonian-two-body",
            1,
            "Newtonian two-body point-mass model",
            vec![EquationSpec::new("gravity", 1, "F = G m1 m2 / r^2").unwrap()],
            vec!["isolated point masses in a shared inertial frame".into()],
            vec![ParameterRequirement::new("G", "m^3 kg^-1 s^-2", true, None).unwrap()],
            vec!["weak-field, non-relativistic regime".into()],
            validity_domain,
            solver,
            vec![ConservedQuantity::Energy],
        )
        .unwrap()
    }

    fn run_id(value: &str) -> SolverRunId {
        SolverRunId::new(value).unwrap()
    }

    fn attempt_id(value: &str) -> SolverAttemptId {
        SolverAttemptId::new(value).unwrap()
    }

    fn interval() -> ConservationTimeIntervalSeconds {
        ConservationTimeIntervalSeconds::new(0.0, 0.25).unwrap()
    }

    fn accepted_attempt(
        index: u64,
        id: &str,
        outcome: SolverAttemptOutcome,
    ) -> SolverAttemptRecord {
        SolverAttemptRecord::new(
            run_id("run-001"),
            attempt_id(id),
            index,
            &manifest(),
            StateRevision::new(10),
            interval(),
            outcome,
        )
        .unwrap()
    }

    #[test]
    fn accepted_attempt_binds_model_solver_revision_and_interval() {
        let record = accepted_attempt(
            1,
            "attempt-001",
            SolverAttemptOutcome::Accepted {
                output_state_revision: StateRevision::new(11),
            },
        );

        assert_eq!(record.model_manifest_id(), "newtonian-two-body@1");
        assert_eq!(record.solver_identity().id(), "two-body-vv");
        assert_eq!(record.solver_identity().version(), 1);
        assert_eq!(record.solver_identity().method(), "velocity-verlet");
        assert_eq!(record.input_state_revision(), StateRevision::new(10));
        assert_eq!(record.output_state_revision(), Some(StateRevision::new(11)));
        assert_eq!(record.time_interval().start_seconds(), 0.0);
        assert_eq!(record.time_interval().end_seconds(), 0.25);
    }

    #[test]
    fn degraded_acceptance_requires_a_declared_fidelity_and_reason() {
        let result = SolverAttemptRecord::new(
            run_id("run-001"),
            attempt_id("attempt-degraded"),
            1,
            &manifest(),
            StateRevision::new(10),
            interval(),
            SolverAttemptOutcome::AcceptedDegraded {
                output_state_revision: StateRevision::new(11),
                fidelity_declaration_id: "reduced-resolution-v1".into(),
                reason: "resource envelope required reduced resolution".into(),
            },
        );
        let record = result.unwrap();
        assert_eq!(record.output_state_revision(), Some(StateRevision::new(11)));

        assert_eq!(
            SolverAttemptRecord::new(
                run_id("run-001"),
                attempt_id("attempt-no-envelope"),
                1,
                &manifest(),
                StateRevision::new(10),
                interval(),
                SolverAttemptOutcome::AcceptedDegraded {
                    output_state_revision: StateRevision::new(11),
                    fidelity_declaration_id: " ".into(),
                    reason: "reduced".into(),
                },
            ),
            Err(SolverAttemptError::InvalidDegradationDeclaration)
        );
    }

    #[test]
    fn rejected_attempt_has_no_output_revision_and_keeps_failure_evidence() {
        let failure = SolverFailure::new(
            SolverFailureKind::ConservationFailure,
            "conservation-residual-exceeded",
            "energy residual exceeds the declared solver budget",
            vec!["energy-balance-001".into()],
        )
        .unwrap();
        let record = accepted_attempt(
            1,
            "attempt-rejected",
            SolverAttemptOutcome::Rejected { failure },
        );
        assert_eq!(record.output_state_revision(), None);
        match record.outcome() {
            SolverAttemptOutcome::Rejected { failure } => {
                assert_eq!(failure.kind(), SolverFailureKind::ConservationFailure);
                assert_eq!(failure.code(), "conservation-residual-exceeded");
                assert_eq!(failure.evidence_ids(), &["energy-balance-001".to_owned()]);
            }
            _ => panic!("expected rejected attempt"),
        }
    }

    #[test]
    fn revision_progression_and_attempt_index_are_validated() {
        let model = manifest();
        let accepted = SolverAttemptOutcome::Accepted {
            output_state_revision: StateRevision::new(10),
        };
        assert_eq!(
            SolverAttemptRecord::new(
                run_id("run-001"),
                attempt_id("attempt-no-revision"),
                1,
                &model,
                StateRevision::new(10),
                interval(),
                accepted,
            ),
            Err(SolverAttemptError::InvalidStateRevisionTransition)
        );

        assert_eq!(
            SolverAttemptRecord::new(
                run_id("run-001"),
                attempt_id("attempt-zero-index"),
                0,
                &model,
                StateRevision::new(10),
                interval(),
                SolverAttemptOutcome::Rejected {
                    failure: SolverFailure::new(
                        SolverFailureKind::TimeStepRejected,
                        "step-too-large",
                        "requested step violates the solver stability envelope",
                        vec![],
                    )
                    .unwrap(),
                },
            ),
            Err(SolverAttemptError::InvalidAttemptIndex)
        );
    }

    #[test]
    fn failure_metadata_rejects_empty_or_duplicate_evidence() {
        assert_eq!(
            SolverFailure::new(
                SolverFailureKind::MissingInput,
                "input-missing",
                " ",
                vec![],
            ),
            Err(SolverAttemptError::MissingIdentityOrDescription)
        );
        assert_eq!(
            SolverFailure::new(
                SolverFailureKind::MissingInput,
                "input-missing",
                "an input is unavailable",
                vec!["input-7".into(), "input-7".into()],
            ),
            Err(SolverAttemptError::DuplicateEvidenceId)
        );
    }

    #[test]
    fn attempt_ledger_records_retries_for_same_interval_without_state_mutation() {
        let first = accepted_attempt(
            1,
            "attempt-001",
            SolverAttemptOutcome::Rejected {
                failure: SolverFailure::new(
                    SolverFailureKind::TimeStepRejected,
                    "step-too-large",
                    "first proposal was rejected",
                    vec![],
                )
                .unwrap(),
            },
        );
        let second = accepted_attempt(
            2,
            "attempt-002",
            SolverAttemptOutcome::Accepted {
                output_state_revision: StateRevision::new(11),
            },
        );

        assert_eq!(first.input_state_revision(), StateRevision::new(10));
        assert_eq!(first.output_state_revision(), None);
        assert_eq!(second.input_state_revision(), StateRevision::new(10));
        assert_eq!(second.output_state_revision(), Some(StateRevision::new(11)));
        assert_eq!(first.time_interval(), second.time_interval());

        let mut ledger = SolverAttemptLedger::new();
        ledger
            .record_batch(vec![first.clone(), second.clone()])
            .unwrap();
        assert_eq!(ledger.attempts(), &[first, second]);
    }

    #[test]
    fn ledger_batch_rejects_duplicate_ids_and_run_indexes_atomically() {
        let first = accepted_attempt(
            1,
            "attempt-001",
            SolverAttemptOutcome::Rejected {
                failure: SolverFailure::new(
                    SolverFailureKind::TimeStepRejected,
                    "retry",
                    "retry required",
                    vec![],
                )
                .unwrap(),
            },
        );
        let duplicate_id = first.clone();
        let mut ledger = SolverAttemptLedger::new();
        assert_eq!(
            ledger.record_batch(vec![first.clone(), duplicate_id]),
            Err(SolverAttemptError::DuplicateAttemptId)
        );
        assert!(ledger.attempts().is_empty());

        let same_run_index = SolverAttemptRecord::new(
            run_id("run-001"),
            attempt_id("attempt-distinct-id"),
            1,
            &manifest(),
            StateRevision::new(10),
            interval(),
            SolverAttemptOutcome::Rejected {
                failure: SolverFailure::new(
                    SolverFailureKind::TimeStepRejected,
                    "retry",
                    "another duplicate index",
                    vec![],
                )
                .unwrap(),
            },
        )
        .unwrap();
        ledger.record(first).unwrap();
        assert_eq!(
            ledger.record(same_run_index),
            Err(SolverAttemptError::DuplicateRunAttemptIndex)
        );
        assert_eq!(ledger.attempts().len(), 1);
        assert_eq!(
            ledger.record_batch(Vec::new()),
            Err(SolverAttemptError::EmptyBatch)
        );
    }
}
