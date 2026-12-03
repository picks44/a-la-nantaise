#!/usr/bin/env bash
# Read-only non-loss check between instruction corpora. Usage: BASE_REF=<ref> bash non-loss.sh
set -u -o pipefail
base=${BASE_REF:?usage: BASE_REF=<ref> bash non-loss.sh}
root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "BLOCKED not_a_git_repository" >&2; exit 2; }
cd "$root" || exit 2
git rev-parse --verify -q "$base^{commit}" >/dev/null || { echo "BLOCKED unknown_ref:$base" >&2; exit 2; }
old=$(git ls-tree -r --name-only "$base" -- .cursor/rules .cursor/commands .cursorrules .claude AGENTS.md CLAUDE.md \
      | while IFS= read -r f; do git show "$base:$f"; printf '\n'; done)
new=$(find AGENTS.md CLAUDE.md .claude -type f 2>/dev/null -exec cat {} +)
tokens=0; bullets=0
while IFS= read -r t; do
    grep -qF -- "$t" <<<"$new" || { echo "MISSING_TOKEN $t"; tokens=$((tokens + 1)); }
done < <(grep -o '`[^`]\{3,80\}`' <<<"$old" | sort -u)
while IFS= read -r p; do
    grep -qF -- "$p" <<<"$new" || { echo "REVIEW_BULLET $p"; bullets=$((bullets + 1)); }
done < <(grep -E '^[[:space:]]*[-*] ' <<<"$old" | sed -E 's/^[[:space:]]*[-*] //' | awk 'length>=45' | cut -c1-45 | sort -u)
echo "missing_tokens=$tokens"
echo "review_bullets=$bullets"
[ "$tokens" -eq 0 ] && [ "$bullets" -eq 0 ] && exit 0 || exit 1
