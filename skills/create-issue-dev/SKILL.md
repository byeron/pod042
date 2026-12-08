---
name: create-issue-dev
description: >-
  issue 作成のうち dev kind を担う側。`create-issue` が dev に dispatch したときに走る:
  `create-issue` の共通パイプラインを適用し、続いて dev テンプレの検証系セクションを記入して検証する。
  入口ではない。kind の割当は `create-issue` の `Choose the kind` 手順にある。
---

# create-issue-dev

**記入と検証を行うのは dev テンプレの kind 固有セクションだけである。共通パイプラインは create-issue の側に残る。**

## Load the required skills (issue-rules, create-issue)

1. `issue-rules/SKILL.md` と `create-issue/SKILL.md` を読み込み、両方をこのファイルが読み込まれたスキルディレクトリの兄弟として解決し、それらの定義と手順を文言どおり適用する。
2. どちらかが欠けていれば、**停止** して欠けた依存を報告する。記憶した手順で作業してはならない。

## Confirm the kind

1. `create-issue` の `Choose the kind` 手順に従って entry の kind を割り当てる。結果が dev でないなら、**停止** して entry を `create-issue` に戻す。このスキルは他の kind のために決して働かない。

## Run the common pipeline

1. dev テンプレを用いて `create-issue` の `Locate the issue folder` と `Common pipeline` の各ステップを適用し、base テンプレが定義するセクションだけを記入して、dev 固有の placeholder には手を入れない。

## Fill the dev sections

1. Verification Scope の表を確定する。各セルはテンプレの placeholder の choices のいずれか一つを持つ。
2. Verification Commands、Before Fix、After Fix の各セクションを、確定したセルに対してテンプレが定める fallback の固定文言で記入する。作成時、After Fix にはテンプレの open 時の文言が入る。

## Check and deliver

1. entry が着手可能であることを検証する。不具合には再現手順と期待される結果があり、Verification Scope の表は確定済みである。不具合の再現手順が欠けているなら、再現セルにはそのセル用のテンプレの choices のうち否定側を記入し、Before Fix の fallback の固定文言をテンプレの定めどおりに記入し、再現に関する問いをテンプレの Blocking Items placeholder に記録する。その blocking item が存在するときだけ、作成済みファイルを承認する。依頼は期待される結果を述べている。
2. 次に、完成済みのファイルへ `create-issue` の `Common check and deliver` の各ステップを適用する。
