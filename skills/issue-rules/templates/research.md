---
title: {{ 期待される状態を記載する。(例) A が解決されている/ B の問題が明らかになっている / C が実装されている }}
status: {{ open / done / closed }}
template-type: research
created: {{YYYY-MM-DD}}
updated: {{YYYY-MM-DD}}
commit: {{ コミットのhash / 空 }}
parent: {{ 親 issue ファイルのパス / 空 }}
owner: {{ 担当者 persona 名 / 空 }}
---
## Background
{{ なぜ issue を解決したいか。達成すると何が改善されるか。1-3 文 }}

## Goal
{{ 期待される状態を記載する (1項目は文章 / 複数項目は list) }}

## Problem
{{ Goal を達成するための課題を列挙する (list)。すべてが解決すれば issue の Goal が達成される。 }}
- {{ 課題a }}
  - {{ 課題a の概要1 }}
  - {{ 課題a の概要2 }}
- {{ 課題b }}
  - {{ 課題b の概要1 }}
  - {{ 課題b の概要2 }}

## Acceptance Criteria
{{ Problem の課題とアプローチの組を記載する (ToDo) }}
- [ ] {{ 課題1: アプローチ }}
  - {{ アプローチの手順1 }}
  - {{ アプローチの手順2 }}
- [ ] Blocking Items に列挙された確証のない事項がすべて「ユーザーへの問い合わせにより確定」または「未確定のまま維持」と決定されている

## Blocking Items
{{ エージェントの作業において、ユーザーに問い合わせる必要がある項目 (list)。調査における確証のない事項（推測・未確認の点・1次情報で裏取りできていない点）も必ずここに「確証なし」と明示して列挙する。ユーザーの判断を待つ項目は接頭 "user: " を付ける。そのような行がゼロであることは読み取り時に数えるもので、本文に記載するものではない }}

## Conclusion
{{ 調査で得られた結論を記載する (list)。他の work が参照できる形で記載する。作成時は "pending" と記載。reopen 以前の記録を示す場合は行頭に "stale: pre-reopen record, not evidence for the done gate" を接頭する。 }}

## Target Files
{{ 新規作成 / 修正 / 追記 を行ったファイルを列挙する (list) }}

## Reference
{{ 参照した資料 / URL。なるべく1次情報を記載する (list) }}

## Conversation Thread
{{ entry の作業後に担当者が残すコメントの list。行の形は "- YYYY-MM-DD persona名: comment"。決まった変更・発見 1 件につき 1 件で、1 作業の追記は複数件よい。追記群の最後の 1 件は接頭 "Next: " で次編集者への依頼を書く。追記のみとし、既存の行は修正・削除しない。作成時は "none" と記載 }}
