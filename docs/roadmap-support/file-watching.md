# File Watching System

**Phase:** MVP
**Priority:** Critical (foundational)

## Overview

Lightweight background process that monitors specified folders for text file changes and queues them for processing.

## Requirements

### Functional

- Monitor user-configured folders recursively
- Detect file events: create, modify, delete
- Filter by file extensions (.md, .txt, code files opt-in)
- Respect ignore patterns (.gitignore-style)
- Queue changed files for chunk detection
- Debounce rapid changes (batch within 2-minute window)

### Non-Functional

- < 50MB RAM footprint
- < 5% CPU during idle monitoring
- < 100ms file event detection latency
- Handle 10,000+ files without slowdown (MVP+)

## Technical Approach

### Library: Python `watchdog`

**Why watchdog:**
- Cross-platform (Windows, macOS, Linux)
- Battle-tested, mature library
- Event-based (efficient, no polling)
- Supports recursive watching

### Architecture

```
FileWatcher
├── ConfigLoader (reads watch folders from config.json)
├── EventHandler (receives file system events)
├── FileFilter (applies extension + ignore rules)
├── ChangeQueue (batches events for processing)
└── ChunkDetector (consumes queue)
```

### Event Flow

1. User saves file in watched folder
2. OS fires file system event → watchdog
3. EventHandler receives event
4. FileFilter checks: Is extension allowed? Is path ignored?
5. If pass: Add to ChangeQueue with timestamp
6. Every 2 minutes: ChangeQueue flushes to ChunkDetector

### Configuration Format

```json
{
  "watch_folders": [
    "/Users/jack/notes",
    "/Users/jack/projects/draftflow"
  ],
  "file_extensions": [".md", ".txt", ".py"],
  "ignore_patterns": [
    "node_modules/**",
    ".git/**",
    "**/*.log",
    "drafts/**"
  ],
  "processing_interval_seconds": 120
}
```

## Edge Cases

**Case 1: Rapid file edits (typing in real-time)**
- Solution: Debounce per file (only process after 5s of no changes)

**Case 2: Large files (> 1MB)**
- Solution: Skip or sample (process first 50KB only)

**Case 3: Binary files accidentally included**
- Solution: Detect encoding, skip if not UTF-8

**Case 4: Symlinks / circular references**
- Solution: watchdog handles by default, but add explicit check

**Case 5: Watch folder deleted/unmounted**
- Solution: Log warning, remove from watch list temporarily

## Performance Optimization

**MVP:** Basic implementation (watchdog defaults)

**MVP+:**
- Incremental indexing (track file hashes, only process if content changed)
- Prioritize recently accessed files (OS metadata)
- Parallel processing (ThreadPoolExecutor for multiple files)

**Production:**
- File content caching (avoid re-reading unchanged files)
- Distributed watching (cloud worker for very large repos)

## Testing Strategy

- Unit tests: FileFilter logic (extensions, ignore patterns)
- Integration tests: watchdog events → queue → processing
- Performance tests: 10k files, measure RAM/CPU
- Manual tests: Real-world folders (Obsidian vault, codebase)

## Dependencies

- `watchdog` (file system monitoring)
- `pathspec` (gitignore-style pattern matching)

## Open Questions

- Should we watch compressed files (.zip)? → No for MVP
- How to handle cloud-synced folders (Dropbox, OneDrive)? → Watch local copy, sync is transparent
- Pause watching during system sleep? → Yes, resume on wake
