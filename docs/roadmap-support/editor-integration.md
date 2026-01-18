# Editor Integration

**Phase:** MVP+ (VS Code in MVP, deep integration in MVP+)
**Priority:** High (drives engagement)

## Overview

Integrate Draftflow into code editors to process active context: code comments, selections, and workspace files. Tighter integration = faster feedback loop = higher usage.

## MVP: VS Code Extension (Basic)

### Architecture

**Extension Host (TypeScript):**
- Spawns Python backend as subprocess
- Communicates via stdio (JSON-RPC)
- Registers commands + UI components

**Python Backend (Shared Core):**
- Same code as desktop app
- Runs in background, monitors workspace

**Benefits of Subprocess:**
- Reuse all logic (file watching, chunk detection, artifact generation)
- No need to port to TypeScript
- Easy to maintain (one codebase)

### Features (MVP Scope)

**1. Status Bar Indicator**
```
[📝 3 suggestions]  ← Click to open panel
```

**2. Suggestion Panel (Webview)**
- Same UI as desktop app (reuse HTML/CSS)
- Opens in sidebar (not intrusive)
- Respects VS Code theme (light/dark mode)

**3. Command Palette**
- `Draftflow: Review Suggestions`
- `Draftflow: Configure Folders`
- `Draftflow: Pause Watching`

**4. Workspace Integration**
- Auto-watch current workspace folders (opt-in on activation)
- Respect `.gitignore` patterns

### Installation

**VS Code Marketplace:**
- One-click install
- First run: Prompt to install Python dependencies (via poetry)
- Auto-detects Python (uses system Python or virtual env)

### Configuration (settings.json)

```json
{
  "draftflow.watchFolders": ["${workspaceFolder}/notes"],
  "draftflow.outputFolder": "${workspaceFolder}/drafts",
  "draftflow.apiKey": "sk-ant-...",
  "draftflow.enableNotifications": true
}
```

## MVP+: Deep Editor Integration

### Code Comment Extraction

**Goal:** Parse comments in active file, suggest artifacts in real-time

**Supported Languages (Priority):**
- Python (`#`)
- JavaScript/TypeScript (`//`, `/* */`)
- Go (`//`)
- Rust (`//`)
- Java/C++ (`//`, `/* */`)

**Implementation:**
- Use VS Code Language Server Protocol (LSP)
- Parse syntax tree (Tree-sitter for performance)
- Extract comment blocks with context (surrounding code)

**Example:**

```python
# TODO: ugly hack, refactor after deploy
# This fixes race condition but adds lock overhead
def process_queue(items):
    with lock:  # prevents concurrent access
        for item in items:
            process(item)
```

**Extracted Chunk:**
```
File: app/queue.py
Lines: 15-17

# TODO: ugly hack, refactor after deploy
# This fixes race condition but adds lock overhead
Context: process_queue function
```

**Suggested Artifact:** Decision Note
```markdown
## Decision: Lock-Based Queue Processing

**Context:**
Temporary fix for race condition in queue processing.

**Tradeoffs:**
- Pros: Prevents concurrency bugs
- Cons: Lock overhead, not ideal long-term

**Follow-up:**
- Refactor after deploy (remove lock, use atomic operations)
```

### Editor Selection Mode

**User Action:** Highlight text → Right-click → "Generate Draft"

**Flow:**
1. User selects text in editor
2. Context menu shows "Generate Draft" (or keyboard shortcut `Cmd+Shift+G`)
3. Opens quick pick: Choose artifact type (Plan, Summary, Task List, etc.)
4. Generates artifact instantly (bypass file watching queue)
5. Shows result in split pane (side-by-side with source)

**UX:**
- Instant feedback (< 3s from selection to suggestion)
- Doesn't modify original file (draft in separate pane)
- One-click insert: "Insert at cursor" button

### Git Integration

**Feature:** Auto-suggest PR description from staged changes

**Trigger:** User runs `git commit` (via Git panel or terminal)

**Flow:**
1. VS Code Git extension fires pre-commit hook
2. Draftflow reads staged diff (`git diff --staged`)
3. Extracts code comments from changed lines
4. Generates PR description
5. Shows in commit message box (user can edit before committing)

**Template:**
```markdown
### Summary
[Generated from code changes]

### Changes
- [File 1]: [Description]
- [File 2]: [Description]

### Testing
- [Inferred from test file changes]
```

### Active Context Awareness

**Prioritize files in current workspace:**
- Files recently opened
- Files with active edits
- Files in current Git branch

**Cross-file suggestions:**
```
You have 5 TODOs across 3 files:
- app/queue.py (2 TODOs)
- app/api.py (2 TODOs)
- tests/test_queue.py (1 TODO)

Suggested artifact: Task List (consolidate all TODOs)
```

**Implementation:**
- Track file access (via VS Code API)
- Boost suggestion score for active files
- Batch related suggestions (group by topic)

## Production: Multi-Editor Support

### JetBrains Plugin (IntelliJ, PyCharm, WebStorm)

**Architecture:**
- Kotlin plugin (native to JetBrains platform)
- Same Python backend (subprocess)
- IDE-native notifications (tool window)

**Features:**
- Same as VS Code (parity)
- Leverages IntelliJ PSI (Program Structure Interface) for better code parsing

### Sublime Text Plugin

**Architecture:**
- Python plugin (native to Sublime)
- Embedded backend (no subprocess, runs in-process)

**Tradeoff:**
- Simpler integration
- Tighter coupling (harder to maintain)

### Vim/Neovim Plugin

**Architecture:**
- Lua plugin (Neovim) or VimScript (Vim)
- Communicates with backend via RPC

**UI:**
- Floating window for suggestions
- Keyboard-centric (no mouse required)

### Web-Based Editors (VS Code Web, GitHub Codespaces)

**Challenge:** No local file system access

**Solution:**
- Backend runs in browser (WASM build of Python?)
- Or: Cloud-hosted backend (suggestions via API)

## Technical Details

### VS Code Extension API

**Key APIs:**
- `vscode.workspace.createFileSystemWatcher` - File watching
- `vscode.window.createWebviewPanel` - Suggestion UI
- `vscode.commands.registerCommand` - Command palette
- `vscode.window.createStatusBarItem` - Status indicator
- `vscode.languages.registerCodeLensProvider` - Inline suggestions (future)

### Subprocess Communication (Python Backend)

**Protocol:** JSON-RPC over stdio

**Messages:**
```json
// Extension → Backend
{ "method": "process_file", "params": { "path": "/path/to/file" } }

// Backend → Extension
{ "result": { "suggestions": [...] } }
```

**Lifecycle:**
- Start backend on extension activation
- Keep running until VS Code closes
- Restart if crashes (exponential backoff)

### Performance Considerations

**Challenge:** Don't block editor UI

**Solutions:**
- All processing in backend (async)
- Debounce file changes (wait 5s of idle before processing)
- Throttle API calls (max 5 concurrent)

### Security

**API Key Storage:**
- VS Code Secret Storage API (encrypted)
- Never log API keys
- Prompt user on first use

**File Access:**
- Only process files in watched folders (explicit opt-in)
- Respect VS Code workspace trust settings

## Testing Strategy

- Extension tests (VS Code Extension Test Runner)
- Integration tests (spawn backend, mock API)
- Manual testing (dogfooding in real projects)

## Metrics to Track

- Extension activation rate (% of installs that activate)
- Daily active users (DAU)
- Suggestions generated per user per day
- Acceptance rate (editor vs. desktop)

## Open Questions

- Should we show suggestions inline (CodeLens)? → Intrusive, defer to Production
- How to handle monorepos (100k+ files)? → Respect `.draftflowignore` (like `.gitignore`)
- What if backend crashes? → Auto-restart, show error notification
