---
name: subagent-orchestration
description: Execute a written multi-task implementation plan with subagents - one fresh implementer per task on its own branch, independent task review (spec compliance plus quality), a default three-round fix cap extendable to five for complex tasks, and one final whole-branch review. Use only when a written plan has multiple independent tasks and work will be delegated to subagents; when the user asks for parallel agents or orchestrated execution; or when one context would be polluted by many tasks. Supersedes superpowers:subagent-driven-development when both are available.
---

# Subagent Orchestration

**Precedence.** This skill implements `AGENTS.md` 3.1 (commits) and 1.12 (effort caps); it never reinterprets them. It supersedes `superpowers:subagent-driven-development` when both are available: that skill forbids parallel implementers, this one permits them under the conditions in "Parallelism". If this file and `AGENTS.md` disagree, `AGENTS.md` wins.

**Companion.** Install this skill alongside the global `AGENTS.md`; the commit and effort rules live there. It requires a harness with a subagent tool that accepts a model parameter. If the harness lacks one, record the limitation and use the best available. Adapted from superpowers' subagent-driven-development (MIT, Copyright (c) 2025 Jesse Vincent): https://github.com/obra/superpowers

**Why subagents.** A fresh subagent gets exactly the context its task needs. This keeps each task focused and preserves the controller's context for coordination. Construct the dispatch; never let a subagent inherit the session history.

## When to use

- A written plan exists with multiple independent tasks.
- Each task is one deliverable, one commit, and one review.
- One context would be polluted by every task.

Do not use it for one small task, tightly coupled work, no plan, or a task that needs no git and no commits. Execute those inline.

## Roles

| Role | Who | Responsibilities | Must not |
|---|---|---|---|
| Controller | main session model | read spec, challenge scope, write plan, extract briefs, dispatch, review packages, adjudicate, run gates, keep ledger | implement product code, fix findings by hand |
| Implementer | fresh subagent per task | implement one brief, tests first, run focused tests, browser-check, commit on its branch, report | dispatch subagents, review its own work, run the full suite while another agent uses shared state, push/merge/rebase/migrate/deploy |
| Task reviewer | fresh subagent per task | independent spec-compliance and quality review of one diff | edit code, trust the report, run the full suite |
| Scoped re-reviewer | fresh subagent per fix round | verdict each finding ADDRESSED or NOT ADDRESSED, plus new breakage in the fix diff | broaden the review |
| Final reviewer | fresh subagent at milestone end | whole-branch review, business numbers, security, accessibility, evidence, deferred-minor triage | re-litigate settled rulings |

The controller's context is the scarce resource. Keep decisions, interfaces, and evidence in files and in the ledger.

## Pipeline and gates

```
intake -> spec/design -> plan draft -> plan review -> revise -> owner approves plan and commit list -> commit plan
       -> per task: brief -> implement on branch -> task review -> fix loop -> complete
       -> final whole-branch review -> one fix wave -> scoped re-review
       -> milestone report
```

`AGENTS.md` 3.1 calls the commit unit a stage. Here, **one task is that stage**: one task, one commit at merge, one review. A milestone is several tasks and gets the final whole-branch review and the full suite.

Hard gates:

1. **Design gate:** no code until the written design or spec is approved.
2. **Plan gate:** no execution until the plan has been reviewed against the real codebase, revised, and approved by the owner, including the exact commit list.
3. **Task gate:** no next task while a task has open Critical or Important findings, or unverified test evidence.
4. **Milestone gate:** no "milestone complete" until the final review is clean or residuals are ruled on.

## Setup

- Read the plan once and the spec it argues from. The spec is the binding authority; the plan is its argument. If no spec exists, the approved plan plus the project `AGENTS.md` is the authority; record that ruling in the ledger.
- If the plan was produced without `grill-me` for a non-trivial project, report the gap and ask whether to grill or proceed. Never auto-reopen an approved plan.
- Work in an isolated worktree unless the owner allows the main branch; record the ruling. Each concurrent implementer gets its own branch and worktree.
- Workspace: `.agent-scratch/<plan-name>/`, added to `.gitignore` or kept outside the repo. It holds the ledger, briefs, reports, and review packages. Never commit it.
- Ledger `progress.md`: first line `# SDD ledger - plan: <plan path>`, then base SHA, branch, and a **role -> exact model ID** table.
- **Commit authority:** at plan approval, record the exact list or range: the plan commit, one commit per task, the fix-round commits on each unshared task branch, and one final fix wave. If the owner did not grant standing approval, the implementer must not commit; it stops with `READY_TO_COMMIT`, the controller gets approval, then commits or authorizes the commit. Never infer standing approval.
- **Git:** do not initialize a repository unless asked. Verify `git config --global user.name` and `git config --global user.email`; if a local `user.email` is set and differs, stop and ask. Some tasks need no git; say so.
- Preflight scan before Task 1: one row per pair of tasks that share a file, interface, runtime state, database, port, or lockfile; plus one row per task checking that its own text agrees with itself. Write the table to the ledger. Rule on every finding before execution.
- Create one todo per task.

After compaction, trust the ledger and `git log` over memory.

## Decomposition and the brief

One task equals one deliverable, one commit, and one review. Batch small same-shape edits into one task: one commit and one review for the batch. Prefer vertical slices: "channels CRUD + money formatting + tests" is a task; "all repositories, then all controllers" is not.

Every brief contains:

- goal and scope boundary, including what is explicitly out,
- exact files to create, modify, or delete,
- interfaces consumed from earlier tasks and produced for later tasks: names, parameter shapes, return shapes,
- exact values from the spec: thresholds, formulas, copy, limits,
- failing test names and the **required behavior** they assert,
- verification commands and browser checks,
- the commit message,
- the report file path.

If the brief contains "handle edge cases", "add appropriate validation", or "TBD", it is not ready. If it contains the full body of every function, it is a transcript, not a brief.

**Tests come from the specification, not the implementation.** The brief states what the code must do; tests assert that behavior and its edge cases. A test that mirrors the code can pass while the behavior is wrong.

**Implementer boundaries:** never push, merge, rebase shared history, migrate, or deploy. If the brief is materially ambiguous, report `NEEDS_CONTEXT`; if the detail is trivial and reversible, choose, state it, and note it in the report.

## Parallelism

Parallelize only work that is independent in three dimensions:

1. **Files:** disjoint write sets. No two concurrent agents touch the same file.
2. **Runtime state:** no shared database reset or seed, no shared port, no concurrent full suite, no shared lockfile.
3. **Contract:** neither task consumes an interface the other is still changing.

| Situation | Parallel? | Why |
|---|---|---|
| Task A DB schema, Task B CSS or fonts | yes | disjoint files, focused tests |
| Task A review (no shared-state test), Task B implementation | yes | review is read-only |
| Two tasks edit the same `app.js`, `app.css`, or routes | no | merge conflict |
| Two integration tests reset the same database | no | destructive shared state |
| Two tasks edit `package.json` or run `npm install` | no | lockfile race |
| Migration plus code depending on the new column | no | contract dependency |

Default to two concurrent streams. Each concurrent implementer works in its own branch and worktree; never share a worktree for parallel implementers. The controller reviews and merges or cherry-picks. If a separate worktree is not possible, serialize.

Mechanics:

- Each agent commits only on its own branch. The controller verifies the branch and commit range before merging.
- Never let concurrent agents run the full suite. Each runs focused files; the controller runs the full suite at the milestone gate.
- Worktrees isolate branches and the git index; they do not replace file ownership.
- If an agent needs a shared file, stop and report `NEEDS_CONTEXT` instead of creating a conflict.
- A review that runs a focused test against shared runtime state is not read-only; serialize it or let the controller run the test.
- While subagents run, do local work: update the ledger, package the next review, read reports. Never poll with short timeouts.

## Dispatch contracts

Every dispatch names the exact provider/model ID, resolved with the models tool, and sets it on the subagent tool. Templates live beside this file:

- `implementer-prompt.md`
- `task-reviewer-prompt.md`
- `re-review-prompt.md`
- `plan-reviewer-prompt.md`
- `final-reviewer-prompt.md`

### Implementer

The dispatch contains, in order:

1. Role and task name.
2. "Read your task brief first - it is your requirements, with the exact values to use verbatim" plus the absolute path. Never paste the whole plan.
3. Context: what exists, only the interfaces this task consumes, environment facts, and the global constraints that bind the task.
4. File ownership and branch/worktree.
5. Pre-resolved ambiguities and rulings, with the cost if wrong when relevant.
6. Test protocol: TDD, tests derived from required behavior, focused files, what not to run concurrently. If the project has no test framework, return `NEEDS_CONTEXT` before writing tests; do not invent one. If the project has no test framework, return `NEEDS_CONTEXT` before writing tests; do not invent one.
7. Browser protocol, if UI: start the server, real interaction, console, viewport.
8. Commit protocol: commit only if standing approval covers this commit; otherwise stop after green tests, leave the changes, and return `READY_TO_COMMIT` with the proposed message. Use the system git identity. Never push, merge, rebase shared history, migrate, or deploy. With separate worktrees, never retry `.git/index.lock`; stop and report.
9. Report file path and report contract.
10. "You do not dispatch subagents. Ask questions before starting if the brief is materially ambiguous."

Never paste accumulated history, prior-task summaries, or unrelated code. A good dispatch is paths, constraints, ownership, and the report contract.

### What the implementer reports

The full report goes to the report file. The reply is at most 15 lines:

- **Status:** `DONE | DONE_WITH_CONCERNS | READY_TO_COMMIT | BLOCKED | NEEDS_CONTEXT`
- Commit SHA and branch (or "not committed" with the proposed message)
- One-line test summary
- Concerns, if any
- Report file path

The full report contains:

- what was implemented and why,
- files changed,
- TDD evidence: RED command and output, GREEN command and output,
- browser and screenshot evidence, with paths and viewport,
- self-review findings that were fixed before reporting,
- concerns, risks, and unverified items.

Never claim a green suite that was not run. Unverified items are labelled, not omitted.

### Status handling

- `DONE`: package the diff and dispatch the task reviewer.
- `DONE_WITH_CONCERNS`: read the concerns; correctness or scope concerns go to review with a note; observations go to the ledger.
- `READY_TO_COMMIT`: verify the tests and the proposed message, get the owner's approval, then commit or tell the implementer to commit.
- `NEEDS_CONTEXT`: answer from the plan, spec, or code if possible and re-dispatch once. If the answer does not exist, stop and ask the owner.
- `BLOCKED`: one diagnostic round; if still blocked, stop and report. Never retry the same failed approach a third time.

### Task reviewer

The reviewer gets five paths: the brief, the project rules, the implementer report, the review worktree at `[HEAD]`, and a single diff package with the commit list, stat summary, and full diff. It also gets the global constraints copied verbatim and one or two concrete named risks.

The reviewer must:

- read the diff package once; not crawl the codebase or re-run git,
- verify every claim against the diff; the report is a claim, not evidence,
- work in the review worktree at the expected HEAD with a clean tree; if the tree is dirty or HEAD differs, stop and report,
- stay read-only except for one focused test against an isolated database or a controller-provisioned test environment,
- **re-run the exact focused test command from the committed tree**; if it fails or cannot run, mark the evidence NOT VERIFIED and the task cannot pass,
- not run the full suite and not dispatch subagents,
- judge spec compliance first, then quality,
- cite `file:line` for every finding.

Output: spec compliance PASS/FAIL plus "cannot verify from diff" items, strengths, Critical/Important/Minor findings, and a task-quality verdict. The controller resolves every "cannot verify" item by reading the file, dispatching a scoped check, or parking it with a ruling; never ignore it.

### Scoped re-review

Only the named findings are verified. Output is ADDRESSED or NOT ADDRESSED per finding with evidence, plus any new breakage in the fix diff only. The re-reviewer re-runs the exact focused test from the fix head, or the controller does; a fix without a fresh focused run is NOT VERIFIED. Out-of-scope observations become deferred minors; they never extend the loop.

### Final reviewer

The final review is whole-branch and gets its own package. It independently re-derives business numbers where the project type warrants it, checks requirements, security, accessibility, architecture, tests, and evidence, triages deferred minors, and lists everything it declined to judge. Condition web-specific checks (CSRF, RBAC, business numbers) on the project type recorded in the iteration contract. The controller rules on every declined item; nothing is dropped silently.

### Never pre-judge

Never tell a reviewer "do not flag X" or "treat this as Minor". If you believe a finding is a false positive, let it be raised and adjudicate it in the review loop.

## Review loop

Severity:

- **Critical:** wrong business number, security or data loss, broken core flow, requirement violation.
- **Important:** the task cannot be trusted until fixed.
- **Minor:** polish; goes to the ledger and `IMPROVEMENTS.md`, never blocks.

Rules:

- Only Critical and Important enter the fix loop.
- Minor findings go to the ledger and `IMPROVEMENTS.md` as they are made. A roll-up nobody reads is a silent discard.
- A finding that conflicts with the plan is a ruling, not an automatic fix. Decide with the spec as authority, record the decision and the cost if wrong, then act.
- Never fix findings in the controller session. Resume the implementer; controller fixes pollute context and skip review.

Three rounds per task by default. A complex task (concurrency, security/auth, data migration, or cross-cutting state - not file count alone) may extend to five; record the reason in the ledger and tell the owner. This extends `AGENTS.md` 1.12; it does not reinterpret it. Never exceed five without explicit approval.

Each fix round counts as one attempt; internal command retries obey the "never twice" rule. The implementer returns `BLOCKED` after two identical failures or three attempts on one problem; a new round does not reset that cap.

- **Rounds 1-2:** resume the original implementer. If the harness cannot resume, dispatch fresh with the brief path, report path, and findings.
- **Round 3:** fresh implementer on a more capable model, with "A prior implementer attempted this task twice; you own it now. Read the report file for what was tried."
- **Rounds 4-5 (extended complex tasks only):** the same fresh, stronger implementer protocol, with the full report file and the remaining findings.
- Every round: the implementer fixes, re-runs only the tests covering the amended code, appends a fix report with command and output, and returns the short contract.
- Every round ends with a scoped re-review of the fix diff, not a re-review of the whole task.

**Pinned model.** If the owner pinned a model, never upgrade silently. After two failed rounds, stop and ask whether to unpin, switch, or extend. A pinned model overrides the escalation ladder.

**The breaker.** If the final allowed round still leaves findings open, stop dispatching and adjudicate:

- **Critical:** never parked. Stop and report to the owner with the full context.
- **Important:** parked only with the owner's explicit ruling, recorded in the ledger.
- **Minor:** park with a written ruling.
- Reviewer wrong or point contestable: park with a ruling; the final review sees both sides.

Every adjudication is a ledger entry. Silent discard is forbidden.

**Final fix wave.** The final review gets one fix wave, executed by a fresh implementer on the integration branch; the controller does not fix. Any new Critical or Important from the wave gets one scoped re-review. If a Critical cannot be fixed, or an Important remains open after the re-review, stop and report; never declare the milestone complete with an unruled Critical or Important. There is no second wave.

## Ledger

Workspace: `.agent-scratch/<plan-name>/` (ignored or outside the repo). `progress.md` starts with the plan path, base SHA, branch, and the role -> model table. Then one line per event:

```
Task 3: implemented <base..head> on <branch>; N focused tests; review dispatched.
Task 3: review -> Needs fixes (Important: ...). Fix <sha>. Re-review dispatched.
Task 3: complete (<base..head>, review clean after 1 fix round).
Task 3: minor (deferred): ...
Ruling: <decision> - <why> - <cost if wrong>.
```

Every ruling and deferred minor is copied to `IMPROVEMENTS.md` as it is made, not only at the end. The ledger is scratch; `IMPROVEMENTS.md` is the durable record.

## Evidence

- Every "done" claim needs a command and output, a test count, or a screenshot at a stated viewport.
- The controller re-runs the focused tests for each DONE task before the task gate, or confirms the reviewer did.
- The controller re-runs the full suite at the milestone gate.
- Screenshots must be real captures at the stated dimensions; the log must contain the commands that recreate them.
- A build claim must come from the production build, not a dev build.
- If a tool is unavailable, say `not verified here - <reason>`, never "passed".
- Test counts must be reproducible from the committed tree; uncommitted test files do not count.

## Model selection

**Before the first dispatch**, write the role -> exact provider/model ID table in the ledger and tell the owner. Resolve IDs with the models tool. Tiers below are selection rationale only; the ledger and every dispatch must contain exact provider/model IDs, never just "mid-tier". Set the model on the subagent tool, not in prose. If the harness has no model parameter, record that limitation and use the best available.

- Mechanical, fully specified single-file tasks with complete code in the brief: cheapest adequate model, System 1 execution with a cheap check. Multi-file changes require System 2 even when mechanical.
- Normal implementation and review: mid-tier (record the exact ID).
- Architecture, plan review, final whole-branch review, adjudication: strongest available model (record the exact ID) and explicit System 2 reasoning.
- If the owner pins a model, use only that model until it fails; then stop and ask whether to unpin.
- Turn count beats token price. Cheap models often take 2-3 times the turns on multi-step work.

## Stop conditions and fallbacks

At least these stop a running plan:

1. An irreversible or destructive operation, and any costly action covered by `AGENTS.md` 1.11.
2. A security-sensitive action.
3. A merge or push to a shared, protected, or main branch, or a publish. The controller may merge or cherry-pick its own task branch into the plan's base branch; record it in the ledger. On a merge conflict, halt and re-dispatch the owning implementer.
4. A plan so broken that every path forward is a guess.
5. A required model unavailable, the owner has not approved the plan or commit list, or a fix round at the cap with an open Critical.
6. Three failed attempts on one problem, or two consecutive attempts on the same subproblem with no new information.

Everything else is a ruling, recorded in the ledger, and the plan continues. Do not park the whole session on a question the spec and plan can answer.

## Failure catalog

| Failure | Prevention |
|---|---|
| Plan assumed functions that did not exist | Plan review against real code before dispatch |
| Reviewer re-ran the full suite and collided with a DB reset | Reviewers re-run only the focused command |
| Two agents edited the same file | File ownership plus separate worktrees |
| Two agents committed into one index | One branch/worktree per implementer |
| Commit used a local fake identity | Verify system `git config user.email` before commit |
| Bundle budget measured on a dev build | Explicit production env; regression marker test |
| "Done" docs described features that did not exist | Evidence rules; final reviewer verifies claims |
| Test mirrored the implementation and passed | Tests derive from required behavior, not the code |
| Empty-state test passed for the wrong reason | Assert rendered state or data attributes, not class names |
| Currency or locale copy violated the spec | Repo-wide guard test on user-facing strings |
| Migration edited after being applied | Never edit applied migrations; add the next numbered one |
| Reviewer accepted a test that could not fail | Reviewer asks "what behavior change would this catch?" |
| Local username or path committed in evidence | Portability guard test plus review |

## Controller checklist

Before dispatch:

- [ ] Plan and exact commit list approved, or per-commit approval scheduled.
- [ ] Git identity verified; branch/worktree assigned per implementer.
- [ ] Role -> exact model table recorded; every dispatch names its model.
- [ ] Brief names exact files, interfaces, required behavior, and tests.
- [ ] File ownership and runtime state are disjoint from any running agent.
- [ ] Rulings for known ambiguities are in the dispatch.

Before task completion:

- [ ] Spec compliance PASS and quality approved.
- [ ] Focused tests re-run from the committed tree; evidence not self-reported.
- [ ] Critical and Important fixed, or parked with the required ruling.
- [ ] Commit SHA, branch, and ledger updated.

Before milestone completion:

- [ ] Full suite green from the committed tree.
- [ ] Final review clean or residuals ruled on.
- [ ] `IMPROVEMENTS.md` contains every deferred minor and every risk.
- [ ] Durable lessons recorded in the project `AGENTS.md`.
- [ ] Rulings reported to the owner.
