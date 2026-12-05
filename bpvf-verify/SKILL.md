---
name: bpvf-verify
description: Use after implementing a BPVF-tracked change to map checks to claims, run real-surface verification, and report evidence tied to the exact candidate fingerprint.
---

# BPVF Verify

Verify the real claim against the real candidate. No proxy passes.

## 1. Lock candidate

- Run `bash <bpvf-skill-dir>/scripts/bpvf-candidate.sh` before and after verification.
- A check is valid only for the candidate fingerprint it was run against. If any file changes, rerun affected checks.

## 2. Map claims to checks

| Claim / protected behaviour | Mechanism | Exact command / CI job | Candidate fingerprint | Evidence |
|---|---|---|---|---|
| <claim> | unit/contract/API/UI/e2e/formal/manual | <command> | <fingerprint> | <log/artifact> |

Pick smallest sufficient set by risk:
- L1: relevant focused check.
- L2: acceptance + regression + meaningful negative case.
- L3: L2 + negative/failure/replay/idempotency/concurrency as relevant + independent oracle/review + recovery evidence for migrations/destructive ops.

## 3. Run real-surface checks

- UI claim -> browser/E2E/actual UI path.
- API claim -> API/integration test.
- DB claim -> isolated DB-safe execution, not SQL-looking-right.
- Migration claim -> ordering/existing data/rollback-forward-fix evidence; never production/shared DB.

Outcomes (exact):
`PASS | FAIL | BLOCKED | NOT-RUN | BASELINE-FAIL | WAIVED`

`BLOCKED/NOT-RUN/WAIVED/BASELINE-FAIL` are not PASS.

## 4. Frame30 commands (choose relevant)

```bash
# identity/scope
bash <bpvf-skill-dir>/scripts/bpvf-candidate.sh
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

# evidence / release gates
bun run sdlc:evidence
bun run gates
bun run gates:release
```

CircleCI is CI authority. Do not claim a pass for a different candidate.

## 5. Report

```text
BPVF Evidence
- Level: L1|L2|L3
- Reference/baseline: <id/status/unknown>
- Candidate: <commit> <tree> <fingerprint> <clean|dirty>
- Claim: <outcome>
- Checks:
  - <command/job> @ <fingerprint> -> PASS|FAIL|BLOCKED|NOT-RUN|BASELINE-FAIL|WAIVED | <evidence>
- Protected behaviour: <checked>
- Not run/blocked: <what + why>
- Risks/unknowns: <remaining>
- Decision: qualified for scope | needs independent review | release-blocked
```
