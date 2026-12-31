#!/usr/bin/env bash
# OpenAI-compatible server on http://127.0.0.1:8080/v1. PORT, CTX, THREADS, CPUS, RESERVE (GiB of VRAM left free) and MODELS can be set.
# The defaults are for an 8-core Ryzen with SMT: six cores for the experts in RAM, two left for everything else.
set -euo pipefail
cd "$(dirname "$0")"
MODELS=${MODELS:-$HOME/models/qwen4}
rocm=${ROCM_PATH:-/opt/rocm}
export PYROCLAST_ROCM=$rocm LD_LIBRARY_PATH=$rocm/lib HSA_USE_SVM=0
exec taskset -c "${CPUS:-0-5,8-13}" pyroclast/target/release/pyroclast serve \
  --model "$MODELS/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf" --ple "$MODELS/Qwen4-35B-A3B-engram-Q8_0.gguf_file" \
  --table ram --ssd off --eyes off --ctx "${CTX:-500000}" --threads "${THREADS:-6}" --ram 50 --park 0 --reserve "${RESERVE:-1}" --port "${PORT:-8080}"
