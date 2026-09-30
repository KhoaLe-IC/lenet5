#!/usr/bin/env bash
set -euo pipefail
project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$project_dir"
mkdir -p build
iverilog -g2012 -s Tb_Lenet5_Top -o build/lenet5.vvp -c rtl/files.f tb/Tb_Lenet5_Top.v
cd data
vvp ../build/lenet5.vvp | tee ../build/simulation.log
if ! grep -Fq '[SUCCESS] Match!' ../build/simulation.log; then
    echo 'Simulation failed: expected prediction 7 and completion before timeout.' >&2
    exit 1
fi
if grep -Eq 'ERROR:|WARNING:|\[FAILURE\]|\[TIMEOUT\]' ../build/simulation.log; then
    echo 'Simulation reported an error or warning; inspect build/simulation.log.' >&2
    exit 1
fi
