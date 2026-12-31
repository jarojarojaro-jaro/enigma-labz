#!/usr/bin/env bash
# MiniCPM5 15B on an RTX 30 or RTX 40 card with 8 GB: cpm5 with experts that trade places, window 262,144. OpenAI API on http://127.0.0.1:8080/v1. PORT changes the port.
set -euo pipefail
source "$(dirname "$0")/../common.sh"
[[ -x $root/build/cpm5-trade/cpm5 ]] || TRADE=1 bash "$root/build-cpm5.sh"
weights=MiniCPM5-15B-A2.5B-QTensor-12G-Q4_K_S.gguf drafter=MiniCPM5-15B-A2.5B-DSpark.gguf
model Qtensor/MiniCPM5-15B-A2.5B-qtensor-GGUF 565bdbe1b95b0016272de3a63ac9e0ceb82d127b $weights 0f1f91d3fc86fb10fffe0899887ec68933cf8d1315f3f88f028de4b9c68332d4
model openbmb/MiniCPM5-15B-A2.5B-DSpark-GGUF fbb7871fae0a29ca526185497e6aafe15e024e99 $drafter 13841d58795d722acfe260b30f8ef2bcd7dfa83709309287d399bb7ecd46df9e
cuda
exec "$root/build/cpm5-trade/cpm5" -m "$root/models/$weights" -md "$root/models/$drafter" --alias minicpm5 --host 127.0.0.1 --port "${PORT:-8080}" \
    -c 262144 --kv q4 --draft-n 7 --draft-p-min 0.55 --reserve 600
