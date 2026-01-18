# Draftflow Product Roadmap

> Turn unfinished thoughts into usable artifacts.

## Vision

Draftflow removes friction from AI interaction by eliminating prompts. It watches your natural work traces (notes, TODOs, half-written thoughts) and quietly offers structured drafts you can accept or ignore. No chat windows. No asking. Just "Draft suggestions available."

**Core Principle:** The tool never waits to be asked. It only offers.

## Success Metrics

- **UX North Star:** Time from thought to artifact < 30 seconds (ambient discovery + accept)
- **Adoption:** 70%+ of suggestions reviewed, 40%+ acceptance rate
- **Retention:** Users check suggestions 3+ times per day after week 1
- **Quality:** Suggested artifacts require < 20% editing to be useful

---

## Phase 1: MVP - Prove the Core Loop

**Goal:** Validate ambient intelligence works. Ship the tightest version that demonstrates value.

**Timeline:** 6-8 weeks

### Core Features

**1. File Watching System**
- Monitor specified folders for text files (.md, .txt, code files opt-in)
- Detect changes (create, modify, delete)
- Lightweight background process (< 50MB RAM)
- User configures watch list (explicit opt-in)

**2. Chunk Detection**
- Identify "unfinished" text fragments:
  - Bullet lists without structure
  - TODO comments in code
  - Incomplete sentences
  - Mixed notes without clear sections
- Score by "messiness" (no caps, incomplete thoughts, lack of structure)
- Queue chunks for processing (batch every 2 minutes)

**3. Artifact Generation**
- 5 core artifact types:
  - **Plan** - Turn scattered thoughts into next steps
  - **Summary** - Condense messy paragraphs
  - **Decision note** - Capture tradeoffs and choices
  - **PR description** - Generate from code comments
  - **Task list** - Extract actionable items
- Cloud API (Anthropic Claude Sonnet) for quality
- Markdown-only output (clean, portable)

**4. Suggestion UI**
- System tray icon (desktop) or status bar (VS Code)
- Notification: "Draft suggestions available" (not intrusive)
- Review panel:
  - Source snippet (what was processed)
  - Suggested artifact with diff view
  - Accept / Dismiss / Edit before accept
- Saves to configured output folder (e.g., `drafts/`)

**5. Configuration**
- Simple JSON config file
- Settings:
  - Watch folders
  - Output folder
  - API key (Anthropic)
  - Processing frequency
  - Artifact types to enable

### Platform Delivery

**Desktop App (Tauri + Python)**
- Tauri for lightweight system tray app
- Python backend for file watching + AI calls
- Cross-platform (Windows, macOS, Linux)
- One-click installer

**VS Code Extension**
- Reuses Python backend (spawns subprocess)
- Status bar indicator
- Command palette: "Draftflow: Review Suggestions"
- Same UX as desktop version

### Technical Decisions (Optimizing for Speed)

**Architecture:**
- Python core (watchdog for file monitoring, anthropic SDK)
- SQLite for suggestion history (lightweight, no server)
- Async processing (don't block file watching)
- Tauri for desktop UI (Rust + web frontend)

**Why This Stack:**
- Poetry + Python = familiar, fast development
- Tauri = small binaries (< 10MB), native performance
- SQLite = no infrastructure, portable
- Anthropic API = best-in-class reasoning for artifacts

**Deferred to Later:**
- Local models (validation first, then optimize costs)
- Editor integration beyond VS Code
- Team/sharing features
- Complex artifact types

### MVP Success Criteria

- Processes 100+ files without lag
- Generates suggestion within 30s of file change
- Users accept 30%+ of suggestions (indicates relevance)
- No false positives on "finished" content

---

## Phase 2: MVP+ - Polish UX & Add Editor Integration

**Goal:** Make it feel magical. Tight integration into developer flow.

**Timeline:** 8-10 weeks

### UX Enhancements

**1. Smarter Suggestion Ranking**
- Prioritize recent activity (files edited in last hour)
- Learn from user accepts/dismisses (simple scoring model)
- Group related suggestions (e.g., multiple TODOs → one plan)
- "High confidence" badge for strong matches

**2. Suggestion History**
- Browse past suggestions (accepted, dismissed, pending)
- Re-apply dismissed suggestions later
- Search by source file or artifact type
- Export all artifacts to consolidated doc

**3. Improved Notification UX**
- Grouping: "3 new suggestions" instead of 3 separate pings
- Smart timing: Don't interrupt during active typing
- Preview in notification (first line of artifact)
- Keyboard shortcuts (Accept: Cmd+Shift+A, Dismiss: Esc)

**4. Artifact Refinements**
- User templates (customize output format per artifact type)
- Confidence scores ("High: 90%" vs "Experimental: 45%")
- Multi-artifact suggestions (e.g., Plan + Task List from same source)
- Inline citations (highlight source text that informed each section)

### Editor Integration (VS Code Deep Integration)

**Code Comment Extraction**
- Parse comments in active file (language-aware: Python #, JS //, etc.)
- Detect patterns:
  - `# TODO: ...` → Task list
  - `# FIXME: ugly but...` → Decision note + tech debt tracking
  - Block comments with rationale → PR description drafts
- Real-time processing (as you type comments)

**Editor Selection Mode**
- Highlight text → Right-click → "Generate Draft"
- Explicit user signal (less ambient, more immediate)
- Inline suggestion (opens in split pane next to selection)

**Active Context Awareness**
- Prioritize files in current workspace
- Cross-file suggestions (e.g., "You have 5 TODOs across 3 files → Plan")
- Git diff integration (suggest PR description from staged changes)

### Local Model Support

**Hybrid Strategy**
- Default: Cloud API (Anthropic Claude)
- Fallback: Local model (llama.cpp + small reasoning model)
- User setting: "Prefer local" for privacy
- Quality indicator: "Using local model (may be less accurate)"

**Local Model Selection**
- Assess hardware on first run (detect CPU/RAM, warn if < 8GB)
- Recommend models based on specs:
  - Low-end: Phi-3 Mini (3.8B, CPU-friendly)
  - Mid-range: Mistral 7B
  - High-end (if GPU): Mixtral 8x7B
- One-click download via UI

**Cost Consideration**
- Cloud API = ~$0.02 per suggestion (acceptable for MVP validation)
- Local = free after initial setup, slower but private

### Additional Features

**Workspace Modes**
- "Focus Mode": Only process files in specific folder (e.g., `notes/`)
- "Stealth Mode": Pause all processing (manual resume)
- "Batch Mode": Process entire watch folder on demand

**Integrations**
- Obsidian vault watching (markdown-specific optimizations)
- Git hook: Auto-suggest PR description on `git commit`
- Slack export (opt-in): Process exported message history

### Platform Expansion

**Desktop App V2**
- Global keyboard shortcut (summon suggestion panel)
- Drag-and-drop files for instant processing
- Dark mode UI

**JetBrains Plugin (IntelliJ, PyCharm, etc.)**
- Same backend as VS Code
- Native IDE notifications

### MVP+ Success Criteria

- 50%+ acceptance rate (up from 30% in MVP)
- Daily active usage (users check 5+ times/day)
- Editor integration drives 60%+ of suggestions
- Local model works on 8GB laptop without lag

---

## Phase 3: Productionalize - Scale, Polish, Monetize

**Goal:** Production-ready for teams. Premium features for power users.

**Timeline:** 12+ weeks

### Enterprise-Grade Features

**1. Team Collaboration**
- Shared suggestion workspace (team reviews drafts together)
- Approval workflows (senior dev approves PR descriptions before use)
- Team templates (standardized artifact formats)
- Analytics dashboard (team adoption, acceptance rates)

**2. Security & Privacy**
- End-to-end encryption for cloud sync
- On-premises deployment option (Docker container)
- Audit logs (what was processed, when, by whom)
- Compliance: GDPR, SOC 2 (for enterprise sales)

**3. Performance Optimization**
- Process 10,000+ files without slowdown
- Incremental indexing (only scan changed files)
- Distributed processing (optional cloud worker for large repos)
- < 100ms suggestion load time

### Premium Features (Open Core Model)

**Free (Core):**
- File watching
- 5 artifact types
- Local model support
- Desktop app + VS Code extension
- 100 suggestions/month (cloud API)

**Pro ($10/month):**
- Unlimited cloud suggestions
- Custom artifact templates
- Advanced editor integrations (JetBrains, Sublime)
- Priority support
- Suggestion history export

**Team ($20/user/month):**
- Collaboration features
- Team analytics
- SSO + admin controls
- On-prem deployment
- SLA + dedicated support

### Standout Features (Differentiation)

**1. Cross-Reference Intelligence**
- Link suggestions: "This plan relates to your decision note from 3 days ago"
- Knowledge graph: Visualize how thoughts connect over time
- "Show me all drafts about [topic]"

**2. Artifact Chains**
- Multi-step workflows:
  - Messy notes → Plan → Task list → PR description
- Auto-suggest next artifact: "You accepted a plan. Generate task list?"
- Timeline view: See artifact evolution

**3. Voice-to-Draft (Mobile Companion)**
- Record voice memo → Transcribe → Generate artifact
- Mobile app: Capture thoughts on-the-go
- Syncs with desktop (appears as suggestion)

**4. Context-Aware Suggestions**
- Time-based: Morning = plan suggestions, evening = summary
- Project detection: Infers project structure, suggests architecture docs
- Learning: "You always edit summaries to add metrics. I'll include them."

**5. API & Integrations**
- REST API for custom workflows
- Zapier integration (e.g., email → Draftflow → Notion)
- CLI tool (`draftflow process notes.md`)

### Multi-Platform Expansion

**Desktop App V3 (Tauri + Rust)**
- Native performance (< 20MB RAM idle)
- Offline-first architecture
- System-wide text capture (optional: watch clipboard)

**Web App (Optional)**
- Upload files for one-off processing
- No installation required (onboarding funnel)
- Limited features (drives desktop adoption)

**Mobile App (React Native)**
- Voice memo capture
- Quick review interface (swipe to accept/dismiss)
- Camera OCR: Photo of whiteboard → structured notes

### Production Success Criteria

- 10,000+ active users (free + paid)
- 15%+ conversion to Pro tier
- 99.9% uptime (cloud infrastructure)
- Sub-100ms p95 latency for suggestions
- Team tier drives 40% of revenue

---

## Technical Architecture (Final State)

### Backend Services

**Core Engine (Python)**
- File watcher (watchdog)
- Chunk detector (NLP + heuristics)
- Artifact generator (LLM orchestration)
- Suggestion queue (async processing)

**API Layer (FastAPI)**
- REST API for frontend clients
- WebSocket for real-time updates
- Auth + rate limiting
- Webhook support (for integrations)

**Data Layer**
- SQLite (local): User config, suggestion cache
- PostgreSQL (cloud): Team data, analytics
- S3 (cloud): Processed artifacts (encrypted)

**AI Layer**
- Cloud: Anthropic Claude (primary), OpenAI (fallback)
- Local: llama.cpp wrapper (runs in subprocess)
- Model router: Choose based on user settings + confidence

### Frontend Clients

**Desktop (Tauri + Svelte)**
- System tray app
- Native notifications
- File picker UI
- Settings panel

**VS Code Extension (TypeScript)**
- Language server protocol for comment parsing
- WebView UI for suggestions
- Command palette integration

**JetBrains Plugin (Kotlin)**
- IDE-native notifications
- Tool window for suggestion review

### Infrastructure

**Development:**
- Poetry for Python deps
- Pytest for testing
- GitHub Actions for CI/CD
- Pre-commit hooks (black, mypy, ruff)

**Production:**
- Docker containers (API + workers)
- Kubernetes (if scaling beyond 10k users)
- Cloudflare (CDN + DDoS protection)
- Sentry (error tracking)
- PostHog (analytics)

---

## Key Architectural Decisions (Rationale)

**Why Tauri over Electron?**
- 10x smaller binaries (< 10MB vs 100MB+)
- Native performance (Rust core)
- Better battery life (critical for ambient tool)

**Why Python core?**
- Fast prototyping (watchdog, SDK integrations)
- Strong AI ecosystem (anthropic, llama.cpp bindings)
- Familiar to target users (developers)

**Why Anthropic Claude over OpenAI?**
- Superior reasoning for structured artifacts
- Better at "understanding intent" from messy text
- Longer context (useful for multi-file processing)

**Why SQLite over PostgreSQL initially?**
- Zero setup (no server to run)
- Fast for single-user workloads
- Portable (users own their data)

**Why open core over fully open?**
- Community adoption + transparency (free tier)
- Monetization path (sustainability)
- Premium features fund development

---

## Risk Mitigation

**Risk 1: Users don't trust AI suggestions**
- Mitigation: Always show source snippet, allow editing before accept
- Confidence scores help set expectations
- Start with low-stakes artifacts (summaries, not code)

**Risk 2: Too many false positives (suggests on finished content)**
- Mitigation: Conservative heuristics (only suggest on clearly unfinished text)
- User feedback loop (learn from dismisses)
- Manual trigger option (right-click → "Generate Draft")

**Risk 3: Privacy concerns (local files sent to cloud)**
- Mitigation: Local model support from MVP+
- Explicit opt-in per folder
- Clear privacy policy + encryption

**Risk 4: Performance (slow on large repos)**
- Mitigation: Incremental indexing (only scan changed files)
- Ignore patterns (.gitignore-style)
- Batch processing with backpressure

**Risk 5: Monetization doesn't work (users stay on free tier)**
- Mitigation: Free tier has hard limits (100 suggestions/month)
- Pro features are "must-haves" for power users (custom templates, unlimited)
- Team tier solves real pain (collaboration, compliance)

---

## Open Questions (Defer to Implementation)

- How to detect "messiness" accurately? (heuristics vs. ML model)
- What's the right processing frequency? (too fast = annoying, too slow = missed)
- Should we auto-apply high-confidence suggestions? (risky, but ultimate UX)
- How to handle multi-language codebases? (comment parsing complexity)

---

## Next Steps

1. **Spec Phase:** Break down MVP into detailed task specifications
2. **Plan Phase:** Create implementation plan with file structure + dependencies
3. **Build Phase:** Iterate on core loop (file watch → chunk detect → suggest)
4. **Validate:** Dogfood internally, measure acceptance rates
5. **Ship MVP:** Release desktop + VS Code extension to early adopters
