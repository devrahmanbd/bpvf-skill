#!/usr/bin/env bash
set -euo pipefail

repo_root=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [[ -z "$repo_root" ]]; then
  echo "BPVF candidate: not a git repository" >&2
  exit 1
fi
cd "$repo_root"

branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "UNKNOWN")
head=$(git rev-parse HEAD 2>/dev/null || echo "UNKNOWN")
tree=$(git rev-parse HEAD^{tree} 2>/dev/null || echo "UNKNOWN")
status=$(git status --porcelain)
changed_count=$(printf '%s\n' "$status" | sed '/^$/d' | wc -l | tr -d ' ')

echo "BPVF CANDIDATE"
echo "repo: $repo_root"
echo "branch: $branch"
echo "head_commit: $head"
echo "head_tree: $tree"
echo "working_tree_clean: $([[ -z "$status" ]] && echo yes || echo no)"
echo "changed_files: $changed_count"
if [[ -n "$status" ]]; then
  echo "status:"
  printf '%s\n' "$status"
fi

if [[ -f .output/DEPLOYED_SHA ]]; then
  echo "deployed_sha_marker: $(tr -d '\n' < .output/DEPLOYED_SHA)"
else
  echo "deployed_sha_marker: none"
fi

echo "note: DEPLOYED_SHA is not proof of current production; verify actual deployment target."
