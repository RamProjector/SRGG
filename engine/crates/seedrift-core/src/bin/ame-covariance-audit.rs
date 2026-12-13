//! Streaming audit for the official AME2026 covariance.mas26 source.
//!
//! Usage:
//!   cargo run -p seedrift-core --bin ame-covariance-audit -- covariance.mas26
//!
//! The source is large; this command processes it line by line and does not
//! materialize the covariance matrix in memory.

use seedrift_core::{parse_ame2026_covariance_line, Ame2026CovarianceCode};
use std::collections::{BTreeMap, BTreeSet};
use std::env;
use std::fs::File;
use std::io::{BufRead, BufReader};
use std::process::ExitCode;

fn audit(path: &str) -> Result<(), String> {
    let file = File::open(path).map_err(|error| format!("{path}: {error}"))?;
    let reader = BufReader::new(file);

    let mut physical_lines = 0usize;
    let mut entries = 0usize;
    let mut variances = 0usize;
    let mut negative_covariances = 0usize;
    let mut special_particle_entries = 0usize;
    let mut previous_pair: Option<(u32, u32)> = None;
    let mut referenced_codes = BTreeSet::new();
    let mut diagonal_codes = BTreeSet::new();
    let mut diagonal_variances = BTreeMap::new();
    let mut off_diagonal_values = Vec::new();
    let mut minimum = f64::INFINITY;
    let mut maximum = f64::NEG_INFINITY;

    for (line_index, line_result) in reader.lines().enumerate() {
        let line_number = line_index + 1;
        physical_lines += 1;
        let line = line_result.map_err(|error| format!("{path}:{line_number}: {error}"))?;
        let Some(entry) = parse_ame2026_covariance_line(&line, line_number)
            .map_err(|error| format!("{path}:{line_number}: {error:?}"))?
        else {
            continue;
        };

        let first = entry.first().raw();
        let second = entry.second().raw();
        let pair = (first, second);
        if previous_pair.is_some_and(|previous| pair <= previous) {
            return Err(format!(
                "{path}:{line_number}: covariance pairs are duplicated or out of order: {first} {second}"
            ));
        }
        previous_pair = Some(pair);

        entries += 1;
        let covariance = entry.covariance_nu2();
        minimum = minimum.min(covariance);
        maximum = maximum.max(covariance);
        if first == second {
            variances += 1;
            diagonal_codes.insert(first);
            diagonal_variances.insert(first, covariance);
        } else {
            off_diagonal_values.push((first, second, covariance));
            if covariance < 0.0 {
                negative_covariances += 1;
            }
        }

        if matches!(
            entry.first(),
            Ame2026CovarianceCode::PionPlus | Ame2026CovarianceCode::PionMinus
        ) || matches!(
            entry.second(),
            Ame2026CovarianceCode::PionPlus | Ame2026CovarianceCode::PionMinus
        ) {
            special_particle_entries += 1;
        }

        referenced_codes.insert(first);
        referenced_codes.insert(second);
    }

    let missing_diagonal: Vec<u32> = referenced_codes
        .difference(&diagonal_codes)
        .copied()
        .collect();

    let mut pairwise_bound_violations = 0usize;
    let mut maximum_absolute_correlation = 0.0_f64;
    for (first, second, covariance) in &off_diagonal_values {
        let variance_first = *diagonal_variances
            .get(first)
            .ok_or_else(|| format!("{path}: missing diagonal variance for code {first}"))?;
        let variance_second = *diagonal_variances
            .get(second)
            .ok_or_else(|| format!("{path}: missing diagonal variance for code {second}"))?;
        let denominator = (variance_first * variance_second).sqrt();
        if denominator == 0.0 {
            if *covariance != 0.0 {
                pairwise_bound_violations += 1;
            }
            continue;
        }
        let absolute_correlation = covariance.abs() / denominator;
        maximum_absolute_correlation = maximum_absolute_correlation.max(absolute_correlation);
        if absolute_correlation > 1.0 + 1e-10 {
            pairwise_bound_violations += 1;
        }
    }

    println!("file={path}");
    println!("physical_lines={physical_lines}");
    println!("covariance_entries={entries}");
    println!("unique_codes={}", referenced_codes.len());
    println!("diagonal_variances={variances}");
    println!("negative_off_diagonal_covariances={negative_covariances}");
    println!("pairwise_correlation_bound_violations={pairwise_bound_violations}");
    println!("maximum_absolute_pairwise_correlation={maximum_absolute_correlation}");
    println!("special_particle_entries={special_particle_entries}");
    println!("minimum_covariance_nu2={minimum}");
    println!("maximum_covariance_nu2={maximum}");
    let expected_lower_triangle_entries = referenced_codes.len() * (referenced_codes.len() + 1) / 2;

    println!("expected_lower_triangle_entries={expected_lower_triangle_entries}");
    println!("codes_missing_diagonal={}", missing_diagonal.len());
    for code in missing_diagonal.iter().take(20) {
        println!("  missing_diagonal_code={code}");
    }

    if entries == 0 {
        return Err(format!("{path}: no covariance records were parsed"));
    }
    if !missing_diagonal.is_empty() {
        return Err(format!(
            "{path}: {} referenced codes have no diagonal variance",
            missing_diagonal.len()
        ));
    }
    if entries != expected_lower_triangle_entries {
        return Err(format!(
            "{path}: expected {expected_lower_triangle_entries} lower-triangle entries, found {entries}"
        ));
    }
    if pairwise_bound_violations != 0 {
        return Err(format!(
            "{path}: {pairwise_bound_violations} covariance pairs violate |Cij| <= sqrt(Cii*Cjj)"
        ));
    }
    Ok(())
}

fn main() -> ExitCode {
    let Some(path) = env::args().nth(1) else {
        eprintln!("usage: ame-covariance-audit <covariance.mas26>");
        return ExitCode::from(2);
    };

    match audit(&path) {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => {
            eprintln!("{error}");
            ExitCode::FAILURE
        }
    }
}
