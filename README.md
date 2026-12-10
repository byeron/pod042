# issue-skills

リポジトリ内の `issues/` フォルダに Markdown ファイルとして issue を管理するためのスキル群。git も外部トラッカーも要求しない。

## 概要

issue の作成、更新、status 遷移、reopen、検証記録、分割、意味の磨き上げを、ファイル規則だけで運用するスキル 8 個。
入力は自然言語の依頼（「issue を作成して」等）で、出力は `issues/` に作られる番号付き Markdown entry（frontmatter とセクションを持つ）である。
定義の正本は `skills/issue-rules/SKILL.md` と `templates/` にあり、他のスキルは手順だけを持つ。
GitHub issue と Issue Tracker API など外部トラッカーを対象とする作業は本スコープ外。

## インストール

```bash
npx skills add byeron/issue-skills --skill '*'
```

## 使い方

issue の操作は、次のスキル表の役割分担で実行される。
kind は entry の分類で、値は dev / research / base の 3 種であり、定義は `issue-rules` の kind 表が正本である。

| スキル | 役割 | 詳細 |
|---|---|---|
| `issue-rules` | issue ファイルの規則を定義する | 定義の正本。フォルダ位置、kind 表、テンプレ 3 種、命名、frontmatter、Status、Parent link、Conversation thread、固定文言、Invariants を定める。単独では起動せず、他スキルが参照する |
| `issue-reviewer-persona` | レビュー用 persona を定義する | definitions-only registry。各 persona は lower-case slug 見出しで domain と character の 2 フィールドを持つ（character は entry の決め事に対して作用し、実装ではない）。単独では起動せず、レビュー用 lens を求めるスキルが読む。persona の追加、変更、削除はユーザー承認を要する別作業 |
| `create-issue` | issue の作成を行う | 入口。entry に kind を割当して対応する kind skill へ dispatch する。base kind は自前で作成 |
| `create-issue-dev` | dev kind の作成を行う | 検証系 4 セクション（スコープ表、検証コマンド、Before / After Fix）の記入と check を行う |
| `create-issue-research` | research kind の作成を行う | Conclusion セクションの記入と check を行う |
| `polish-issue` | open な entry の意味の磨き上げを行う | reviewer は entry の `owner`（担当を示すバトン）から選び、persona レビューで Goal と Problem と Acceptance Criteria の候補を出し、improvement table で根拠づけ適用する（根拠は entry 本文、ユーザー回答、この run が読んだ出典の 3 種）。参照 identifier のインライン定義と、Complexity criteria（サイネフィン）で組み立てる松竹梅の approach 提示を含む。証拠系セクションと checked AC は不変。純文章修正、構造修理、1 entry 内の複数課題（分割候補）は報告のみ。分割の実行は decomp-issue の領分 |
| `decomp-issue` | open な親の分割を行う | 独立着手できる子 entry 群へ分割する。mapping 表で網羅を担保し、create 手順を委譲し、子側に `parent` を記録する |
| `update-issue` | 既存 entry の更新を行う | status 遷移、reopen、stale マーカー、検証記録、blocking item 解決、作業単位の締めを扱う |

## ライフサイクル

entry の status は open、done、closed の 3 種のいずれかである。
status は done または closed へ遷移し、必要なら reopen を経つ。
status の意味と遷移規則の正本は `skills/issue-rules/SKILL.md` の Status 節であり、この節は案内である。
食い違えば rules が勝つ。

- 作成。create-issue が entry を作成し、初期 status は open である。
- 磨き上げ。polish-issue は open の entry の意味を精緻化し、会話スレッドにコメントを追記して `Next: ` 依頼で締め、`owner` でバトンを渡す。
- 分割。1 entry に課題が多すぎるときは、decomp-issue が open な親を子 entry 群へ分ける。子を持つ entry の done はユーザー決定のみで動く。
- 進行。進行は update-issue が進める。update も全ての作業単位を `Next: ` 依頼コメントで締める。blocking item の行頭に `user: ` がある行はユーザー判断を待っていることを示し、待たないことは記載ではなく読み取り時に導出する。
- 完了。done は entry の kind の検証ゲートが成立し、検証記録が entry 自身に載って初めて遷移する。
- 終止。closed は以後作業を行わないという事務の決定で、Goal の成否を主張せず、到達には常にユーザー決定を要する。
- reopen。開き直しより古い検証記録には stale マーカーが付き、done ゲートの証拠ではなくなる。標識された行は新しい証拠によって置換される。

`scripts/entry_triage.sh` は 4 つの引き出しを持てる。`user: ` 行でユーザー待ちの open entry、`Next: ` 依頼と `owner` が設定済みの entry、`Next: ` 依頼がない entry、各 entry の最新の `Next: ` 行である。
subcommand はそれぞれ `user-blocked`、`ready`、`unpolished`、`asks`。

## 設定

設定項目は frontmatter の既定値のみ。
既定値の正本は `skills/issue-rules/SKILL.md` の `frontmatter default values` 節であり、この表は案内である。
食い違えば rules が勝つ。

| Field | Default | Meaning |
|---|---|---|
| `title` | 計算値 | 期待される終端状態を 1 行で示す Goal セクションの短縮形 |
| `status` | `open` | 許される choices はテンプレ placeholder が正本。choices の追加はテンプレ編集によってのみ行われる |
| `template-type` | 各テンプレ自身の literal | entry の kind。作成時に設定し、以後の変更はユーザー決定 |
| `created` / `updated` | 計算値 `YYYY-MM-DD` | 作成日 / 最終編集日 |
| `commit` | `""` | この issue の変更を載せる commit の参考記録。done のゲートではない |
| `parent` | `""` | 親 entry のパス。子側にだけ記録し、子集合は link 検索から導出する。`""` は親なし |
| `owner` | `""` | entry の担当を示すバトン。値は persona registry で定義された名のみ（`""` は未割当）。consumer が自律的に割り当て、引き継ぎし、編集にユーザー決定は不要。次の run の reviewer はこれを読む |

issues フォルダの位置はプロジェクトルートの `issues/` 固定（`issue/` や `todos/` は不可）で、設定項目はない。

## 開発

作成物の共通検査:

```bash
ls issues/                     # 0001-... 0002-... 0003-... と連番、1 ファイル 1 kind
grep -l '{{' issues/*.md       # どのファイルでもヒットなしが正常
grep -n 'template-type' issues/*.md
grep -n '^status' issues/*.md  # 作成直後は全て open
```

リポジトリ構成:

```text
docs/
├── test_issue_creation.md
└── draft_lint_proofread.md
scripts/
└── entry_triage.sh
skills/
├── create-issue/
├── create-issue-dev/
├── create-issue-research/
├── decomp-issue/
├── polish-issue/
├── update-issue/
├── issue-reviewer-persona/
└── issue-rules/
    ├── SKILL.md
    ├── docs/
    └── templates/
```
