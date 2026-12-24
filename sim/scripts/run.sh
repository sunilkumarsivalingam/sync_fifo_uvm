#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUN_DIR="$(pwd)"

echo "Run directory: ${RUN_DIR}"

xrun \
    -64bit \
    -sv \
    -uvm \
    -timescale 1ns/1ps \
    -f "${SCRIPT_DIR}/../filelist/rtl.f" \
    -f "${SCRIPT_DIR}/../filelist/tb.f" \
    -top sync_fifo_tb \
    -access +rwc \
    -l "${RUN_DIR}/xrun.log" \
    -coverage all \
    -abvcoveron \
    -abvrecordvacuous \
    -covworkdir "${RUN_DIR}/cov_work" \
    -covscope sync_fifo \
    -covtest uvm_run \
    -covoverwrite \
    "$@"