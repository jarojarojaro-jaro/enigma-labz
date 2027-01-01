#!/usr/bin/env bash
# OpenAI-compatible server on http://127.0.0.1:8080/v1. PORT, CTX, THREADS, CPUS and RESERVE (GiB of VRAM left free) can be set.
# The defaults are for an 8-core Ryzen with SMT: six cores for the experts in RAM, two left for everything else.
set -euo pipefail
cd "$(dirname "$0")"
rocm=${ROCM_PATH:-/opt/rocm}
export PYROCLAST_ROCM=$rocm LD_LIBRARY_PATH=$rocm/lib HSA_USE_SVM=0 PYROCLAST_HUGEPAGES=1
exec taskset -c "${CPUS:-0-5,8-13}" pyroclast/target/release/pyroclast serve --model weights/UD-Q4_K_XL --draft weights/mtp --eyes off \
  --ctx "${CTX:-500000}" --threads "${THREADS:-6}" --ram 50 --park 2 --reserve "${RESERVE:-0.75}" --swaps 64 --port "${PORT:-8080}"
