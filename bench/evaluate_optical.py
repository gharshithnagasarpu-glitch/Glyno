"""Score concentration estimates from prepared samples after unblinding."""
import argparse
import csv
import math
import sys
from collections import defaultdict
from pathlib import Path
from statistics import fmean


def read_rows(path, fields):
    with path.open(newline="", encoding="utf-8-sig") as stream:
        reader = csv.DictReader(stream)
        if not reader.fieldnames or not set(fields).issubset(reader.fieldnames):
            raise ValueError(f"{path}: expected columns {', '.join(fields)}")
        rows = {}
        for line, row in enumerate(reader, 2):
            trial = (row.get("trial_id") or "").strip()
            if not trial or trial in rows:
                raise ValueError(f"{path}:{line}: blank or duplicate trial_id")
            rows[trial] = row
        if not rows:
            raise ValueError(f"{path}: no trials")
        return rows


def concentration(row, field, trial):
    try:
        value = float(row[field])
    except (TypeError, ValueError):
        raise ValueError(f"{trial}: invalid {field}") from None
    if not math.isfinite(value) or value < 0:
        raise ValueError(f"{trial}: {field} must be finite and nonnegative")
    return value


def evaluate(estimates, references):
    if estimates.keys() != references.keys():
        raise ValueError("Estimate and reference files must have matching trial IDs")
    groups = defaultdict(list)
    rejected = defaultdict(int)
    for trial, row in estimates.items():
        instrument = (row.get("instrument") or "").strip()
        motion = (row.get("motion") or "").strip().lower()
        if not instrument or motion not in ("still", "moving"):
            raise ValueError(f"{trial}: specify an instrument and still or moving")
        key = (instrument, motion)
        reference = concentration(references[trial], "reference_mg_dl", trial)
        quality = (row.get("quality") or "").strip().lower()
        if quality not in ("", "accepted", "rejected"):
            raise ValueError(f"{trial}: quality must be accepted or rejected")
        if quality == "rejected":
            if (row["estimate_mg_dl"] or "").strip() or not (row.get("rejection_reason") or "").strip():
                raise ValueError(f"{trial}: rejected scans need a reason and a blank estimate")
            rejected[key] += 1
        else:
            groups[key].append(concentration(row, "estimate_mg_dl", trial) - reference)
    return groups, rejected


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("estimates", type=Path)
    parser.add_argument("references", type=Path)
    args = parser.parse_args()
    try:
        estimates = read_rows(args.estimates, ("trial_id", "instrument", "motion", "estimate_mg_dl"))
        references = read_rows(args.references, ("trial_id", "reference_mg_dl"))
        groups, rejected = evaluate(estimates, references)
    except (OSError, ValueError, csv.Error) as error:
        parser.error(str(error))
    writer = csv.writer(sys.stdout)
    writer.writerow(["instrument", "motion", "attempted", "accepted", "rejected", "coverage_pct", "mae_mg_dl", "rmse_mg_dl", "bias_mg_dl"])
    for instrument, motion in sorted(groups.keys() | rejected.keys()):
        key = (instrument, motion)
        errors = groups[key]
        total = len(errors) + rejected[key]
        row = [instrument, motion, total, len(errors), rejected[key], f"{100 * len(errors) / total:.2f}"]
        if not errors:
            writer.writerow([*row, "", "", ""])
            continue
        mae = fmean(map(abs, errors))
        rmse = math.hypot(*errors) / math.sqrt(len(errors))
        writer.writerow([*row, f"{mae:.2f}", f"{rmse:.2f}", f"{fmean(errors):.2f}"])


if __name__ == "__main__":
    main()
