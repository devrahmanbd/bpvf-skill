---
name: bpvf-challenge
description: Use for L2/L3 BPVF changes or shaky claims to adversarially test the implementation and its oracles. A finding counts only when a run proves it.
---

# BPVF Challenge

Assume the change is wrong until the real candidate proves it. Challenge the claim, not just the code.

## 1. Challenge the oracle

- Does the check prove the user-visible/system claim, or only an implementation detail?
- Would it fail for the bug this change is meant to prevent? If not, strengthen the oracle.
- Is evidence tied to the current candidate fingerprint? If files changed, rerun.
- For L2/L3, use an independent oracle where practical (different test angle, real runtime path, property, manual repro, review).

## 2. Attack the change (pick by risk)

- Negative/invalid/missing/stale/forged input
- Unauthorized/cross-tenant access
- Duplicate/retry/replay/idempotency
- Concurrency/race/state transition
- Migration/rollback/partial failure
- Blast radius: what else depends on this assumption? prove by running code

## 3. Stronger checks (use existing tools)

- Property tests (`test:properties` / fast-check) for invariants.
- Mutation (`test:mutation`) for oracle strength.
- Formal/model checks (`test:bend`, `test:lean`, `test:tla`) for state/money/auth/concurrency/parsers.
- Browser/API/security exploration (`e2e:*`, Bombadil/security suites) for real workflows.

## 4. Report findings

```text
Challenge
- Candidate: <fingerprint>
- Oracle check: <what proves the claim / weakness>
- Attacks run:
  - <attack> -> <command> -> <result/evidence>
- Findings: <none | finding + repro/output>
- Verdict: high|medium|low confidence
- Decision: qualified for scope | needs review | release-blocked
```

A "finding" needs a run/output. A "fixed" claim needs a rerun on the current candidate.
