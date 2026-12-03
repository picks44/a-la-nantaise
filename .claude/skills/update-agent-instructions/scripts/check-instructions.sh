#!/usr/bin/env bash
# Read-only metrics for agent instructions. Exit 0 = ok, 1 = violations, 2 = blocked.
set -u -o pipefail
root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "BLOCKED not_a_git_repository" >&2; exit 2; }
cd "$root" || exit 2
emit() { printf '%s=%s\n' "$@"; }
violations=0
warn() { echo "VIOLATION: $*" >&2; violations=$((violations + 1)); }
max_lines=${MAX_AGENTS_LINES:-200}; max_words=${MAX_AGENTS_WORDS:-1200}

if [[ -f AGENTS.md ]]; then
    al=$(wc -l < AGENTS.md | tr -d ' '); aw=$(wc -w < AGENTS.md | tr -d ' ')
    emit agents_md_lines "$al"; emit agents_md_words "$aw"
    [[ "$al" -le "$max_lines" ]] || warn "AGENTS.md lines=$al (max $max_lines)"
    [[ "$aw" -le "$max_words" ]] || warn "AGENTS.md words=$aw (max $max_words)"
    grep -qi 'cursor' AGENTS.md && emit agents_md_mentions_cursor yes
else
    warn "AGENTS.md missing"
fi
if [[ -f CLAUDE.md ]]; then
    grep -qx '@AGENTS.md' CLAUDE.md || warn "CLAUDE.md does not import @AGENTS.md"
fi

for skill_dir in .claude/skills/*/; do
    [[ -d "$skill_dir" ]] || continue
    name=$(basename "$skill_dir"); skill_md="${skill_dir}SKILL.md"
    if [[ ! -f "$skill_md" ]]; then
        if [[ "$name" == update-agent-instructions ]] && [[ -d "${skill_dir}scripts" ]]; then
            continue
        fi
        warn "missing $skill_md"
        continue
    fi
    fm=$(awk 'NR==1{next} /^---$/{exit} {print}' "$skill_md")
    lines=$(wc -l < "$skill_md" | tr -d ' '); words=$(wc -w < "$skill_md" | tr -d ' ')
    emit "skill_${name}_lines" "$lines"; emit "skill_${name}_words" "$words"
    fm_name=$(awk '/^name:/{sub(/^name:[[:space:]]*/,""); gsub(/["\047]/,""); print; exit}' <<<"$fm")
    [[ "$fm_name" == "$name" ]] || warn "$name frontmatter name=$fm_name"
    if grep -q '^disable-model-invocation: *true' <<<"$fm"; then
        grep -qx 'Run this procedure only when the user explicitly asks for it.' "$skill_md" || warn "$name missing procedure guard line"
        grep -q '^## Critical rules' "$skill_md" || warn "$name missing ## Critical rules"
        [[ "$lines" -le 250 ]] || emit "skill_${name}_over_250_lines" "$lines"
    else
        [[ "$lines" -le 500 ]] || warn "$name domain lines=$lines (max 500)"
        first=$(awk '/^---$/{c++;next} c>=2 && /^## /{print;exit}' "$skill_md")
        [[ "$first" == "## Critical rules" ]] || warn "$name first section is not ## Critical rules"
        cr=$(awk '/^## Critical rules$/{on=1;next} /^## /{on=0} on && /^- /{c++} END{print c+0}' "$skill_md")
        [[ "$cr" -le 12 ]] || warn "$name Critical rules bullets=$cr (max 12)"
        grep -q '^## Files in scope' "$skill_md" || warn "$name missing ## Files in scope"
        grep -q '^## Related skills' "$skill_md" || warn "$name missing ## Related skills"
    fi
    while IFS= read -r glob; do
        [[ -z "$glob" ]] && continue
        matched=""
        sub=$(git config -f .gitmodules --get-regexp '^submodule\..*\.path$' 2>/dev/null | awk '{print $2}' | while read -r sp; do [[ "$glob" == "$sp"/* ]] && { echo "$sp"; break; }; done)
        if [[ -n "$sub" ]]; then
            [[ -d "$sub" ]] && matched=submodule
        else
            for g in $(eval "echo ${glob//\*/\\*}" 2>/dev/null || echo "$glob"); do
                g=${g//\\/}
                if [[ "$g" == *'*'* || "$g" == *'?'* || "$g" == *'['* ]]; then
                    matched=$(git ls-files -- ":(glob)$g" 2>/dev/null | head -1)
                else
                    matched=$(git ls-files -- "$g" 2>/dev/null | head -1)
                fi
                [ -n "$matched" ] && break
            done
        fi
        [ -n "$matched" ] || warn "$name dead glob: $glob"
    done < <(awk '/^paths:/{p=1;next} p && /^  - /{gsub(/^  - /,""); gsub(/["\047]/,""); print; next} p && /^[^ ]/{p=0}' <<<"$fm")
    for f in "$skill_dir"references/* "$skill_dir"scripts/*; do
        [[ -e "$f" ]] || continue
        rel=${f#"$skill_dir"}
        grep -qF "$rel" "$skill_md" || warn "$name orphan file: $rel"
        [[ "$f" == *.md ]] && [[ "$(tail -n 1 "$f")" == '#'* ]] && warn "$name truncated reference: $rel"
    done
done

if [[ -f AGENTS.md ]]; then
    while IFS='|' read -r _ sk _ paths _; do
        sk=$(printf '%s' "$sk" | tr -d '` ')
        [[ -f ".claude/skills/$sk/SKILL.md" ]] || { warn "Skills index row without skill: $sk"; continue; }
        fm=$(awk 'NR==1{next} /^---$/{exit} {print}' ".claude/skills/$sk/SKILL.md")
        plist=$(awk '/^paths:/{p=1;next} p && /^  - /{gsub(/^  - /,""); gsub(/["\047]/,""); print; next} p && /^[^ ]/{p=0}' <<<"$fm")
        while IFS= read -r p; do
            [[ -z "$p" ]] && continue
            grep -qxF -- "$p" <<<"$plist" || warn "Skills index path not in $sk paths: $p"
        done < <(grep -o '`[^`]*`' <<<"$paths" | tr -d '`')
    done < <(awk '/^## ([0-9]+\. )?Skills index/{f=1;next} /^## /{f=0} f && /^\| `/' AGENTS.md)
fi

emit violations "$violations"
[[ "$violations" -eq 0 ]] && exit 0 || exit 1
