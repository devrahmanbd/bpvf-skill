---
name: bpvf-verify
description: Use after implementing a BPVF-tracked change to run relevant checks, map evidence to the exact candidate, and report honest PASS/FAIL/BLOCKED/NOT-RUN results.
---

# BPVF Verify

Verify the real claim against the real candidate. Do not report green by implication.

## 1. Lock candidate identity

- Re-run `bpvf/scripts/bpvf-candidate.sh` (or git rev-parse/status). 
- If code changed after a check ran, that check is stale for the new candidate.
- Record: commit/tree/dirty working tree + changed files.

## 2. Map checks to claims

For each acceptance criterion and protected behaviour, pick an existing mechanism:

| Claim | Mechanism | Command / CI job | Evidence |
|---|---|---|---|
| <claim> | unit/contract/e2e/manual/CI/formal | <exact command> | <log/artifact> |

Use the smallest sufficient set by risk level.

## 3. Run and record

- Run new-behaviour checks first, then relevant regressions.
- Verify the actual surface: UI behaviour -> browser/E2E; API -> API/integration; DB/migration -> isolated DB-safe check (not SQL inspection alone).
- For L2/L3 add negative/failure cases. For L3 add adversarial/replay/idempotency/concurrency/recovery checks as relevant.

Outcomes (use exactly):
- `PASS` ran and passed
- `FAIL` ran and failed
- `BLOCKED` could not run (missing env/oracle/tool/access)
- `NOT-RUN` not attempted
- `BASELINE-FAIL` failed before change, evidenced and irrelevant
- `WAIVED` explicitly authorized

Never convert BLOCKED/NOT-RUN/WAIVED/BASELINE-FAIL to PASS.

## 4. Frame30 commands (pick relevant)

```bash
# identity/scope
git rev-parse HEAD && git rev-parse HEAD^{tree}
bun run gate:scope
bun run gate:drift

# static/logic
bun run lint
bun run typecheck
bun run test
bun run test:contracts
bun run test:properties
bun run test:dies
bun run test:features

# formal/mutation when justified
bun run test:bend
bun run test:lean
bun run test:tla
bun run test:mutation

# UI/e2e (skipped mandatory = BLOCKED)
bun run e2e:critical
bun run e2e:security
bun run e2e

# evidence
bun run sdlc:evidence
```

## 5. Report

```text
BPVF Evidence
- Level: L1|L2|L3
- Reference/baseline: <id/status/unknown>
- Candidate: <commit> <tree> <clean|dirty>
- Claim: <outcome>
- Checks:
  - <command/job> -> PASS|FAIL|BLOCKED|NOT-RUN|BASELINE-FAIL|WAIVED | <evidence>
- Protected behaviour: <checked>
- Not run/blocked: <what + why>
- Risks/unknowns: <remaining>
- Decision: qualified for scope | needs review | release-blocked
```

If any mandatory check is FAIL/BLOCKED for an L3 invariant, decision is release-blocked.
