#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
case ${1:-all} in
    decode) units=(instruction_decoder control_unit alu_control immediate_generator) ;;
    all)
        units=()
        for tb in tb/unit/tb_*.sv; do
            name=${tb##*/tb_}
            units+=("${name%.sv}")
        done ;;
    *) echo "usage: run_regression.sh [decode|all]" >&2; exit 2 ;;
esac

for name in "${units[@]}"; do
    bash scripts/run_unit.sh "$name"
done

rtl=(rtl/riscv_pkg.sv)
for file in rtl/*.sv; do
    if [[ $file != rtl/riscv_pkg.sv ]]; then rtl+=("$file"); fi
done
for src in programs/asm/*.S; do
    p=$(basename "$src" .S)
    python3 scripts/reference.py "$p"
    if [[ ${1:-all} == decode ]]; then continue; fi
    param="IMEM_INIT=\"programs/hex/$p.hex\""
    if [[ ${SIM:-iverilog} == verilator ]]; then
        "${VERILATOR:-verilator}" --binary --timing -j 3 -Itb/common --top-module tb_cpu_top \
            --Mdir "build/cpu_$p" "-G$param" "${rtl[@]}" tb/integration/tb_cpu_top.sv
        cmd=("build/cpu_$p/Vtb_cpu_top")
    else
        iverilog -g2012 -I tb/common -s tb_cpu_top "-Ptb_cpu_top.$param" \
            -o "build/$p.vvp" "${rtl[@]}" tb/integration/tb_cpu_top.sv
        cmd=(vvp "build/$p.vvp")
    fi
    "${cmd[@]}" "+PROG=$p" | tee "build/$p.log"
    grep -Fq '[PASS]' "build/$p.log"
    if grep -Fq '[FAIL]' "build/$p.log"; then exit 1; fi
done
echo "REGRESSION PASSED (${1:-all})"
