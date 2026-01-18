# Local Model Support

**Phase:** MVP+ (Hybrid: Cloud primary, Local fallback)
**Priority:** Medium-High (privacy, cost, offline use)

## Overview

Enable users to run Draftflow entirely offline using local LLMs. This addresses privacy concerns, reduces API costs, and enables use in restricted environments (no internet, enterprise policies).

**Tradeoff:** Local models (< 10B params) are weaker at reasoning than Claude 3.5 Sonnet. Artifact quality may be lower.

## User Needs

**Why Local Models?**
1. **Privacy:** Don't send proprietary code/notes to cloud
2. **Cost:** Avoid API charges (heavy users: $50+/month)
3. **Offline:** Work on flights, no internet
4. **Low Latency:** No network round-trip (< 1s generation)
5. **Enterprise:** Company policy forbids cloud AI

**User Expectations:**
- Slightly lower quality is acceptable (mark as "local model")
- Should "just work" (one-click setup)
- Shouldn't slow down computer (< 50% CPU, < 4GB RAM)

## Hardware Assessment (First Run)

**Detect capabilities:**
- CPU cores (lscpu, sysctl, wmic)
- RAM (total, available)
- GPU (nvidia-smi for CUDA, rocm-smi for AMD)

**Recommendations:**

| Hardware | Model | Speed | Quality |
|----------|-------|-------|---------|
| CPU only, 8GB RAM | Phi-3 Mini (3.8B) | 5-10 tok/s | Fair |
| CPU only, 16GB RAM | Mistral 7B | 3-5 tok/s | Good |
| CPU only, 32GB RAM | Llama 3 8B | 3-5 tok/s | Good |
| GPU (8GB VRAM) | Mistral 7B | 30-50 tok/s | Good |
| GPU (16GB+ VRAM) | Mixtral 8x7B | 20-30 tok/s | Excellent |

**User's Case (No GPU, likely 16GB RAM):**
→ Recommend **Mistral 7B Instruct** (good balance of quality and speed)

## Model Selection

### Criteria

1. **Instruction following:** Must respect artifact templates
2. **Reasoning:** Can infer structure from messy text
3. **Conciseness:** Doesn't over-elaborate (common LLM issue)
4. **Markdown formatting:** Outputs clean, valid Markdown
5. **Size:** < 10B params (runs on consumer hardware)

### Recommended Models (MVP+)

**Tier 1 (Best Quality, Slower):**
- **Mistral 7B Instruct v0.2** (7B params)
  - Strong instruction following
  - Good at structured output
  - GGUF format (llama.cpp compatible)
  - Size: ~4GB (Q4 quantization)

**Tier 2 (Fast, Lower Quality):**
- **Phi-3 Mini Instruct** (3.8B params)
  - Optimized for low-end hardware
  - Fast on CPU (Intel/AMD)
  - Size: ~2.3GB (Q4)
  - Acceptable for simple artifacts (task lists, summaries)

**Tier 3 (GPU Required, Best Quality):**
- **Llama 3 8B Instruct** (8B params)
  - Near-GPT-3.5 quality
  - Requires GPU or 16GB+ RAM
  - Size: ~4.7GB (Q4)

### Model Download

**User Flow:**
1. User enables "Use local model" in settings
2. App detects hardware, suggests model
3. User clicks "Download Mistral 7B" (one-click)
4. Downloads from Hugging Face (progress bar)
5. Verifies checksum, extracts to `~/.draftflow/models/`
6. Auto-configures llama.cpp

**Storage:**
- Model files: `~/.draftflow/models/mistral-7b-instruct.gguf`
- Config: `~/.draftflow/model_config.json`

## Inference Backend

### Library: llama.cpp

**Why llama.cpp:**
- Cross-platform (Windows, macOS, Linux)
- CPU optimized (SIMD, AVX2, etc.)
- GPU support (CUDA, Metal, ROCm)
- GGUF format (quantized models, smaller size)
- Python bindings (llama-cpp-python)

**Installation:**
```bash
poetry add llama-cpp-python
```

**Compilation (with GPU support):**
```bash
CMAKE_ARGS="-DLLAMA_CUBLAS=on" pip install llama-cpp-python
```

### Integration

**Architecture:**
```
DraftflowBackend
├── LLMRouter
│   ├── CloudProvider (Anthropic, OpenAI)
│   └── LocalProvider (llama.cpp)
└── ArtifactGenerator
    ├── Uses LLMRouter
    └── Adjusts prompts based on provider
```

**Code:**
```python
from llama_cpp import Llama

class LocalProvider:
    def __init__(self, model_path: str):
        self.llm = Llama(
            model_path=model_path,
            n_ctx=4096,  # Context window
            n_threads=8,  # CPU threads
            n_gpu_layers=0  # 0 = CPU only, >0 = GPU offload
        )

    def generate(self, prompt: str, max_tokens: int = 500) -> str:
        response = self.llm(
            prompt,
            max_tokens=max_tokens,
            temperature=0.3,
            stop=["</s>", "\n\n\n"]  # Stop sequences
        )
        return response["choices"][0]["text"]
```

**Prompt Adjustments for Local Models:**

Local models are more sensitive to prompt format. Use explicit structure:

```
### Instruction
You are a writing assistant. Transform the rough notes below into a structured plan.

### Input
- infra refactor soon
- postgres locks maybe issue?
- talk to sam

### Output (Markdown only)
## [Your Plan Here]

### Response:
```

→ Forces model to follow format (more reliable than Claude-style prompts)

## Quality Mitigation

**Local models are weaker. How to compensate:**

### 1. Simplify Artifact Types

**Local mode supports:**
- Task List (easiest)
- Summary (simple)
- Plan (acceptable)

**Cloud-only (for now):**
- Decision Note (requires nuanced reasoning)
- PR Description (needs code understanding)

### 2. Confidence Scoring

**Always mark local suggestions:**
```
🤖 Generated with local model (may need editing)
```

**Lower acceptance threshold:**
- Cloud: Show if confidence > 70%
- Local: Show if confidence > 50% (accept more false positives)

### 3. Fallback Prompts

**If local model produces malformed output:**
1. Retry with simpler prompt (more explicit instructions)
2. If still fails: Suggest using cloud API for this chunk

### 4. User Education

**First-time local model use:**
```
⚠️ Local models are faster and private, but may produce lower-quality artifacts.
You can switch to cloud API anytime for better results.

[Continue with Local] [Use Cloud Instead]
```

## Performance Optimization

### CPU Optimization

**llama.cpp flags:**
- Use AVX2/AVX512 (modern CPUs)
- BLAS acceleration (OpenBLAS, Apple Accelerate)
- Optimal thread count (detect with `os.cpu_count()`)

**Benchmarking:**
- Mistral 7B Q4 on Intel i7 (8 cores): ~5 tokens/sec
- Target: < 2s for 100-token artifact (acceptable latency)

### GPU Acceleration

**CUDA (NVIDIA):**
```python
llm = Llama(
    model_path="mistral-7b.gguf",
    n_gpu_layers=32,  # Offload all layers to GPU
    n_ctx=4096
)
```

**Metal (Apple Silicon):**
- Automatic via llama.cpp (detect M1/M2/M3)
- Exceptional performance (Mistral 7B: 40+ tok/s on M2)

**User's Case (No GPU):**
- Stick to CPU inference
- Recommend smaller model (Phi-3 Mini) if speed is an issue

### Memory Management

**Quantization:**
- Q4_K_M (4-bit): Best balance (4GB for Mistral 7B)
- Q5_K_M (5-bit): Slightly better quality (5GB)
- Q8_0 (8-bit): Near-full quality (7GB, slower)

**User's laptop (no GPU, assume 16GB RAM):**
→ Use Q4_K_M (leaves ~12GB for OS and other apps)

### Caching

**Context caching:**
- llama.cpp supports KV cache (reuse previous tokens)
- Useful for repeated prompts (artifact templates)

**Prompt caching:**
- Store common prompt prefixes (system instructions)
- Only send new chunk each time (saves inference time)

## Hybrid Strategy (MVP+ Default)

**Smart Router:**
1. User sets preference: "Cloud", "Local", or "Hybrid" (default)
2. Hybrid logic:
   - Simple artifacts (task list, summary) → Local
   - Complex artifacts (decision note, PR description) → Cloud
   - If cloud API fails (rate limit, network error) → Fallback to local

**User Setting:**
```json
{
  "ai_backend": "hybrid",  // cloud | local | hybrid
  "prefer_local_for": ["task_list", "summary"],
  "fallback_to_local": true
}
```

## Privacy Guarantee

**Local mode = truly offline:**
- No network calls to AI APIs
- All processing on device
- Logs stay local (no telemetry if opted out)

**Transparency:**
- Clear indicator when using local vs. cloud
- User can verify (check network activity)

## Testing Strategy

- Performance benchmarks (latency, tokens/sec) on reference hardware
- Quality comparison (golden dataset: Claude vs. local, measure acceptance rate)
- User testing (A/B test: cloud vs. local, track user preference)

## Open Questions

- Should we support fine-tuning local models on user's data? → Production feature (advanced)
- What if user has GPU but it's in use (gaming, etc.)? → Detect, fallback to CPU
- How to update models (new versions released)? → Auto-update prompt (MVP+)
