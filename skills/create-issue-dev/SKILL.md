---
name: create-issue-dev
description: >-
  `create-issue` が dev に dispatch したときにだけ走る側である。
  入口ではない。
---

# create-issue-dev

**記入と検証を行うのは dev テンプレの kind 固有セクションだけである。共通パイプラインは create-issue の側に残る。**

## Load the required skills

以下のスキルを読む (両方このファイルが読み込まれたスキルディレクトリの兄弟として解決し、その定義と手順を文言どおり適用する)
- `issue-rules/SKILL.md`
- `create-issue/SKILL.md`

1. どちらかが欠けていれば、**停止** して欠けた依存を報告する。記憶した手順で作業してはならない。

## Confirm the kind

1. `create-issue` の `Choose the kind` 節項目 1 に従って entry の kind を割り当てる。結果が dev でないなら、**停止** して entry を `create-issue` に戻す。このスキルは他の kind のために決して働かない。

## Run the common pipeline

1. dev テンプレを用いて `create-issue` の `Locate the issue folder` と `Common pipeline` の各ステップを適用し、base テンプレが定義するセクションだけを記入して、dev 固有の placeholder には手を入れない。

## Fill the dev sections

1. Verification Scope の表を確定する。各セルはテンプレの placeholder の choices のいずれか一つを持つ。
2. Verification Commands、Before Fix、After Fix の各セクションを、確定したセルに対してテンプレが定める fallback の固定文言で記入する。作成時、After Fix にはテンプレの open 時の文言が入る。

## Check and deliver

1. entry が着手可能であることを検証する:
   - 不具合に再現手順がある
   - 期待される結果が依頼に述べられている
   - Verification Scope の表は確定済み
2. 再現手順が欠けているなら:
   - 再現セルにはそのセルの choices のうち否定側を記入する
   - Before Fix にはテンプレが定める fallback の固定文言を記入する
   - 再現に関する問いをテンプレの Blocking Items placeholder に記録する
3. この節の item 2 の blocking item が存在するときだけ、作成済みファイルを承認する
4. 完成済みのファイルへ `create-issue` の `Common check and deliver` の各ステップを適用する
