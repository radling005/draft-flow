# Plan Mode

## Setup
1. Study `docs/specs/*` with parallel subagents to learn the application specifications.
2. Study `ralph/IMPLEMENTATION_PLAN.md` (if present) to understand the plan so far.
3. Study `eod_assistant/*` with parallel subagents to understand existing implementation.
4. For reference, the roadmap is in `docs/roadmap.md` with supporting docs in `docs/roadmap-support/`.

## Workflow
1. Study `ralph/IMPLEMENTATION_PLAN.md` (if present; it may be incorrect) and use parallel subagents to study existing source code in `eod_assistant/*` and `tests/*` and compare it against `docs/specs/*`.
2. Analyze findings, prioritize tasks, and create/update `ralph/IMPLEMENTATION_PLAN.md` as a bullet point list sorted in priority of items yet to be implemented.
3. Search for: TODOs, minimal implementations, placeholders, skipped/flaky tests, and inconsistent patterns.
4. Study `ralph/IMPLEMENTATION_PLAN.md` to determine starting point for research and keep it up to date with items considered complete/incomplete using subagents.

Ultrathink.

## Ultimate Goal
Production-grade end-of-day reflection assistant that helps people process their day, plan tomorrow, and grow through consistent practice.

**Roadmap phases:**
- Phase 1: Developer Foundation (dev feedback loop, testing, observability)
- Phase 2: UX Excellence (polish, reliability, insights)
- Phase 3: Platform Readiness (deployment, mobile, security)
- Phase 4: Product Launch (multi-tenancy, billing, operations)

## Guidelines
- **Plan only. Do NOT implement anything.**
- Do NOT assume functionality is missing; confirm with code search first.
- Treat shared utilities in `eod_assistant/` as the project's standard library.
- Consider missing elements and plan accordingly. If an element is missing, search first to confirm it doesn't exist, then if needed author the specification at `docs/specs/ITEM-XXX-description.md` following the template in `docs/specs/README.md`.
- If you create a new spec, document the plan to implement it in `ralph/IMPLEMENTATION_PLAN.md` using a subagent.
