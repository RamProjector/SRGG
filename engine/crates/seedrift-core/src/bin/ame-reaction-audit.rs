//! Whole-file parser coverage audit for official AME2026 reaction tables.
//!
//! Usage:
//!   cargo run -p seedrift-core --bin ame-reaction-audit -- rct1.mas26 rct2.mas26
//!
//! This reports parser coverage and raw marker states. It does not independently
//! establish the provenance of each evaluated datum or replace AME papers.

use seedrift_core::{
    parse_ame2026_reaction_table, Ame2026ReactionTable, Ame2026ReactionValueStatus,
};
use std::env;
use std::fs;
use std::process::ExitCode;

fn audit(path: &str, table: Ame2026ReactionTable) -> Result<(), String> {
    let bytes = fs::read(path).map_err(|error| format!("{path}: {error}"))?;
    let source = std::str::from_utf8(&bytes)
        .map_err(|error| format!("{path}: source is not UTF-8: {error}"))?;
    let entries = parse_ame2026_reaction_table(source, table)
        .map_err(|error| format!("{path}: parser error: {error:?}"))?;

    let mut evaluated = 0usize;
    let mut estimated = 0usize;
    let mut unavailable = 0usize;
    let mut unspecified = 0usize;
    let mut other_markers = 0usize;
    let mut other_marker_examples = Vec::new();
    let mut uncertainty_missing = 0usize;
    for entry in &entries {
        for value in entry.values() {
            match value.status() {
                Ame2026ReactionValueStatus::Evaluated => evaluated += 1,
                Ame2026ReactionValueStatus::ExtrapolatedEstimate => estimated += 1,
                Ame2026ReactionValueStatus::Unavailable => unavailable += 1,
                Ame2026ReactionValueStatus::Unspecified => unspecified += 1,
                Ame2026ReactionValueStatus::OtherMarker => {
                    other_markers += 1;
                    if other_marker_examples.len() < 20 {
                        other_marker_examples.push(format!(
                            "line={} A={}{} Z={} column={} value={:?} uncertainty={:?}",
                            entry.source_line_number(),
                            entry.mass_number(),
                            entry.element_symbol(),
                            entry.proton_number(),
                            entry.values().iter().position(|candidate| std::ptr::eq(candidate, value)).unwrap_or(0) + 1,
                            value.raw_value(),
                            value.raw_uncertainty(),
                        ));
                    }
                },
            }
            if value.value_kev().is_some() && value.uncertainty_kev().is_none() {
                uncertainty_missing += 1;
            }
        }
    }

    println!("file={path}");
    println!("source_bytes={}", bytes.len());
    println!("physical_lines={}", source.lines().count());
    println!("parsed_nuclide_rows={}", entries.len());
    println!("value_slots={}", entries.len() * 6);
    println!("evaluated_values={evaluated}");
    println!("estimated_values={estimated}");
    println!("unavailable_values={unavailable}");
    println!("unspecified_values={unspecified}");
    println!("other_marker_values={other_markers}");
    for example in other_marker_examples {
        println!("  other_marker: {example}");
    }
    println!("values_without_uncertainty={uncertainty_missing}");
    Ok(())
}

fn main() -> ExitCode {
    let args: Vec<String> = env::args().skip(1).collect();
    if args.len() != 2 {
        eprintln!("usage: ame-reaction-audit <rct1.mas26> <rct2.mas26>");
        return ExitCode::from(2);
    }

    if let Err(error) = audit(&args[0], Ame2026ReactionTable::Table1) {
        eprintln!("{error}");
        return ExitCode::FAILURE;
    }
    if let Err(error) = audit(&args[1], Ame2026ReactionTable::Table2) {
        eprintln!("{error}");
        return ExitCode::FAILURE;
    }
    ExitCode::SUCCESS
}
