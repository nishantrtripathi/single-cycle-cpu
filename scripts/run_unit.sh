#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
name="${1:?usage: run_unit.sh MODULE}"
top="tb_$name"
tb="tb/unit/$top.sv"
mkdir -p build
sources=(rtl/riscv_pkg.sv "rtl/$name.sv" "$tb")
if [[ ${SIM:-iverilog} == verilator ]]; then
    "${VERILATOR:-verilator}" --binary --timing -j 3 -Itb/common --top-module "$top" \
        --Mdir "build/$top" "${sources[@]}"
    "build/$top/V$top" | tee "build/$top.log"
else
    iverilog -g2012 -I tb/common -s "$top" -o "build/$top.vvp" "${sources[@]}"
    vvp "build/$top.vvp" | tee "build/$top.log"
fi
grep -Fq '[PASS]' "build/$top.log"
if grep -Fq '[FAIL]' "build/$top.log"; then exit 1; fi
