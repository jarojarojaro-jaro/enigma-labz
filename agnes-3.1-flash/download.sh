#!/usr/bin/env bash
# NumaroQ IQ4_XS (24.1 GB) and the Q8_0 n-gram table of Qwen4 (21.8 GB), which Agnes shares, checked by SHA-256.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p weights
get() {
  if [[ ! -f weights/$3 ]]; then
    curl -fL --retry 8 -C - -o "weights/$3.part" "https://huggingface.co/$1"
    printf '%s  %s.part\n' "$2" "weights/$3" | sha256sum -c -
    mv "weights/$3.part" "weights/$3"
  fi
}
t=Qwen4-35B-A3B-engram-Q8_0.gguf_file
get "unsloth/Qwen4-35B-A3B-GGUF/resolve/e1bd2361e113c6445bcacb4f1f9c8b99e46a2dda/engram/$t" 0d6fdae2bf06db3dc0275cc307f147b2b4f74d0c1406f22713a6ee45ce4e31ec "$t"
m=Agnes-3.1-Flash-NumaroQ-IQ4_XS-00001-of-00002.gguf
get "Numaro/Agnes-3.1-Flash-NumaroQ-GGUF/resolve/main/IQ4_XS/$m" 9c370b6346f379dd476746a1b2f08a021c9c5698b90b47b97945b787dc65e590 "$m"
echo "Weights ready in $PWD/weights"
