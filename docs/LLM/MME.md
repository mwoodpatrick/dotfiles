---
type: Concept
description: ""
---

A **Mixture-of-Experts (MoE) LLM** is a neural network architecture that splits its feed-forward/MLP layers into many smaller sub-networks (**experts**) and uses a learned **router** (or gating network) to activate only a small subset of those experts for each token.

Instead of running every parameter on every token like a **dense** model, an MoE model decouples **total parameter count** (knowledge capacity) from **active parameters per token** (compute cost and latency).

---

### How It Works

1. **Token enters a layer:** Attention runs normally, then the representation reaches an MoE block.
2. **Router scores experts:** A small gating layer outputs weights over $N$ experts (e.g., 64, 128, or more).
3. **Top-$k$ selection:** Only the top $k$ experts (commonly 1, 2, or a few) are invoked for that token, often alongside optional "shared" experts that always run.
4. **Weighted combination:** The selected experts' outputs are combined using the router weights and passed to the next layer.

---

### Why People Use MoE

* **Better quality-per-FLOP:** You can pack far more specialized knowledge into total weights while keeping inference speed closer to a much smaller dense model.
* **Domain specialization:** Different experts naturally specialize in syntax, math, code, reasoning patterns, or languages without forcing a single monolithic MLP to hold everything.
* **Fits the `gpt-oss:120b-cloud` picture:** Earlier, `ollama show` reported ~116.8B total parameters with `MXFP4` quantization—in an MoE design, that large parameter pool is why memory/storage requirements are high even though per-token compute is lower than a 120B dense model.

---

### Tradeoffs & Gotchas

* **VRAM / memory footprint is still driven by *total* weights:** Even if only a few experts fire per token, all experts generally need to be resident (or streamed/paged quickly) in memory—which is why quantization (like `MXFP4`) and cloud hosting matter so much.
* **Routing & load-balance quirks:** Poorly balanced routing can cause expert collapse or uneven latency, and fine-tuning/quantization can behave differently than on dense models.
* **Batching & systems complexity:** MoE kernels do more gather/scatter/all-to-all communication in multi-GPU setups, so throughput depends heavily on batch size and serving engine support.

Are you looking at MoE mainly from a **serving/quantization** angle (like local/cloud Ollama), or comparing **MoE vs. dense** for coding and formal-proof workloads?


---

[Mixture of Experts (MoE) search](https://gemini.google.com/app/3360504ab2f85bdd)
[Mixture of Experts (MoE) ](https://www.bing.com/search?q=mixture+of+experts&form=ANNTH1&refig=6b27eb879d5d4667924e56ce6f550fcc&pc=W147&ucpdpc=UCPD&adppc=EDGEDBB&pq=mixture+&pqlth=8&assgl=18&sgcn=mixture+of+experts&qs=LS&sgtpv=LS&smvpcn=0&swbcn=10&sctcn=0&sc=10-8&sp=2&ghc=0&cvid=6b27eb879d5d4667924e56ce6f550fcc&clckatsg=1&hsmssg=0)

Mixture of Experts (MoE) is a neural-network architecture that uses a learned router to send each input token to only a small subset of specialized “expert” subnetworks, increasing model capacity without activating all parameters for every token. 
Hugging Face
Hugging Face
+1

How it works
A typical MoE layer contains:

Experts — separate feed-forward neural networks that can specialize in different patterns or domains.
Router or gating network — scores the experts for each token.
Sparse selection — chooses the top-1 or top-
k
 experts.
Output aggregation — combines the selected experts’ outputs, usually using routing probabilities.
For token 
x
, a simplified top-
k
 formulation is:

y
=
∑
i
∈
𝒯
(
x
)
p
i
(
x
)
E
i
(
x
)
where 
E
i
 is expert 
i
, 
p
i
(
x
)
 is its routing weight, and 
𝒯
(
x
)
 is the selected expert set.

Why use MoE?
MoE separates:

Total parameter capacity — how many parameters the model contains.
Active computation — how many parameters process each token.
This allows a model to contain many parameters while using only a fraction of them for each token. The result can be higher capacity at roughly comparable per-token computation to a smaller dense model. 
Hugging Face
Hugging Face
+1

For example, an “8-expert” model may have eight feed-forward subnetworks, but route each token to only one or two of them.

Dense models vs. MoE models
Aspect	Dense model	MoE model
Parameters used per token	Nearly all	Only selected experts
Specialization	Implicit within shared weights	More explicit across experts
Total memory	Usually lower for the same active size	Can be high because all experts must often be stored
Compute efficiency	Predictable	Potentially lower per-token compute
Systems complexity	Simpler	Requires routing, token dispatch, balancing, and communication
Main risk	Expensive scaling	Expert imbalance and routing overhead
Main challenges
Load imbalance: the router may send too many tokens to a few experts, leaving others underused.
Token overflow: experts often have a capacity limit; excess tokens may be dropped or handled through fallback mechanisms.
Communication cost: in distributed training, tokens may need to move between GPUs to reach their assigned experts.
Training instability: routing decisions and sparse activation can make optimization more difficult.
Memory requirements: although only some experts are active per token, the full expert pool may need to remain available in memory. 
Hugging Face
Hugging Face
+2
MoE systems commonly add an auxiliary load-balancing loss so that routing probabilities and actual token assignments are distributed more evenly across experts.

MoE in large language models
In Transformer-based language models, MoE layers commonly replace the dense feed-forward network while leaving self-attention largely unchanged. The router examines each token’s representation after attention and dispatches it to selected expert feed-forward networks. 
Hugging Face
Hugging Face
+1

A prominent example is Switch Transformer, which uses top-1 routing: each token is sent to one expert. The authors reported up to a 7× pretraining-speed improvement over comparable dense baselines under their experimental setup, while also demonstrating models at trillion-parameter scale. 
arXiv.org
arXiv.org
+1

Simple analogy
A dense model is like sending every customer to every department.

An MoE model is like having a receptionist—the router—send each customer only to the departments most relevant to their request. The organization can have many departments, but each customer uses only a few.

In short, MoE increases model capacity through conditional computation: many parameters exist, but only selected experts are activated for each token.
