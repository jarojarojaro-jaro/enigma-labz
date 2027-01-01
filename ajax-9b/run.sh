#!/usr/bin/env bash
# OpenAI-compatible server on http://127.0.0.1:8080/v1. PORT, CTX, CPUS, CACHE_RAM (MiB) and VISION=1 (pictures, 1.1 GiB more) can be set.
set -euo pipefail
cd "$(dirname "$0")"
export GGML_HIP_K047=1 GGML_HIP_K012=1 GGML_HIP_FA_D256_VAR=83 GGML_HIP_Q8_WMMA=1
# Recorded PM4 command buffers. Keep these four together: PM4=1 without WA=2 can reset the GPU. PM4=0 is the safe fallback.
export GGML_HIP_PM4=${PM4:-1} GGML_HIP_PM4_WA=2 GGML_HIP_PM4_GUARD=1 HSA_USE_SVM=0
export GGML_HIP_PM4_MIN_DISPATCH=16 GGML_HIP_PM4_LAZY_EXEC=1
# Speculation: MTP drafts plus copies from the context that agree with them.
export LLAMA_SPEC_LOOKUP=3 LLAMA_SPEC_LOOKUP_W=16 LLAMA_SPEC_LOOKUP_AGREE=1 LLAMA_SPEC_COUPLED=1 LLAMA_GPU_VERIFY=1
export LLAMA_MTP_REQUANT_CACHE=${XDG_CACHE_HOME:-$HOME/.cache}/llama-mtp-ajax
export LLAMA_SERVER_CACHE_SHARE_MIN=1024 LLAMA_SERVER_CACHE_EVICT=cost LLAMA_SERVER_CACHE_THIN=4
export LLAMA_SERVER_CACHE_PREFIX=2 LLAMA_SERVER_CACHE_HUGE=1 LLAMA_CKPT_VRAM=2 LLAMA_SERVER_YIELD_FAST=2
export LLAMA_SERVER_SAFE_SPECIAL=1 LLAMA_SERVER_SAFE_TOOLS=1 LLAMA_SERVER_REASONING_CONTROL=0
export LLAMA_TOKENIZE_PAR=8 LLAMA_CHAT_NATIVE=0 LLAMA_CHAT_LATE_SYSTEM=1
mkdir -p "$LLAMA_MTP_REQUANT_CACHE"
bin=$PWD/llama.cpp/build-hip/bin
export LD_LIBRARY_PATH=$bin:${ROCM_PATH:-/opt/rocm/core-10.0}/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
eyes=(); [[ ${VISION:-0} = 0 ]] || eyes=(--mmproj weights/mmproj-ajax-f16.gguf)
exec taskset -c "${CPUS:-2-5}" "$bin/llama-server" --host 127.0.0.1 --port "${PORT:-8080}" --alias ajax-9b \
  -m weights/ajax-merged-Q8_0.gguf "${eyes[@]}" -ngl 999 -fa on -ctk q4_0 -ctv q4_0 -c "${CTX:-262144}" -b 1024 -ub 1024 -np 1 --jinja \
  --temp 1.0 --top-p 0.95 --cache-ram "${CACHE_RAM:-8192}" \
  --spec-type draft-mtp --spec-draft-n-max 4 --spec-draft-vocab ../qwen3.8-27b/draft-vocab.txt --spec-draft-vocab-n 65536 \
  --spec-draft-head-type iq4_xs --spec-mtp-type iq4_xs -ctkd q4_0 -ctvd q4_0 "$@"
