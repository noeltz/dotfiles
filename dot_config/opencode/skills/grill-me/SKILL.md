---
name: grill-me
description: Interview the user relentlessly about a project, feature, plan, or design until every decision that changes the result is settled. Use before starting any non-trivial project, feature, architecture choice, migration, or expensive-to-reverse change; when the user says "grill me", "ask me questions", or wants an idea stress-tested; or when a request is vague and guessing would be costly. Do not use for trivial, clearly scoped edits.
---

# Grill Me

Adapted from Matt Pocock's `grilling` skill (MIT, Copyright (c) 2026 Matt Pocock): https://github.com/mattpocock/skills. See `NOTICE` for the full upstream license.

The goal is not a plan. The goal is shared understanding: the user should end the session able to defend every decision to someone who was not there.

## When to use

Use before work whose direction is expensive to undo: a new project, a feature with more than one moving part, an architecture or data-model choice, a migration, a public API, a paid or destructive operation.

Do not use for a typo, a color change, a rename, or a task that passes 1.3's frontier test (no open decision changes the plan), including a precisely specified multi-file edit. Grilling a trivial task wastes the user's time.

## The design tree

Treat the work as a tree of decisions. A decision can be asked only when the decisions it depends on are settled. The set of questions that can be asked now is the frontier.

Work in rounds. Ask the whole frontier in one round, numbered. Cap a round at the questions that block the next decision; hold the rest with stated defaults. Each question carries your recommended answer and a one-line reason, worded so that "yes" accepts it. Wait for the answers, recompute the frontier, ask the next round. Never ask a question whose answer depends on another question still open in the same round. Cap at three rounds by default; for a complex project, continue while material decisions remain, up to five. After the final round, consolidate the remaining defaults and ask one final confirmation. If the user confirms, 1.3 is satisfied; remaining items are provisional with their cost-if-wrong. If the answer reopens the frontier, record the defaults and stop, or ask one narrowly scoped follow-up; do not loop.

Format:

```
Q1 - <title>: <question, options, and the trade-off that matters>
Recommended: <answer> - <why>

Q2 - <title>: ...
Recommended: ...
```

Use the harness's `question` or ask tool when choices are discrete; if it is unavailable, ask in plain numbered text. Use plain text when the answer needs a sentence.

## Facts vs decisions

Facts are your job, never the user's. If a question can be answered by reading the code, the docs, the config, git history, or running a command, look it up. Do not spend the user's attention on what a tool can tell you.

Decisions are the user's. Put each one to them and wait. Do not fill a gap with a silent default and then present the result as agreed.

If the user is short on time, present the open recommendations as provisional, list what changes if each is wrong, and ask one consolidated go/no-go. If the user explicitly said to work end-to-end without interruption, take the recommendations, write them to `IMPROVEMENTS.md` under `## Decisions`, state them in one line, and proceed without a go/no-go for non-material choices only. Material intent, product, or technical ambiguity and unresolvable blockers still stop. Provisional decisions never authorize code on their own; only the end-to-end instruction does.

## What to probe

Do not stop at the literal request. For each task, find the dimensions that can change the result, and ask only about those. Useful dimensions, as prompts rather than a checklist:

- **Goal and success:** what must be true for this to be worth doing? What is the smallest version that proves it?
- **Users and conditions:** who uses it, where, on what device, under what constraints? What must a beginner understand without help?
- **Non-goals and anti-goals:** what is explicitly out, and what would make this a failure even if it works?
- **Scope and quality bar:** prototype or production? How long will it live? How much tests, review, docs, security, and polish does it deserve?
- **Platform and stack:** what must it integrate with, what already exists, what may not be added?
- **Data:** shape, source, lifetime, privacy, migration, deletion, backup.
- **Failure and abuse:** what happens on bad input, partial failure, retry, concurrency, hostile use?
- **Environment and operations:** deploy target, configuration, secrets, observability, maintenance, who runs it?
- **Accessibility and inclusion:** keyboard, focus, contrast, color vision, motion, text size, screen reader; does color carry meaning?
- **Performance and scale:** expected load, worst case, latency budget, cost per request.
- **Time, money, and reversibility:** deadline, budget, paid calls, what cannot be undone.
- **Iteration:** what this iteration delivers, what it leaves out, its main risks and mitigations, and the time estimate with unknowns.
- **Acceptance:** how will the user verify it is done?

Ask about a dimension only when its answer changes the plan. Otherwise state your default in one line and move on.

## Finish

The frontier is empty when no open decision can change what gets built and every assumption is stated. Do not pretend to literal 100% certainty; that is not reachable.

Then:

1. Print the settled decisions as a short list: decision, chosen answer, one-line why; mark provisional ones.
2. State the assumptions you are making and the cost if each is wrong.
3. Ask for confirmation that you share the same understanding, unless end-to-end mode applies.
4. Persist durable standards in the project `AGENTS.md`; put the decision log in `IMPROVEMENTS.md` under `## Decisions`, or in the spec or ADR the project uses. Writing this decision log is allowed before confirmation; writing product code is not.
5. Do not write product code or dispatch implementation before confirmation. The decision log and the scratch prototype are the only allowed writes.

If a question cannot be settled by talking - a visual choice, a feel, a format - stop grilling. Build a throwaway prototype in a scratch path, never commit it, show it, and ask for a one-line reaction. The prototype does not authorize production code. If the scope is too large for one session, split it and grill the pieces.
