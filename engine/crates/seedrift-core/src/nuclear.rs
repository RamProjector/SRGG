//! Nuclide identity and strong/electromagnetic reaction bookkeeping.
//!
//! This module deliberately does not contain a nuclide mass table or reaction
//! rates. It provides exact integer conservation checks before those data
//! sources and numerical solvers are introduced.

/// Integer identity of a nuclide. This is a bookkeeping identity, not a claim
/// that every possible (Z, N) pair is experimentally observed or bound.
#[derive(Clone, Copy, Debug, Eq, Hash, Ord, PartialEq, PartialOrd)]
pub struct Nuclide {
    protons: u16,
    neutrons: u16,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum NuclideError {
    NoNucleons,
}

impl Nuclide {
    /// Creates a nuclide from proton number Z and neutron number N.
    /// A free neutron (Z=0, N=1) is valid; an empty nucleus is not.
    pub const fn new(protons: u16, neutrons: u16) -> Result<Self, NuclideError> {
        if protons == 0 && neutrons == 0 {
            return Err(NuclideError::NoNucleons);
        }
        Ok(Self { protons, neutrons })
    }

    pub const fn proton_number(self) -> u16 {
        self.protons
    }

    pub const fn neutron_number(self) -> u16 {
        self.neutrons
    }

    pub const fn mass_number(self) -> u32 {
        self.protons as u32 + self.neutrons as u32
    }
}

/// A positive integer number of identical nuclides in one reaction side.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct ReactionTerm {
    nuclide: Nuclide,
    multiplicity: u32,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ReactionTermError {
    ZeroMultiplicity,
}

impl ReactionTerm {
    pub const fn new(nuclide: Nuclide, multiplicity: u32) -> Result<Self, ReactionTermError> {
        if multiplicity == 0 {
            return Err(ReactionTermError::ZeroMultiplicity);
        }
        Ok(Self {
            nuclide,
            multiplicity,
        })
    }

    pub const fn nuclide(self) -> Nuclide {
        self.nuclide
    }

    pub const fn multiplicity(self) -> u32 {
        self.multiplicity
    }
}

/// A nuclear reaction represented by nuclide-only reactants and products.
///
/// This first contract is intentionally limited to strong/electromagnetic
/// nuclear reactions. Weak reactions require explicit lepton species and
/// lepton-number accounting; they must not be forced through this type.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct NuclearReaction {
    reactants: Vec<ReactionTerm>,
    products: Vec<ReactionTerm>,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ReactionError {
    EmptyReactants,
    EmptyProducts,
    CountOverflow,
    BaryonNumberNotConserved { reactants: u64, products: u64 },
    ElectricChargeNotConserved { reactants: u64, products: u64 },
}

impl NuclearReaction {
    pub fn new(
        reactants: Vec<ReactionTerm>,
        products: Vec<ReactionTerm>,
    ) -> Result<Self, ReactionError> {
        if reactants.is_empty() {
            return Err(ReactionError::EmptyReactants);
        }
        if products.is_empty() {
            return Err(ReactionError::EmptyProducts);
        }
        let reaction = Self {
            reactants,
            products,
        };
        reaction.validate_conservation()?;
        Ok(reaction)
    }

    pub fn reactants(&self) -> &[ReactionTerm] {
        &self.reactants
    }

    pub fn products(&self) -> &[ReactionTerm] {
        &self.products
    }

    /// Checks exact baryon-number and electric-charge conservation using
    /// integer arithmetic. No floating-point tolerance is involved.
    pub fn validate_conservation(&self) -> Result<(), ReactionError> {
        let (reactant_baryons, reactant_charge) = totals(&self.reactants)?;
        let (product_baryons, product_charge) = totals(&self.products)?;

        if reactant_baryons != product_baryons {
            return Err(ReactionError::BaryonNumberNotConserved {
                reactants: reactant_baryons,
                products: product_baryons,
            });
        }
        if reactant_charge != product_charge {
            return Err(ReactionError::ElectricChargeNotConserved {
                reactants: reactant_charge,
                products: product_charge,
            });
        }
        Ok(())
    }
}

fn totals(terms: &[ReactionTerm]) -> Result<(u64, u64), ReactionError> {
    terms
        .iter()
        .try_fold((0_u64, 0_u64), |(baryons, charge), term| {
            let count = u64::from(term.multiplicity);
            let next_baryons = u64::from(term.nuclide.mass_number())
                .checked_mul(count)
                .and_then(|value| baryons.checked_add(value))
                .ok_or(ReactionError::CountOverflow)?;
            let next_charge = u64::from(term.nuclide.proton_number())
                .checked_mul(count)
                .and_then(|value| charge.checked_add(value))
                .ok_or(ReactionError::CountOverflow)?;
            Ok((next_baryons, next_charge))
        })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn nuclide(z: u16, n: u16) -> Nuclide {
        Nuclide::new(z, n).expect("valid non-empty nuclide")
    }

    fn term(z: u16, n: u16, multiplicity: u32) -> ReactionTerm {
        ReactionTerm::new(nuclide(z, n), multiplicity).expect("positive multiplicity")
    }

    #[test]
    fn accepts_neutron_and_rejects_empty_nuclide() {
        assert_eq!(nuclide(0, 1).mass_number(), 1);
        assert_eq!(Nuclide::new(0, 0), Err(NuclideError::NoNucleons));
    }

    #[test]
    fn derives_mass_number_from_protons_and_neutrons() {
        let helium_four = nuclide(2, 2);
        assert_eq!(helium_four.proton_number(), 2);
        assert_eq!(helium_four.neutron_number(), 2);
        assert_eq!(helium_four.mass_number(), 4);
    }

    #[test]
    fn rejects_zero_reaction_multiplicity() {
        assert_eq!(
            ReactionTerm::new(nuclide(1, 0), 0),
            Err(ReactionTermError::ZeroMultiplicity)
        );
    }

    #[test]
    fn conserves_baryon_number_and_charge_for_alpha_fusion_example() {
        // 2 helium-4 nuclei -> beryllium-8 (bookkeeping example).
        let reaction = NuclearReaction::new(vec![term(2, 2, 2)], vec![term(4, 4, 1)])
            .expect("conserved reaction");
        assert_eq!(reaction.validate_conservation(), Ok(()));
    }

    #[test]
    fn rejects_baryon_number_violation() {
        let result = NuclearReaction::new(vec![term(1, 0, 1)], vec![term(1, 1, 1)]);
        assert_eq!(
            result,
            Err(ReactionError::BaryonNumberNotConserved {
                reactants: 1,
                products: 2,
            })
        );
    }

    #[test]
    fn rejects_charge_violation_even_when_baryon_number_matches() {
        let result = NuclearReaction::new(vec![term(1, 1, 1)], vec![term(0, 2, 1)]);
        assert_eq!(
            result,
            Err(ReactionError::ElectricChargeNotConserved {
                reactants: 1,
                products: 0,
            })
        );
    }

    #[test]
    fn rejects_empty_reaction_sides() {
        assert_eq!(
            NuclearReaction::new(vec![], vec![term(1, 0, 1)]),
            Err(ReactionError::EmptyReactants)
        );
        assert_eq!(
            NuclearReaction::new(vec![term(1, 0, 1)], vec![]),
            Err(ReactionError::EmptyProducts)
        );
    }

    #[test]
    fn multiplicities_are_included_in_conservation_totals() {
        let reaction =
            NuclearReaction::new(vec![term(1, 0, 2), term(0, 1, 2)], vec![term(1, 1, 2)])
                .expect("same total proton and neutron counts");
        assert_eq!(reaction.reactants().len(), 2);
        assert_eq!(reaction.products()[0].multiplicity(), 2);
    }
}


/// Deterministic expected-population model for one radioactive state.
///
/// This represents the ensemble expectation under a constant, memoryless
/// decay rate. It does not sample individual decay events or encode branches.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct RadioactiveDecay {
    half_life_seconds: f64,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum DecayError {
    InvalidHalfLife,
    InvalidElapsedTime,
    InvalidInitialPopulation,
}

impl RadioactiveDecay {
    /// Constructs a decay law from a finite, strictly positive half-life.
    pub fn from_half_life_seconds(half_life_seconds: f64) -> Result<Self, DecayError> {
        if !half_life_seconds.is_finite() || half_life_seconds <= 0.0 {
            return Err(DecayError::InvalidHalfLife);
        }
        Ok(Self { half_life_seconds })
    }

    pub const fn half_life_seconds(self) -> f64 {
        self.half_life_seconds
    }

    /// Fraction of the initial population expected to remain after elapsed time.
    pub fn remaining_fraction(self, elapsed_seconds: f64) -> Result<f64, DecayError> {
        if !elapsed_seconds.is_finite() || elapsed_seconds < 0.0 {
            return Err(DecayError::InvalidElapsedTime);
        }
        let half_lives = elapsed_seconds / self.half_life_seconds;
        Ok((-std::f64::consts::LN_2 * half_lives).exp())
    }

    /// Fraction expected to have decayed; exp_m1 preserves small-time precision.
    pub fn decayed_fraction(self, elapsed_seconds: f64) -> Result<f64, DecayError> {
        if !elapsed_seconds.is_finite() || elapsed_seconds < 0.0 {
            return Err(DecayError::InvalidElapsedTime);
        }
        let half_lives = elapsed_seconds / self.half_life_seconds;
        Ok(-(-std::f64::consts::LN_2 * half_lives).exp_m1())
    }

    /// Expected remaining population. A non-integer result is an ensemble mean.
    pub fn expected_remaining(
        self,
        initial_population: f64,
        elapsed_seconds: f64,
    ) -> Result<f64, DecayError> {
        if !initial_population.is_finite() || initial_population < 0.0 {
            return Err(DecayError::InvalidInitialPopulation);
        }
        Ok(initial_population * self.remaining_fraction(elapsed_seconds)?)
    }
}

#[cfg(test)]
mod radioactive_decay_tests {
    use super::*;

    fn decay(half_life: f64) -> RadioactiveDecay {
        RadioactiveDecay::from_half_life_seconds(half_life).expect("valid half-life")
    }

    #[test]
    fn decay_is_exactly_zero_at_zero_elapsed_time() {
        let law = decay(10.0);
        assert_eq!(law.remaining_fraction(0.0), Ok(1.0));
        assert_eq!(law.decayed_fraction(0.0), Ok(0.0));
    }

    #[test]
    fn half_life_leaves_half_the_expected_population() {
        assert!((decay(10.0).remaining_fraction(10.0).unwrap() - 0.5).abs() < 1e-15);
    }

    #[test]
    fn integer_half_lives_match_powers_of_two() {
        let law = decay(2.0);
        for n in 0..12 {
            let expected = 2.0_f64.powi(-(n as i32));
            assert!((law.remaining_fraction(2.0 * n as f64).unwrap() - expected).abs() < 1e-14);
        }
    }

    #[test]
    fn small_time_decayed_fraction_uses_stable_evaluation() {
        let fraction = decay(1.0).decayed_fraction(1e-12).unwrap();
        assert!(fraction > 0.0);
        assert!((fraction / (std::f64::consts::LN_2 * 1e-12) - 1.0).abs() < 1e-10);
    }

    #[test]
    fn large_elapsed_time_approaches_complete_decay() {
        assert_eq!(decay(1.0).remaining_fraction(1e6), Ok(0.0));
        assert_eq!(decay(1.0).decayed_fraction(1e6), Ok(1.0));
    }

    #[test]
    fn expected_population_scales_linearly_with_initial_population() {
        assert_eq!(decay(5.0).expected_remaining(100.0, 5.0), Ok(50.0));
    }

    #[test]
    fn rejects_invalid_half_life_and_time() {
        for value in [0.0, -1.0, f64::NAN, f64::INFINITY] {
            assert_eq!(
                RadioactiveDecay::from_half_life_seconds(value),
                Err(DecayError::InvalidHalfLife)
            );
        }
        let law = decay(1.0);
        for value in [-1.0, f64::NAN, f64::INFINITY] {
            assert_eq!(
                law.remaining_fraction(value),
                Err(DecayError::InvalidElapsedTime)
            );
        }
    }

    #[test]
    fn rejects_invalid_initial_population() {
        let law = decay(1.0);
        for value in [-1.0, f64::NAN, f64::INFINITY] {
            assert_eq!(
                law.expected_remaining(value, 0.0),
                Err(DecayError::InvalidInitialPopulation)
            );
        }
    }

    #[test]
    fn exponential_decay_obeys_semigroup_property() {
        let law = decay(3.0);
        let sequential =
            law.remaining_fraction(2.0).unwrap() * law.remaining_fraction(7.0).unwrap();
        let combined = law.remaining_fraction(9.0).unwrap();
        assert!((sequential - combined).abs() < 1e-15);
    }

    #[test]
    fn remaining_fraction_is_monotonic_and_bounded() {
        let law = decay(4.0);
        let values: Vec<_> = (0..100)
            .map(|step| law.remaining_fraction(step as f64).unwrap())
            .collect();
        assert!(values.iter().all(|value| (0.0..=1.0).contains(value)));
        assert!(values.windows(2).all(|pair| pair[1] <= pair[0]));
    }
}


#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum BatemanError {
    InvalidPopulation,
    InvalidDecayConstant,
    InvalidBranchingFraction,
    InvalidElapsedTime,
}

/// Analytic two-member parent -> daughter decay chain for constant rates.
///
/// The branching fraction is the fraction of parent decays feeding this
/// daughter. Other branches are not represented by this two-member result.
pub fn two_member_decay_chain(
    parent_initial: f64,
    daughter_initial: f64,
    parent_decay_constant_per_second: f64,
    daughter_decay_constant_per_second: f64,
    branching_fraction: f64,
    elapsed_seconds: f64,
) -> Result<(f64, f64), BatemanError> {
    if !parent_initial.is_finite()
        || parent_initial < 0.0
        || !daughter_initial.is_finite()
        || daughter_initial < 0.0
    {
        return Err(BatemanError::InvalidPopulation);
    }
    if !parent_decay_constant_per_second.is_finite()
        || parent_decay_constant_per_second < 0.0
        || !daughter_decay_constant_per_second.is_finite()
        || daughter_decay_constant_per_second < 0.0
    {
        return Err(BatemanError::InvalidDecayConstant);
    }
    if !branching_fraction.is_finite() || !(0.0..=1.0).contains(&branching_fraction) {
        return Err(BatemanError::InvalidBranchingFraction);
    }
    if !elapsed_seconds.is_finite() || elapsed_seconds < 0.0 {
        return Err(BatemanError::InvalidElapsedTime);
    }

    let parent_rate = parent_decay_constant_per_second;
    let daughter_rate = daughter_decay_constant_per_second;
    let parent_survival = (-parent_rate * elapsed_seconds).exp();
    let daughter_survival = (-daughter_rate * elapsed_seconds).exp();
    let parent_final = parent_initial * parent_survival;
    let rate_difference = daughter_rate - parent_rate;

    let integrated_parent = if rate_difference == 0.0 {
        elapsed_seconds * parent_survival
    } else if rate_difference > 0.0 {
        parent_survival * (-(-rate_difference * elapsed_seconds).exp_m1())
            / rate_difference
    } else {
        daughter_survival * (rate_difference * elapsed_seconds).exp_m1()
            / rate_difference
    };

    let daughter_source =
        branching_fraction * parent_rate * parent_initial * integrated_parent;
    let daughter_final = daughter_initial * daughter_survival + daughter_source;

    Ok((parent_final, daughter_final))
}

#[cfg(test)]
mod bateman_tests {
    use super::*;

    fn evolve(
        parent_rate: f64,
        daughter_rate: f64,
        branch: f64,
        elapsed: f64,
    ) -> (f64, f64) {
        two_member_decay_chain(100.0, 0.0, parent_rate, daughter_rate, branch, elapsed)
            .expect("valid decay chain")
    }

    #[test]
    fn equal_decay_constants_use_analytic_limit() {
        let (parent, daughter) = evolve(0.2, 0.2, 1.0, 3.0);
        let expected_parent = 100.0 * (-0.6_f64).exp();
        let expected_daughter = 100.0 * 0.2 * 3.0 * (-0.6_f64).exp();
        assert!((parent - expected_parent).abs() < 1e-13);
        assert!((daughter - expected_daughter).abs() < 1e-13);
    }

    #[test]
    fn unequal_rates_match_bateman_solution() {
        let (parent, daughter) = evolve(0.5, 0.1, 1.0, 2.0);
        let expected_parent = 100.0 * (-1.0_f64).exp();
        let expected_daughter =
            100.0 * 0.5 / (0.1 - 0.5) * ((-1.0_f64).exp() - (-0.2_f64).exp());
        assert!((parent - expected_parent).abs() < 1e-13);
        assert!((daughter - expected_daughter).abs() < 1e-13);
    }

    #[test]
    fn near_equal_rates_remain_finite_and_continuous() {
        let equal = evolve(0.2, 0.2, 1.0, 3.0).1;
        let near = evolve(0.2, 0.2 + 1e-12, 1.0, 3.0).1;
        assert!(near.is_finite());
        assert!((near - equal).abs() < 1e-9);
    }

    #[test]
    fn zero_branching_produces_no_daughter_from_parent() {
        let (_, daughter) = evolve(0.5, 0.1, 0.0, 2.0);
        assert_eq!(daughter, 0.0);
    }

    #[test]
    fn zero_parent_rate_preserves_parent_and_daughter() {
        let (parent, daughter) = two_member_decay_chain(10.0, 4.0, 0.0, 0.0, 1.0, 50.0)
            .expect("valid stable chain");
        assert_eq!((parent, daughter), (10.0, 4.0));
    }

    #[test]
    fn invalid_chain_inputs_are_rejected() {
        assert_eq!(
            two_member_decay_chain(-1.0, 0.0, 1.0, 1.0, 1.0, 1.0),
            Err(BatemanError::InvalidPopulation)
        );
        assert_eq!(
            two_member_decay_chain(1.0, 0.0, -1.0, 1.0, 1.0, 1.0),
            Err(BatemanError::InvalidDecayConstant)
        );
        assert_eq!(
            two_member_decay_chain(1.0, 0.0, 1.0, 1.0, 1.1, 1.0),
            Err(BatemanError::InvalidBranchingFraction)
        );
        assert_eq!(
            two_member_decay_chain(1.0, 0.0, 1.0, 1.0, 1.0, -1.0),
            Err(BatemanError::InvalidElapsedTime)
        );
    }
}
