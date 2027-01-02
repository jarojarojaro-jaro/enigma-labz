#!/usr/bin/env bash
# OpenAI-compatible server on http://127.0.0.1:8080/v1. PORT, CTX, THREADS, CPUS and RESERVE (GiB of VRAM left free) can be set.
# The defaults are for an 8-core Ryzen with SMT: six cores for the experts in RAM, two left for everything else.
set -euo pipefail
cd "$(dirname "$0")"
rocm=${ROCM_PATH:-/opt/rocm}
export PYROCLAST_ROCM=$rocm LD_LIBRARY_PATH=$rocm/lib HSA_USE_SVM=0
exec taskset -c "${CPUS:-0-5,8-13}" pyroclast/target/release/pyroclast serve --model weights/Agnes-3.1-Flash-NumaroQ-IQ4_XS-00001-of-00002.gguf --ple weights/Qwen4-35B-A3B-engram-Q8_0.gguf_file \
  --table disk --ram 12 --ssd off --kv int8 --bar 0.25 --eyes off --ctx "${CTX:-500000}" --threads "${THREADS:-6}" --park 0 --reserve "${RESERVE:-0.5}" --port "${PORT:-8080}"
