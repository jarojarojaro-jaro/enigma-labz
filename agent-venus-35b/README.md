# Agent-Venus 35B on a single Radeon RX 7900 XTX

Qwen4 35B trained further as an agent, in 4 bits with a 500K window, on a PC with 11 GB of RAM to spare.

| Average tok/s | As downloaded | Now |
|---|---:|---:|
| **Code** | 230 | **275** |
| **English prose** | 172 | **188** |
| **Reading a 33K-token prompt** | **7,131** | 6,256 |
| **RAM for the model** | 45 GB | **11 GB** |

One stock 24 GB card, 2 January 2027, one run, T=0, no thinking, one user. Code is seven tasks (Python, Rust, Java, JSON and a file edit), prose is three, up to 400 tokens per answer, averaged over tokens. With 55K tokens in the window it writes 166 tok/s. A code hidden in the 33K prompt came back right. [Raw results](results/).

VRAM is **23.8 GiB**: the engine fills the card with experts, whatever the length of the chat.

| With 255K tokens in the window, tok/s | Fresh chat | 255K |
|---|---:|---:|
| Code | 275 | **218** |
| English prose | 188 | **145** |
| Reading the last 32K tokens | 6,256 | **5,801** |

A code hidden in the middle of those 255K tokens came back right. One run, [raw](results/long-window.jsonl). We have not filled the whole 500K window.

## Needs

* RX 7900 XTX, Linux, ROCm 10
* 16 GB of free RAM and 61 GB of disk, an SSD for the n-gram table
* An 8-core CPU with AVX2. We use a Ryzen 7 5700X

## Build and launch

```bash
bash build.sh      # Pyroclast at the commit we measured, needs Rust
bash download.sh   # the model, the n-gram table and the draft head
bash run.sh        # http://127.0.0.1:8080/v1, ready after about 30 s
```

`run.sh` pins the engine to six cores. On another CPU set `CPUS` and `THREADS`. If a display runs on the same card, set `RESERVE=2`.

## What made it faster

* **The draft head of Qwen4 itself: code 230 → 277, prose 172 → 188.** The head in the Venus file guesses 2.0 tokens per step in code, Qwen's current one 3.1. [draft-head.py](draft-head.py) fetches only that block (594 MB) and keeps the old one. The head only guesses, Venus still checks every token.
* **The n-gram table stays on the SSD and experts on the card have no copy in RAM.** 45 GB of RAM became 11. It costs 2% in writing and 12% in reading. The room for this comes from keeping the chat in 8 bits instead of 16, which is not exact. We have not measured how much that changes the answers.
* **The draft head may guess on at a lower confidence,** 0.25 instead of 0.35: prose +2%, code +2%.

Tried without gain: more experts in VRAM, 64 swaps per step, eight threads, longer copies from the chat.

## Engine and licenses

**Built on [Pyroclast](https://github.com/AlienTekOrigin/Pyroclast) by AlienTekOrigin**, who wrote the engine and its kernels. Its license allows **noncommercial use only**. This folder downloads it from its own repository and contains none of its code. Model: [inclusionAI/Agent-Venus-35BA3B](https://huggingface.co/inclusionAI/Agent-Venus-35BA3B). Weights: [netprojects](https://huggingface.co/netprojects/Agent-Venus-35BA3B-GGUF) Q4_K_XL. Draft head and n-gram table: [Unsloth's Qwen4](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF).
