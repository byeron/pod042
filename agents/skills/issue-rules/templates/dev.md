---
id: {{ CLI が番号を採番。ファイル名は NNNN-<slug>.md (4 桁ゼロ埋め)。slug はアドレスで、作成後に変えない }}
status: {{ open / done / closed }}
template-type: dev
created: {{YYYY-MM-DD}}
updated: {{YYYY-MM-DD}}
commit: {{ コミットのhash / 空 }}
parent: {{ 親 entry のパス / 空 }}
blocked-by: {{ 着手の前に完了を待つ entry のパス (list) / [] }}
request: {{ baton が無い間は null。あるときは action (次動作) / detail (依頼の詳細) / requester (baton を置いた persona) / at (YYYY-MM-DDThh:mm) の map }}
---
## Background
{{ なぜ issue を解決したいか。達成すると何が改善されるか。1-3 文 }}

## Goal
{{ 期待される状態を記載する (1項目は文章 / 複数項目は list)。編集はユーザーのみ }}

## Problem
{{ Goal を達成するための課題を列挙する (list)。すべてが解決すれば issue の Goal が達成される }}
- {{ 課題a }}
  - {{ 課題a の概要1 }}
  - {{ 課題a の概要2 }}
- {{ 課題b }}
  - {{ 課題b の概要1 }}

## Acceptance Criteria
{{ 課題とアプローチの組を checkbox 無しで記載する。id は AC1, AC2 の順。アプローチは選択済みの方針だけ書き、候補は questions に載せる }}
- AC1: {{ 主張: 何が真になれば達成か }} / approach: {{ 選択済みのアプローチ }}

## Questions
{{ AC の主張の中に残った未知変数を yaml block に記載する。変数が無い間は [] のまま置く。state の遷移は CLI の動詞 (ask / answer / accept / observe) でのみ起き、手で閉じた状態を書かない }}
```yaml
# 記載例:
# - qid: Q1
#   kind: adjudication   # verification (実測の証拠で閉じる) / adjudication (ユーザーの決定で閉じる) / acceptance (未確定のまま維持する宣言で閉じる)
#   shape: enumerated    # enumerated (2 つ以上の選択肢) / open
#   state: open          # 初期値は open。閉じた状態は動詞の結果として載る
#   ask: {{ 問い }}
#   options:             # enumerated のみ。選択肢とその得・失
#     - label: {{ 選択肢 }}
#       gains: {{ その選択で得るもの }}
#       losses: {{ その選択で失うもの }}
[]
```

## Verification Scope
| 条件 | 該当 |
|---|---|
| ターミナルによる機械的な検証 | {{ 〇 / × }} |
| 事象の再現 | {{ 〇 / × }} |

## Evidence
{{ AC の check と questions の閉鎖を支える記録。1 証拠につき行頭 "- EVn" の block 1 つ、参照は AC id か qid。done ゲートとしての有効性は evidence の時刻と reopen の時刻の比較で読み取り時に決まるので、有効・無効を本文に書かない }}
- EV1 {{YYYY-MM-DD}} {{persona名}} → {{ AC1 / Q1 }}
  - cmd: {{ 検証コマンド。機械的な検証が × なら "該当なし" }}
  - before: {{ 修正前のコマンドと出力 (複数組可)。機械的な検証が × なら "該当なし"、〇 で再現が × なら "再現手順不明" }}
  - after: {{ 修正後の出力。issue open の間は "修正待ち" }}

## Target Files
{{ 新規作成 / 修正 / 追記 を行ったファイルを列挙する (list) }}

## Reference
{{ 参照した資料 / URL。なるべく1次情報を記載する (list) }}

## Conversation Thread
{{ entry の作業後に担当者が残すコメントの list。行の形は "- YYYY-MM-DD persona名: comment"。決まった変更・発見 1 件につき 1 件で、1 作業の追記は複数件よい。追記のみとし、既存の行は修正・削除しない。純粋な履歴のみで、baton の移動は frontmatter の request に書き、その事実の記録だけがここに載る。作成時は "none" と記載 }}
