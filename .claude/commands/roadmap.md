---
name: roadmap
description: Product roadmap manager - track progress, intake new work, update status
triggers:
  - roadmap
  - roadmap status
  - roadmap intake
  - what's next
  - project status
---

# Roadmap Manager

Product roadmap and backlog manager for Draftflow. Tracks progress, intakes new work, maintains priorities.

## File Structure

```
docs/
  roadmap.md                    # High-level phases overview
  backlog.md                    # Prioritized work queue (source of truth)
  specs/                        # Detailed specs for items being worked
    ITEM-XXX-short-name.md
  roadmap-support/              # Detailed docs per area
    file-watching.md            # MVP
    chunk-detection.md          # MVP
    artifact-generation.md      # MVP
    suggestion-ui.md            # MVP
    editor-integration.md       # MVP+
    local-models.md             # MVP+
    architecture.md             # All phases
```

## Roadmap Phases

1. **MVP** - Core loop (file watch → chunk detect → artifact → suggest)
2. **MVP+** - UX polish, editor integration, local models
3. **Production** - Scale, teams, monetization

## Commands

### `/roadmap` (no args) - Interactive Menu

Show current status and offer actions:
1. **Status** - Show progress summary
2. **Intake** - Add new item
3. **Prioritize** - Reorder backlog
4. **Spec** - Create spec for an item
5. **Update** - Mark items complete
6. **Review** - Check git history against roadmap

### `/roadmap intake <description>`

Intake a new feature, bug, or task. Workflow:

1. **Parse** the description to understand what's being requested
2. **Ask clarifying questions** if needed:
   - What problem does this solve?
   - Is this a bug, feature, or improvement?
   - Any specific requirements or constraints?
   - Urgency/importance signals?
3. **Categorize** into a roadmap phase/area
4. **Generate ID** (ITEM-XXX format, sequential)
5. **Add to backlog** with:
   - ID, title, type, phase, status (New)
   - Brief description
   - Date added
6. **Suggest priority** based on:
   - Alignment with current phase focus
   - Dependencies
   - Complexity estimate

### `/roadmap status`

Generate a status report:

1. **Read backlog.md** for current items and priorities
2. **Scan recent git history** (last 2 weeks):
   ```bash
   git log --oneline --since="2 weeks ago"
   git diff --stat HEAD~20
   ```
3. **Map commits to roadmap areas** by file paths:
   - `draftflow/watcher/*` → File Watching
   - `draftflow/detector/*` → Chunk Detection
   - `draftflow/generator/*` → Artifact Generation
   - `draftflow/ui/*` → Suggestion UI
   - `draftflow/editor/*` → Editor Integration
   - `draftflow/local/*` → Local Models
   - `tests/*` → Testing
   - `docs/*` → Documentation
4. **Check for ITEM-XXX references** in commits
5. **Output summary**:
   - Current phase focus
   - P0/P1 items and their status
   - Recent activity by area
   - Items that may be complete (based on git)
   - Stale items (no activity in 2+ weeks)

### `/roadmap update`

Update roadmap docs based on completed work:

1. **Identify completed items** from git or user input
2. **Show proposed changes** to:
   - backlog.md (move to Done section)
   - Relevant support doc (check off items)
   - roadmap.md (update status table)
3. **Get approval** before making changes
4. **Commit** with message: `docs: update roadmap status [ITEM-XXX]`

### `/roadmap spec <item-id or description>`

Create a detailed spec for work:

1. **Find item** in backlog (by ID or fuzzy match)
2. **Read relevant roadmap support doc** for context
3. **Generate spec** using template from `docs/specs/README.md`
4. **Save to** `docs/specs/ITEM-XXX-short-name.md`
5. **Update backlog** item status to "Specced"

### `/roadmap prioritize`

Interactive prioritization:

1. **Show current P0/P1/P2** items
2. **Ask** what to adjust
3. **Update backlog.md** with new order
4. **Commit** change

## Backlog Item Lifecycle

```
New → Triaged → Specced → In Progress → Done
                ↓
            Deferred (with reason)
```

## Backlog Format

```markdown
# Draftflow Backlog

## P0 - Current Focus
| ID | Title | Type | Phase | Status | Added |
|----|-------|------|-------|--------|-------|
| ITEM-001 | File watching system | feature | MVP | In Progress | 2026-01-18 |

## P1 - Up Next
...

## P2 - Planned
...

## Backlog - Not Yet Prioritized
...

## Done
| ID | Title | Completed | Outcome |
|----|-------|-----------|---------|
```

## Git Commit Convention

When working on backlog items, use:
```
type(area): description [ITEM-XXX]
```

Types: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`
Areas: `watcher`, `detector`, `generator`, `ui`, `editor`, `local`, `arch`

Examples:
- `feat(watcher): implement watchdog file monitoring [ITEM-001]`
- `fix(detector): improve messiness scoring accuracy [ITEM-015]`
- `docs: update roadmap status [ITEM-001]`

## Behavior Guidelines

### On Intake
- Always ask enough questions to understand the request
- Don't assume priority - suggest based on phase alignment
- Generate clear, actionable title
- Link to relevant roadmap area

### On Status
- Be honest about what's actually done vs planned
- Flag stale items that need attention
- Highlight blockers or dependencies

### On Updates
- Always show changes before committing
- Keep backlog.md as source of truth
- Update support docs to reflect reality

### Proactive Suggestions
- If user describes work that matches a backlog item, mention it
- If commits suggest something is done, ask about marking complete
- If priority seems misaligned with phase, flag it

## Quick Reference

| Command | What it does |
|---------|--------------|
| `/roadmap` | Interactive menu |
| `/roadmap intake <desc>` | Add new item to backlog |
| `/roadmap status` | Show progress report |
| `/roadmap update` | Mark items complete |
| `/roadmap spec <item>` | Create detailed spec |
| `/roadmap prioritize` | Reorder backlog |

ARGUMENTS: $ARGUMENTS
