# Artifact Generation

**Phase:** MVP
**Priority:** Critical (core value)

## Overview

Transform messy text chunks into structured, useful artifacts using LLM reasoning. The quality of generated artifacts determines user acceptance rate (target: 40%+).

## Artifact Types (MVP)

### 1. Plan

**Input:** Scattered thoughts, bullet points about next steps
**Output:** Structured plan with problem, steps, risks

**Template:**
```markdown
## [Title] – First Pass Plan

**Problem:**
- [Key issue or goal]

**Next Steps:**
1. [Action item with specific outcome]
2. [Action item]
3. [Action item]

**Risks:**
- [Potential blocker or concern]
```

**Example:**
Input:
```
- infra refactor soon
- postgres locks maybe issue?
- talk to sam
- scary to touch prod
```

Output:
```markdown
## Infra Refactor – First Pass Plan

**Problem:**
- Suspected Postgres locking causing instability

**Next Steps:**
1. Confirm lock metrics with monitoring dashboard
2. Identify queries involved in lock contention
3. Sync with Sam before making prod changes

**Risks:**
- Production impact if rushed
- May need downtime window
```

### 2. Summary

**Input:** Long, unstructured paragraph or multiple disjointed thoughts
**Output:** Concise 2-3 sentence summary

**Example:**
Input:
```
I think the problem with AI tools is they optimize output
but not confidence
people stop trusting themselves
```

Output:
```markdown
Many AI tools optimize for output quality, not user confidence. Over time, this can erode a person's trust in their own thinking, even as productivity appears to improve.
```

### 3. Decision Note

**Input:** Thoughts about tradeoffs, pros/cons, uncertainty
**Output:** Structured decision with context, options, choice

**Template:**
```markdown
## Decision: [Topic]

**Context:**
[Why this decision matters]

**Options Considered:**
- **Option A:** [Description] – Pros: X, Cons: Y
- **Option B:** [Description] – Pros: X, Cons: Y

**Decision:**
[Chosen option] – [Brief rationale]

**Follow-up:**
- [Any deferred decisions or next steps]
```

### 4. PR Description

**Input:** Code comments, TODOs, inline rationale
**Output:** Formatted PR description

**Template:**
```markdown
### Why
[What problem this solves]

### Changes
- [Key change 1]
- [Key change 2]

### Tradeoffs
- [Any compromises or technical debt]

### Testing
- [How to verify]

### Follow-up
- [Future improvements]
```

**Example:**
Input (code comments):
```python
# ugly but fixes race condition
# need to revisit once queue is stable
```

Output:
```markdown
### Why
Fixes a race condition occurring under high concurrency.

### Changes
- Added mutex lock around queue access

### Tradeoffs
- Temporary workaround pending queue refactor
- Slight performance overhead (~5ms per operation)

### Follow-up
- Replace with atomic queue operation (Issue #42)
```

### 5. Task List

**Input:** Mixed notes with implicit action items
**Output:** Checkable task list with priorities

**Template:**
```markdown
## Tasks

**High Priority:**
- [ ] [Action item with clear outcome]

**Medium Priority:**
- [ ] [Action item]

**Low Priority / Nice-to-have:**
- [ ] [Action item]
```

## LLM Strategy

### Model Selection (MVP)

**Primary:** Anthropic Claude 3.5 Sonnet
- Superior reasoning for structured output
- Better at inferring intent from messy text
- 200K context (useful for multi-chunk processing)
- Cost: ~$3 per 1M input tokens, ~$15 per 1M output tokens

**Why not GPT-4?**
- Claude is better at "reading between the lines" (key for messy text)
- More reliable structured output (Markdown consistency)
- Anthropic's emphasis on safety = fewer hallucinations

### Prompt Engineering

**System Prompt (Global):**
```
You are a writing assistant that transforms rough, unfinished thoughts into structured artifacts.

Guidelines:
- Be concise. Preserve the user's voice and intent.
- Don't add information that wasn't implied. No hallucinations.
- If the input is too vague, produce a minimal artifact with placeholders.
- Use Markdown formatting strictly.
- Assume the user will edit the output, so leave room for refinement.
```

**Artifact-Specific Prompts:**

*Plan:*
```
The user has rough notes about a task or project. Create a "First Pass Plan" with:
- Problem: 1-2 sentences on the core issue
- Next Steps: 3-5 actionable items (be specific)
- Risks: 1-2 potential blockers

Keep it pragmatic. Don't invent steps that aren't implied.
```

*Summary:*
```
The user has written disjointed thoughts on a topic. Condense into 2-3 clear sentences. Preserve their perspective and key insights.
```

*Decision Note:*
```
The user is weighing options. Capture:
- Context: Why this matters
- Options: What they're considering (with tradeoffs)
- Recommendation (if implied, otherwise say "To be decided")

Don't force a decision if they haven't made one.
```

### Prompt Template (Per Artifact)

```python
def generate_artifact(chunk: str, artifact_type: str) -> str:
    prompt = f"""
{SYSTEM_PROMPT}

{ARTIFACT_PROMPTS[artifact_type]}

Input:
{chunk}

Output (Markdown only):
"""

    response = anthropic_client.messages.create(
        model="claude-3-5-sonnet-20241022",
        max_tokens=1000,
        temperature=0.3,  # Lower = more focused
        messages=[{"role": "user", "content": prompt}]
    )

    return response.content[0].text
```

## Quality Control

### Confidence Scoring (MVP+)

After generating artifact, assess quality:

**Heuristics:**
- Output length < 50% of input → Likely too compressed (low confidence)
- Contains placeholders ("[TODO]", "[Name]") → Incomplete (medium)
- Well-formatted Markdown (headings, bullets) → High
- No hallucination indicators (no new proper nouns) → High

**Score:** 0-100
- < 50: "Experimental" (show with warning)
- 50-80: "Medium confidence"
- 80+: "High confidence"

### Hallucination Prevention

**Techniques:**
- Low temperature (0.3) → Reduces creativity
- Explicit prompt: "Don't add information not in the input"
- Fact-checking (MVP+): Compare output entities to input (no new names/dates)

**Testing:**
- Golden dataset: 50 inputs with known "correct" outputs
- Measure hallucination rate (should be < 5%)

## Edge Cases

**Case 1: Input too short (< 10 words)**
- Solution: Return placeholder artifact with "[needs more detail]"

**Case 2: Input in code (not natural language)**
```python
def foo():
    # TODO fix
    pass
```
- Solution: Infer from code context: "Fix foo function (details unclear)"

**Case 3: Input is a question**
```
how should we handle auth?
```
- Solution: Generate decision note with "Options to explore" (not a definitive answer)

**Case 4: Input is already structured**
```
## Plan
1. Do X
2. Do Y
```
- Solution: Should be caught by chunk detection (low messiness score)

**Case 5: Multiple artifacts from one chunk**
```
need to refactor auth (TODO)
also fix the bug in checkout
write docs for API
```
- Solution: Split into 3 task list items (one artifact)

## Performance Optimization

### MVP
- Sequential processing (one chunk at a time)
- Target: < 5s per artifact (API latency)

### MVP+
- Batch processing (send multiple chunks in one API call)
- Caching: If chunk seen before, reuse artifact
- Parallel requests (up to 5 concurrent API calls)

### Production
- Streaming output (show artifact as it's generated)
- Speculative generation (pre-generate for high-likelihood chunks)
- A/B test: Claude vs. GPT-4 (optimize cost/quality tradeoff)

## Local Model Support (MVP+)

**Challenge:** Local models (< 10B params) are weaker at reasoning

**Mitigation:**
- Simpler prompts (more explicit instructions)
- Smaller artifact types (just task list + summary for local)
- Lower expectations (mark as "local model - may need editing")

**Recommended Models:**
- Mistral 7B Instruct (good instruction following)
- Phi-3 Mini (3.8B, fast on CPU)
- Llama 3 8B (balanced quality/speed)

**Fallback Strategy:**
If local model fails (malformed output), suggest using cloud API

## Testing Strategy

- Unit tests: Each artifact type (input → expected output format)
- Integration tests: Full flow (chunk → API → artifact)
- Golden dataset: 100 real-world examples, measure acceptance rate
- A/B testing: Different prompts, measure user edits (fewer = better)

## Metrics to Track

- **Acceptance rate** (target: 40%+ for MVP)
- **Edit rate** (target: < 20% of accepted artifacts need major edits)
- **Artifact type distribution** (which types are most used?)
- **Latency** (target: < 5s per artifact)
- **Cost per artifact** (target: < $0.02 for cloud API)

## Open Questions

- Should we allow user to customize prompts? → MVP+
- What if user wants to generate multiple artifact types from same input? → Show top 2 suggestions
- How to handle very long chunks (> 500 tokens)? → Summarize input first, then generate
