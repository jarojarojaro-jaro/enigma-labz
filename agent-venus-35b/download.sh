#!/usr/bin/env bash
# netprojects Q4_K_XL (38.8 GB) and the Q8_0 n-gram table of Qwen4 (21.8 GB), checked by SHA-256, then the draft head of Qwen4 goes into the model file.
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
m=Agent-Venus-35BA3B-Q4_K_XL.gguf
get "netprojects/Agent-Venus-35BA3B-GGUF/resolve/main/$m" 6e402ff33e053c70b787d3d05693a04eb8e57c6b8d11937ebcbbb4cadefad649 "$m"
# 594 MB from Unsloth's Qwen4 file of the same layout. The old head stays in weights/old-draft-head.bin.
[[ -f weights/old-draft-head.bin ]] || python3 draft-head.py "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf" "weights/$m" weights/old-draft-head.bin
echo "Weights ready in $PWD/weights"
