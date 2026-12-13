//! Provenance-bearing nuclear mass records and neutral-atom beta-decay Q values.
//!
//! This is a formula laboratory, not an AME/NUBASE importer. The current
//! functions accept explicitly supplied neutral-atomic mass records and never
//! assume missing mass covariance is zero.

use crate::decay_scheme::NuclearState;

pub const U_C2_MEV_CODATA_2022: f64 = 931.494_103_72;
pub const ELECTRON_REST_ENERGY_MEV_CODATA_2022: f64 = 0.510_998_950_69;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum MassConvention {
    NeutralAtom,
    BareNucleus,
    FreeParticle,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum MassEvaluation {
    Ame2026,
    Ame2020,
    Nubase2026,
    Custom,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum MassDataStatus {
    Evaluated,
    ExtrapolatedEstimate,
    UserSupplied,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct MassRecord {
    state: NuclearState,
    convention: MassConvention,
    mass_u: f64,
    standard_uncertainty_u: Option<f64>,
    evaluation: MassEvaluation,
    data_status: MassDataStatus,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum MassRecordError {
    InvalidMass,
    InvalidUncertainty,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum QValueError {
    WrongMassConvention,
    WrongBetaMinusTransition,
    WrongBetaPlusTransition,
    WrongElectronCaptureTransition,
    InvalidCovariance,
    InvalidCombinedVariance,
    NonFiniteQValue,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum QValueUncertaintyStatus {
    MassCovariancePropagated,
    UnavailableWithoutCompleteMassUncertaintiesAndCovariance,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct QValueResult {
    q_mev: f64,
    mass_uncertainty_mev: Option<f64>,
    uncertainty_status: QValueUncertaintyStatus,
    contains_extrapolated_input: bool,
}

impl MassRecord {
    pub fn new(
        state: NuclearState,
        convention: MassConvention,
        mass_u: f64,
        standard_uncertainty_u: Option<f64>,
        evaluation: MassEvaluation,
        data_status: MassDataStatus,
    ) -> Result<Self, MassRecordError> {
        if !mass_u.is_finite() || mass_u <= 0.0 {
            return Err(MassRecordError::InvalidMass);
        }
        if standard_uncertainty_u
            .is_some_and(|uncertainty| !uncertainty.is_finite() || uncertainty < 0.0)
        {
            return Err(MassRecordError::InvalidUncertainty);
        }
        Ok(Self {
            state,
            convention,
            mass_u,
            standard_uncertainty_u,
            evaluation,
            data_status,
        })
    }

    pub const fn state(self) -> NuclearState {
        self.state
    }

    pub const fn convention(self) -> MassConvention {
        self.convention
    }

    pub const fn mass_u(self) -> f64 {
        self.mass_u
    }

    pub const fn standard_uncertainty_u(self) -> Option<f64> {
        self.standard_uncertainty_u
    }

    pub const fn evaluation(self) -> MassEvaluation {
        self.evaluation
    }

    pub const fn data_status(self) -> MassDataStatus {
        self.data_status
    }
}

impl QValueResult {
    pub const fn q_mev(self) -> f64 {
        self.q_mev
    }

    /// This is the uncertainty from the supplied mass covariance only.
    /// CODATA conversion-constant uncertainties are not yet included.
    pub const fn mass_uncertainty_mev(self) -> Option<f64> {
        self.mass_uncertainty_mev
    }

    pub const fn uncertainty_status(self) -> QValueUncertaintyStatus {
        self.uncertainty_status
    }

    pub const fn contains_extrapolated_input(self) -> bool {
        self.contains_extrapolated_input
    }
}

/// Neutral-atomic-mass Q value for beta-minus decay.
///
/// The parent must have (Z,A) and the daughter (Z+1,A). No electron-rest-mass
/// correction is applied to this neutral-atom relation.
pub fn beta_minus_q_value(
    parent: MassRecord,
    daughter: MassRecord,
    covariance_u2: Option<f64>,
) -> Result<QValueResult, QValueError> {
    validate_neutral_atomic_masses(parent, daughter)?;
    let parent_nuclide = parent.state.nuclide();
    let daughter_nuclide = daughter.state.nuclide();
    if u32::from(daughter_nuclide.proton_number()) != u32::from(parent_nuclide.proton_number()) + 1
        || daughter_nuclide.mass_number() != parent_nuclide.mass_number()
    {
        return Err(QValueError::WrongBetaMinusTransition);
    }

    build_q_value(
        (parent.mass_u - daughter.mass_u) * U_C2_MEV_CODATA_2022,
        parent,
        daughter,
        covariance_u2,
    )
}

/// Neutral-atomic-mass Q value for beta-plus decay.
///
/// The 2 m_e c^2 correction is mandatory when neutral atomic masses are used.
pub fn beta_plus_q_value(
    parent: MassRecord,
    daughter: MassRecord,
    covariance_u2: Option<f64>,
) -> Result<QValueResult, QValueError> {
    validate_neutral_atomic_masses(parent, daughter)?;
    let parent_nuclide = parent.state.nuclide();
    let daughter_nuclide = daughter.state.nuclide();
    if u32::from(parent_nuclide.proton_number()) != u32::from(daughter_nuclide.proton_number()) + 1
        || daughter_nuclide.mass_number() != parent_nuclide.mass_number()
    {
        return Err(QValueError::WrongBetaPlusTransition);
    }

    build_q_value(
        (parent.mass_u - daughter.mass_u) * U_C2_MEV_CODATA_2022
            - 2.0 * ELECTRON_REST_ENERGY_MEV_CODATA_2022,
        parent,
        daughter,
        covariance_u2,
    )
}

/// Neutral-atomic-mass Q value for electron capture.
///
/// The Q value is the total atomic-mass difference. Shell-specific neutrino
/// energies, atomic rearrangement, recoil, and nuclear final-state excitation
/// are not calculated by this function.
pub fn electron_capture_q_value(
    parent: MassRecord,
    daughter: MassRecord,
    covariance_u2: Option<f64>,
) -> Result<QValueResult, QValueError> {
    validate_neutral_atomic_masses(parent, daughter)?;
    let parent_nuclide = parent.state.nuclide();
    let daughter_nuclide = daughter.state.nuclide();
    if u32::from(parent_nuclide.proton_number()) != u32::from(daughter_nuclide.proton_number()) + 1
        || daughter_nuclide.mass_number() != parent_nuclide.mass_number()
    {
        return Err(QValueError::WrongElectronCaptureTransition);
    }

    build_q_value(
        (parent.mass_u - daughter.mass_u) * U_C2_MEV_CODATA_2022,
        parent,
        daughter,
        covariance_u2,
    )
}

fn validate_neutral_atomic_masses(
    parent: MassRecord,
    daughter: MassRecord,
) -> Result<(), QValueError> {
    if parent.convention != MassConvention::NeutralAtom
        || daughter.convention != MassConvention::NeutralAtom
    {
        return Err(QValueError::WrongMassConvention);
    }
    Ok(())
}

fn build_q_value(
    q_mev: f64,
    parent: MassRecord,
    daughter: MassRecord,
    covariance_u2: Option<f64>,
) -> Result<QValueResult, QValueError> {
    let mass_uncertainty_mev = match (
        parent.standard_uncertainty_u,
        daughter.standard_uncertainty_u,
        covariance_u2,
    ) {
        (Some(parent_sigma), Some(daughter_sigma), Some(covariance)) => {
            if !covariance.is_finite()
                || covariance.abs() > parent_sigma * daughter_sigma + f64::EPSILON
            {
                return Err(QValueError::InvalidCovariance);
            }
            let variance_u2 =
                parent_sigma * parent_sigma + daughter_sigma * daughter_sigma - 2.0 * covariance;
            if !variance_u2.is_finite() || variance_u2 < -f64::EPSILON {
                return Err(QValueError::InvalidCombinedVariance);
            }
            Some(variance_u2.max(0.0).sqrt() * U_C2_MEV_CODATA_2022)
        }
        _ => None,
    };

    if !q_mev.is_finite() {
        return Err(QValueError::NonFiniteQValue);
    }

    Ok(QValueResult {
        q_mev,
        mass_uncertainty_mev,
        uncertainty_status: if mass_uncertainty_mev.is_some() {
            QValueUncertaintyStatus::MassCovariancePropagated
        } else {
            QValueUncertaintyStatus::UnavailableWithoutCompleteMassUncertaintiesAndCovariance
        },
        contains_extrapolated_input: parent.data_status == MassDataStatus::ExtrapolatedEstimate
            || daughter.data_status == MassDataStatus::ExtrapolatedEstimate,
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::decay_scheme::NuclearStateId;
    use crate::nuclear::Nuclide;

    fn record(
        z: u16,
        n: u16,
        mass_u: f64,
        uncertainty_u: Option<f64>,
        convention: MassConvention,
        status: MassDataStatus,
    ) -> MassRecord {
        let nuclide = Nuclide::new(z, n).expect("valid nuclide");
        MassRecord::new(
            NuclearState::new(nuclide, NuclearStateId::Ground),
            convention,
            mass_u,
            uncertainty_u,
            MassEvaluation::Ame2026,
            status,
        )
        .expect("valid mass record")
    }

    #[test]
    fn beta_minus_uses_neutral_atomic_mass_difference() {
        let parent = record(
            27,
            33,
            59.999,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let daughter = record(
            28,
            32,
            59.998,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let q = beta_minus_q_value(parent, daughter, None).expect("valid beta-minus Q");
        assert!((q.q_mev() - U_C2_MEV_CODATA_2022 * 0.001).abs() < 1.0e-9);
        assert_eq!(
            q.uncertainty_status(),
            QValueUncertaintyStatus::UnavailableWithoutCompleteMassUncertaintiesAndCovariance
        );
    }

    #[test]
    fn beta_plus_includes_two_electron_rest_energies() {
        let parent = record(
            28,
            32,
            59.999,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let daughter = record(
            27,
            33,
            59.998,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let q = beta_plus_q_value(parent, daughter, None).expect("valid beta-plus Q");
        let expected = 0.001 * U_C2_MEV_CODATA_2022 - 2.0 * ELECTRON_REST_ENERGY_MEV_CODATA_2022;
        assert!((q.q_mev() - expected).abs() < 1.0e-9);
    }

    #[test]
    fn electron_capture_does_not_subtract_two_electron_masses() {
        let parent = record(
            28,
            32,
            59.999,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let daughter = record(
            27,
            33,
            59.998,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let q = electron_capture_q_value(parent, daughter, None).expect("valid EC Q");
        assert!((q.q_mev() - 0.001 * U_C2_MEV_CODATA_2022).abs() < 1.0e-9);
    }

    #[test]
    fn propagates_two_mass_uncertainty_with_explicit_covariance() {
        let parent = record(
            27,
            33,
            59.999,
            Some(1.0e-6),
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let daughter = record(
            28,
            32,
            59.998,
            Some(2.0e-6),
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let q = beta_minus_q_value(parent, daughter, Some(0.5e-12)).expect("valid covariance");
        let expected_sigma = 2.0e-6 * U_C2_MEV_CODATA_2022;
        assert!((q.mass_uncertainty_mev().expect("propagated") - expected_sigma).abs() < 1.0e-12);
        assert_eq!(
            q.uncertainty_status(),
            QValueUncertaintyStatus::MassCovariancePropagated
        );
    }

    #[test]
    fn does_not_assume_missing_covariance_is_zero() {
        let parent = record(
            27,
            33,
            59.999,
            Some(1.0e-6),
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let daughter = record(
            28,
            32,
            59.998,
            Some(2.0e-6),
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let q = beta_minus_q_value(parent, daughter, None).expect("central value available");
        assert_eq!(q.mass_uncertainty_mev(), None);
    }

    #[test]
    fn rejects_incompatible_mass_conventions_and_transitions() {
        let parent = record(
            27,
            33,
            59.999,
            None,
            MassConvention::BareNucleus,
            MassDataStatus::Evaluated,
        );
        let daughter = record(
            28,
            32,
            59.998,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        assert_eq!(
            beta_minus_q_value(parent, daughter, None),
            Err(QValueError::WrongMassConvention)
        );

        let parent = record(
            27,
            33,
            59.999,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let wrong_daughter = record(
            28,
            31,
            59.998,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        assert_eq!(
            beta_minus_q_value(parent, wrong_daughter, None),
            Err(QValueError::WrongBetaMinusTransition)
        );
    }

    #[test]
    fn preserves_extrapolated_input_status_and_rejects_bad_records() {
        let parent = record(
            27,
            33,
            59.999,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::ExtrapolatedEstimate,
        );
        let daughter = record(
            28,
            32,
            59.998,
            None,
            MassConvention::NeutralAtom,
            MassDataStatus::Evaluated,
        );
        let q = beta_minus_q_value(parent, daughter, None).expect("valid Q");
        assert!(q.contains_extrapolated_input());

        let state = parent.state();
        assert_eq!(
            MassRecord::new(
                state,
                MassConvention::NeutralAtom,
                f64::NAN,
                None,
                MassEvaluation::Ame2026,
                MassDataStatus::Evaluated,
            ),
            Err(MassRecordError::InvalidMass)
        );
        assert_eq!(
            MassRecord::new(
                state,
                MassConvention::NeutralAtom,
                60.0,
                Some(-1.0),
                MassEvaluation::Ame2026,
                MassDataStatus::Evaluated
            ),
            Err(MassRecordError::InvalidUncertainty)
        );
    }
}
