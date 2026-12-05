---
name: bpvf-challenge
description: Use for L2/L3 BPVF changes, or when verification looks too easy, to challenge claims with negative/adversarial cases, independent oracles, and risk-appropriate formal/property/mutation checks.
---

# BPVF Challenge

Assume the change is wrong until the real artifact proves otherwise. "It passes" is not enough.

## Challenge the claim

- **Oracle:** does the test/check actually prove the claim, or just the implementation shape? A test you wrote may be tautological.
- **Surface:** was the real surface exercised (UI/API/DB/runtime), not a mock/proxy?
- **Candidate:** does evidence belong to this exact commit/tree/working tree?
- **Scope:** did unrelated files/behaviour change? (`git diff --stat`, scope guard).

## L2/L3 attacks (pick relevant)

- Negative/invalid/missing/stale/forged input
- Unauthorized/cross-tenant access
- Duplicate/retry/replay/idempotency
- Concurrency/state transitions
- Boundary and failure paths
- Regression on protected behaviour

## Stronger verification when warranted

Use existing project tools, not new platforms:

- **Property tests** (`test:properties` / fast-check) for invariants over many inputs.
- **Mutation** (`test:mutation`) when oracle strength matters.
- **Formal/model checks** (`test:bend`, `test:lean`, `test:tla`) for state machines, money/inventory/auth invariants, concurrency, parsers/unsafe logic.
- **Adversarial browser/API exploration** (Playwright/Bombadil/security suites) for real workflows.

A finding counts when a run shows it. A fix claim counts when a rerun shows the failure is gone and protected behaviour still holds.

## Stop/block conditions

Report `BLOCKED` / release-blocked (do not "work around") when:
- required oracle/environment unavailable
- only way to pass is weakening requirement/test/policy
- critical baseline failure exists (security/auth/tenant/money/data integrity/destructive ops)
- migration/destructive/prod action lacks authorization
- risk of unrelated tenant/user/production impact

## Output

Add to evidence:

```text
Challenge
- Oracle checked: <independent?>
- Attacks run: <cases>
- Findings: <none | finding + command/output>
- Stronger checks: <property/mutation/formal/e2e> -> <result>
- Verdict: confidence high|medium|low + reason
```
