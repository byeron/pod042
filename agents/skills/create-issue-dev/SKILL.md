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

1. entry の性質を `issue-rules` の kind 表に照らして kind を決める。結果が dev でないなら、**停止** して entry を `create-issue` に戻す。このスキルは他の kind のために決して働かない。

## Run the common pipeline

1. `create-issue` のフォルダ位置、重複確認、テンプレ記入、番号付けの手順を dev テンプレで適用し、base テンプレが定義するセクションだけを記入して、dev 固有の placeholder には手を入れない。

## Fill the dev sections

1. Verification Scope の表を確定する。各セルはテンプレの placeholder の choices のいずれか一つを持つ。
2. Evidence block に最初の証拠記録を 1 件記入する。cmd と before は確定した Verification Scope のセルに対してテンプレが定める fallback の固定文言で埋める (機械的な検証が × なら cmd は該当なし、機械的な検証が 〇 で再現が × なら before は再現手順不明、それ以外は修正前のコマンドと出力)。after は作成時の文言「修正待ち」のままで置く。

## Check and deliver

1. entry が着手可能であることを検証する:
   - 不具合に再現手順がある
   - 期待される結果が依頼に述べられている
   - Verification Scope の表は確定済み
2. 再現手順が欠けているなら:
   - 再現セルには × を記入する
   - 最初の証拠記録の before にはテンプレが定める fallback の固定文言を記入する
   - 再現に関する問いをテンプレの Questions yaml block に question として加える (qid は Q1 から採番、kind は verification、shape は open、state は open)
3. 再現手順を欠く entry はこの question により読み取り時に blocked になる。作成自体は認められ、以後の着手は issue-rules の着手の権限のゲートが防ぐ
4. 完成済みのファイルへ `create-issue` の検査と報告の手順を適用する
