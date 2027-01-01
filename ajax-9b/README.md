# Ajax 9B on a single Radeon RX 7900 XTX

[PewDiePie's agent model](https://huggingface.co/pewdsiepie/Ajax-9B) in **8 bits** with its **full 262,144-token window**, on one stock 24 GB card.

| Average tok/s | The author's command, stock llama.cpp | This setup |
|---|---:|---:|
| **Code** | 113 | **308** |
| **English prose** | 86 | **202** |
| **Reading a 32.8K-token prompt** | 1,717 | **2,887** |
| New chat behind a 55K-token system message, high reasoning | 69 | **168** |
| Peak VRAM | 18.9 GiB | **13.6 GiB** |

1 January 2027, T=0, no thinking, one user. Code is seven tasks (Python, Rust, Java, JSON and a file edit), prose is three, up to 400 tokens each, server-side rates weighted by tokens. One run each; three more runs of our build gave the same code and prose within 1%. The left column is llama.cpp `4c3c5810f` with the settings from the model page and only the window raised to 262,144. It keeps the cache in 16 bits, we use 4. Raw results: [now](results/common-test.jsonl), [before](results/common-test-upstream.jsonl), [with the picture reader loaded](results/common-test-with-vision.jsonl).

**Made for Odysseus.** The author does not recommend Ajax in other apps, and we see the same. On 280 tool-calling tasks outside [Odysseus](https://github.com/odysseus-dev/odysseus) the base without the adapter was a little better: 216 against 209 without thinking, 239 against 232 with it. We have not tested web research, which is what it was trained for.

## Build and launch

Needs an RX 7900 XTX, Linux, ROCm 10, git, cmake, [uv](https://docs.astral.sh/uv/), 31 GB of disk while the weights are merged and about 11 GB after.

```bash
bash build.sh    # llama.cpp at a fixed commit with our patches
bash merge.sh    # downloads the parts, makes the merged Q8_0 file and checks its SHA-256
bash run.sh      # http://127.0.0.1:8080/v1, VISION=1 for pictures
```

The numbers above come from our working tree, which also holds a few experiments that were off. The patches apply cleanly to a fresh checkout of the same commit. We have not measured a build made with these scripts yet, and we made the merged file with the same two Python programs step by step, not with `merge.sh` in one go.

## What we changed

* **The adapter is part of the weights now.** The author ships the base and the training apart, and llama.cpp multiplies both for every token. Merged once: code 174 → 277 tok/s, prose 144 → 175, reading 1,931 → 2,752. Precision stays at 8 bits. Against the 16-bit model with the adapter, the loss (KLD) was 0.151 ± 0.015 merged and 0.125 ± 0.014 with the adapter on top, on 12K tokens of tool-calling chats, so within the error. On the 280 tasks the merged file was not worse: 216 against 209, and 236 against 232 with thinking.
* **8-bit weights are read once for five tokens.** Checking four drafts means multiplying five columns, and Q8_0 read its weights again for every one of them. [`q8.patch`](q8.patch) gives it the path that the other formats already have. The products themselves take 5 to 33% less time. Prose 175 → 202, code 277 → 307. `test-backend-ops` passes 2,496 of 2,496 and 933 of 933. Sums are added in another order, so the last digits differ (1e-7).
* **Our engine from the [Qwen3.8 folder](../qwen3.8-27b/)**: same architecture, drafts from the model's own MTP head, 4 deep, and a 4-bit cache.

Tried and dropped: a separate DFlash drafter (code the same, prose 147 against 168, reading slower), other draft depths, a smaller or bigger draft vocabulary, stopping unsure drafts early.

## Licenses

Ajax and its base [Qwen 3.5 9B](https://huggingface.co/Qwen/Qwen3.5-9B) are Apache-2.0, llama.cpp is MIT. This folder contains no weights. The base has its refusals removed by the author.
