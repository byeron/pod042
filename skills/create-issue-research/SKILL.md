---
name: create-issue-research
description: >-
  `create-issue` が research に dispatch したときにだけ走る側である。
  入口ではない。
---

# create-issue-research

**記入と検証を行うのは research テンプレの kind 固有セクションだけである。共通パイプラインは create-issue の側に残る。**

## Load the required skills

以下のスキルを読む (両方このファイルが読み込まれたスキルディレクトリの兄弟として解決し、その定義とパイプラインを文言どおり適用する)
- `issue-rules/SKILL.md`
- `create-issue/SKILL.md`

1. どちらかが欠けていれば、**停止** して欠けた依存を報告する。記憶した手順で作業してはならない。

## Confirm the kind

1. `create-issue` の `Choose the kind` 手順の項目 1 に従って entry の kind を割り当てる。結果が research でないなら、**停止** して entry を `create-issue` に戻す。このスキルは他の kind のために決して働かない。

## Run the common pipeline

1. research テンプレを用いて `create-issue` の `Locate the issue folder` と `Common pipeline` の各ステップを適用し、base テンプレが定義するセクションだけを記入して、research 固有の placeholder には手を入れない。

## Fill the research section

1. Conclusion セクションには、テンプレがそこに定義した作成時文言を記入する。実際の結論は、調査が終わった後で書かれる。

## Check and deliver

1. entry が着手可能であることを検証する:
   - Problem の list が記入済みである
   - すべての Acceptance Criteria 項目（課題とアプローチの組）が、そのアプローチを手順のサブ項目つきで携えている
   - 固定の不確実性解決項目（issue-rules の `Fixed wording`）が Acceptance Criteria として原文どおり存在する
2. 固定項目はアプローチのサブ項目を取らない
3. 完成済みのファイルへ `create-issue` の `Common check and deliver` の各ステップを適用する
