#!/usr/bin/env bash
set -euo pipefail

out="${1:-BPVF-EVIDENCE.md}"
if [[ -e "$out" ]]; then
  echo "Refusing to overwrite existing file: $out" >&2
  exit 2
fi

candidate_head=$(git rev-parse HEAD 2>/dev/null || echo "UNKNOWN")
candidate_tree=$(git rev-parse HEAD^{tree} 2>/dev/null || echo "UNKNOWN")
branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "UNKNOWN")
ts=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

cat > "$out" <<EOF
# BPVF Evidence Record

- Created (UTC): $ts
- Level: L1|L2|L3
- Reference/baseline: <id + PROPOSED|OBSERVED|VERIFIED|ACCEPTED | UNKNOWN>
- Candidate branch: $branch
- Candidate commit: $candidate_head
- Candidate tree: $candidate_tree
- Working tree: <clean | dirty; list changed files>
- Scope: <files/areas changed>

## Claim

- User outcome: <one sentence>
- Acceptance criteria:
  - [ ] <observable fact>
- Protected behaviour / invariants:
  - [ ] <must remain true>

## Verification

| Check / command | Result (PASS/FAIL/BLOCKED/NOT-RUN/BASELINE-FAIL/WAIVED) | Evidence |
|---|---|---|
| <command or CI job> | <result> | <log/artifact/link/notes> |

## Baseline failures / exclusions

- <none | failure + baseline evidence + relevance + review>

## Not run / blocked

- <none | what + why>

## Risks / unknowns

- <remaining risk>

## Decision

- <qualified for scope | needs independent review | release-blocked>
EOF

echo "Wrote $out"
