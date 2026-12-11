# Scoped Re-Review Prompt Template

Model: `[MODEL]` (informational; the controller sets it on the subagent tool).

Scoped re-review of the fix for Task [N]. Verify only the findings below; do not broaden into a new task review.

## Findings

1. [Finding, expected behavior, file:line if known.]
2. [Finding ...]

## Inputs

- Fix diff: `[FIX DIFF PATH]` (previous reviewed head `[PREV]`, fix head `[HEAD]`)
- Review worktree: `[WORKTREE PATH]` at fix head `[HEAD]`
- Report: `[REPORT PATH]`

Re-run the exact focused test command from the fix head, or confirm the controller ran it. Do not re-run the full suite.

## Output

For each finding: `ADDRESSED` or `NOT ADDRESSED`, with `file:line` evidence.

New breakage in the fix diff: none, or a list with severity.

Verdict: all findings addressed, or fixes required.
