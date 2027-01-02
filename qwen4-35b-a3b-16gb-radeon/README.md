# Qwen4 35B on a 16 GB Radeon RX 6900 XT or 6800 XT

The whole 35B model on a 16 GB card from 2020, with a 256K window.

| Average tok/s | RX 6900 XT | RX 6800 XT ¹ |
|---|---:|---:|
| **Code** | **234** | 224 |
| **English prose** | **161** | 149 |
| **Reading a 33K-token prompt** | **2,396** | 1,360 |
| With 200K tokens in the window: code / prose | 172 / 121 | |
| Reading those 200K tokens | 2,151 | |
| Peak VRAM | 15.4 GiB | 15.7 GiB |

2 January 2027, stock cards on rented Linux PCs, one run of this `run.sh` on each, T=0, no thinking, one user. Code is seven tasks (Python, Rust, Java, JSON and a file edit), prose is three, up to 400 tokens per answer, averaged over tokens. A hidden code came back right at 33K and at 200K tokens. [Raw results](results/).

¹ That PC had 5 GB of RAM. Chats of 55K tokens worked, reading 100K or 200K at once stopped the engine, because it takes back experts from the SSD while it reads. The RX 6900 XT had 19 GB.

## Needs

* RX 6800, 6800 XT, 6900 XT or 6950 XT (`gfx1030`), Linux, a driver for ROCm. We ran the 6800 XT and the 6900 XT only
* 40 GB of free disk, an SSD. 16 GB of RAM or more for long prompts
* Nothing else on the card: the setup leaves about 1 GB of VRAM free

## Launch

```bash
bash run.sh    # http://127.0.0.1:8080/v1
```

The first start installs [Strata](https://github.com/Niko1221/Strata) and downloads the engine, the weights and the n-gram table, 38 GB. Later starts take about a minute.

## What made it faster

| Change, RX 6900 XT | Code | Prose |
|---|---:|---:|
| Strata's own settings | 210 | 148 |
| Five draft tokens instead of three | 232 | 154 |
| Draft head in 4 bits | **241** | **160** |

* **The model fits whole.** GSQ-RCO IQ3_XXS takes 14 GB on the card. The 21.8 GB n-gram table stays on the SSD, a few rows are read per token.
* **The chat in 4 bits, the newest 65,536 tokens in VRAM,** the rest in RAM. The whole window in VRAM was slower, 176 in code.

One run per row, and two runs of the last one gave 241 and 234 in code.

Tried without gain: DFlash2 drafting (235 and 144), [Pyroclast](https://github.com/AlienTekOrigin/Pyroclast) 0.7.6 (130 and 94 on the same file), other limits for the draft head.

After a long prompt the next question waits: about 7 s with 200K tokens, 11 s before we had the engine save its state more often.

## Engine and licenses

**Built on [Strata](https://github.com/Niko1221/Strata) by Niko1221**, unmodified, downloaded from its releases. These are settings. Weights: [ISTA-DASLab GSQ-RCO](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF) of [Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B). Strata and the model keep their own licenses.
