//! Provenance-bearing nuclear mass records and neutral-atom beta-decay Q values.
//!
//! This is a formula laboratory, not an AME/NUBASE importer. The current
//! functions accept explicitly supplied neutral-atomic mass records and never
//! assume missing mass covariance is zero.

use crate::decay_scheme::{NuclearState, NuclearStateId};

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
    WrongAlphaDecayTransition,
    WrongNeutronSeparationTransition,
    WrongProtonSeparationTransition,
    WrongNuclearState,
    WrongParticleIdentity,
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

/// Pairwise covariances for a three-mass linear combination, in u^2.
/// The field names refer to the input order documented by each calculation.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct MassCovariance3 {
    first_second_u2: f64,
    first_third_u2: f64,
    second_third_u2: f64,
}

impl MassCovariance3 {
    pub fn new(
        first_second_u2: f64,
        first_third_u2: f64,
        second_third_u2: f64,
    ) -> Result<Self, QValueError> {
        if !first_second_u2.is_finite()
            || !first_third_u2.is_finite()
            || !second_third_u2.is_finite()
        {
            return Err(QValueError::InvalidCovariance);
        }
        Ok(Self {
            first_second_u2,
            first_third_u2,
            second_third_u2,
        })
    }

    pub const fn first_second_u2(self) -> f64 {
        self.first_second_u2
    }

    pub const fn first_third_u2(self) -> f64 {
        self.first_third_u2
    }

    pub const fn second_third_u2(self) -> f64 {
        self.second_third_u2
    }
}

/// Alpha-decay total Q value using neutral atomic masses:
/// parent - daughter - neutral helium-4 atom.
pub fn alpha_decay_q_value(
    parent: MassRecord,
    daughter: MassRecord,
    helium: MassRecord,
    covariance: Option<MassCovariance3>,
) -> Result<QValueResult, QValueError> {
    validate_three_ground_states(parent, daughter, helium)?;
    validate_atomic(parent)?;
    validate_atomic(daughter)?;
    validate_atomic(helium)?;
    let p = parent.state.nuclide();
    let d = daughter.state.nuclide();
    let a = helium.state.nuclide();
    if u32::from(p.proton_number()) != u32::from(d.proton_number()) + 2
        || p.mass_number() != d.mass_number() + 4
        || a.proton_number() != 2
        || a.neutron_number() != 2
    {
        return Err(QValueError::WrongAlphaDecayTransition);
    }
    build_three_mass_result(
        (parent.mass_u - daughter.mass_u - helium.mass_u) * U_C2_MEV_CODATA_2022,
        [parent, daughter, helium],
        [-1.0, 1.0, 1.0],
        covariance,
    )
}

/// Neutron separation energy using neutral atomic parent/daughter masses
/// and a free-neutron mass. Input order: parent, daughter, neutron.
pub fn neutron_separation_energy(
    parent: MassRecord,
    daughter: MassRecord,
    neutron: MassRecord,
    covariance: Option<MassCovariance3>,
) -> Result<QValueResult, QValueError> {
    validate_three_ground_states(parent, daughter, neutron)?;
    validate_atomic(parent)?;
    validate_atomic(daughter)?;
    validate_free_particle(neutron, 0, 1)?;
    let p = parent.state.nuclide();
    let d = daughter.state.nuclide();
    if p.proton_number() != d.proton_number() || p.mass_number() != d.mass_number() + 1 {
        return Err(QValueError::WrongNeutronSeparationTransition);
    }
    build_three_mass_result(
        (daughter.mass_u + neutron.mass_u - parent.mass_u) * U_C2_MEV_CODATA_2022,
        [parent, daughter, neutron],
        [-1.0, 1.0, 1.0],
        covariance,
    )
}

/// Proton separation energy using neutral atomic parent/residual masses
/// and a neutral hydrogen-1 atom. Input order: parent, residual, hydrogen.
pub fn proton_separation_energy(
    parent: MassRecord,
    residual: MassRecord,
    hydrogen: MassRecord,
    covariance: Option<MassCovariance3>,
) -> Result<QValueResult, QValueError> {
    validate_three_ground_states(parent, residual, hydrogen)?;
    validate_atomic(parent)?;
    validate_atomic(residual)?;
    validate_atomic(hydrogen)?;
    let p = parent.state.nuclide();
    let r = residual.state.nuclide();
    let h = hydrogen.state.nuclide();
    if u32::from(p.proton_number()) != u32::from(r.proton_number()) + 1
        || p.mass_number() != r.mass_number() + 1
        || h.proton_number() != 1
        || h.neutron_number() != 0
    {
        return Err(QValueError::WrongProtonSeparationTransition);
    }
    build_three_mass_result(
        (residual.mass_u + hydrogen.mass_u - parent.mass_u) * U_C2_MEV_CODATA_2022,
        [parent, residual, hydrogen],
        [-1.0, 1.0, 1.0],
        covariance,
    )
}

fn validate_three_ground_states(
    first: MassRecord,
    second: MassRecord,
    third: MassRecord,
) -> Result<(), QValueError> {
    if [first, second, third]
        .iter()
        .any(|record| record.state.state_id() != NuclearStateId::Ground)
    {
        return Err(QValueError::WrongNuclearState);
    }
    Ok(())
}

fn validate_atomic(record: MassRecord) -> Result<(), QValueError> {
    if record.convention != MassConvention::NeutralAtom {
        return Err(QValueError::WrongMassConvention);
    }
    Ok(())
}

fn validate_free_particle(
    record: MassRecord,
    expected_z: u16,
    expected_n: u16,
) -> Result<(), QValueError> {
    if record.convention != MassConvention::FreeParticle
        || record.state.nuclide().proton_number() != expected_z
        || record.state.nuclide().neutron_number() != expected_n
    {
        return Err(QValueError::WrongParticleIdentity);
    }
    Ok(())
}

fn build_three_mass_result(
    q_mev: f64,
    records: [MassRecord; 3],
    coefficients: [f64; 3],
    covariance: Option<MassCovariance3>,
) -> Result<QValueResult, QValueError> {
    if !q_mev.is_finite() {
        return Err(QValueError::NonFiniteQValue);
    }

    let uncertainty = match (
        records[0].standard_uncertainty_u,
        records[1].standard_uncertainty_u,
        records[2].standard_uncertainty_u,
        covariance,
    ) {
        (Some(s0), Some(s1), Some(s2), Some(cov)) => {
            let sigmas = [s0, s1, s2];
            let covariances = [cov.first_second_u2, cov.first_third_u2, cov.second_third_u2];
            let pairs = [(0, 1), (0, 2), (1, 2)];
            for (value, (i, j)) in covariances.iter().zip(pairs) {
                if value.abs() > sigmas[i] * sigmas[j] + f64::EPSILON {
                    return Err(QValueError::InvalidCovariance);
                }
            }

            // Reject a pairwise-valid but globally impossible 3x3 covariance matrix.
            let v0 = s0 * s0;
            let v1 = s1 * s1;
            let v2 = s2 * s2;
            let c01 = cov.first_second_u2;
            let c02 = cov.first_third_u2;
            let c12 = cov.second_third_u2;
            let determinant = v0 * v1 * v2 + 2.0 * c01 * c02 * c12
                - v0 * c12 * c12
                - v1 * c02 * c02
                - v2 * c01 * c01;
            let determinant_scale = (v0 * v1 * v2)
                .abs()
                .max((c01 * c02 * c12).abs())
                .max(f64::MIN_POSITIVE);
            if !determinant.is_finite() || determinant < -64.0 * f64::EPSILON * determinant_scale {
                return Err(QValueError::InvalidCovariance);
            }

            let variance = coefficients[0] * coefficients[0] * v0
                + coefficients[1] * coefficients[1] * v1
                + coefficients[2] * coefficients[2] * v2
                + 2.0 * coefficients[0] * coefficients[1] * c01
                + 2.0 * coefficients[0] * coefficients[2] * c02
                + 2.0 * coefficients[1] * coefficients[2] * c12;
            if !variance.is_finite() || variance < -f64::EPSILON {
                return Err(QValueError::InvalidCombinedVariance);
            }
            Some(variance.max(0.0).sqrt() * U_C2_MEV_CODATA_2022)
        }
        _ => None,
    };

    Ok(QValueResult {
        q_mev,
        mass_uncertainty_mev: uncertainty,
        uncertainty_status: if uncertainty.is_some() {
            QValueUncertaintyStatus::MassCovariancePropagated
        } else {
            QValueUncertaintyStatus::UnavailableWithoutCompleteMassUncertaintiesAndCovariance
        },
        contains_extrapolated_input: records
            .iter()
            .any(|record| record.data_status == MassDataStatus::ExtrapolatedEstimate),
    })
}

#[cfg(test)]
mod three_mass_tests {
    use super::*;
    use crate::decay_scheme::NuclearStateId;
    use crate::nuclear::Nuclide;

    fn rec(
        z: u16,
        n: u16,
        mass: f64,
        sigma: Option<f64>,
        convention: MassConvention,
    ) -> MassRecord {
        MassRecord::new(
            NuclearState::new(Nuclide::new(z, n).expect("nuclide"), NuclearStateId::Ground),
            convention,
            mass,
            sigma,
            MassEvaluation::Ame2026,
            MassDataStatus::Evaluated,
        )
        .expect("mass record")
    }

    #[test]
    fn alpha_decay_uses_neutral_helium_atom_and_signed_difference() {
        let p = rec(84, 126, 210.01, None, MassConvention::NeutralAtom);
        let d = rec(82, 124, 206.0, None, MassConvention::NeutralAtom);
        let he = rec(2, 2, 4.0, None, MassConvention::NeutralAtom);
        let q = alpha_decay_q_value(p, d, he, None).expect("alpha Q");
        let expected = 0.01 * U_C2_MEV_CODATA_2022;
        assert!((q.q_mev() - expected).abs() < 1.0e-10);
    }

    #[test]
    fn neutron_separation_requires_free_neutron_mass() {
        let p = rec(6, 7, 12.999, None, MassConvention::NeutralAtom);
        let d = rec(6, 6, 12.0, None, MassConvention::NeutralAtom);
        let n = rec(0, 1, 1.0, None, MassConvention::FreeParticle);
        let energy = neutron_separation_energy(p, d, n, None).unwrap().q_mev();
        assert!((energy - 0.001 * U_C2_MEV_CODATA_2022).abs() < 1.0e-10);
        let wrong = rec(0, 1, 1.0, None, MassConvention::NeutralAtom);
        assert_eq!(
            neutron_separation_energy(p, d, wrong, None),
            Err(QValueError::WrongParticleIdentity)
        );
    }

    #[test]
    fn proton_separation_uses_neutral_hydrogen_atom() {
        let p = rec(6, 7, 12.999, None, MassConvention::NeutralAtom);
        let d = rec(5, 7, 12.0, None, MassConvention::NeutralAtom);
        let h = rec(1, 0, 1.0, None, MassConvention::NeutralAtom);
        let energy = proton_separation_energy(p, d, h, None).unwrap().q_mev();
        assert!((energy - 0.001 * U_C2_MEV_CODATA_2022).abs() < 1.0e-10);
    }

    #[test]
    fn negative_neutron_separation_energy_is_preserved() {
        let p = rec(6, 7, 13.001, None, MassConvention::NeutralAtom);
        let d = rec(6, 6, 12.0, None, MassConvention::NeutralAtom);
        let n = rec(0, 1, 1.0, None, MassConvention::FreeParticle);
        let energy = neutron_separation_energy(p, d, n, None).unwrap().q_mev();
        assert!((energy + 0.001 * U_C2_MEV_CODATA_2022).abs() < 1.0e-10);
    }

    #[test]
    fn three_mass_covariance_includes_all_cross_terms() {
        let p = rec(6, 7, 13.0, Some(1e-6), MassConvention::NeutralAtom);
        let d = rec(6, 6, 12.0, Some(2e-6), MassConvention::NeutralAtom);
        let n = rec(0, 1, 1.0, Some(3e-6), MassConvention::FreeParticle);
        let cov = MassCovariance3::new(1e-12, 2e-12, 1e-12).unwrap();
        let result = neutron_separation_energy(p, d, n, Some(cov)).unwrap();
        let expected = (10e-12_f64).sqrt() * U_C2_MEV_CODATA_2022;
        assert!((result.mass_uncertainty_mev().unwrap() - expected).abs() < 1e-12);
    }

    #[test]
    fn incomplete_three_mass_uncertainty_is_not_assumed_independent() {
        let p = rec(6, 7, 13.0, Some(1e-6), MassConvention::NeutralAtom);
        let d = rec(6, 6, 12.0, Some(2e-6), MassConvention::NeutralAtom);
        let n = rec(0, 1, 1.0, Some(3e-6), MassConvention::FreeParticle);
        assert_eq!(
            neutron_separation_energy(p, d, n, None)
                .unwrap()
                .mass_uncertainty_mev(),
            None
        );
    }

    #[test]
    fn rejects_non_positive_semidefinite_covariance_matrix() {
        let p = rec(6, 7, 13.0, Some(1.0), MassConvention::NeutralAtom);
        let d = rec(6, 6, 12.0, Some(1.0), MassConvention::NeutralAtom);
        let n = rec(0, 1, 1.0, Some(1.0), MassConvention::FreeParticle);
        let cov = MassCovariance3::new(0.9, 0.9, -0.9).unwrap();
        assert_eq!(
            neutron_separation_energy(p, d, n, Some(cov)),
            Err(QValueError::InvalidCovariance)
        );
    }
}
