//! Independent AME2026 mass-derived reaction-energy regression benchmarks.
//!
//! The fixed-width rows below encode values from the official AME2026 mass table.
//! Derived energies are compared with the corresponding rct1/rct2 published entries.
//! Missing covariance is deliberately not replaced by independence.

use crate::{
    alpha_decay_q_value, neutron_separation_energy, parse_ame2026_mass_table,
    proton_separation_energy, MassConvention, MassDataStatus, MassEvaluation, MassRecord,
};

fn mass_row(
    z: u16,
    n: u16,
    a: u16,
    symbol: &str,
    integer_mass: &str,
    fractional_micro_u: &str,
    uncertainty_micro_u: &str,
) -> String {
    let mut bytes = vec![b' '; 135];
    let fields = [
        (1, 4, format!("{:>3}", i32::from(n) - i32::from(z))),
        (4, 9, format!("{n:>5}")),
        (9, 14, format!("{z:>5}")),
        (14, 19, format!("{a:>5}")),
        (20, 23, format!("{symbol:<3}")),
        (28, 42, format!("{:>14}", "0.0")),
        (106, 109, format!("{integer_mass:>3}")),
        (110, 123, format!("{fractional_micro_u:>13}")),
        (123, 135, format!("{uncertainty_micro_u:>12}")),
    ];
    bytes[0] = b'0';
    for (start, end, value) in fields {
        assert_eq!(value.len(), end - start);
        bytes[start..end].copy_from_slice(value.as_bytes());
    }
    String::from_utf8(bytes).expect("ASCII AME2026 row")
}

fn ame2026_mass_rows() -> String {
    [
        mass_row(0, 1, 1, "n", "1", "008664.91590", "0.00047"),
        mass_row(1, 0, 1, "H", "1", "007825.03191", "0.00001"),
        mass_row(1, 2, 3, "H", "3", "016049.28140", "0.00003"),
        mass_row(2, 1, 3, "He", "3", "016029.32199", "0.00002"),
        mass_row(2, 2, 4, "He", "4", "002603.25465", "0.00004"),
        mass_row(4, 4, 8, "Be", "8", "005305.103", "0.037"),
    ]
    .join("\n")
}

fn mass(z: u16, a: u16) -> MassRecord {
    let entries = parse_ame2026_mass_table(&ame2026_mass_rows()).expect("AME2026 rows parse");
    entries
        .iter()
        .find(|entry| {
            let nuclide = entry.record().state().nuclide();
            nuclide.proton_number() == z && nuclide.mass_number() == u32::from(a)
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
    let q = proton_separation_energy(parent, residual, hydrogen, None).expect("proton separation");
    let rct2_sp_kev = 19_813.87;
    let difference_kev = (q.q_mev() * 1_000.0 - rct2_sp_kev).abs();

    assert!(difference_kev < 0.01, "difference={difference_kev} keV");
    assert_eq!(q.mass_uncertainty_mev(), None);
}
