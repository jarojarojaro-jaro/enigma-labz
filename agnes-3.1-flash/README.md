# Agnes 3.1 Flash on a single Radeon RX 7900 XTX

Qwen4 35B that runs eight of its forty layers twice. 4 bits, a 500K window, 11 GB of RAM.

| Average tok/s | 45 GB of RAM | 11 GB of RAM |
|---|---:|---:|
| **Code** | 254 | **258** |
| **English prose** | **168** | 163 |
| **Reading a 33K-token prompt** | **5,871** | 5,102 |

One stock 24 GB card, 2 January 2027, one run with 45 GB, the median of four with 11 GB (code 252 to 258), T=0, no thinking, one user. Code is seven tasks (Python, Rust, Java, JSON and a file edit), prose is three, up to 400 tokens per answer, averaged over tokens. With 55K tokens in the window it writes 134 tok/s. A code hidden in the 33K prompt came back right. [Raw results](results/) are for the 11 GB setup.

VRAM is **23.8 GiB**: the engine fills the card with experts, whatever the length of the chat.

| With 255K tokens in the window, tok/s | Fresh chat | 255K |
|---|---:|---:|
| Code | 258 | **205** |
| English prose | 163 | **132** |
| Reading the last 32K tokens | 5,102 | **4,745** |

A code hidden in the middle of those 255K tokens came back right. One run, [raw](results/long-window.jsonl). We have not filled the whole 500K window.

## Needs

* RX 7900 XTX, Linux, ROCm 10
* 16 GB of free RAM and 46 GB of disk, an SSD for the n-gram table
* An 8-core CPU with AVX2. We use a Ryzen 7 5700X

## Build and launch

```bash
bash build.sh      # Pyroclast at the commit we measured, with the sizes of Agnes, needs Rust
bash download.sh   # the model and the n-gram table, checked by SHA-256
bash run.sh        # http://127.0.0.1:8080/v1, ready after about 30 s
```

`run.sh` pins the engine to six cores. On another CPU set `CPUS` and `THREADS`. If a display runs on the same card, set `RESERVE=2`.

## What we changed

* **Two numbers in the engine.** Pyroclast expects the 40 blocks and 10 attention layers of Qwen4. Agnes has 48 and 12, because the repeated layers are written out in its file. [build.sh](build.sh) sets them. An engine built this way runs Agnes only.
* **The n-gram table stays on the SSD and experts on the card have no copy in RAM.** 45 GB of RAM became 11. The room for this comes from keeping the chat in 8 bits instead of 16, which is not exact. We have not measured how much that changes the answers.

Tried without gain: more experts in VRAM, other limits for the draft head, longer copies from the chat. Each step goes through 48 blocks instead of 40, and that is where the time is.

## Engine and licenses

**Built on [Pyroclast](https://github.com/AlienTekOrigin/Pyroclast) by AlienTekOrigin**, who wrote the engine and its kernels. Its license allows **noncommercial use only**. This folder downloads it from its own repository and contains none of its code. Weights: [Numaro](https://huggingface.co/Numaro/Agnes-3.1-Flash-NumaroQ-GGUF) IQ4_XS, see its page for the license of the model. N-gram table: [Unsloth's Qwen4](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF).
