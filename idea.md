🧩 “Draftflow”

Tagline: Turn unfinished thoughts into usable artifacts.

Core idea

You don’t “capture” thoughts.
You leave traces while working.

Draftflow watches lightweight text fragments you already create and quietly turns them into first-pass structure.

No recording. No chatting. No asking.

What it does (concretely)

Draftflow ingests:

Scratch notes

TODO comments

Half-written paragraphs

Bulleted brain dumps

Inline thoughts in code

Slack / journal / markdown fragments (opt-in)

Then it proposes outputs you can accept or ignore.

Example flows

1. Notes → Plan

Input

- infra refactor soon
- postgres locks maybe issue?
- talk to sam
- scary to touch prod

Suggested output

## Infra Refactor – First Pass Plan

Problem:

- Suspected Postgres locking causing instability

Next steps:

1. Confirm lock metrics
2. Identify queries involved
3. Sync with Sam before prod changes

Risk:

- Production impact if rushed

2. Code comments → PR description

Input (code)

# ugly but fixes race condition

# need to revisit once queue is stable

Output

### Why

Fixes a race condition occurring under high concurrency.

### Tradeoffs

- Temporary workaround
- Cleanup planned after queue stabilization

### Follow-up

- Replace with atomic queue operation

3. Half-written text → Coherent draft

Input

I think the problem with AI tools is they optimize output
but not confidence
people stop trusting themselves

Output

Many AI tools optimize for output quality, not user confidence.
Over time, this can erode a person’s trust in their own thinking,
even as productivity appears to improve.

Key design principle

You never ask it to help. It only offers.

No chat window.
No prompts.
Just “Draft suggestions available”.

MVP (very doable)

Desktop app or editor plugin

Watches selected folders / files

Chunk detection (unfinished / messy text)

Small set of artifact types:

Plan

Summary

Decision note

PR description

Task list

Accept / dismiss per suggestion

Markdown-only output

Why this is interesting

Competes with nothing directly

Complements Obsidian, VS Code, Notion

Avoids “AI assistant fatigue”

Feels like thinking scaffolding, not automation

Who this is secretly for

Solo devs

Engineers with TODO anxiety

People who write around ideas before committing

Anyone who hates “prompting”
