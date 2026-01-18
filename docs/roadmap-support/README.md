# Roadmap Support Files

This directory contains detailed breakdowns for each major area of the Draftflow roadmap.

## Core Technical Areas

### [file-watching.md](file-watching.md)
File system monitoring architecture. How we detect changes, filter files, and queue them for processing.

**Key Decisions:**
- watchdog library (cross-platform, event-based)
- Debouncing strategy (batch changes within 2-minute window)
- Ignore patterns (.gitignore-style)

### [chunk-detection.md](chunk-detection.md)
Algorithm for identifying "unfinished" or "messy" text that's a candidate for artifact generation.

**Key Decisions:**
- Heuristic scoring (MVP) → ML classifier (MVP+)
- Messiness score threshold (> 60 = process)
- Chunk extraction (max 500 tokens per chunk)

### [artifact-generation.md](artifact-generation.md)
LLM-powered transformation of messy text into structured artifacts (plans, summaries, etc.).

**Key Decisions:**
- Anthropic Claude 3.5 Sonnet (best reasoning)
- 5 artifact types (MVP): Plan, Summary, Decision Note, PR Description, Task List
- Prompt engineering patterns
- Confidence scoring

### [suggestion-ui.md](suggestion-ui.md)
User interface for reviewing, accepting, or dismissing draft suggestions.

**Key Decisions:**
- Card-based layout (source + suggested draft)
- Keyboard shortcuts (Enter to accept, Esc to dismiss)
- Non-intrusive notifications ("Draft suggestions available")
- Output folder: ~/drafts/ (user-configurable)

### [editor-integration.md](editor-integration.md)
Deep integration with code editors (VS Code, JetBrains, etc.) for active context processing.

**Key Decisions:**
- VS Code extension in MVP (subprocess architecture)
- Code comment extraction (MVP+)
- Git integration (auto-suggest PR descriptions)
- Selection mode (highlight → generate draft)

### [local-models.md](local-models.md)
Strategy for running Draftflow entirely offline using local LLMs.

**Key Decisions:**
- llama.cpp for inference (CPU + GPU support)
- Mistral 7B Instruct (best balance for no-GPU hardware)
- Hybrid mode (local for simple artifacts, cloud for complex)
- Hardware assessment on first run

### [architecture.md](architecture.md)
Overall system design, tech stack, and architectural patterns.

**Key Decisions:**
- Python backend (Poetry, watchdog, anthropic SDK)
- Tauri + Svelte desktop app (small binaries, native performance)
- SQLite database (local-first, portable)
- JSON-RPC for VS Code extension (stdio communication)

## How to Use These Files

**For Spec Phase:**
- Reference these breakdowns when writing detailed task specs
- Each file includes requirements, edge cases, and open questions

**For Plan Phase:**
- Use as input for implementation planning
- Identify dependencies and critical path

**For Build Phase:**
- Refer to technical details and code examples
- Check testing strategy and success criteria

## Quick Reference

| Phase | Focus Areas |
|-------|-------------|
| **MVP** | file-watching, chunk-detection, artifact-generation, suggestion-ui, architecture |
| **MVP+** | editor-integration, local-models, all areas (enhancements) |
| **Production** | architecture (scaling), editor-integration (multi-platform) |

## Related Documents

- [../roadmap.md](../roadmap.md) - High-level product roadmap
- [../specs/](../specs/) - Detailed task specifications (created during spec phase)
- [../../ralph/IMPLEMENTATION_PLAN.md](../../ralph/IMPLEMENTATION_PLAN.md) - Prioritized build tasks
