# Qwen4 35B-A3B in Unsloth's new 4-bit quant on one RX 7900 XTX

Unsloth Dynamic 3.5 **UD-Q4_K_XL**, the original model, with a **500,000-token window**. The file is too big for the card together with that window, so 95% of the experts start in VRAM and the rest in system RAM.

| Average tok/s | This setup | [SC117 with DFlash2](../qwen4-35b-a3b-sc117/citri/) |
|---|---:|---:|
| **Code** | **297** | 466 |
| **English prose** | **203** | 288 |
| **Reading a 32.8K-token prompt** | **6,920** | 4,976 |
| New chat behind a 55K-token system message, high reasoning | 184 | not the same test |
| Window | 500K | 450K |
| Model file | 25.1 GB, 4-bit, original | 15.5 GB, 3-bit, uncensored |

1 January 2027, two runs, stock card, one user, T=0. Code is seven tasks (Python, Rust, Java, JSON and a file edit), prose is three, up to 400 tokens each (one edit: 606), no thinking, server-side rates weighted by tokens. The SC117 column is the same test on 28 December, two runs. [Raw results](results/common-test.jsonl).

**Newest: Pyroclast 0.7.6 instead of 0.6.23.** On the same day the old one gave 280 in code, 203 in prose and 6,425 in reading ([one run](results/common-test-0.6.23.jsonl)). On 280 tool-calling tasks both gave 232 right answers.

**Four long tasks,** 29 December, Pyroclast 0.6.23: a 3D game, a product page, a free choice and a pool table with real physics, each as one HTML file. High reasoning, T=1, one try each, no token limit: **200 tok/s on average over 160,697 tokens**, 13 min 24 s for all four.

**Pick this one** if you want the original model in 4 bits, or if you mostly read long prompts. **Pick [SC117](../qwen4-35b-a3b-sc117/citri/)** for speed. We have not compared the quality of the two files.

A code hidden in the 32.8K-token prompt came back right, first token after 4.7 s. Peak VRAM in this test was **23.3 GiB**. We have not filled the whole window yet.

## Needs

* RX 7900 XTX, Linux, ROCm 10
* 64 GB of RAM: the n-gram table alone takes 20.3 GiB
* 47 GB of disk
* An 8-core CPU with AVX2. We use a Ryzen 7 5700X with DDR4-3200

## Build and launch

```bash
bash build.sh      # Pyroclast 0.7.6 at a fixed commit, needs Rust
bash download.sh   # the model and the n-gram table, checked by SHA-256
bash run.sh        # http://127.0.0.1:8080/v1, ready after about 36 s
```

The table is the same file as in our [SC117 setup](../qwen4-35b-a3b-sc117/), so it is not downloaded twice if both use the same `MODELS` folder. `run.sh` pins the engine to six cores; on another CPU set `CPUS` and `THREADS`. If a display runs on the same card, set `RESERVE=2`. Set 500000 in your client too.

The numbers above come from our own build of this commit, without changes. We have not measured a build made with these scripts yet.

## What we tried on 0.6.23

| Setting | Result |
|---|---|
| Drafting on after a fully accepted draft (one of our switches) | 215.2 → 215.4 tok/s on code, below our 2% bar |
| 32 or 64 experts changing places per step | no change, 182 tok/s at T=0.7 both ways |
| 2 draft tokens instead of 3 | slower, 180 against 182 |

So the defaults stayed. On short chats 99.6% of the experts a token asked for were already on the card.

## Engine and licenses

**Built on [Pyroclast](https://github.com/AlienTekOrigin/Pyroclast) by AlienTekOrigin**, who wrote the engine and its kernels. Its license allows **noncommercial use only**. This folder downloads it from its own repository and contains none of its code. Weights: [Unsloth](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF), Apache-2.0 like [Qwen4](https://huggingface.co/Qwen/Qwen4-35B-A3B).
