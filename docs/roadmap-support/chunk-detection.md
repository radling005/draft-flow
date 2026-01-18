# Chunk Detection

**Phase:** MVP
**Priority:** Critical (core intelligence)

## Overview

Identify "unfinished" or "messy" text fragments that are candidates for artifact generation. The key is to distinguish between polished content (ignore) and rough drafts (process).

## Goals

- High precision: Don't suggest on finished content (false positives are annoying)
- Good recall: Catch most unfinished text (some misses are acceptable)
- Fast: < 1s to analyze a typical file (< 10KB)

## "Unfinished" Text Characteristics

### Patterns to Detect

**1. Bullet lists without structure**
```
- need to fix bug
- talk to sam
- postgres issue?
```
→ Looks like TODO list, not formatted document

**2. TODO comments in code**
```python
# TODO: refactor this ugly hack
# FIXME: race condition here
# NOTE: revisit after deploy
```

**3. Incomplete sentences**
```
I think the problem is
users don't trust
need better UX
```
→ Fragments, not complete thoughts

**4. Mixed notes (no clear sections)**
```
auth system broken
maybe jwt?
sam mentioned oauth but complex
ship quick
```
→ Stream of consciousness, not organized

**5. Low polish indicators**
- No capitalization at line start
- Trailing thoughts ("...", "idk", "maybe?")
- Filler words ("um", "basically", "kinda")
- Shorthand ("gotta", "gonna", "ppl")

### Patterns to IGNORE (finished content)

- Headings with hierarchy (# Title, ## Section)
- Complete paragraphs (3+ sentences with punctuation)
- Code blocks (fenced with ```)
- Formatted lists (numbered, or bullets with multi-sentence items)
- Tables, diagrams, citations

## Technical Approach

### Scoring Algorithm (Heuristic-Based for MVP)

Each file gets a "messiness score" (0-100). Threshold: > 60 = process.

**Scoring Factors:**

| Factor | Points | Rationale |
|--------|--------|-----------|
| < 50% lines start with capital | +20 | Unpolished |
| Contains TODO/FIXME/NOTE | +15 | Explicit signal |
| Avg sentence length < 5 words | +15 | Fragmentary |
| > 30% lines end without punctuation | +15 | Incomplete thoughts |
| Contains filler words | +10 | Casual, unfinished |
| No headings or structure | +10 | Unorganized |
| Recently modified (< 1hr) | +10 | Active work |
| Shorthand detected | +5 | Quick notes |

**Penalty (reduce score):**

| Factor | Points | Rationale |
|--------|--------|-----------|
| Contains code blocks | -20 | Likely documentation |
| Has heading hierarchy | -15 | Structured doc |
| Long paragraphs (> 50 words) | -10 | Polished prose |
| Proper noun capitalization | -10 | Careful writing |

### Implementation (Python)

```python
class ChunkDetector:
    def analyze_file(self, path: str) -> Optional[ChunkCandidate]:
        content = read_file(path)
        score = 0

        # Run scoring heuristics
        score += self._check_capitalization(content)
        score += self._check_todo_comments(content)
        score += self._check_sentence_length(content)
        # ... etc

        if score > THRESHOLD:
            chunks = self._extract_chunks(content)
            return ChunkCandidate(
                path=path,
                score=score,
                chunks=chunks,
                suggested_artifact=self._infer_artifact_type(content)
            )
        return None

    def _extract_chunks(self, content: str) -> List[str]:
        # Split into logical chunks (paragraphs, bullet groups, comment blocks)
        # Max chunk size: 500 tokens (fits LLM context)
        pass
```

### Chunk Extraction

Don't process entire file → extract relevant fragments.

**Rules:**
- Bullet list = one chunk
- Comment block = one chunk
- Paragraph group = one chunk
- Max 500 tokens per chunk (LLM efficiency)

**Example:**
```
File: project-notes.md (2000 words)

Chunk 1 (lines 15-25): Messy bullet list about auth
Chunk 2 (lines 40-50): TODO comments about refactor
Chunk 3 (lines 100-110): Half-written paragraph on UX

→ Generate 3 separate suggestions
```

## Artifact Type Inference

Based on content, suggest which artifact to generate:

| Pattern | Artifact Type |
|---------|---------------|
| Bullet list with action words | Task List |
| Code comments with rationale | PR Description |
| Mixed thoughts about decision | Decision Note |
| Scattered next steps | Plan |
| Long unstructured paragraph | Summary |

**Fallback:** If unclear, default to "Summary" (safest)

## MVP vs. MVP+ vs. Production

### MVP: Heuristic scoring
- Fast, deterministic
- Good enough for validation
- Easy to debug (transparent rules)

### MVP+: Light ML classifier
- Train on user accepts/dismisses
- Simple logistic regression (scikit-learn)
- Features: heuristic scores + n-grams
- Improves precision (fewer false positives)

### Production: Transformer-based classifier
- Fine-tuned BERT/RoBERTa for "messiness" detection
- High accuracy, slower (run on GPU or cloud)
- Personalized per user (learns their style)

## Edge Cases

**Case 1: Finished doc with TODO section**
- Solution: Analyze sections independently (only suggest on TODO section)

**Case 2: Code file with comments that are explanatory (not messy)**
```python
# This function calculates the Fibonacci sequence
# using dynamic programming for O(n) complexity
```
- Solution: Check comment style (explanatory = complete sentences + structure)

**Case 3: Journal entry (intentionally informal)**
```
today was rough
shipped the feature but bugs everywhere
gotta fix tomorrow
```
- Solution: Still process (user can dismiss if they don't want suggestions)

**Case 4: Meeting notes (already structured)**
```
## Meeting Notes - 2025-01-15
- Attendees: Jack, Sam
- Discussed: Auth refactor
- Next steps: Review PR by Friday
```
- Solution: Low score (has headings, structured bullets)

## Testing Strategy

- Unit tests: Each heuristic function (capitalization, TODO detection, etc.)
- Golden dataset: 100 files (50 messy, 50 finished), measure precision/recall
- A/B test: Heuristic vs. ML (track acceptance rates)
- User feedback: "Was this useful?" button on suggestions

## Performance

- Target: < 1s for 10KB file
- Optimization: Regex caching, lazy evaluation
- Parallelization: Batch processing with multiprocessing

## Open Questions

- Should we process very short files (< 3 lines)? → Probably not, too little signal
- What if user explicitly marks a file "always process"? → Add metadata tag (MVP+)
- How to handle multilingual text? → Start with English, expand later
