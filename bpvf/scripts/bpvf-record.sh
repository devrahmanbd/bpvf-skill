#!/usr/bin/env bash
set -euo pipefail

out="${1:-BPVF-EVIDENCE.md}"
if [[ -e "$out" ]]; then
  echo "Refusing to overwrite existing file: $out" >&2
  exit 2
fi

repo_root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$repo_root"
candidate_head=$(git rev-parse HEAD 2>/dev/null || echo "UNKNOWN")
candidate_tree=$(git rev-parse HEAD^{tree} 2>/dev/null || echo "UNKNOWN")
branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "UNKNOWN")
ts=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
fingerprint=$(bash "$(dirname "$0")/bpvf-candidate.sh" 2>/dev/null | awk -F': ' '/candidate_fingerprint/{print $2}' || echo "UNKNOWN")
status=$(git status --porcelain=v1 --untracked-files=all || true)

cat > "$out" <<EOF
# BPVF Evidence Record

- Created (UTC): $ts
- Level: L1|L2|L3
- Reference/baseline: <id + PROPOSED|OBSERVED|VERIFIED|ACCEPTED | UNKNOWN>
- Candidate branch: $branch
- Candidate commit: $candidate_head
- Candidate tree: $candidate_tree
- Candidate fingerprint: $fingerprint
- Working tree: $( [[ -z "$status" ]] && echo "clean" || echo "dirty" )

## Claim

- User outcome: <one sentence>
- Acceptance criteria:
  - [ ] <observable fact>
- Protected behaviour / invariants:
  - [ ] <must remain true>

## Verification

| Check / command | Candidate fingerprint | Result (PASS/FAIL/BLOCKED/NOT-RUN/BASELINE-FAIL/WAIVED) | Evidence |
|---|---|---|---|
| <command or CI job> | $fingerprint | <result> | <log/artifact/link/notes> |

## Baseline failures / exclusions

- <none | failure + baseline evidence + relevance + review>

## Not run / blocked

- <none | what + why>

## Risks / unknowns

- <remaining risk>

## Decision

- <qualified for scope | needs independent review | release-blocked>

## Working tree status at record creation

\`\`\`text
${status:-clean}
\`\`\`
EOF

echo "Wrote $out"
