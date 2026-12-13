#!/usr/bin/env python3
"""Dense global PSD audit for the pinned AME2026 covariance matrix.

The source is rounded decimal data. The reported tolerance therefore covers
floating-point eigensolver roundoff only; it does not erase source-rounding
uncertainty or turn a materially negative eigenvalue into an acceptable result.
"""
from __future__ import annotations

import argparse
import math
import sys
from pathlib import Path

import numpy as np


def load_matrix(path: Path) -> tuple[np.ndarray, int, int]:
    records: list[tuple[int, int, float]] = []
    codes: set[int] = set()
    previous: tuple[int, int] | None = None
    physical_lines = 0

    with path.open("r", encoding="ascii") as source:
        for line_number, line in enumerate(source, 1):
            physical_lines += 1
            fields = line.split()
            if not fields:
                continue
            try:
                first = int(fields[0])
            except ValueError:
                continue
            if len(fields) != 3:
                raise ValueError(f"line {line_number}: numeric row must have exactly 3 fields")
            try:
                second = int(fields[1])
                value = float(fields[2])
            except ValueError as error:
                raise ValueError(f"line {line_number}: malformed numeric covariance row") from error
            if first < second:
                raise ValueError(f"line {line_number}: row is not in lower-triangle order")
            if not math.isfinite(value):
                raise ValueError(f"line {line_number}: non-finite covariance")
            pair = (first, second)
            if previous is not None and pair <= previous:
                raise ValueError(f"line {line_number}: duplicate or out-of-order pair {pair}")
            previous = pair
            if first == second and value < 0.0:
                raise ValueError(f"line {line_number}: negative diagonal variance")
            records.append((first, second, value))
            codes.add(first)
            codes.add(second)

    ordered_codes = sorted(codes)
    expected = len(ordered_codes) * (len(ordered_codes) + 1) // 2
    if len(records) != expected:
        raise ValueError(f"expected {expected} lower-triangle records, found {len(records)}")

    indices = {code: index for index, code in enumerate(ordered_codes)}
    matrix = np.zeros((len(ordered_codes), len(ordered_codes)), dtype=np.float64)
    seen_diagonal: set[int] = set()
    for first, second, value in records:
        i, j = indices[first], indices[second]
        matrix[i, j] = value
        matrix[j, i] = value
        if first == second:
            seen_diagonal.add(first)
    missing = codes.difference(seen_diagonal)
    if missing:
        raise ValueError(f"{len(missing)} covariance codes have no diagonal variance")
    return matrix, physical_lines, len(records)


def audit(path: Path) -> int:
    matrix, physical_lines, entries = load_matrix(path)
    eigenvalues = np.linalg.eigvalsh(matrix, UPLO="L")
    spectral_scale = float(np.max(np.abs(eigenvalues)))
    tolerance = (
        spectral_scale * np.finfo(np.float64).eps * matrix.shape[0] * 100.0
        if spectral_scale
        else 0.0
    )
    minimum = float(eigenvalues[0])
    maximum = float(eigenvalues[-1])
    material_negative = int(np.count_nonzero(eigenvalues < -tolerance))
    numerical_zero = int(np.count_nonzero(np.abs(eigenvalues) <= tolerance))
    negative_total = int(np.count_nonzero(eigenvalues < 0.0))

    print(f"source={path}")
    print(f"physical_lines={physical_lines}")
    print(f"covariance_entries={entries}")
    print(f"matrix_dimension={matrix.shape[0]}")
    print(f"matrix_bytes={matrix.nbytes}")
    print(f"eigenvalue_min_nu2={minimum:.17g}")
    print(f"eigenvalue_max_nu2={maximum:.17g}")
    print(f"spectral_scale_nu2={spectral_scale:.17g}")
    print(f"floating_point_tolerance_nu2={tolerance:.17g}")
    print(f"negative_eigenvalues_total={negative_total}")
    print(f"eigenvalues_within_roundoff_tolerance={numerical_zero}")
    print(f"materially_negative_eigenvalues={material_negative}")
    if material_negative:
        print(
            "PSD_RESULT=FAIL: covariance matrix has eigenvalues below the "
            "floating-point roundoff tolerance"
        )
        return 1
    print("PSD_RESULT=PASS_WITH_NUMERICAL_TOLERANCE")
    print(
        "NOTE=This checks the rounded source matrix numerically; it does not "
        "recover pre-rounding covariance estimates."
    )
    return 0


def self_test() -> int:
    positive = np.array([[2.0, 1.0], [1.0, 2.0]])
    indefinite = np.array([[1.0, 2.0], [2.0, 1.0]])
    assert np.linalg.eigvalsh(positive)[0] > 0.0
    assert np.linalg.eigvalsh(indefinite)[0] < 0.0
    print("self_test=passed")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", nargs="?", type=Path)
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    if args.source is None:
        parser.error("source path is required unless --self-test is used")
    try:
        return audit(args.source)
    except (OSError, UnicodeError, ValueError, np.linalg.LinAlgError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
