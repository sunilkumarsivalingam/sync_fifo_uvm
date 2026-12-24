#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILELIST_DIR="${SCRIPT_DIR}/../filelist"

echo "Compile directory: $PWD"

xrun -64bit -sv -uvm -compile \
    -timescale 1ns/1ps \
    -f "${FILELIST_DIR}/rtl.f" \
    -f "${FILELIST_DIR}/tb.f"