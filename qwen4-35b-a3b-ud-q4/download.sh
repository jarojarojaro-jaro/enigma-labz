#!/usr/bin/env bash
# Unsloth Dynamic 3.5 UD-Q4_K_XL (25.1 GB, with its MTP draft head) and the Q8_0 n-gram table (21.8 GB), at a fixed revision, checked by SHA-256.
# The second part of the model on that page is the same table in 4 bits. It is not needed here.
set -euo pipefail
MODELS=${MODELS:-$HOME/models/qwen4}
mkdir -p "$MODELS"
get() {
  if [[ ! -f $MODELS/$3 ]]; then
    curl -fL --retry 8 -C - -o "$MODELS/$3.part" "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/e1bd2361e113c6445bcacb4f1f9c8b99e46a2dda/$1"
    printf '%s  %s.part\n' "$2" "$MODELS/$3" | sha256sum -c -
    mv "$MODELS/$3.part" "$MODELS/$3"
  fi
}
m=Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf
t=Qwen4-35B-A3B-engram-Q8_0.gguf_file
get "UD-Q4_K_XL/$m" a890a0e126b81d9718d67d35f848c6e92d63d25e34984d4d2d663cedb40fd9ce "$m"
get "engram/$t" 0d6fdae2bf06db3dc0275cc307f147b2b4f74d0c1406f22713a6ee45ce4e31ec "$t"
echo "Weights ready in $MODELS"
