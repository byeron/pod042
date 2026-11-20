# テンプレートを増やす手順

1. `templates/<kind>.md`: 新規作成する。frontmatter は既存テンプレと同一キーにし、`template-type` にその kind のリテラルを入れる（interface 条項）。
2. `templates/<kind>.md`: base（`issue.md`）の全セクションを意図的複製として含め、kind 固有セクションを追加する（Templates item 2）。fallback 文言は Fixed wording 原則に従う。
3. `issue-rules/SKILL.md`: kind 表に kind / テンプレ / covers の行を追加する（Templates item 3）。
4. `templates/issue.md` と `templates/<kind>.md`: `## ` 見出しの双方向比較で base との同期を確認する（Templates item 6）。例:
   `diff <(grep '^## ' templates/issue.md) <(grep '^## ' templates/<kind>.md)`
   （差分があれば、意図的な追加か脱落かを両方向で判定して修正する）
5. `create-issue/SKILL.md`: dispatch に kind 行を追加する（Templates item 5）。
6. `create-issue-<kind>/SKILL.md`: kind 固有の記入・check 手順が必要な場合のみ新規作成する。骨格は `create-issue-dev` / `create-issue-research` を写す（Load → Confirm the kind → Run the common pipeline → 差分記入 → Check and deliver）。

手順中の rules 参照は item 番号での参照にとどめ、定義の再記述は行わない（contract item 3）。
