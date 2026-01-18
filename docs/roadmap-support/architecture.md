# Technical Architecture

**Phase:** All phases (evolves over time)
**Priority:** Critical (foundation for everything)

## Overview

High-level system design, technology choices, and architectural patterns for Draftflow. Optimized for rapid development, maintainability, and scalability.

## Architecture Principles

1. **Modular:** Core logic independent of UI (reuse across desktop, VS Code, web)
2. **Async:** Non-blocking file processing (don't freeze UI)
3. **Testable:** Pure functions, dependency injection, mocks
4. **Portable:** User data stays local (SQLite, files)
5. **Privacy-first:** Explicit opt-in for cloud, local-first architecture

## System Diagram (MVP)

```
┌─────────────────────────────────────────────────────────┐
│                        Frontend                          │
│  ┌──────────────┐              ┌──────────────┐        │
│  │ Desktop App  │              │ VS Code Ext  │        │
│  │  (Tauri +    │              │ (TypeScript) │        │
│  │   Svelte)    │              │              │        │
│  └──────┬───────┘              └──────┬───────┘        │
│         │                             │                 │
│         └─────────────┬───────────────┘                 │
│                       │ JSON-RPC / HTTP                  │
└───────────────────────┼──────────────────────────────────┘
                        │
┌───────────────────────┼──────────────────────────────────┐
│                  Backend (Python)                        │
│  ┌───────────────────▼─────────────────────────────┐    │
│  │            DraftflowCore                         │    │
│  │  ┌──────────────┐  ┌──────────────┐            │    │
│  │  │ FileWatcher  │→ │ChunkDetector │            │    │
│  │  │ (watchdog)   │  │              │            │    │
│  │  └──────────────┘  └──────┬───────┘            │    │
│  │                            │                     │    │
│  │  ┌─────────────────────────▼──────────────┐    │    │
│  │  │      ArtifactGenerator                  │    │    │
│  │  │  ┌──────────┐    ┌──────────┐          │    │    │
│  │  │  │LLMRouter │───▶│CloudAPI  │          │    │    │
│  │  │  │          │    │(Anthropic)│          │    │    │
│  │  │  │          │───▶│LocalLLM  │          │    │    │
│  │  │  └──────────┘    │(llama.cpp)│          │    │    │
│  │  │                  └──────────┘          │    │    │
│  │  └─────────────────────┬──────────────────┘    │    │
│  │                        │                        │    │
│  │  ┌─────────────────────▼──────────────────┐    │    │
│  │  │     SuggestionManager                   │    │    │
│  │  │  - Queue (pending suggestions)          │    │    │
│  │  │  - History (accepted/dismissed)         │    │    │
│  │  │  - Storage (SQLite)                     │    │    │
│  │  └─────────────────────────────────────────┘    │    │
│  └──────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────┘
```

## Tech Stack

### Backend (Core Engine)

**Language:** Python 3.11+
**Why Python:**
- Rapid prototyping (get to MVP fast)
- Rich ecosystem (watchdog, anthropic SDK, llama.cpp bindings)
- Cross-platform (runs on Windows, macOS, Linux)
- Target audience (developers) familiar with Python

**Dependency Management:** Poetry
**Why Poetry:**
- Better than pip + requirements.txt
- Lock files (reproducible builds)
- Virtual env management (isolated dependencies)
- Easy to distribute (poetry build → wheel)

**Key Libraries:**
- `watchdog` - File system monitoring
- `anthropic` - Claude API client
- `llama-cpp-python` - Local LLM inference
- `fastapi` - REST API (Production)
- `pydantic` - Data validation
- `sqlalchemy` - ORM for SQLite
- `pathspec` - Gitignore-style pattern matching

### Frontend

**Desktop App:** Tauri + Svelte
**Why Tauri:**
- Tiny binaries (< 10MB vs. Electron's 100MB+)
- Native performance (Rust core)
- Better security (sandboxed, no Node.js)
- Battery efficient (critical for always-running app)

**Why Svelte:**
- Lightweight (no virtual DOM overhead)
- Reactive (easy state management)
- Fast to develop (less boilerplate than React/Vue)
- Compiles to vanilla JS (small bundle size)

**VS Code Extension:** TypeScript
**Why TypeScript:**
- VS Code native language (best API support)
- Type safety (fewer runtime errors)
- Good tooling (IntelliSense, refactoring)

### Data Layer

**Database:** SQLite
**Why SQLite:**
- Zero setup (no server to run)
- Fast for single-user (< 100k records)
- Portable (user owns their data, single file)
- Reliable (ACID, battle-tested)

**Schema (MVP):**
```sql
-- Suggestions queue
CREATE TABLE suggestions (
    id INTEGER PRIMARY KEY,
    source_file TEXT NOT NULL,
    source_lines TEXT,  -- "15-22"
    chunk_text TEXT NOT NULL,
    artifact_type TEXT NOT NULL,  -- plan, summary, etc.
    artifact_content TEXT NOT NULL,
    confidence_score REAL,
    status TEXT NOT NULL,  -- pending, accepted, dismissed
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);

-- User configuration
CREATE TABLE config (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

-- Processing history (for analytics)
CREATE TABLE events (
    id INTEGER PRIMARY KEY,
    event_type TEXT NOT NULL,  -- file_changed, suggestion_generated, etc.
    metadata TEXT,  -- JSON
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**File Storage:**
- Accepted artifacts → `~/drafts/*.md`
- Config → `~/.draftflow/config.json`
- Logs → `~/.draftflow/logs/`
- Models (local) → `~/.draftflow/models/`

### AI Layer

**Cloud API:** Anthropic Claude 3.5 Sonnet
**Why Anthropic:**
- Best reasoning for structured output (critical for artifacts)
- Superior "reading between the lines" (messy text → intent)
- 200K context (useful for multi-file processing)
- Strong safety guarantees (fewer hallucinations)

**Local Models:** llama.cpp (GGUF format)
**Why llama.cpp:**
- CPU optimized (SIMD, AVX2)
- GPU support (CUDA, Metal)
- Quantization (4-bit models, low memory)
- Active community, well-maintained

**Cost Analysis (Cloud):**
- Claude Sonnet: $3/M input tokens, $15/M output tokens
- Avg artifact: 100 input tokens, 200 output tokens
- Cost per artifact: ~$0.003 (very cheap)
- 1000 artifacts/month = $3 (acceptable for MVP users)

## Communication Patterns

### Desktop App ↔ Backend

**Protocol:** HTTP (REST)
**Why:** Simple, well-understood, easy to debug

**Endpoints (MVP):**
```
GET  /suggestions         → List pending suggestions
POST /suggestions/:id/accept → Accept suggestion
POST /suggestions/:id/dismiss → Dismiss suggestion
GET  /config              → Get configuration
POST /config              → Update configuration
GET  /status              → Backend health check
```

**Alternative (Considered):** WebSockets (for real-time updates)
→ Defer to MVP+ (adds complexity, HTTP polling is fine for MVP)

### VS Code Extension ↔ Backend

**Protocol:** JSON-RPC over stdio
**Why:** No network, lower latency, simpler security

**Messages:**
```json
// Extension → Backend
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "get_suggestions",
  "params": {}
}

// Backend → Extension
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "suggestions": [...]
  }
}
```

## Concurrency & Performance

### File Watching

**Challenge:** Don't block on file processing

**Solution:**
- File watcher runs in main thread (watchdog is async-friendly)
- File changes → Queue (thread-safe)
- Background worker thread consumes queue

**Code:**
```python
from queue import Queue
from threading import Thread

change_queue = Queue()

def file_watcher_thread():
    watcher = FileWatcher(on_change=lambda path: change_queue.put(path))
    watcher.start()

def processor_thread():
    while True:
        path = change_queue.get()  # Blocks until item available
        process_file(path)
        change_queue.task_done()

Thread(target=file_watcher_thread, daemon=True).start()
Thread(target=processor_thread, daemon=True).start()
```

### LLM Inference

**Challenge:** Anthropic API is slow (2-5s per request)

**Solution (MVP+):**
- Parallel requests (up to 5 concurrent)
- Request pooling (batch similar chunks)
- Caching (if same chunk seen recently, reuse artifact)

**Code:**
```python
import asyncio
from concurrent.futures import ThreadPoolExecutor

executor = ThreadPoolExecutor(max_workers=5)

async def generate_artifacts(chunks):
    tasks = [
        asyncio.get_event_loop().run_in_executor(
            executor, generate_artifact, chunk
        )
        for chunk in chunks
    ]
    return await asyncio.gather(*tasks)
```

## Error Handling

### Retry Logic

**API Failures (rate limits, timeouts):**
- Exponential backoff (1s, 2s, 4s, 8s)
- Max 3 retries
- Fallback to local model (if enabled)

**Local Model Failures (crashes, malformed output):**
- Retry with simpler prompt
- If still fails: Log error, skip chunk

### User-Facing Errors

**Graceful degradation:**
- API key invalid → Show setup prompt
- Model download failed → Offer manual download link
- Backend crashed → Auto-restart, show notification

**Logging:**
- Errors → `~/.draftflow/logs/error.log`
- Events → `~/.draftflow/logs/events.log` (for debugging)
- Rotation: Keep last 7 days, max 50MB

## Security & Privacy

### API Key Storage

**Desktop:** OS keyring (Keychain on macOS, Credential Manager on Windows)
**VS Code:** VS Code Secret Storage API (encrypted)

**Never log API keys:**
```python
logger.info(f"Using API key: {api_key[:8]}...")  # Truncate
```

### File Access

**Principle of least privilege:**
- Only access files in watched folders (explicit opt-in)
- Respect `.draftflowignore` (like `.gitignore`)
- Never auto-upload files to cloud (only text chunks via API)

### Data Privacy

**Local-first:**
- SQLite database stays on device
- Artifacts saved locally (user controls storage)
- Telemetry opt-in only (disabled by default)

**Cloud API:**
- Only send text chunks (not full files)
- Use Anthropic's "no training" tier (MVP+ / paid users)
- Clear privacy policy (what data is sent, how it's used)

## Testing Strategy

### Unit Tests (pytest)

**Coverage target:** 80%+ for core logic

**Key areas:**
- ChunkDetector (heuristics, scoring)
- FileFilter (extension matching, ignore patterns)
- ArtifactGenerator (prompt construction, output parsing)

**Mocks:**
- LLM API (mock responses, avoid real API calls in tests)
- File system (use tempdir for test files)

### Integration Tests

**End-to-end flows:**
1. File changed → Chunk detected → Artifact generated → Suggestion created
2. User accepts suggestion → File saved → History updated

**Test fixtures:**
- Golden dataset (50 input/output pairs)
- Test config files
- Sample watch folders

### Performance Tests

**Benchmarks:**
- File watching: 10k files, measure RAM/CPU
- Chunk detection: 100 files, measure latency
- Artifact generation: 50 chunks, measure throughput

**Regression:** Track metrics over time (CI dashboard)

### Manual Testing

**Dogfooding:**
- Use Draftflow to build Draftflow
- Track acceptance rates, bugs, UX friction
- Weekly feedback sessions (internal team)

## CI/CD

**Platform:** GitHub Actions

**Pipeline:**
1. Lint (ruff, black for Python; eslint for TypeScript)
2. Type check (mypy for Python; tsc for TypeScript)
3. Unit tests (pytest, coverage report)
4. Integration tests (full backend + frontend)
5. Build artifacts (wheel for Python, binaries for Tauri)
6. Release (tag → publish to GitHub releases, VS Code marketplace)

**Pre-commit Hooks:**
- Format code (black, prettier)
- Run linter (ruff, eslint)
- Type check (mypy, tsc)

## Deployment

### Desktop App

**Distribution:**
- GitHub Releases (download installers)
- Auto-update (Tauri built-in updater)
- Installers: `.dmg` (macOS), `.exe` (Windows), `.AppImage` (Linux)

### VS Code Extension

**Distribution:**
- VS Code Marketplace (one-click install)
- Auto-update (VS Code handles it)

### Python Backend

**Packaging:**
- Poetry build → wheel (`.whl`)
- Bundled with desktop app (no separate install)
- VS Code extension: Downloads on first activation

## Production Architecture (Phase 3)

**Scaling changes:**

1. **API Layer (FastAPI):**
   - Backend becomes a web service (multi-user)
   - Authentication (JWT tokens)
   - Rate limiting (per-user quotas)

2. **Database (PostgreSQL):**
   - Migrate from SQLite (supports concurrent writes)
   - Team collaboration (shared suggestions)

3. **Cloud Workers:**
   - Process large repos asynchronously
   - Distributed processing (multiple nodes)

4. **Infrastructure:**
   - Docker containers (backend API, workers)
   - Kubernetes (if > 10k users)
   - Cloudflare (CDN, DDoS protection)
   - S3 (artifact storage, encrypted)

## Open Questions

- Should backend be a long-running service or on-demand? → Long-running (faster response)
- How to handle version migrations (database schema changes)? → Alembic (SQL migrations)
- What if user has multiple devices? → Cloud sync (Production feature)
