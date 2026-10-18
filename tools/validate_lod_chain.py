#!/usr/bin/env python3
"""DCC-agnostic LOD chain validator for Seedrift.

Validates that every asset's LOD chain stays inside the project's triangle
budget and that the chain is complete (LOD0..LODn, strictly decreasing).
Reads a JSON manifest so it can run in CI without a DCC or the engine.

Manifest format (see lod_manifest.example.json):
    {
      "assets": [
        {"name": "grazer", "type": "character", "lod_tris": [14200, 7600, 2900, 780]},
        {"name": "relay_obelisk", "type": "hero_prop", "lod_tris": [3800, 1400, 380]}
      ]
    }

Exit code 0 = all assets pass, 1 = at least one violation.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

# Triangle budgets per asset type, ordered LOD0 (highest) .. LODn.
LOD_BUDGETS: dict[str, list[int]] = {
    "character": [15000, 8000, 3000, 800],
    "hero_prop": [4000, 1500, 400],
    "small_prop": [500, 200],
    "creature": [9000, 4500, 1600, 500],
    "foliage": [1200, 500, 150],
}

# A LOD level must be at most this fraction of the level above it, otherwise the
# chain is not actually reducing cost and the LOD is wasted.
MAX_LOD_RATIO = 0.75


def validate_asset(asset: dict) -> list[str]:
    errors: list[str] = []
    name = asset.get("name", "<unnamed>")
    asset_type = asset.get("type", "")
    lod_tris = asset.get("lod_tris", [])

    budgets = LOD_BUDGETS.get(asset_type)
    if budgets is None:
        return [f"{name}: unknown asset type '{asset_type}' (known: {', '.join(sorted(LOD_BUDGETS))})"]

    if not lod_tris:
        return [f"{name}: no lod_tris provided"]

    if len(lod_tris) < len(budgets):
        errors.append(
            f"{name}: incomplete LOD chain — {len(lod_tris)} level(s) for type "
            f"'{asset_type}' which requires {len(budgets)} (LOD0..LOD{len(budgets) - 1})"
        )

    for index, count in enumerate(lod_tris):
        if index >= len(budgets):
            errors.append(f"{name}: LOD{index} ({count} tris) exceeds the {len(budgets)}-level budget for '{asset_type}'")
            continue
        budget = budgets[index]
        if count > budget:
            errors.append(f"{name} LOD{index}: {count} tris exceeds budget of {budget}")

    for index in range(1, len(lod_tris)):
        previous, current = lod_tris[index - 1], lod_tris[index]
        if current >= previous:
            errors.append(f"{name} LOD{index}: {current} tris is not lower than LOD{index - 1} ({previous})")
        elif previous > 0 and current / previous > MAX_LOD_RATIO:
            errors.append(
                f"{name} LOD{index}: {current} tris is {current / previous:.0%} of LOD{index - 1} "
                f"(expected <= {MAX_LOD_RATIO:.0%}) — LOD is not reducing cost meaningfully"
            )

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Seedrift LOD chains against triangle budgets.")
    parser.add_argument("manifest", type=Path, help="Path to the LOD manifest JSON.")
    parser.add_argument("--quiet", action="store_true", help="Only print failures.")
    args = parser.parse_args()

    if not args.manifest.exists():
        print(f"error: manifest not found: {args.manifest}", file=sys.stderr)
        return 1

    data = json.loads(args.manifest.read_text(encoding="utf-8"))
    assets = data.get("assets", [])
    if not assets:
        print("error: manifest contains no assets", file=sys.stderr)
        return 1

    all_errors: list[str] = []
    for asset in assets:
        errors = validate_asset(asset)
        all_errors.extend(errors)
        if not args.quiet:
            status = "FAIL" if errors else "PASS"
            print(f"[{status}] {asset.get('name', '<unnamed>')} ({asset.get('type', '?')}) {asset.get('lod_tris', [])}")

    print()
    if all_errors:
        print(f"{len(all_errors)} LOD budget violation(s):")
        for error in all_errors:
            print(f"  - {error}")
        return 1

    print(f"All {len(assets)} asset(s) within LOD budget.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
