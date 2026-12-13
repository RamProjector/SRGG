//! Extract and validate a selected real AME2026 covariance block.
//!
//! Usage:
//!   cargo run -p seedrift-core --bin ame-covariance-block-audit -- covariance.mas26 CODE CODE CODE
//!
//! Codes use the raw AME2026 nuclide encoding AAA*10000 + ZZZ*10 + isomer.
//! This command retains source-line provenance and validates the selected
//! three-mass covariance mapping without loading the full archive.

use seedrift_core::{Ame2026CovarianceBlock, Ame2026CovarianceCode};
use std::env;
use std::fs::File;
use std::io::BufReader;
use std::process::ExitCode;

fn run() -> Result<(), String> {
    let args: Vec<String> = env::args().skip(1).collect();
    if args.len() != 4 {
        return Err(
            "usage: ame-covariance-block-audit <covariance.mas26> <code1> <code2> <code3>"
                .to_owned(),
        );
    }
    let codes: Vec<Ame2026CovarianceCode> = args[1..]
        .iter()
        .map(|raw| {
            let value = raw
                .parse::<u32>()
                .map_err(|error| format!("invalid nuclide code {raw:?}: {error}"))?;
            Ame2026CovarianceCode::from_raw(value)
                .map_err(|error| format!("invalid AME2026 code {value}: {error:?}"))
        })
        .collect::<Result<_, _>>()?;
    let file = File::open(&args[0]).map_err(|error| format!("{}: {error}", args[0]))?;
    let block = Ame2026CovarianceBlock::from_reader(&codes, BufReader::new(file))
        .map_err(|error| format!("{}: {error:?}", args[0]))?;
    let mapped = block
        .mass_covariance3(codes[0], codes[1], codes[2])
        .map_err(|error| format!("three-mass mapping failed: {error:?}"))?;

    println!("source={}", args[0]);
    println!("dimension={}", block.dimension());
    for row in 0..block.dimension() {
        for column in 0..block.dimension() {
            println!(
                "code_{}_code_{} covariance_nu2={:.12e} covariance_u2={:.12e} source_line={}",
                codes[row].raw(),
                codes[column].raw(),
                block.covariance_nu2(row, column).expect("complete block"),
                block.covariance_u2(row, column).expect("complete block"),
                block
                    .source_line_number(row, column)
                    .expect("source provenance")
            );
        }
    }
    println!("mapped_first_second_u2={:.12e}", mapped.first_second_u2());
    println!("mapped_first_third_u2={:.12e}", mapped.first_third_u2());
    println!("mapped_second_third_u2={:.12e}", mapped.second_third_u2());
    Ok(())
}

fn main() -> ExitCode {
    match run() {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => {
            eprintln!("{error}");
            ExitCode::FAILURE
        }
    }
}
