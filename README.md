# Enigma LABZ: fast local LLM setups for the Radeon RX 7900 XTX

Our best setup for each model on one stock **RX 7900 XTX · 24 GB · Linux**. No overclock, no power tuning. Each folder has the build, the weight download, the launcher and the raw measurements.

| Model | Code, tok/s | Prose, tok/s | Reading a 30K prompt, tok/s | Context | Peak VRAM |
|---|---:|---:|---:|---:|---:|
| **[Qwen4 35B](qwen4-35b-a3b-sc117/citri/)** | **466** | **288** | 4,976 | 450K | 19.1 GiB |
| **[Ajax 9B](ajax-9b/)** | **307** | **202** | 3,206 | 262K | 13.6 GiB |
| **[Qwen4 35B, new Unsloth 4-bit](qwen4-35b-a3b-ud-q4/)** ² | **297** | **203** | 6,920 | 500K | 23.3 GiB |
| **[Muse Glimmer 1.5 30B](muse-glimmer-1.5-30b/)** | **291** | **150** | 1,319 | 500K | 19.9 GiB |
| **[Agent-Venus 35B](agent-venus-35b/)** ⁴ | **275** | **188** | 6,256 | 500K | 23.8 GiB |
| **[Agnes 3.1 Flash](agnes-3.1-flash/)** ⁴ | **252** | **161** | 5,102 | 500K | 23.8 GiB |
| **[Mistral 5 Nano 95B](mistral-5-nano-95b/)** ² | **206** | **146** | 5,331 | 500K | 23.6 GiB |
| **[Qwen3.8 27B](qwen3.8-27b/)** | **168** | **103** | 872 | 262K | 22.8 GiB |
| **[Inkling 2 Mini](inkling-2-mini/)** | 161 ¹ | | 2,083 ¹ | 697K | 24.0 GiB |
| **[MiniCPM5 15B](minicpm5-15b/)**, NVIDIA cards ³ | 229 | 170 | 3,556 | 524K | 10.9 GiB |
| **[Qwen4 35B on 16 GB](qwen4-35b-a3b-16gb-radeon/)**, RX 6900 XT ⁵ | 234 | 161 | 2,396 | 262K | 15.4 GiB |

Measured on 2 January 2027: Agent-Venus and Agnes (one run each). On 1 January: Ajax (one run), the Unsloth 4-bit Qwen4, Glimmer and Mistral (two runs each). Qwen4 on 28 December (two runs), Qwen3.8 on the 22nd. One user, T=0, English. Code is the average of seven tasks (Python, Rust, Java, JSON and a file edit), prose of three. Glimmer thinks before it answers, and that is included; the others answer directly. Glimmer's code rate [changes with the date](muse-glimmer-1.5-30b/): the build of 26 December gave 287 that day and 254 the next. Raw results: [Qwen4](qwen4-35b-a3b-sc117/citri/results/), [Glimmer](muse-glimmer-1.5-30b/citri/common-test.jsonl), [Qwen3.8](qwen3.8-27b/speed.jsonl).

¹ An older test: the median of four short mixed prompts, and reading a 128K prompt. Do not compare it with the other rows.

² Part of the experts live in system RAM (64 GB needed). The engine allows noncommercial use only. Peak VRAM of the 4-bit Qwen4 is from this test, not from a full window.

³ Not on the RX 7900 XTX: this is an RTX 5060 Ti 16 GB, 28 December, one run, three code tasks, two of prose and a 10K prompt. The folder also has setups for 8 GB and 12 GB cards.

⁴ 11 GB of RAM. The engine fills the card with experts, so the VRAM is the same for short and long chats. It allows noncommercial use only.

⁵ Not on the RX 7900 XTX: an RX 6900 XT 16 GB, 2 January, one run. The RX 6800 XT is in the folder. [Ajax](ajax-9b/#on-a-16-gb-rx-6900-xt-or-6800-xt) runs on both cards too: 171, 109 and 1,669 on the RX 6900 XT.

## Which one

* **[Qwen4 35B](qwen4-35b-a3b-sc117/citri/)**, SC117 uncensored, GSQ-RCO IQ3_XXS. The fastest one, for code and agents. For Polish and other languages use its [MTP setup](qwen4-35b-a3b-sc117/README.md).
* **[Ajax 9B](ajax-9b/)**, PewDiePie's agent model in 8 bits with its full window. Small and fast, made for his app Odysseus.
* **[Qwen4 35B, new Unsloth 4-bit](qwen4-35b-a3b-ud-q4/)**, Unsloth Dynamic 3.5 UD-Q4_K_XL. The original model in 4 bits with a 500K window. Slower at writing, faster at reading long prompts.
* **[Agent-Venus 35B](agent-venus-35b/)**, netprojects Q4_K_XL. Qwen4 trained further as an agent, with the draft head of Qwen4 itself.
* **[Agnes 3.1 Flash](agnes-3.1-flash/)**, NumaroQ IQ4_XS. Qwen4 that runs eight of its layers twice.
* **[Muse Glimmer 1.5 30B](muse-glimmer-1.5-30b/)**, Unsloth UD-Q4_K_XL. A dense model that thinks first, with a 500K window.
* **[Mistral 5 Nano 95B](mistral-5-nano-95b/)**, Unsloth UD-Q4_K_XL. The biggest one: 95B on a 24 GB card, with the CPU doing part of the experts.
* **[Qwen3.8 27B](qwen3.8-27b/)**, OrcaRouter Uncensored Q4_K_M in the table, Unsloth UD-Q4_K_XL also supported. Full native window.
* **[Inkling 2 Mini](inkling-2-mini/)**, AtomicChat Uncensored AD-Q4_K. The longest window, tested with 633,877 tokens.
* **[Qwen4 35B on 16 GB](qwen4-35b-a3b-16gb-radeon/)**, GSQ-RCO IQ3_XXS in Strata. The whole model on an RX 6800 XT or 6900 XT with a 256K window.
* **[MiniCPM5 15B](minicpm5-15b/)**, for one NVIDIA card with 8, 12 or 16 GB. A window of 254K tokens or more even on 8 GB.

Run one at a time, and set the context limit in your client too. [What made them faster](OPTIMIZATIONS.md).

Custom inference setups by **Enigma LABZ**, built on [Citri](https://github.com/kazuho/citri) by Kazuho Oku (Qwen4, Glimmer), [Pyroclast](https://github.com/AlienTekOrigin/Pyroclast) by AlienTekOrigin (Mistral, 4-bit Qwen4, Agent-Venus, Agnes), [llama.cpp](https://github.com/ggml-org/llama.cpp) (Qwen3.8, Ajax), [Project Maya](https://github.com/mw00/project-maya) (Inkling), [Strata](https://github.com/Niko1221/Strata) by Niko1221 (Qwen4 on 16 GB), and [cpm5](https://github.com/webhead2oo9/cpm5) by webhead2oo9 and [Basalt](https://github.com/dendec/basalt/tree/minicpm5) with dendec's MiniCPM5 branch (MiniCPM5).

Scripts and patches: MIT. Models and engines keep their own licenses (see each folder).
