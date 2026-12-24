#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export IMC_RUN_DIR="${1:-$PWD/cov_work/sync_fifo/uvm_run}"
export IMC_REPORT_DIR="${2:-$PWD/reports}"
if ! compgen -G "$IMC_RUN_DIR/*.ucd" >/dev/null; then
    echo "No coverage data in $IMC_RUN_DIR. Check the simulation log and run directory." >&2
    exit 1
fi
mkdir -p "$IMC_REPORT_DIR"
imc -exec "$SCRIPT_DIR/imc_report.tcl"
