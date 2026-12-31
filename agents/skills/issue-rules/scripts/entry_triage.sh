#!/usr/bin/env bash
# entry_triage.sh - status、Questions yaml、frontmatter request から
# entry を機械的に triage する。定義の正本は agents/skills/issue-rules/SKILL.md
# (Status / Questions / Fixed wording)。ready は rules 随一の導出 (open question ゼロ)。
# 実際に着手するかは request との一致で拾うエージェント側が決める (着手の権限 条項 5)。
#
# 使い方: scripts/entry_triage.sh <subcommand> [issues dir]   (既定: issues)
#   user-blocked     open かつ state open の question で kind が verification 以外を持つ → ユーザーの決定待ち
#   verify-pending   open かつ kind verification の open があり、ユーザー待ちがない      → 検証で閉じる作業
#   ready            open かつ state open の question がゼロ                            → rules の着手可能
#   awaiting-request ready だが request が置かれていない                                → dispatch する baton が無い
#   unpolished       ファイルに {{ }} placeholder が残る (テンプレ放置)                  → 磨きが必要
#   asks             open entry の request block (キューの中身)
set -euo pipefail

sub="${1:?subcommand: user-blocked | verify-pending | ready | awaiting-request | unpolished | asks}"
dir="${2:-issues}"
shopt -s nullglob
files=("$dir"/*.md)

is_open() { grep -q '^status: open' "$1"; }

unpolished() { grep -q '{{' "$1"; }

# Questions 節の yaml block を読み、state が open の question を kind で数える。
# stdout: "user_wait verify total"。kind が verification のものが verify、
# それ以外 (adjudication / acceptance / 判読不能) はユーザー側に数える。
q_counts() {
  awk '
    function val(s) { sub(/^[^:]+:[ \t]*/, "", s); sub(/[ \t]*#.*$/, "", s); gsub(/[ \t]+$/, "", s); return s }
    function emit() {
      if (state == "open") {
        tot++
        if (kind == "verification") ver++
        else                        ua++
      }
    }
    /^## Questions/ { inq = 1; next }
    /^## /          { inq = 0 }
    inq {
      t = $0; sub(/^[ \t]+/, "", t)
      if (t ~ /^#/ || t ~ /^```/) next
      if (t ~ /^- /) { if (started) emit(); kind = ""; state = ""; started = 1 }
      else if (started) {
        if      (t ~ /^kind:/)  kind  = val(t)
        else if (t ~ /^state:/) state = val(t)
      }
    }
    END { if (started) emit(); printf "%d %d %d\n", ua, ver, tot }
  ' "$1"
}

# request: null / 空 / placeholder は baton 無し。
# `request:` の直後に行頭インデントの field が続く、またはインライン値があれば baton 有り。
request_set() {
  awk '
    /^request:/ {
      rest = $0; sub(/^request:[ \t]*/, "", rest)
      if (rest == "null" || rest ~ /^\{\{/) next
      if (rest == "") { getline nx; if (nx ~ /^[ \t]+[^ \t]/) found = 1 }
      else found = 1
    }
    END { exit !found }
  ' "$1"
}

counts() { q_counts "$1"; }

case "$sub" in
  user-blocked)
    for f in "${files[@]}"; do
      is_open "$f" || continue
      read -r ua _ _ < <(counts "$f")
      [ "$ua" -gt 0 ] && echo "$f"
    done ;;
  verify-pending)
    for f in "${files[@]}"; do
      is_open "$f" || continue
      read -r ua ver _ < <(counts "$f")
      [ "$ver" -gt 0 ] && [ "$ua" -eq 0 ] && echo "$f"
    done ;;
  ready)
    for f in "${files[@]}"; do
      is_open "$f" || continue
      read -r _ _ tot < <(counts "$f")
      [ "$tot" -eq 0 ] && echo "$f"
    done ;;
  awaiting-request)
    for f in "${files[@]}"; do
      is_open "$f" || continue
      read -r _ _ tot < <(counts "$f")
      [ "$tot" -eq 0 ] && ! request_set "$f" && echo "$f"
    done ;;
  unpolished)
    for f in "${files[@]}"; do
      unpolished "$f" && echo "$f"
    done ;;
  asks)
    for f in "${files[@]}"; do
      is_open "$f" || continue
      request_set "$f" || continue
      awk '/^request:/{r=1; print FILENAME": "$0; next} /^[^ \t]/{r=0} r' "$f"
    done ;;
  *)
    echo "unknown subcommand: $sub" >&2; exit 2 ;;
esac
