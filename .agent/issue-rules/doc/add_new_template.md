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

## コマンドで実施する場合

`templates/` への作業は issue の consumer 作業ではないため rules の自動ロードは走らない。この doc を読んだエージェントが実施する場合、以下の順でコマンドを使い、判定を要する箇所（kind の covers 文言・kind 固有セクションと fallback 文言）では必ずユーザーに確認を取る。

1. 現状の kind 一覧の確認（step 1 前）:
   `ls templates/` — `issue.md` 以外のファイル名が既存 kind
2. 複製対象の確定（step 2 の下準備）:
   `grep '^## ' templates/issue.md` — base の全セクション一覧
3. 新規テンプレの作成（step 2 の実体。コピー後の編集が判断作業）:
   `cp templates/issue.md templates/<kind>.md` — その後 frontmatter に `template-type: <kind>` の行追加と kind 固有セクションの記入
4. 見出しの同期検査（step 4 そのもの）:
   `diff <(grep '^## ' templates/issue.md) <(grep '^## ' templates/<kind>.md)`
   — 追加（`>`）は kind 固有セクションのみ、脱落（`<`）は 0 行でなければならない
5. frontmatter キー統一の検査（interface 条項の機械確認）:
   `diff <(awk '/^---$/{n++} n==1' templates/issue.md | grep -E '^[a-z-]+:' | cut -d: -f1) <(awk '/^---$/{n++} n==1' templates/<kind>.md | grep -E '^[a-z-]+:' | cut -d: -f1)`
   — 差分 0 行が合格
6. プレースホルダの残存確認（記入漏れ検知。値ではない）:
   `grep -c '{{' templates/<kind>.md`
7. テキスト編集（step 3・5・6 の SKILL.md 編集）はコマンド化しない。編集後に参照が通ったか確認する:
   `grep -n '<kind>' SKILL.md ../create-issue/SKILL.md`
