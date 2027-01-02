#!/usr/bin/env bash
# Makes weights/ajax-merged-Q8_0.gguf: the author's adapter added to the 16-bit weights, then Q8_0, in the layout of the author's own Q8_0 file.
# Downloads 11 GB and streams 19 GB more without storing it. Needs 31 GB of disk while it runs, 11 GB after, uv, git and about 6 GB of RAM.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p weights merge; w=$PWD/weights
sum=99fe54775f8b8cf3ca31f4d1fa9b127ec8f6b27f604e501552f67e2770500a72
[[ -f $w/ajax-merged-Q8_0.gguf ]] && { echo "$sum  $w/ajax-merged-Q8_0.gguf" | sha256sum -c -; exit; }
get() {
  [[ -f $w/$1 ]] || { curl -fL --retry 8 -C - -o "$w/$1.part" "https://huggingface.co/pewdsiepie/Ajax-9B-GGUF/resolve/9b5d7f1e836ebf8c3d1061264aedfb482ced73ed/$1"; mv "$w/$1.part" "$w/$1"; }
  echo "$2  $w/$1" | sha256sum -c -
}
get ajax-adapter-f32.gguf 9829109f27c7cd01a9ab11e3e9a1a4d8ed1b000d776d373aad05aec43428184f
get mmproj-ajax-f16.gguf c8cdf77cfff9640da21570a7cd9a520eba6385d38f4fd825a3b1a9c6dde16ec9
get ajax-base-Q8_0.gguf b3fea3baa3442cb3480754d34107311e7f7649445f8628d25a8ea4db319bafe9
[[ -d merge/llama.cpp ]] || git clone -q --depth 1 --branch b12811 https://github.com/ggml-org/llama.cpp merge/llama.cpp
[[ -d merge/venv ]] || { uv venv -q merge/venv; uv pip install -q --python merge/venv/bin/python torch --index-url https://download.pytorch.org/whl/cpu
  uv pip install -q --python merge/venv/bin/python transformers sentencepiece safetensors numpy protobuf requests huggingface_hub; }
py=merge/venv/bin/python
$py merge.py "$PWD/merge/llama.cpp" "$w/ajax-adapter-f32.gguf" "$PWD/merge/merged.gguf"
$py layout.py "$PWD/merge/llama.cpp" "$w/ajax-base-Q8_0.gguf" "$PWD/merge/merged.gguf" "$w/ajax-adapter-f32.gguf" "$w/ajax-merged-Q8_0.gguf.part"
echo "$sum  $w/ajax-merged-Q8_0.gguf.part" | sha256sum -c - && mv "$w/ajax-merged-Q8_0.gguf.part" "$w/ajax-merged-Q8_0.gguf"
rm -f merge/merged.gguf; echo "Ready. ajax-base-Q8_0.gguf and ajax-adapter-f32.gguf in $w are not needed any more."
