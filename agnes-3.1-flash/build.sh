#!/usr/bin/env bash
# Pyroclast 0.7.6 at the commit we measured. Needs git, curl, a C compiler, Rust and ROCm 10 or newer (ROCM_PATH, default /opt/rocm).
set -euo pipefail
cd "$(dirname "$0")"
[ -d pyroclast ] || git clone https://github.com/AlienTekOrigin/Pyroclast pyroclast
cd pyroclast
git fetch -q origin && git checkout -q 8ffb066a3353fbb77ce2dfbb7a7cafa1d4c233be
command -v cargo >/dev/null || { echo 'Rust is missing: https://rustup.rs' >&2; exit 1; }
# Agnes runs eight of the forty blocks twice, so the engine must expect 48 blocks and 12 attention layers
sed -i -E 's/^(pub const BLOCKS: usize = )40;/\148;/; s/^(pub const ATTN: usize = )10;/\112;/; s/^(pub const NAME: &str = )"Qwen4 35B-A3B";/\1"Agnes 3.1 Flash";/' src/qwen4/sizes.rs
sed -i 's/ATTNS = 10;/ATTNS = 12;/' kernels/qwen4.cpp
grep -q 'BLOCKS: usize = 48;' src/qwen4/sizes.rs && grep -q 'ATTNS = 12;' kernels/qwen4.cpp || { echo 'The sizes are not where we expect them' >&2; exit 1; }
PYROCLAST_CHIPS=gfx1100 PYROCLAST_ROCM=${ROCM_PATH:-/opt/rocm} cargo build --release
echo "Built $PWD/target/release/pyroclast"
