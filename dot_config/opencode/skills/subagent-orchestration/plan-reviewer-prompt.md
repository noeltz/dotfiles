# Plan Reviewer Prompt Template

Model: `[MODEL]` (informational; the controller sets it on the subagent tool).

Review this draft plan before execution. Do not write code or rewrite the plan; report only what would make it wrong or ambiguous.

## Inputs

- Plan: `[PLAN PATH]`
- Spec: `[SPEC PATH]`
- Project rules: `[AGENTS PATH]`
- Project type and risk profile: `[FROM THE ITERATION CONTRACT]`
- Real code the plan claims to consume: `[FILES OR DIRS]`

## Check

1. **Interface reality:** every function, table, route, and config key the plan calls exists with the same name and shape. List mismatches with plan line and real code.
2. **Formula fidelity:** compare each task against the spec; flag divergences.
3. **Data and schema fit:** constraints, precision, nullability, migrations.
4. **Transactions and security:** atomicity, access scoping, and the applicable subset of RBAC, CSRF, and secret handling.
5. **Test realism:** tests derive from required behavior, not the implementation; assertions that cannot work or cannot fail, order dependence, flaky concurrency, fixtures.
6. **Scope and order:** dependencies, shared files, runnable software after each step.
7. **Environment:** unavailable tools, owner-only evidence, false claims.

## Output

Ranked findings: `Plan section - what is wrong - why it changes execution - concrete fix`.

Include a short clean list. If nothing important remains, say so. Do not modify files.
