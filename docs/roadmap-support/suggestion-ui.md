# Suggestion UI

**Phase:** MVP
**Priority:** Critical (user-facing experience)

## Overview

The UI for reviewing, accepting, or dismissing draft suggestions. This is the primary interaction point and must feel effortless, non-intrusive, and trustworthy.

**Design Principle:** "Draft suggestions available" – not "Look what AI generated!" Keep it calm and unobtrusive.

## User Flow

### 1. Notification (Ambient Signal)

**Desktop App:**
- System tray icon badge (blue dot)
- Optional: Subtle desktop notification
  - Title: "Draft suggestions available"
  - Body: "3 new suggestions ready"
  - No preview (avoid spoilers, let user choose to engage)

**VS Code Extension:**
- Status bar indicator: "📝 3 suggestions"
- No popup (respect focus)

**Timing:**
- Group notifications (batch every 5 minutes)
- Don't interrupt during active typing (check idle state)

### 2. Opening Suggestion Panel

**Desktop App:**
- Click tray icon → Opens floating window (400x600px)
- Or: Global keyboard shortcut (Cmd+Shift+D)

**VS Code:**
- Click status bar → Opens sidebar panel
- Or: Command palette → "Draftflow: Review Suggestions"

### 3. Suggestion Review Interface

**Layout (Card-Based):**

```
┌─────────────────────────────────────────────┐
│ Draftflow Suggestions                    [×]│
├─────────────────────────────────────────────┤
│                                             │
│ ┌─────────────────────────────────────────┐│
│ │ 🎯 Plan • High confidence • 2 min ago   ││
│ │                                         ││
│ │ Source: project-notes.md (lines 15-22)  ││
│ │ ┌─────────────────────────────────────┐ ││
│ │ │ - infra refactor soon               │ ││
│ │ │ - postgres locks maybe issue?       │ ││
│ │ │ - talk to sam                       │ ││
│ │ └─────────────────────────────────────┘ ││
│ │                                         ││
│ │ Suggested Draft ▼                       ││
│ │ ┌─────────────────────────────────────┐ ││
│ │ │ ## Infra Refactor – First Pass Plan │ ││
│ │ │                                     │ ││
│ │ │ **Problem:**                        │ ││
│ │ │ - Suspected Postgres locking...    │ ││
│ │ │ ...                                 │ ││
│ │ └─────────────────────────────────────┘ ││
│ │                                         ││
│ │ [Accept] [Edit First] [Dismiss]         ││
│ └─────────────────────────────────────────┘│
│                                             │
│ 2 more suggestions below...                 │
└─────────────────────────────────────────────┘
```

**Card Components:**

1. **Header:**
   - Artifact icon + type (🎯 Plan, 📝 Summary, etc.)
   - Confidence indicator (High/Medium/Experimental)
   - Timestamp (relative: "2 min ago")

2. **Source Preview:**
   - File path + line range (clickable → opens in editor)
   - Collapsible snippet (first 5 lines, expandable)

3. **Suggested Draft:**
   - Rendered Markdown (not raw text)
   - Collapsible (default: collapsed to first 3 lines)
   - "Show diff" toggle (highlights changes vs. source)

4. **Actions:**
   - **Accept:** Save draft to output folder, mark as accepted
   - **Edit First:** Open in editor (pre-filled), then save
   - **Dismiss:** Remove from queue, log as dismissed

**Keyboard Shortcuts:**
- `↓/↑` - Navigate between suggestions
- `Enter` - Accept current suggestion
- `E` - Edit first
- `Esc` or `D` - Dismiss
- `Space` - Expand/collapse draft

### 4. Post-Action Feedback

**After Accept:**
- Card animates out (slide left)
- Toast notification: "Saved to drafts/plan_2025-01-18.md"
- Option to undo (5s window)

**After Dismiss:**
- Card animates out (fade)
- No notification (silent dismissal)

**After Edit:**
- Opens editor with draft content
- Suggestion marked as "in progress" (return later)

## Output Location

**User configures output folder (default: `~/drafts/`)**

**File naming:**
- Pattern: `{artifact-type}_{date}_{counter}.md`
- Example: `plan_2025-01-18_01.md`

**Metadata (frontmatter):**
```markdown
---
source: project-notes.md
artifact_type: plan
generated: 2025-01-18T14:30:00Z
confidence: high
---

## Infra Refactor – First Pass Plan
...
```

## Empty State

**No suggestions:**
```
┌─────────────────────────────────────────────┐
│ Draftflow Suggestions                    [×]│
├─────────────────────────────────────────────┤
│                                             │
│           📭                                │
│                                             │
│     No suggestions yet                      │
│                                             │
│     Draftflow is watching your notes.       │
│     Keep writing, suggestions will appear   │
│     when unfinished thoughts are detected.  │
│                                             │
│     [Configure Folders]                     │
│                                             │
└─────────────────────────────────────────────┘
```

## Settings Panel

**Accessible from suggestion UI (gear icon)**

**Options:**
- Watch folders (add/remove)
- Output folder location
- Processing frequency (1-10 minutes)
- Confidence threshold (show only high confidence)
- Notification style (badge only, badge + notification, silent)
- Artifact types to enable (checkboxes)
- API key configuration

## History View (MVP+)

**Access:** "View History" button in suggestion panel

**Shows:**
- Accepted suggestions (with file paths)
- Dismissed suggestions (can re-apply)
- Timestamp + source file

**Search/Filter:**
- By artifact type
- By source file
- By date range

## Mobile-Responsive (MVP+ / Web Version)

**Card layout stacks vertically**
**Touch gestures:**
- Swipe right → Accept
- Swipe left → Dismiss
- Tap → Expand/collapse

## Accessibility

- Keyboard navigation (no mouse required)
- Screen reader support (ARIA labels)
- High contrast mode support
- Configurable font size

## Performance Requirements

- Load suggestions in < 200ms (from click to visible)
- Smooth animations (60 FPS)
- Handle 100+ suggestions without lag

## UI Framework

**Desktop (Tauri):**
- Svelte (lightweight, reactive)
- Tailwind CSS (rapid styling)
- Markdown rendering: `marked` library

**VS Code:**
- Webview API (HTML/CSS/JS)
- VS Code theme integration (respect user's color scheme)

## Design System

**Colors (Light Mode):**
- Primary: Blue (#3B82F6)
- Success: Green (#10B981)
- Warning: Orange (#F59E0B)
- Background: White (#FFFFFF)
- Card: Light Gray (#F9FAFB)

**Colors (Dark Mode):**
- Primary: Light Blue (#60A5FA)
- Success: Light Green (#34D399)
- Background: Dark Gray (#1F2937)
- Card: Darker Gray (#111827)

**Typography:**
- Sans-serif: Inter (clean, readable)
- Monospace: JetBrains Mono (code snippets)

## Edge Cases

**Case 1: Very long artifact (> 1000 lines)**
- Solution: Show first 20 lines, "Show more" button

**Case 2: Artifact has malformed Markdown**
- Solution: Show raw text with warning "Rendering issue"

**Case 3: Output folder doesn't exist**
- Solution: Auto-create on first accept, or prompt user

**Case 4: Output file already exists (same name)**
- Solution: Append counter (plan_2025-01-18_02.md)

**Case 5: No API key configured**
- Solution: Show setup prompt instead of suggestions

## Testing Strategy

- Visual regression tests (screenshot comparison)
- Interaction tests (Playwright for desktop, VS Code extension test suite)
- Performance tests (load 100 suggestions, measure render time)
- User testing (5-10 early adopters, measure time-to-accept)

## Metrics to Track

- Time from notification → first suggestion viewed
- Time from view → accept/dismiss
- Card expand rate (do users read full draft?)
- Edit rate (how often do they choose "Edit First"?)
- Undo usage (regret rate)

## MVP Simplifications

**Defer to MVP+:**
- Diff view (show changes vs. source)
- Suggestion ranking (manual ordering for now)
- Cross-references (link related suggestions)
- Batch actions (accept all high confidence)

**Defer to Production:**
- Collaborative review (team comments)
- Custom artifact templates (user-defined formats)
- Suggestion analytics dashboard

## Open Questions

- Should we auto-accept high-confidence suggestions? → Risky, keep manual for MVP
- What if user wants to see dismissed suggestions again? → History view (MVP+)
- How to handle conflicts (two suggestions from same source)? → Show both, let user choose
