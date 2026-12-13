//! Independent AME2026 mass-derived reaction-energy regression benchmarks.
//!
//! Values below are transcribed from the official AMDC mass.mas26 table.
//! Their derived energies are compared with the corresponding rct1/rct2
//! entries. Missing covariance is deliberately not replaced by independence.

use crate::{
    alpha_decay_q_value, neutron_separation_energy, parse_ame2026_mass_table,
    proton_separation_energy, MassConvention, MassDataStatus, MassEvaluation, MassRecord,
    U_C2_MEV_CODATA_2022,
};

const AME2026_ROWS: &str = r#"0  1    1    0    1  n         8071.31807     0.00044       0.0        0.0     B-    782.3470     0.0004    1 008664.91590     0.00047
   -1    0    1    1 H          7288.97108     0.00001      0.0      0.0   B-      *                1 007825.03191    0.00001
0  1    2    1    3 H         14949.81099    0.00002   2827.265    0.000 B-     18.592    0.000   3 016049.28140    0.00003
   -1    1    2    3 He        14931.21892    0.00002   2572.680    0.000 B- -13736#    2000#      3 016029.32199    0.00002
0  2    3    1    4 He         2424.91636    0.00004   7073.915    0.000 B- -22898.274  212.132   4 002603.25465    0.00004
0  0    4    4    8 Be         4941.673      0.035     7062.435    0.004 B- -17979.931    1.000   8 005305.103      0.037
"#;

fn mass(z: u16, a: u16) -> MassRecord {
    let entries = parse_ame2026_mass_table(AME2026_ROWS).expect("official AME2026 rows parse");
    entries
        .iter()
        .find(|entry| {
            let nuclide = entry.record().state().nuclide();
            nuclide.proton_number() == z && nuclide.mass_number() == a
        })
        .unwrap_or_else(|| panic!("missing AME2026 nuclide Z={z}, A={a}"))
        .record()
}

fn free_neutron() -> MassRecord {
    let neutral_neutron_row = mass(0, 1);
    MassRecord::new(
        neutral_neutron_row.state(),
        MassConvention::FreeParticle,
        neutral_neutron_row.mass_u(),
        neutral_neutron_row.standard_uncertainty_u(),
        MassEvaluation::Ame2026,
        MassDataStatus::Evaluated,
    )
    .expect("free neutron mass record")
}

#[test]
fn ame2026_mass_derived_alpha_q_matches_rct1_beryllium_eight() {
    let parent = mass(4, 8);
    let helium = mass(2, 4);
    let q = alpha_decay_q_value(parent, helium, helium, None).expect("alpha Q");
    let rct1_q_alpha_kev = 91.84;
    let difference_kev = (q.q_mev() * 1_000.0 - rct1_q_alpha_kev).abs();

    assert!(difference_kev < 0.01, "difference={difference_kev} keV");
    assert_eq!(q.mass_uncertainty_mev(), None);
    assert!(q.contains_extrapolated_input());
    assert!(U_C2_MEV_CODATA_2022.is_finite());
}

#[test]
fn ame2026_mass_derived_neutron_separation_matches_rct2_helium_four() {
    let parent = mass(2, 4);
    let daughter = mass(2, 3);
    let q = neutron_separation_energy(parent, daughter, free_neutron(), None)
        .expect("neutron separation");
    let rct2_sn_kev = 20_577.62;
    let difference_kev = (q.q_mev() * 1_000.0 - rct2_sn_kev).abs();

    assert!(difference_kev < 0.01, "difference={difference_kev} keV");
    assert_eq!(q.mass_uncertainty_mev(), None);
}

#[test]
fn ame2026_mass_derived_proton_separation_matches_rct2_helium_four() {
    let parent = mass(2, 4);
    let residual = mass(1, 3);
    let hydrogen = mass(1, 1);
    let q = proton_separation_energy(parent, residual, hydrogen, None)
        .expect("proton separation");
    let rct2_sp_kev = 19_813.87;
    let difference_kev = (q.q_mev() * 1_000.0 - rct2_sp_kev).abs();

    assert!(difference_kev < 0.01, "difference={difference_kev} keV");
    assert_eq!(q.mass_uncertainty_mev(), None);
}
