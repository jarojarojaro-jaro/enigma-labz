#!/usr/bin/env bash
# cpm5 at the commit we measured, with our patch. Needs git, curl, python3, patch, xz, g++ and CMake 3.25 or newer.
# TRADE=1 adds trade-experts.patch (the 8gb folder) and builds into build/cpm5-trade.
# ARCH: 86 for RTX 30, 89 for RTX 40, 120 for RTX 50. Without it: the installed card, or all three when there is none.
set -euo pipefail
source "$(dirname "$0")/common.sh"
cuda
arch=${ARCH:-$(nvidia-smi --query-gpu=compute_cap --format=csv,noheader 2>/dev/null | head -n 1 | tr -d . || true)}
name=cpm5${TRADE:+-trade}
source_tree https://github.com/webhead2oo9/cpm5 5355f528a1fca5392b1c87f791ce5ab665c5902d cpm5.patch "$root/build/$name-src"
[[ -z ${TRADE:-} ]] || patch --batch --fuzz=0 -p1 -d "$root/build/$name-src" < "$root/trade-experts.patch"
CUDA_DIR=$CUDA bash "$root/build/$name-src/linux-build.sh" "${arch:-86;89;120}" "$root/build/$name"
echo "Built $root/build/$name/cpm5"
