//! In-memory transactional acceptance of solver-produced candidate state.
//!
//! A transition evaluates against a cloned snapshot. Only a matching accepted
//! solver-attempt record can atomically replace the authoritative value and
//! advance its revision. This is not durable storage and does not atomically
//! coordinate external transfers, random streams, or an external audit sink.

use crate::{
    conservation_diagnostics::ConservationTimeIntervalSeconds,
    solver_attempt::{SolverAttemptOutcome, SolverAttemptRecord, StateRevision},
};

/// Authoritative in-memory state with a monotonic revision.
#[derive(Clone, Debug, PartialEq)]
pub struct VersionedState<T> {
    revision: StateRevision,
    value: T,
}

impl<T> VersionedState<T> {
    pub const fn new(revision: StateRevision, value: T) -> Self {
        Self { revision, value }
    }

    pub const fn revision(&self) -> StateRevision {
        self.revision
    }

    pub const fn value(&self) -> &T {
        &self.value
    }

    /// Begin an isolated candidate from the current authoritative snapshot.
    ///
    /// The candidate is cloned so mutations made during evaluation cannot
    /// affect the authoritative state before commit.
    pub fn begin_transition(
        &self,
        time_interval: ConservationTimeIntervalSeconds,
    ) -> StateTransition<T>
    where
        T: Clone,
    {
        StateTransition {
            base_revision: self.revision,
            time_interval,
            candidate: self.value.clone(),
        }
    }
}

/// Uncommitted candidate state and the exact input revision/interval it used.
#[derive(Clone, Debug, PartialEq)]
pub struct StateTransition<T> {
    base_revision: StateRevision,
    time_interval: ConservationTimeIntervalSeconds,
    candidate: T,
}

impl<T> StateTransition<T> {
    pub const fn base_revision(&self) -> StateRevision {
        self.base_revision
    }

    pub const fn time_interval(&self) -> ConservationTimeIntervalSeconds {
        self.time_interval
    }

    pub const fn candidate(&self) -> &T {
        &self.candidate
    }

    pub fn candidate_mut(&mut self) -> &mut T {
        &mut self.candidate
    }

    /// Commit only when the authoritative state is still the exact input
    /// revision and the attempt record accepts precisely the next revision.
    ///
    /// All validation occurs before either authoritative field is changed.
    pub fn commit(
        self,
        authoritative: &mut VersionedState<T>,
        attempt: SolverAttemptRecord,
    ) -> Result<SolverAttemptRecord, StateTransitionError> {
        if authoritative.revision != self.base_revision {
            return Err(StateTransitionError::StaleBaseRevision);
        }
        if attempt.input_state_revision() != self.base_revision {
            return Err(StateTransitionError::AttemptInputRevisionMismatch);
        }
        if attempt.time_interval() != self.time_interval {
            return Err(StateTransitionError::TimeIntervalMismatch);
        }

        let expected_revision = self
            .base_revision
            .get()
            .checked_add(1)
            .ok_or(StateTransitionError::RevisionExhausted)?;
        let expected_revision = StateRevision::new(expected_revision);

        match attempt.outcome() {
            SolverAttemptOutcome::Accepted {
                output_state_revision,
            }
            | SolverAttemptOutcome::AcceptedDegraded {
                output_state_revision,
                ..
            } if *output_state_revision == expected_revision => {}
            SolverAttemptOutcome::Accepted { .. }
            | SolverAttemptOutcome::AcceptedDegraded { .. } => {
                return Err(StateTransitionError::AcceptedAttemptRevisionMismatch);
            }
            SolverAttemptOutcome::Rejected { .. } => {
                return Err(StateTransitionError::RejectedAttemptCannotCommit);
            }
        }

        authoritative.value = self.candidate;
        authoritative.revision = expected_revision;
        Ok(attempt)
    }

    /// Finalize a rejected attempt without touching authoritative state.
    /// The attempt must describe this candidate's exact input revision/interval.
    pub fn reject(
        self,
        attempt: SolverAttemptRecord,
    ) -> Result<SolverAttemptRecord, StateTransitionError> {
        if attempt.input_state_revision() != self.base_revision {
            return Err(StateTransitionError::AttemptInputRevisionMismatch);
        }
        if attempt.time_interval() != self.time_interval {
            return Err(StateTransitionError::TimeIntervalMismatch);
        }
        if !matches!(attempt.outcome(), SolverAttemptOutcome::Rejected { .. }) {
            return Err(StateTransitionError::AcceptedAttemptCannotBeRejected);
        }
        Ok(attempt)
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum StateTransitionError {
    StaleBaseRevision,
    AttemptInputRevisionMismatch,
    TimeIntervalMismatch,
    RejectedAttemptCannotCommit,
    AcceptedAttemptCannotBeRejected,
    AcceptedAttemptRevisionMismatch,
    RevisionExhausted,
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        model_manifest::{
            EquationSpec, ParameterRequirement, PhysicalModelManifest, SolverIdentity,
            TimeStepPolicy,
        },
        provenance::{DomainAxis, MultiValidityDomain, ValidityDomain},
        solver_attempt::{
            SolverAttemptId, SolverAttemptOutcome, SolverFailure, SolverFailureKind, SolverRunId,
        },
        ConservedQuantity,
    };

    fn manifest() -> PhysicalModelManifest {
        let domain = MultiValidityDomain::new(vec![
            DomainAxis::new(
                "separation",
                "m",
                ValidityDomain::new(1.0, 10.0, 0.1).unwrap(),
            )
            .unwrap(),
        ])
        .unwrap();
        PhysicalModelManifest::new(
            "transaction-fixture",
            1,
            "State transition fixture",
            vec![EquationSpec::new("identity", 1, "x_next = f(x)").unwrap()],
            vec!["test-only state transition".into()],
            vec![ParameterRequirement::new("scale", "1", true, None).unwrap()],
            vec!["test fixture".into()],
            domain,
            SolverIdentity::new(
                "transaction-test",
                1,
                "test candidate transform",
                TimeStepPolicy::Fixed,
                Some(1),
            )
            .unwrap(),
            vec![ConservedQuantity::Energy],
        )
        .unwrap()
    }

    fn interval() -> ConservationTimeIntervalSeconds {
        ConservationTimeIntervalSeconds::new(2.0, 3.0).unwrap()
    }

    fn accepted(index: u64, input: u64, output: u64) -> SolverAttemptRecord {
        SolverAttemptRecord::new(
            SolverRunId::new("run-transaction").unwrap(),
            SolverAttemptId::new(format!("attempt-{index}")).unwrap(),
            index,
            &manifest(),
            StateRevision::new(input),
            interval(),
            SolverAttemptOutcome::Accepted {
                output_state_revision: StateRevision::new(output),
            },
        )
        .unwrap()
    }

    fn rejected(index: u64, input: u64) -> SolverAttemptRecord {
        SolverAttemptRecord::new(
            SolverRunId::new("run-transaction").unwrap(),
            SolverAttemptId::new(format!("attempt-{index}")).unwrap(),
            index,
            &manifest(),
            StateRevision::new(input),
            interval(),
            SolverAttemptOutcome::Rejected {
                failure: SolverFailure::new(
                    SolverFailureKind::PhysicalAdmissibilityViolation,
                    "candidate-invalid",
                    "candidate failed the fixture admissibility check",
                    vec!["candidate-check-1".into()],
                )
                .unwrap(),
            },
        )
        .unwrap()
    }

    #[test]
    fn accepted_candidate_atomically_replaces_value_and_advances_one_revision() {
        let mut state = VersionedState::new(StateRevision::new(7), vec![1.0, 2.0]);
        let mut transition = state.begin_transition(interval());
        transition.candidate_mut()[0] = 9.0;

        let record = transition.commit(&mut state, accepted(1, 7, 8)).unwrap();

        assert_eq!(state.revision(), StateRevision::new(8));
        assert_eq!(state.value(), &[9.0, 2.0]);
        assert_eq!(record.output_state_revision(), Some(StateRevision::new(8)));
    }

    #[test]
    fn rejected_attempt_does_not_mutate_authoritative_state() {
        let mut state = VersionedState::new(StateRevision::new(7), vec![1.0, 2.0]);
        let mut transition = state.begin_transition(interval());
        transition.candidate_mut()[0] = 99.0;

        transition.reject(rejected(1, 7)).unwrap();

        assert_eq!(state.revision(), StateRevision::new(7));
        assert_eq!(state.value(), &[1.0, 2.0]);
    }

    #[test]
    fn stale_candidate_cannot_overwrite_a_newer_authoritative_revision() {
        let mut state = VersionedState::new(StateRevision::new(7), vec![1.0]);
        let stale = state.begin_transition(interval());
        let current = state.begin_transition(interval()).commit(&mut state, accepted(1, 7, 8));
        current.unwrap();

        assert_eq!(
            stale.commit(&mut state, accepted(2, 7, 8)),
            Err(StateTransitionError::StaleBaseRevision)
        );
        assert_eq!(state.revision(), StateRevision::new(8));
        assert_eq!(state.value(), &[1.0]);
    }

    #[test]
    fn mismatched_interval_or_revision_is_rejected_without_mutation() {
        let mut state = VersionedState::new(StateRevision::new(7), vec![1.0]);
        let transition = state.begin_transition(interval());
        let wrong_interval = ConservationTimeIntervalSeconds::new(3.0, 4.0).unwrap();
        let wrong_record = SolverAttemptRecord::new(
            SolverRunId::new("run-transaction").unwrap(),
            SolverAttemptId::new("attempt-wrong-interval").unwrap(),
            1,
            &manifest(),
            StateRevision::new(7),
            wrong_interval,
            SolverAttemptOutcome::Accepted {
                output_state_revision: StateRevision::new(8),
            },
        )
        .unwrap();

        assert_eq!(
            transition.commit(&mut state, wrong_record),
            Err(StateTransitionError::TimeIntervalMismatch)
        );
        assert_eq!(state.revision(), StateRevision::new(7));
        assert_eq!(state.value(), &[1.0]);
    }

    #[test]
    fn rejected_attempt_cannot_commit_candidate_state() {
        let mut state = VersionedState::new(StateRevision::new(7), vec![1.0]);
        let transition = state.begin_transition(interval());

        assert_eq!(
            transition.commit(&mut state, rejected(1, 7)),
            Err(StateTransitionError::RejectedAttemptCannotCommit)
        );
        assert_eq!(state.revision(), StateRevision::new(7));
        assert_eq!(state.value(), &[1.0]);
    }

    #[test]
    fn output_revision_must_be_exactly_the_next_revision() {
        let mut state = VersionedState::new(StateRevision::new(7), vec![1.0]);
        let transition = state.begin_transition(interval());

        assert_eq!(
            transition.commit(&mut state, accepted(1, 7, 9)),
            Err(StateTransitionError::AcceptedAttemptRevisionMismatch)
        );
        assert_eq!(state.revision(), StateRevision::new(7));
        assert_eq!(state.value(), &[1.0]);
    }

    #[test]
    fn rejected_attempt_cannot_be_marked_as_a_rejection_if_it_was_accepted() {
        let state = VersionedState::new(StateRevision::new(7), vec![1.0]);
        let transition = state.begin_transition(interval());

        assert_eq!(
            transition.reject(accepted(1, 7, 8)),
            Err(StateTransitionError::AcceptedAttemptCannotBeRejected)
        );
    }

    #[test]
    fn revision_overflow_is_rejected_without_mutation() {
        let mut state = VersionedState::new(StateRevision::new(u64::MAX), vec![1.0]);
        let transition = state.begin_transition(interval());
        let attempt = SolverAttemptRecord::new(
            SolverRunId::new("run-transaction").unwrap(),
            SolverAttemptId::new("attempt-overflow").unwrap(),
            1,
            &manifest(),
            StateRevision::new(u64::MAX),
            interval(),
            SolverAttemptOutcome::Accepted {
                output_state_revision: StateRevision::new(u64::MAX),
            },
        )
        .unwrap_err();

        let _ = attempt;
        assert_eq!(
            transition.commit(&mut state, accepted_overflow_record()),
            Err(StateTransitionError::RevisionExhausted)
        );
        assert_eq!(state.revision(), StateRevision::new(u64::MAX));
        assert_eq!(state.value(), &[1.0]);
    }

    fn accepted_overflow_record() -> SolverAttemptRecord {
        // The attempt record itself permits any strictly increasing revision.
        // Use the maximum representable revision so the transaction must reject
        // the impossible next revision at commit time.
        SolverAttemptRecord::new(
            SolverRunId::new("run-transaction").unwrap(),
            SolverAttemptId::new("attempt-overflow-valid").unwrap(),
            1,
            &manifest(),
            StateRevision::new(u64::MAX - 1),
            interval(),
            SolverAttemptOutcome::Accepted {
                output_state_revision: StateRevision::new(u64::MAX),
            },
        )
        .unwrap()
    }
}
