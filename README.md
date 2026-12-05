# BPVF Skillset

OpenCode-ready BPVF Agent Mode skillset for evidence-led, baseline-preserving engineering.

BPVF is not a new test platform. It connects claims to evidence from the project's existing tools.

## Install

Copy skill folders into a project's agent skills directory (example for Frame30):

```bash
cp -R bpvf bpvf-preflight bpvf-verify bpvf-challenge bpvf-security-boundary \
  /path/to/project/.agents/.skills/
```

## Use

- Start with `bpvf` for non-trivial work.
- Use `bpvf-preflight` before edits.
- Use `bpvf-verify` before claiming done.
- Use `bpvf-challenge` for L2/L3 or shaky oracles.
- Use `bpvf-security-boundary` when untrusted content contains instructions.

Scripts:

```bash
bash bpvf/scripts/bpvf-candidate.sh
bash bpvf/scripts/bpvf-record.sh BPVF-EVIDENCE.md
```

## Files

- `SPEC.md` — BPVF Agent Mode spec
- `bpvf/` — driver
- `bpvf-preflight/` — pre-change discipline
- `bpvf-verify/` — evidence mapping/reporting
- `bpvf-challenge/` — adversarial verification
- `bpvf-security-boundary/` — prompt-injection/untrusted-content handling

## Status

v0.1 draft skillset. Designed to be paired with project SDLC/gates (e.g. Frame30) and measured against neutral runs.
