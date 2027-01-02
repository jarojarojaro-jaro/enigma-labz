#!/usr/bin/env bash
# llama.cpp at a fixed commit, our engine patch of the Qwen3.8 folder, and the Q8_0 kernels on top. Needs ROCm 10, cmake and git.
# GPU=gfx1030 builds for the RX 6800 and 6900 series.
set -euo pipefail
cd "$(dirname "$0")"
root=$PWD
rev=e60eff95f
export ROCM_PATH=${ROCM_PATH:-/opt/rocm/core-10.0}
if [[ ! -d llama.cpp/.git ]]; then
  git clone --no-checkout --filter=blob:none https://github.com/ggml-org/llama.cpp.git llama.cpp
  git -C llama.cpp checkout --detach "$rev"
fi
cd llama.cpp
[[ $(git rev-parse HEAD) == "$rev"* ]] || { echo 'Wrong llama.cpp revision' >&2; exit 1; }
patch_once() { git apply --reverse --check "$1" 2>/dev/null || git apply "$1"; }
git apply --reverse --check "$root/q8.patch" 2>/dev/null || { patch_once "$root/../qwen3.8-27b/engine.patch"; git apply "$root/q8.patch"; }
rm -rf build-hip/tools/ui  # web page files of an older build stop the new one
cmake -S . -B build-hip -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$ROCM_PATH" \
  -DCMAKE_HIP_COMPILER="$ROCM_PATH/lib/llvm/bin/clang++" -DGGML_HIP=ON -DGPU_TARGETS=${GPU:-gfx1100} \
  -DGGML_HIP_GRAPHS=ON -DGGML_HIP_NO_VMM=ON -DGGML_NATIVE=ON -DLLAMA_BUILD_TESTS=OFF -DLLAMA_USE_PREBUILT_UI=OFF
cmake --build build-hip --target llama-server -j "${JOBS:-2}"
