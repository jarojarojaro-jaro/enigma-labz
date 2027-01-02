# Ajax 9B on a single Radeon RX 7900 XTX

[PewDiePie's agent model](https://huggingface.co/pewdsiepie/Ajax-9B) in **8 bits** with its **full 262,144-token window**, on one stock 24 GB card.

| Average tok/s | The author's command, stock llama.cpp | This setup |
|---|---:|---:|
| **Code** | 113 | **307** |
| **English prose** | 86 | **202** |
| **Reading a 32.8K-token prompt** | 1,717 | **3,206** |
| New chat behind a 55K-token system message, high reasoning | 69 | **164** |
| Peak VRAM | 18.9 GiB | **13.6 GiB** |

1 January 2027, T=0, no thinking, one user. Code is seven tasks (Python, Rust, Java, JSON and a file edit), prose is three, up to 400 tokens each, server-side rates weighted by tokens. One run each; a second run of the same version gave the same numbers within 1%. The left column is llama.cpp `4c3c5810f` with the settings from the model page and only the window raised to 262,144. It keeps the cache in 16 bits, we use 4. Raw results: [now](results/common-test.jsonl), [before](results/common-test-upstream.jsonl), [with the picture reader loaded](results/common-test-with-vision.jsonl).

**Made for Odysseus.** The author does not recommend Ajax in other apps, and we see the same. On 280 tool-calling tasks outside [Odysseus](https://github.com/odysseus-dev/odysseus) the base without the adapter was a little better: 216 against 209 without thinking, 239 against 232 with it. We have not tested web research, which is what it was trained for.

## Build and launch

Needs an RX 7900 XTX, Linux, ROCm 10, git, cmake, [uv](https://docs.astral.sh/uv/), 31 GB of disk while the weights are merged and about 11 GB after.

```bash
bash build.sh    # llama.cpp at a fixed commit with our patches
bash merge.sh    # downloads the parts, makes the merged Q8_0 file and checks its SHA-256
bash run.sh      # http://127.0.0.1:8080/v1, VISION=1 for pictures
```

The numbers in the right column come from our own build of the same sources; a build made with this `build.sh` gave 307, 202 and 3,208. We made the merged file with the same two Python programs step by step, not with `merge.sh` in one go. The server has no web page, only the API.

## On a 16 GB RX 6900 XT or 6800 XT

| Average tok/s, RX 6900 XT | Stock llama.cpp, 64K window | This setup, 262K window |
|---|---:|---:|
| **Code** | 86 | **171** |
| **English prose** | 62 | **109** |
| **Reading a 32.8K-token prompt** | 1,266 | **1,669** |
| Peak VRAM | 12.3 GiB | **13.8 GiB** |

Stock llama.cpp with the 8-bit file and the adapter does not start with the full window on 16 GB. An RX 6800 XT gave 156, 97 and 1,236 with this setup. Same test, 2 January 2027, one run, rented PCs. Build with `GPU=gfx1030 bash build.sh` and start with `PM4=0 bash run.sh`; the RX 6900 XT numbers are from this `run.sh` with a binary we built from the same sources. These cards have no matrix units, and writing uses 97% of their memory speed.

## What we changed

* **Reading +11%: wide batches in FP16 on the matrix units.** Weights and inputs are turned into FP16 in shared memory and multiplied with the 16×16×16 instructions of RDNA3, from 96 tokens on. Same build, switch off and on (`GGML_HIP_Q8_WMMA`): reading 2,883 → 3,206 tok/s (+11%), code 307 → 307, prose 202 → 202. Perplexity on WikiText 7.245 → 7.250, error ±0.09. The first version of 1 January, online for about an hour, rounded the weights twice and wrote prose at 196: if you built it, pull and build again. With that version 214 of 280 tool-calling answers were right against 209 before. Part of [`q8.patch`](q8.patch).
* **The adapter is part of the weights now.** The author ships the base and the training apart, and llama.cpp multiplies both for every token. Merged once: code 174 → 277 tok/s, prose 144 → 175, reading 1,931 → 2,752. Precision stays at 8 bits. Against the 16-bit model with the adapter, the loss (KLD) was 0.151 ± 0.015 merged and 0.125 ± 0.014 with the adapter on top, on 12K tokens of tool-calling chats, so within the error. On the 280 tasks the merged file was not worse: 216 against 209, and 236 against 232 with thinking.
* **8-bit weights are read once for five tokens.** Checking four drafts means multiplying five columns, and Q8_0 read its weights again for every one of them. [`q8.patch`](q8.patch) gives it the path that the other formats already have. The products themselves take 5 to 33% less time. Prose 175 → 202, code 277 → 307. `test-backend-ops` passes 2,516 of 2,516 and 933 of 933 with both kernels. Sums are added in another order, so the last digits differ (1e-7).
* **Our engine from the [Qwen3.8 folder](../qwen3.8-27b/)**: same architecture, drafts from the model's own MTP head, 4 deep, and a 4-bit cache.

Tried and dropped: a separate DFlash drafter (code the same, prose 147 against 168, reading slower), other draft depths, a smaller or bigger draft vocabulary, stopping unsure drafts early.

## Licenses

Ajax and its base [Qwen 3.5 9B](https://huggingface.co/Qwen/Qwen3.5-9B) are Apache-2.0, llama.cpp is MIT. This folder contains no weights. The base has its refusals removed by the author.
