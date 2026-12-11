# テンプレートを増やす手順

1. `agents/skills/issue-rules/templates/<kind>.md`: 新規作成する。frontmatter は既存テンプレと同一キーにし、`template-type` にその kind のリテラルを入れる（interface 条項）。
2. `agents/skills/issue-rules/templates/<kind>.md`: base（`issue.md`）の全セクションを意図的複製として含め、kind 固有セクションを追加する（Templates item 2）。fallback 文言は Fixed wording 原則に従う。
3. `agents/skills/issue-rules/SKILL.md`: kind 表に kind / テンプレ / covers の行を追加する（Templates item 3）。
4. `agents/skills/issue-rules/templates/issue.md` と `templates/<kind>.md`: `## ` 見出しの双方向比較で base との同期を確認する（Templates item 6）。差分があれば、意図的な追加か脱落かを両方向で判定して修正する。
5. `agents/skills/create-issue/SKILL.md`: dispatch に kind 行を追加する（Templates item 5）。
6. `agents/skills/create-issue-<kind>/SKILL.md`: kind 固有の記入と check の手順が必要な場合のみ新規作成する。骨格は `create-issue-dev` / `create-issue-research` を写す（Load → Confirm the kind → Run the common pipeline → 差分記入 → Check and deliver）。

手順中の rules 参照は item 番号での参照にとどめ、定義の再記述は行わない（contract item 3）。

## テンプレを変えた後の entry 側

上の手順で base か既存 kind のテンプレのセクションや frontmatter キーを変えた場合、既存 entry は旧構造のまま残る。新規 kind を追加しただけでは既存 entry はずれない（kind の割当は作成時の行為であり、既存 entry の `template-type` は変わらない）。テンプレの構造を変えたら、同ディレクトリの `sync_entries.md` の scan を走らせ、挿入のみで寄せる。削除、改名、値のマッピングは entry 側の別の判断としてユーザーに尋ねる。

## コマンドで実施する場合

`agents/skills/issue-rules/templates/` への作業は issue の consumer 作業ではないため rules の自動ロードは走らない。この doc を読んだエージェントが実施する場合、以下のコマンドを使い、判定を要する箇所（kind の covers 文言、kind 固有セクション、fallback 文言）では必ずユーザーに確認を取る。ブロック番号は上の手順の番号と対応する。リポジトリルートから実行する。

### 開始前

```bash
T=agents/skills/issue-rules/templates
S=agents/skills/issue-rules/SKILL.md
ls "$T"
```

`$T` は rules の `templates/` を、`$S` は rules 本体を指す。`issue.md` 以外のファイル名が既存 kind。

### 手順 2（下準備）

```bash
grep '^## ' "$T/issue.md"
```

複製対象となる base の全セクション一覧。

### 手順 2（作成。コピー後の編集が判断作業）

```bash
cp "$T/issue.md" "$T/<kind>.md"
```

その後、frontmatter に `template-type: <kind>` の行を追加し（手順 1）、kind 固有セクションを記入する。

### 手順 4（同期検査）

```bash
diff <(grep '^## ' "$T/issue.md") <(grep '^## ' "$T/<kind>.md")
```

追加（`>`）は kind 固有セクションのみ、脱落（`<`）は 0 行でなければならない。

### 追加検査: frontmatter キー統一（interface 条項の機械確認）

```bash
diff <(awk '/^---$/{n++} n==1' "$T/issue.md" | grep -E '^[a-z-]+:' | cut -d: -f1) \
     <(awk '/^---$/{n++} n==1' "$T/<kind>.md" | grep -E '^[a-z-]+:' | cut -d: -f1)
```

差分 0 行が合格。

### 追加検査: プレースホルダ残存（記入漏れ検知。値ではない）

```bash
grep -c '{{' "$T/<kind>.md"
```

### 手順 3、5、6 の編集後（参照貫通の確認）

```bash
grep -n '<kind>' "$S" agents/skills/create-issue/SKILL.md
```

SKILL.md への編集自体はコマンド化しない。

## チェック用プロンプト

変更後にエージェントへ検査させるための指示プロンプト。そのまま貼り付けて使用する。

```text
docs/add_new_template.md を読み、その検査コマンドのみを実施せよ。
ファイルの作成や編集は一切行ってはならない。変数 $T と $S はその doc の開始前ブロックで定義する。

対象: $T のうち issue.md を除く全ファイル（各派生テンプレ）。

各派生テンプレについて実施:
1. 見出し同期検査:
   diff <(grep '^## ' "$T/issue.md") <(grep '^## ' "$T/<file>")
   脱落（< 行）は即 defect。追加（> 行）は $S の kind 表の covers 文言に
   照らして意図の裏付けがあれば pass、なければ「判断要」として報告。
2. frontmatter キー統一検査（doc の該当コマンド）: 差分 0 行で pass。
3. プレースホルダ形状確認: grep -c '{{' の数を報告のみ（判定しない）。
4. 反映検査: 各 kind について
   grep -n '<kind>' "$S" agents/skills/create-issue/SKILL.md
   で kind 表と dispatch の双方に行が立っていることを確認。

報告形式: 1 テンプレ 1 検査で 1 行（pass / fail / 判断要 + 差分の要約）。
fail と判断要にはファイル名と該当行を添える。停止条件: $T か
$S が読めない場合はそこで停止し、欠落を報告する。
```
