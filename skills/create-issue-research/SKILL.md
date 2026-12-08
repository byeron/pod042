---
name: create-issue-research
description: >-
  issue 作成のうち research kind を担う側。`create-issue` が research に dispatch したときに走る:
  `create-issue` の共通パイプラインを適用したあと、research テンプレの Conclusion セクションを記入して
  check する。入口ではない。kind の割当は `create-issue` の `Choose the kind` 手順が持つ。
---

# create-issue-research

**記入と check を行うのは research テンプレの kind 固有セクションだけ。共通パイプラインは create-issue の側に残る。**

## Load the required skills (issue-rules, create-issue)

1. `issue-rules/SKILL.md` と `create-issue/SKILL.md` を読み込む。両方はこのファイルが読み込まれたスキルディレクトリの兄弟として解決し、その定義とパイプラインを文言どおり適用する。
2. どちらかが欠けていれば **停止** し、不足を報告する。記憶した手順で作業してはならない。

## Confirm the kind

1. `create-issue` の `Choose the kind` 手順に従って entry の kind を割り当てる。結果が research でなければ **停止** して entry を `create-issue` に戻す。このスキルが他の kind のために働くことは絶対にない。

## Run the common pipeline

1. research テンプレを使って `create-issue` の `Locate the issue folder` と `Common pipeline` の各ステップを適用する。記入するのは base テンプレが定義するセクションだけにし、research 固有の placeholder は触れずに残す。

## Fill the research section

1. Conclusion セクションには、テンプレがそこに定義した作成時文言を記入する。実際の結論は、調査が終わった後で書かれる。

## Check and deliver

1. entry が着手可能な状態かを検証する。Problem の list が記入済みで、課題とアプローチの組である Acceptance Criteria 項目はすべて、そのアプローチを手順のサブ項目つきで携えていること。固定の不確実性解決項目（issue-rules の `Fixed wording`）は Acceptance Criteria として原文どおり存在しなければならない。この項目はアプローチのサブ項目を取らない。
2. その後、完成したファイルに対して `create-issue` の `Common check and deliver` の各ステップを適用する。
