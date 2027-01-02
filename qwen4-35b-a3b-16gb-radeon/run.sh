#!/usr/bin/env bash
# Qwen4 35B on a 16 GB RX 6800 XT or 6900 XT with Strata. The first start downloads the engine, the weights (15.5 GB) and the n-gram table (21.8 GB).
# OpenAI-compatible server on http://127.0.0.1:8080/v1. PORT and DATA (folder for the downloads) can be set. Stop it with: strata launch --stop
set -euo pipefail
export PATH=$HOME/.local/bin:$PATH
command -v strata >/dev/null || { f=$(mktemp); curl -fsSL https://github.com/Niko1221/Strata/releases/download/v0.2.49/install.sh -o "$f"; sh "$f"; }
mkdir -p "${DATA:-$PWD/strata-data}"
exec strata launch --family qwen4-35b-a3b --model gsq-rco-iq3_xxs --backend amd --data-dir "${DATA:-$PWD/strata-data}" --yes --no-tui \
  --context 256k --kv q4_0 --kv-resident 65536 --vision off --parallel 1 --draft-vocab en --set spec=5 --set mtp-q4=all --set prompt-cache-every=4096 --no-api-key --port "${PORT:-8080}" "$@"
