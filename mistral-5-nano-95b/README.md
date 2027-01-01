# Mistral 5 Nano 95B on a single Radeon RX 7900 XTX

A 95B model on a 24 GB card: the busiest experts live in VRAM, the rest in system RAM, where the CPU calculates them.

| Average tok/s | Our first run, 4 threads | Now |
|---|---:|---:|
| **Code** | 153 | **206** |
| **English prose** | 121 | **146** |
| **Reading a 30K-token prompt** | 4,420 | **5,331** |
| Next question on the same long text, first token | 3.4 s ¹ | **0.6 s** |

500,000-token window, one stock 24 GB card, 1 January 2027, T=0, no thinking, one user. Code is seven tasks (Python, Rust, Java, JSON and a file edit), prose is three, up to 400 tokens per answer, plain average of the rates the server reports. Two runs now, two before. [Raw results](results/).

¹ Pyroclast 0.6.23 on 1 January, one run: code 202, prose 139, reading 4,434.

The long-chat numbers below are from 27 December and Pyroclast 0.6.23.

| In a long chat, one run | 124K tokens | 442K tokens |
|---|---:|---:|
| Prose / code, tok/s | 138 / 141 | 112 / 135 |
| Reading the new part, tok/s | 4,162 | 3,483 |
| Next question, first token | 2.5 s | 2.9 s |

A code hidden in the text came back right both times. Peak VRAM **23.6 GiB**, whatever the length: a longer chat takes room from the experts.

## Needs

* RX 7900 XTX, Linux, ROCm 10
* **64 GB of RAM**, about 50 of them for the model, and 57 GB of disk
* An 8-core CPU with AVX2. We use a Ryzen 7 5700X with DDR4-3200, faster RAM helps

## Build and launch

```bash
bash build.sh      # Pyroclast at the commit we measured, needs Rust
bash download.sh   # Unsloth UD-Q4_K_XL and its draft head, checked by SHA-256
bash run.sh        # http://127.0.0.1:8080/v1, ready after about 40 s
```

`run.sh` pins the engine to six cores. On another CPU set `CPUS` and `THREADS`. If a display runs on the same card, set `RESERVE=2`.

## What we changed

The engine is unmodified, these are settings.

* **Newest, 1 January: Pyroclast 0.7.6.** AlienTekOrigin's new release against 0.6.23 on the same day: reading +20%, prose +5%, code +2%, and the next question on a long text starts in 0.6 s instead of 3.4 s. On 280 tool-calling tasks it gave 232 right answers, the old one 233.

* **Six CPU threads instead of four:** code 153 → 182, prose 121 → 134.
* **More experts in VRAM:** 0.75 GiB left free instead of 2, so 5,308 experts fit instead of 4,906. Together with the next two: code 182 → 201, prose 132 → 139.
* **Up to 64 experts change places per step** (32 until December), so the card follows the topic faster.
* **Huge pages** for the 46 GiB of experts in RAM.

We also tried DFlash2 drafting in another engine (109 tok/s in code, no better than the model's own draft head there) and several HIP settings (no change).

## Engine and licenses

**Built on [Pyroclast](https://github.com/AlienTekOrigin/Pyroclast) by AlienTekOrigin**, who wrote the engine and its kernels. Its license allows **noncommercial use only**. This folder downloads it from its own repository and contains none of its code. The model has [Mistral's own license](https://huggingface.co/mistralai/NemoChonk-Nano-95B-A7B-Preview). Weights: [Unsloth](https://huggingface.co/unsloth/NemoChonk-Nano-95B-A7B-Preview-GGUF).
