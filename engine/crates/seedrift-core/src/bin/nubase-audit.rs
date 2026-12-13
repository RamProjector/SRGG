//! Reproducible whole-file audit for an official NUBASE2026 ASCII source file.
//!
//! Usage from the engine workspace:
//!   cargo run -p seedrift-core --bin nubase-audit -- /path/to/nubase.mas26.txt
//!
//! Pin the exact source bytes separately with:
//!   sha256sum /path/to/nubase.mas26.txt
//!
//! This command reports parser coverage; it does not infer branch provenance,
//! decay products, or whether ASCII branch intensities were directly measured.

use seedrift_core::{parse_nubase2026_table, NubaseDecayDatumKind, NubaseDecayIntensity};
use std::collections::BTreeMap;
use std::env;
use std::fs;
use std::process::ExitCode;

fn main() -> ExitCode {
    let Some(path) = env::args_os().nth(1) else {
        eprintln!("usage: nubase-audit <path-to-nubase.mas26.txt>");
        return ExitCode::from(2);
    };

    let bytes = match fs::read(&path) {
        Ok(bytes) => bytes,
        Err(error) => {
            eprintln!("cannot read source file: {error}");
            return ExitCode::FAILURE;
        }
    };
    let source = match std::str::from_utf8(&bytes) {
        Ok(source) => source,
        Err(error) => {
            eprintln!("source is not valid UTF-8: {error}");
            return ExitCode::FAILURE;
        }
    };
    let entries = match parse_nubase2026_table(source) {
        Ok(entries) => entries,
        Err(error) => {
            eprintln!("NUBASE parser rejected a data row: {error:?}");
            return ExitCode::FAILURE;
        }
    };

    let physical_lines = source.lines().count();
    let comment_lines = source
        .lines()
        .filter(|line| line.trim_start().starts_with('#'))
        .count();
    let mut mode_counts = BTreeMap::<String, usize>::new();
    let mut intensity_counts = BTreeMap::<&'static str, usize>::new();
    let mut unparsed_examples = Vec::new();
    let mut unparsed_total = 0usize;
    let mut decay_modes = 0usize;
    let mut abundances = 0usize;
    let mut unspecified_decay_mode_intensities = 0usize;

    for entry in &entries {
        for datum in entry.decay_data() {
            match datum.kind() {
                NubaseDecayDatumKind::DecayMode => decay_modes += 1,
                NubaseDecayDatumKind::IsotopicAbundance => abundances += 1,
            }
            *mode_counts.entry(datum.mode().to_owned()).or_default() += 1;

            let class = match datum.intensity() {
                NubaseDecayIntensity::Unspecified => {
                    if datum.kind() == NubaseDecayDatumKind::DecayMode {
                        unspecified_decay_mode_intensities += 1;
                    }
                    "unspecified"
                }
                NubaseDecayIntensity::Unknown => "unknown",
                NubaseDecayIntensity::Exact { .. } => "exact",
                NubaseDecayIntensity::Approximate { .. } => "approximate",
                NubaseDecayIntensity::LessThan { .. } => "less-than",
                NubaseDecayIntensity::GreaterThan { .. } => "greater-than",
                NubaseDecayIntensity::NumericWithMarker { .. } => "numeric-with-marker",
                NubaseDecayIntensity::Unparsed { raw } => {
                    unparsed_total += 1;
                    if unparsed_examples.len() < 20 {
                        unparsed_examples.push(format!(
                            "line {}: mode={} token={:?} intensity={:?}",
                            entry.source_line_number(),
                            datum.mode(),
                            datum.raw(),
                            raw
                        ));
                    }
                    "unparsed"
                }
            };
            *intensity_counts.entry(class).or_default() += 1;
        }
    }

    println!("source_bytes={}", bytes.len());
    println!("physical_lines={physical_lines}");
    println!("comment_lines={comment_lines}");
    println!("parsed_records={}", entries.len());
    println!("decay_mode_tokens={decay_modes}");
    println!("isotopic_abundance_tokens={abundances}");
    println!("unspecified_decay_mode_intensities={unspecified_decay_mode_intensities}");
    println!("intensity_classes:");
    for (class, count) in intensity_counts {
        println!("  {class}={count}");
    }
    println!("mode_frequencies:");
    for (mode, count) in mode_counts {
        println!("  {mode}={count}");
    }
    println!("unparsed_intensity_tokens={unparsed_total}");
    println!("unparsed_examples={}", unparsed_examples.len());
    for example in unparsed_examples {
        println!("  {example}");
    }

    if entries.len() != 6_151 {
        eprintln!(
            "WARNING: expected 6151 records for the cited NUBASE2026 distribution; observed {}. Confirm source edition and completeness.",
            entries.len()
        );
    }
    if unparsed_total == 0 {
        println!("NOTE: no unparsed intensity tokens were found in the full source.");
    } else {
        println!("WARNING: unparsed intensity tokens require grammar review before importer use.");
    }

    // Keep the pinned-edition audit fail-closed: a source edition/record-count
    // change or any newly encountered token syntax requires explicit review.
    if entries.len() != 6_151 || unparsed_total != 0 {
        return ExitCode::FAILURE;
    }

    ExitCode::SUCCESS
}
