#!/usr/bin/env bash
# mep Phase 0 measurements (skill `mep`). Read-only: never fetches, writes, or calls gh / npm publish.
# The skill runs `git fetch origin` first. Output: key=value lines.
# Branches: source main, target main (scope vs origin/main); no SemVer bump, no tags, version SoT package.json fixed 0.0.0.
# Exit codes: 0 = continue, 10 = NO-OP, 20 = blocked (see outcome_reason).
# Usage: mep-scope.sh [--source <branch>] [--resume]
set -u -o pipefail

remote=origin
source_branch=main
target_branch=main
resume=false

emit() { printf '%s=%s\n' "$1" "$2"; }
finish() {
    emit outcome_hint "$1"
    if [ -n "$2" ]; then emit outcome_reason "$2"; fi
    exit "$3"
}
# count_into <var> <reason> <range>: sets <var> to `git rev-list --count <range>`; blocks on error or non-number.
count_into() {
    local out
    out=$(git rev-list --count "$3") || finish BLOCKED "git_error:$2" 20
    case "$out" in ''|*[!0-9]*) finish BLOCKED "git_error:$2" 20 ;; esac
    printf -v "$1" '%s' "$out"
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --source)
            { [ "$#" -ge 2 ] && [ -n "$2" ]; } || finish BLOCKED usage:source_needs_branch 20
            source_branch=$2
            shift 2
            ;;
        --resume)
            resume=true
            shift
            ;;
        *)
            echo "usage: $0 [--source <branch>] [--resume]" >&2
            finish BLOCKED "usage:unknown_argument:$1" 20
            ;;
    esac
done

top=$(git rev-parse --show-toplevel 2>/dev/null) || finish BLOCKED not_a_git_repository 20
[ -n "$top" ] || finish BLOCKED not_a_git_repository 20
cd "$top" || finish BLOCKED git_error:cd_toplevel 20
emit resume_mode "$resume"

src="$remote/$source_branch"
tgt="$remote/$target_branch"

# 0.1 Branch.
current_branch=$(git branch --show-current) || finish BLOCKED git_error:branch_show_current 20
emit current_branch "${current_branch:-DETACHED}"
head=$(git rev-parse --short HEAD) || finish BLOCKED git_error:rev_parse_head 20
emit head "$head"

# 0.2 Working tree. a-la-nantaise RUN_OWNED on resume: .work/mep/* (gitignored).
status_lines=$(git status --porcelain) || finish BLOCKED git_error:status 20
blocking_files=0
if [ -z "$status_lines" ]; then
    emit working_tree clean
else
    emit working_tree dirty
    while IFS= read -r line; do
        xy=${line:0:2}
        path=${line:3}
        case "$xy" in *R*|*C*) path=${path##* -> } ;; esac
        emit working_tree_file "$xy $path"
        if [ "$resume" = true ]; then
            case "$path" in
                .work/mep/*) continue ;;
            esac
        fi
        blocking_files=$((blocking_files + 1))
    done <<EOF_STATUS
$status_lines
EOF_STATUS
fi
emit working_tree_blocking_files "$blocking_files"

for ref in "$src" "$tgt"; do
    git rev-parse --verify -q "$ref^{commit}" >/dev/null || finish BLOCKED "missing_ref:$ref" 20
done

# 0.2b SOURCE_SYNC_STATE (HEAD <-> origin/main).
count_into behind rev_list_behind "HEAD..$src"
count_into ahead rev_list_ahead "$src..HEAD"
if [ "$ahead" -eq 0 ] && [ "$behind" -eq 0 ]; then
    state=SYNCED
elif [ "$behind" -eq 0 ]; then
    state=AHEAD_LOCAL
elif [ "$ahead" -eq 0 ]; then
    state=BEHIND_REMOTE
else
    state=DIVERGED
fi
emit source_sync_state "$state"
emit ahead "$ahead"
emit behind "$behind"

# 0.3 Scope = origin/main -> HEAD, breakdown, package version (informational; no SemVer bump).
merge_base=$(git merge-base "$tgt" HEAD) || finish BLOCKED "git_error:merge_base" 20
[ -n "$merge_base" ] || finish BLOCKED "git_error:merge_base" 20
emit merge_base "$merge_base"
count_into total_scope rev_list_release_scope "$tgt..HEAD"
emit total_release_scope "$total_scope"
diff_names=$(git diff --name-only "$tgt...HEAD") || finish BLOCKED git_error:diff_release_scope 20
if [ -z "$diff_names" ]; then
    diff_files=0
else
    diff_files=$(printf '%s\n' "$diff_names" | wc -l | tr -d ' ')
fi
emit release_diff_files "$diff_files"
emit remote_source_commits "0"
emit local_ahead_commits "$ahead"
emit main_only_commits "0"
package_main=$(git show "$tgt:package.json") || finish BLOCKED git_error:show_package_json 20
versions=$(printf '%s\n' "$package_main" | sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p')
published_version=${versions%%$'\n'*}
[ -n "$published_version" ] || finish BLOCKED published_version_missing 20
emit published_version "$published_version"
emit latest_tag ""

# Outcome hint, in Phase 0 order: branch, dirty tree, sync state, then 0.4 NO-OP.
if [ "$current_branch" != "$source_branch" ]; then
    finish BLOCKED "wrong_branch:${current_branch:-DETACHED}" 20
fi
if [ "$blocking_files" -gt 0 ]; then
    finish BLOCKED preexisting_dirty 20
fi
case "$state" in
    BEHIND_REMOTE) finish BLOCKED source_behind_remote 20 ;;
    DIVERGED) finish BLOCKED source_diverged 20 ;;
esac
if [ "$total_scope" -eq 0 ] && [ "$diff_files" -eq 0 ]; then
    finish NO-OP "" 10
fi
finish CONTINUE "" 0