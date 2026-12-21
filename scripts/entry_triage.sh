#!/usr/bin/env bash
# entry_triage.sh - 固定文言（status / user: 接頭 / Next: 接頭 / owner）から
# entry を機械的に triage する。定義の正本は agents/skills/issue-rules/SKILL.md の
# Fixed wording。「ready」は合成近似であり、最終的な着手可否の判断は
# 拾うエージェント側にある（ready の主張は格納しない設計）。
#
# 使い方: scripts/entry_triage.sh <subcommand> [issues dir]   (既定: issues)
#   user-blocked  open かつ Blocking Items 節に user: 行          → 私の判断待ち
#   verify-pending open かつ Blocking Items 節に user: 以外の未解決行 → 検証で閉じる作業
#   ready         open かつ Blocking Items 節に未解決行なし かつ Next: あり + owner 設定済み
#   unpolished    Next: 行がない entry（磨けば user 待ちが見える化される）
#   asks          各 entry の最後の Next: 行（キューの中身）
set -euo pipefail

sub="${1:?subcommand: user-blocked | verify-pending | ready | unpolished | asks}"
dir="${2:-issues}"
shopt -s nullglob
files=("$dir"/*.md)

is_open()       { grep -q '^status: open' "$1"; }
owner_set()     { grep -Eq '^owner: "[^"]' "$1"; }
next_line()     { grep 'Next: ' "$1" | tail -1; }
user_blocked()  { awk '/^## Blocking Items/{b=1;next} /^## /{b=0} b' "$1" | grep -q 'user: '; }
# Blocking Items 節の未解決行（`- ` 箇条書き。`- none` は解決済み扱い）
blocking_rows() { awk '/^## Blocking Items/{b=1;next} /^## /{b=0} b' "$1" \
                  | grep -E '^[[:space:]]*- ' | grep -vE '^[[:space:]]*- none[[:space:]]*$' | grep -q .; }

case "$sub" in
  user-blocked)
    for f in "${files[@]}"; do
      is_open "$f" && user_blocked "$f" && echo "$f"
    done ;;
  verify-pending)
    for f in "${files[@]}"; do
      is_open "$f" && blocking_rows "$f" && ! user_blocked "$f" && echo "$f"
    done ;;
  ready)
    for f in "${files[@]}"; do
      is_open "$f" || continue
      blocking_rows "$f" && continue
      next_line "$f" | grep -q . && owner_set "$f" && echo "$f"
    done ;;
  unpolished)
    for f in "${files[@]}"; do
      is_open "$f" || continue
      next_line "$f" | grep -q . || echo "$f"
    done ;;
  asks)
    for f in "${files[@]}"; do
      l=$(next_line "$f") && [ -n "$l" ] && echo "$f: $l"
    done ;;
  *)
    echo "unknown subcommand: $sub" >&2; exit 2 ;;
esac
