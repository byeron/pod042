---
name: create-issue
description: >-
  リポジトリの `issues/` フォルダに issue を Markdown ファイルで管理しているプロジェクトで、
  新しい issue の起票が必要なときに使う: 「issue を作成して」「バグを登録して」「機能追加したい」
  「この件をメモして」などの依頼があるときが該当する。既存の issue の編集、トリアージ、
  外部トラッカーには使わない。
---

# create-issue

**`issue-rules` が定めるテンプレからのみ issue を作成する。どれの一つも当てはまらない場合は停止し、どのテンプレが不足しているかを報告して、何も作成しない。**

## Load the required skills (issue-rules, create-issue-dev, create-issue-research)

1. `issue-rules/SKILL.md`、`create-issue-dev/SKILL.md`、`create-issue-research/SKILL.md` を読む。3 つともこのファイルが読み込まれたスキルディレクトリの兄弟として解決し、`issue-rules/SKILL.md` の全定義を、以下の手順で何か行う前に適用する。
2. どれか欠けていれば **停止** する: 必須スキルがインストールされていないと報告し、何も作成しない。規則を発明したり、他のプロジェクトで記憶した規則を代用したりしてはならない。
3. このスキルの文章が手順 1 で読み込んだ定義と食い違う場合、その定義が勝つ。食い違った文章はメンテナンス欠陥としてユーザーへ報告する。

## Choose the kind

1. `issue-rules` が定める kind の表を読み、entry の性質をカバーする kind を割り当てる。他の二つの kind のどちらもカバーしない場合、または性質が不明な場合は、base を割り当てる。
2. kind に応じて dispatch する:
   - `dev` → 兄弟スキル `create-issue-dev` の手順をすべて適用する
   - `research` → 兄弟スキル `create-issue-research` の手順をすべて適用する
   - `base` → 以下の節を実行する (Locate the issue folder、Common pipeline、Common check and deliver)

## Locate the issue folder

1. `issue-rules` の issues フォルダ位置の定義に従って、issues フォルダを解決する。
2. 存在しない場合は **停止** する: issues フォルダが見つからないと報告する。フォルダを作成してはならない。issues をどこに置くかの決定はユーザーの仕事である。

## Common pipeline

1. まず重複を確認する: 報告の中の主要語と類似タイトルで issues フォルダを grep する。既存 issue が同じ件をカバーしている場合は、二つ目を作成せず、そのファイルを報告する。
2. `issue-rules` の `templates/` フォルダから、その kind に割り当てられたテンプレを読む。テンプレが存在しない場合は **停止** する: 不足しているテンプレを報告し、`issue-rules` の `templates/` フォルダへ追加するようユーザーに依頼する。構造を発明せず、ファイルを作成せず、古い issue ファイルをテンプレの代わりに使うことも決してしてはならない。
3. そのテンプレを埋めて新しいファイルを作成する: その frontmatter キーと **すべての** セクション見出しを保ち、placeholder を置き換える。各 `{{ ... }}` 表現を、**中括弧も含めて**、実際の値に置き換える。作成したファイルのどこにも `{{` と `}}` のマーカーを残してはならない。
4. kind 固有のセクションを持つ kind では、このパイプラインは base のテンプレが定義するセクションだけを埋め、kind 固有の placeholder は次にそれを埋める kind skill に残す。
5. 番号を割り当てる: 既存の issue ファイルを列挙し、最大の数値プレフィックスを見つけてその次を使う。ファイル名は `issue-rules` のファイル名の定義に従う。選んだ番号が既に使われていれば、次の空き番号を使う。

## Common check and deliver

作成したファイルを開き直し、`{{` と `}}` の placeholder マーカーが残っていないことを確認する (`{{` を grep する)。フォルダ内のファイルの間で番号プレフィックスが一意であることを検証する。その間に別のファイルが同じ番号を使っていた場合は、次の空き番号へ振り直す。新しいファイルのパスとタイトルだけを報告し、本文全体を貼り付けない。このスキルは既存の issue を編集せず、closed にせず、ラベルを書き換えない。
