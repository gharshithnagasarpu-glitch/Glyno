#!/bin/sh
set -eu

project_dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
cd "$project_dir"

incomplete=0
for board in band puck; do
    for record in footprint segment; do
        if ! grep -Eq "^[[:space:]]*\($record[[:space:]]" "$board.kicad_pcb"; then
            printf '%s: no %s records in the PCB.\n' "$board" "$record"
            incomplete=1
        fi
    done
done
if [ "$incomplete" -ne 0 ]; then
    printf 'Neither placement-only PCB was exported. Complete the board layouts before running fabrication verification.\n' >&2
    exit 2
fi

cli=${KICAD_CLI:-kicad-cli}
if ! command -v "$cli" >/dev/null 2>&1; then
    cli=/Applications/KiCad/KiCad.app/Contents/MacOS/kicad-cli
fi
if [ ! -x "$cli" ] && ! command -v "$cli" >/dev/null 2>&1; then
    printf 'KiCad CLI unavailable.\n' >&2
    exit 3
fi

check_dir=$(mktemp -d "$project_dir/checks.XXXXXX")
check_failed=0
for board in band puck; do
    "$cli" sch erc --severity-all --exit-code-violations \
        --output "$check_dir/$board-erc.rpt" "$board.kicad_sch" || check_failed=1
    "$cli" pcb drc --schematic-parity --severity-all --exit-code-violations \
        --output "$check_dir/$board-drc.rpt" "$board.kicad_pcb" || check_failed=1
done
if [ "$check_failed" -ne 0 ]; then
    printf 'Verification failed. See %s\n' "$check_dir" >&2
    exit 4
fi

layers=F.Cu,In1.Cu,In2.Cu,B.Cu,F.Mask,B.Mask,F.SilkS,B.SilkS,F.Paste,B.Paste,Edge.Cuts
export_dir=$(mktemp -d "$project_dir/fab-candidate.XXXXXX")
for board in band puck; do
    mkdir "$export_dir/$board"
    "$cli" pcb export gerbers --check-zones --layers "$layers" \
        --output "$export_dir/$board/" "$board.kicad_pcb"
    "$cli" pcb export drill --format excellon --excellon-separate-th \
        --generate-report --report-path "$export_dir/$board/drill-report.txt" \
        --output "$export_dir/$board/" "$board.kicad_pcb"
done
printf 'Candidate files: %s\nReports: %s\n' "$export_dir" "$check_dir"
