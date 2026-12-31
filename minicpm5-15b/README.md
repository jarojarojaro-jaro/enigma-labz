# MiniCPM5 15B on one NVIDIA card with 8, 12 or 16 GB

The window is 254K to 524K tokens, and a short chat does not pay for it: memory for the conversation is taken from the card only as the conversation grows.

| Card | Folder | Window | Code, tok/s | Prose | JSON | Thinking | Reading 10K tokens | Peak VRAM |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| RTX 5060 Ti 8 GB | [8gb-rtx50](8gb-rtx50/run.sh) | 253,952 | **143.6** | **120.3** | 238.4 | 178.3 | 571 | 7.2 GiB |
| RTX 5060 8 GB | [8gb-rtx50](8gb-rtx50/run.sh) | 253,952 | **124.2** | **102.4** | 197.4 | 148.7 | 475 | 7.1 GiB |
| RTX 4060 8 GB | [8gb](8gb/run.sh) | 262,144 | **76.0** | **66.8** | 102.6 | 69.9 | 1,215 | 7.1 GiB |
| RTX 3070 8 GB | [8gb](8gb/run.sh) | 262,144 | **65.3** | **68.5** | 84.7 | 52.3 | 1,628 | 7.1 GiB |
| RTX 3060 12 GB | [12gb](12gb/run.sh) | 262,144 | **184.9** | **131.8** | 297.2 | 207.6 | 2,326 | 10.4 GiB |
| RTX 4070 12 GB | [12gb](12gb/run.sh) | 262,144 | **249.6** | **194.2** | 448.3 | 349.4 | 5,050 | 10.4 GiB |
| RTX 5070 12 GB | [12gb](12gb/run.sh) | 262,144 | **309.6** | **228.7** | 508.2 | 433.9 | 5,565 | 10.4 GiB |
| RTX 4060 Ti 16 GB | [16gb](16gb/run.sh) | 524,288 | **170.5** | **128.3** | 300.7 | 242.8 | 3,840 | 10.6 GiB |
| RTX 5060 Ti 16 GB | [16gb](16gb/run.sh) | 524,288 | **229.1** | **170.3** | 383.9 | 286.5 | 3,556 | 10.9 GiB |

28 December 2026, Linux, rented cards, one run each, T=0, one user, always with the DSpark drafter. Code is three tasks (Python, Rust, Java), prose two, JSON and thinking one each, up to 400 tokens per answer, timed at the client from the first piece of text to the last. Peak VRAM is for these short chats and grows with longer ones. Two cards ran below their standard power limit: the RTX 5060 at 125 of 145 W and the RTX 4060 Ti at 150 of 165 W. [Raw results](results/), [the machines](results/machines.csv).

**The same card in llama.cpp** (b13747, a 262,144-token window, the best of the settings we tried):

| Card | llama.cpp, code / prose | Here | Code |
|---|---:|---:|---:|
| RTX 5060 Ti 8 GB | 40.1 / 33.2 | **143.6 / 120.3** | +258% |
| RTX 3060 12 GB | 105.6 / 107.3 ¹ | **184.9 / 131.8** | +75% |
| RTX 5060 Ti 16 GB ² | 182.8 / 156.2 | **229.1 / 170.3** | +25% |

¹ Without the drafter. With it llama.cpp wrote 96.6 / 74.6 here. ² llama.cpp with a 327,680-token window, the largest of our steps that fit. [Raw results](results/llama-cpp.jsonl).

## Pick your folder

* **RTX 50 with 8 GB:** [`8gb-rtx50`](8gb-rtx50/run.sh). The Basalt engine, which needs an RTX 50 card.
* **RTX 30 or RTX 40 with 8 GB:** [`8gb`](8gb/run.sh). The cpm5 engine with experts that trade places, KV in 4 bits.
* **12 GB, RTX 30 or newer:** [`12gb`](12gb/run.sh). The cpm5 engine, conversation memory (KV) in 4 bits.
* **16 GB, RTX 30 or newer:** [`16gb`](16gb/run.sh). The same with KV in 8 bits and twice the window.

```bash
sudo apt install git curl python3 patch xz-utils g++ cmake ninja-build
git clone https://github.com/jarojarojaro-jaro/enigma-labz.git
cd enigma-labz/minicpm5-15b
bash 12gb/run.sh       # or 8gb/run.sh, 8gb-rtx50/run.sh, 16gb/run.sh
```

The first start builds the engine and downloads the weights: 9.8 GB for cpm5 (`8gb`, `12gb`, `16gb`), 11.2 GB for Basalt (`8gb-rtx50`). You need x86-64 Linux, an NVIDIA driver from the 580 branch or newer, and GCC 13 for Basalt (Ubuntu 24.04 has it). Basalt's authors warn about 615 drivers older than 615.71.09: replies loop endlessly. If CUDA 13 is not installed, the script takes the parts it needs from NVIDIA (0.9 GB) into this folder, without root. cuBLAS 13 has to be on the library path when the engine runs, and `run.sh` takes care of that.

```bash
curl -fsS http://127.0.0.1:8080/v1/chat/completions -H 'Content-Type: application/json' \
  -d '{"model":"minicpm5","messages":[{"role":"user","content":"Reply only OK"}],"enable_thinking":false}'
```

OpenAI-compatible base URL `http://127.0.0.1:8080/v1`, model `minicpm5`. The model thinks first unless the request says `"enable_thinking": false`. Set the window from the table in your client too. `PORT=8081 bash 12gb/run.sh` changes the port. The cpm5 setups leave 600 MiB of the card free for your desktop, Basalt 256 MiB.

## How a long window fits

* **The KV grows with the chat.** KV is the memory of the conversation. Engines usually reserve it for the whole window at the start, and on a small card that pushes the model out. Here only the addresses are reserved, and memory is added when the chat needs it.
* **Rarely used experts make room.** The model has 160 experts per layer and uses a few for each token. In cpm5 they are sorted by how often they are used. When the KV needs space, the least used ones move to system RAM in 2 MB pages, under the same address, so the rest of the engine does not notice. Basalt already kept a cache of experts on the card, and now the KV takes space from it step by step.
* **On 8 GB, experts trade places** ([`trade-experts.patch`](trade-experts.patch)). Too few experts fit on these cards, and every chat uses its own group of them. After each round up to 48 experts in system RAM change places with colder ones on the card, while the drafter works. Before a long prompt is read, each layer gathers all its experts on the card. The same kind of machine before and after:

  | | Code | Prose | Reading 10K tokens |
  |---|---:|---:|---:|
  | RTX 4060 | 54.3 → **76.0** | 39.0 → **66.8** | 379 → **1,215** |
  | RTX 3070 | 38.8 → **65.3** | 27.8 → **68.5** | 154 → **1,628** |
* **4-bit KV with a rotation** (`--kv q4`, 8 and 12 GB). Each block of 32 values is rotated before rounding, which spreads the error. It is still less exact than 8 bits. To use 8 bits, change `q4` to `q8_0` in `12gb/run.sh`. A long chat then pushes more experts to RAM.
* **Two big lookup tables live in system RAM,** because a token reads only one row of each.

cpm5 was a Windows program. [`cpm5.patch`](cpm5.patch) also ports it to Linux and lets it read the QTensor weights. The Basalt change is [`basalt.patch`](basalt.patch).

## Long chats

| Card | 51K tokens: writing / reading | 104K tokens | Another question about the same 51K |
|---|---:|---:|---:|
| RTX 5060 Ti 8 GB | 66.6 / 429 tok/s | 46.7 / 284 tok/s | 112 s |
| RTX 5060 8 GB | 59.4 / 336 | 40.6 / 213 | 139 s |
| RTX 4060 8 GB | 46.5 / 903 | not measured | 0.75 s |
| RTX 3070 8 GB | 41.8 / 1,409 | not measured | 1.67 s |
| RTX 3060 12 GB | 97.9 / 1,273 | not measured | 0.24 s |
| RTX 4070 12 GB | 149.6 / 2,753 | not measured | 0.16 s |
| RTX 5070 12 GB | 177.8 / 2,954 | not measured | 0.18 s |
| RTX 4060 Ti 16 GB | 112.7 / 2,177 | not measured | 0.18 s |
| RTX 5060 Ti 16 GB | 125.5 / 1,914 | 61.2 / 1,150 | 0.22 s |

Two code words hidden in the text came back right in every run.

## What is not good yet

* **Older 8 GB cards depend on the PC.** Half of the work is moving experts over PCIe. The RTX 4060 had PCIe 4.0. On another machine with PCIe 3.0 the build before the trades wrote 33.2 tok/s in code instead of 54.3, and llama.cpp 30.3. We have not run the new one there.
* **Basalt reads slowly:** 571 tok/s on the RTX 5060 Ti 8 GB. On an RTX 5070 it wrote as fast as cpm5 (309.9 in code) but read 1,764 tok/s instead of 5,565, so 12 GB cards get cpm5.
* **One conversation in memory.** When you go back to another chat, everything after the part they share is read again. In our test Basalt also read the whole text again for a different question about it (last column above).
* **The full window with the drafter is not timed** in these versions. Our longest run was 229,043 tokens on the RTX 5060 Ti 16 GB, with other weights and all KV reserved from the start: 29.0 tok/s, both code words found.
* **Windows is not tested** with our patches.
* **The `8gb` folder is built but not run.** These scripts build it from scratch, and the source is the same as in our own build, which gave the numbers above. We have not started that exact build on a card yet.
* **The first start of the 8 GB folder is slow.** Building Basalt took about 17 minutes on 8 cores, cpm5 with its downloads under 5. We ran both folders from scratch on a rented Ubuntu 24.04 machine with an RTX 5060 Ti 16 GB. If something fails, please open an issue.

## Engines and licenses

Built on **[cpm5](https://github.com/webhead2oo9/cpm5) by webhead2oo9** and **[Basalt](https://github.com/jesdga95/basalt)**, with [the MiniCPM5 branch by dendec](https://github.com/dendec/basalt/tree/minicpm5), both MIT. They wrote the engines and their kernels, and our patches are MIT too.

Model and DSpark drafter: [OpenBMB](https://huggingface.co/openbmb/MiniCPM5-15B-A2.5B-DSpark-GGUF). Weights for 12 and 16 GB: [Qtensor](https://huggingface.co/Qtensor/MiniCPM5-15B-A2.5B-qtensor-GGUF), QTensor-12G-Q4_K_S. Pack for 8 GB: [ai-inspire](https://huggingface.co/ai-inspire/MiniCPM5-15B-A2.5B-Basalt). All Apache-2.0. The order of the experts comes from the importance matrix of [bartowski](https://huggingface.co/bartowski/MiniCPM5-15B-A2.5B-GGUF).
