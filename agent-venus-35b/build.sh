#!/usr/bin/env bash
# Pyroclast 0.7.6 at the commit we measured. Needs git, curl, a C compiler, Rust and ROCm 10 or newer (ROCM_PATH, default /opt/rocm).
set -euo pipefail
cd "$(dirname "$0")"
[ -d pyroclast ] || git clone https://github.com/AlienTekOrigin/Pyroclast pyroclast
cd pyroclast
git fetch -q origin && git checkout -q 8ffb066a3353fbb77ce2dfbb7a7cafa1d4c233be
command -v cargo >/dev/null || { echo 'Rust is missing: https://rustup.rs' >&2; exit 1; }
PYROCLAST_CHIPS=gfx1100 PYROCLAST_ROCM=${ROCM_PATH:-/opt/rocm} cargo build --release
echo "Built $PWD/target/release/pyroclast"
