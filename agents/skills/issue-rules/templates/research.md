---
id: {{ CLI が番号を採番。ファイル名は NNNN-<slug>.md (4 桁ゼロ埋め)。slug はアドレスで、作成後に変えない }}
status: {{ open / done / closed }}
template-type: research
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
{{ 調査における確証のない事項（推測・未確認の点・1次情報で裏取りできていない点）は必ずここで変数として明示する。実測・一次情報の確認で閉じるものは kind: verification、ユーザーの判断を待つものは kind: adjudication。[] のまま置くのは変数が無いことの宣言 }}
```yaml
# 記載例:
# - qid: Q1
#   kind: verification   # verification (実測の証拠で閉じる) / adjudication (ユーザーの決定で閉じる) / acceptance (未確定のまま維持する宣言で閉じる)
#   shape: open          # enumerated (2 つ以上の選択肢) / open
#   state: open          # 初期値は open。閉じた状態は動詞の結果として載る
#   ask: {{ 確証のない事項と、何が確認できれば閉じるか }}
[]
```

## Conclusion
{{ 調査で得られた結論を記載する (list)。他の work が参照できる形で記載する。作成時は "pending" と記載 }}

## Target Files
{{ 新規作成 / 修正 / 追記 を行ったファイルを列挙する (list) }}

## Reference
{{ 参照した資料 / URL。なるべく1次情報を記載する (list) }}

## Conversation Thread
{{ entry の作業後に担当者が残すコメントの list。行の形は "- YYYY-MM-DD persona名: comment"。決まった変更・発見 1 件につき 1 件で、1 作業の追記は複数件よい。追記のみとし、既存の行は修正・削除しない。純粋な履歴のみで、baton の移動は frontmatter の request に書き、その事実の記録だけがここに載る。作成時は "none" と記載 }}
