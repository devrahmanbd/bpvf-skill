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
status=$(git status --porcelain=v1 --untracked-files=all)
changed_count=$(printf '%s\n' "$status" | sed '/^$/d' | wc -l | tr -d ' ')

# Fingerprint must change when tracked or untracked working-tree state changes.
fingerprint=$(python3 - <<'PY'
import hashlib, subprocess, sys, os
h = hashlib.sha256()
def add(label, b):
    h.update(label.encode()+b'\0'+str(len(b)).encode()+b'\0')
# HEAD + tree
for cmd,label in [(['git','rev-parse','HEAD'],'HEAD'),(['git','rev-parse','HEAD^{tree}'],'TREE')]:
    r=subprocess.run(cmd,capture_output=True)
    add(label,(r.stdout or b'').strip())
# status (includes untracked names)
r=subprocess.run(['git','status','--porcelain=v1','--untracked-files=all'],capture_output=True)
add('STATUS',r.stdout or b'')
# tracked diff (unstaged + staged)
for cmd,label in [(['git','diff'],'DIFF'),(['git','diff','--cached'],'DIFF_CACHED')]:
    r=subprocess.run(cmd,capture_output=True)
    add(label,r.stdout or b'')
# untracked file contents (NUL-safe)
r=subprocess.run(['git','ls-files','--others','--exclude-standard','-z'],capture_output=True)
names=[n for n in (r.stdout or b'').split(b'\0') if n]
for name in names:
    add('UNTRACKED_NAME',name)
    try:
        with open(name,'rb') as f: add('UNTRACKED_CONTENT',f.read())
    except Exception as e:
        add('UNTRACKED_ERROR',str(e).encode())
print(h.hexdigest())
PY
)

echo "BPVF CANDIDATE"
echo "repo: $repo_root"
echo "branch: $branch"
echo "head_commit: $head"
echo "head_tree: $tree"
echo "working_tree_clean: $([[ -z "$status" ]] && echo yes || echo no)"
echo "changed_files: $changed_count"
echo "candidate_fingerprint: $fingerprint"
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
echo "note: any file change after a check invalidates that check for this candidate."
