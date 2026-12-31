#!/usr/bin/env bash
# Pyroclast 0.6.23 at the commit we measured. Needs git, curl, a C compiler and ROCm 10 or newer (ROCM_PATH, default /opt/rocm).
set -euo pipefail
cd "$(dirname "$0")"
[ -d pyroclast ] || git clone https://github.com/AlienTekOrigin/Pyroclast pyroclast
cd pyroclast
git fetch -q origin && git checkout -q eea9a48d4087db4536274f75b369699c67999bc1
command -v cargo >/dev/null || { echo 'Rust is missing: https://rustup.rs' >&2; exit 1; }
PYROCLAST_CHIPS=gfx1100 PYROCLAST_ROCM=${ROCM_PATH:-/opt/rocm} cargo build --release
echo "Built $PWD/target/release/pyroclast"
