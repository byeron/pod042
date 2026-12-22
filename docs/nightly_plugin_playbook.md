---
created: 2026-12-22
updated: 2026-12-22
status: playbook
title: 夜間プラグイン開発手順書
---

# 夜間プラグイン開発手順書

この文書は、夜間ルーティングプラグインを別セッションで開発するための手順と完了条件を定める。
設計の正本は次の 2 文書にあり、本書はそれらを上書きしない。食い違いがあれば設計 2 文書が正しい。

- `docs/agent_ready_plugin_notes.md` — 読み取り契約、ドロワー定義、プラグインの書き込み境界
- `docs/nightly_routing_design.md` — 時刻の区切り（夕方承認・夜間実行・朝報告）、承認モデル、lease registry、空振り処理

## 作るもの

`issues/` フォルダを読み取り契約で解析し、6 ドロワーに分類し、夕方にユーザーへ質問と作業提案を出し、承認分だけを夜間にスキルセッションへ dispatch し、朝に結果を再計算して読み上げる、時刻起動のプラグイン。
プラグインは entry を一切編集しない。この境界が開発全体の受け入れ条件でもある。

## リポジトリの状態（2026-12-22）

- ブランチ: `plan-b-templates`（未 push）。作業前に HEAD を確認すること
- スキル: `agents/skills/` に create-issue（+ dev / research 種）、exec-issue、polish-issue、split-issue、issue-rules、issue-reviewer-persona が確定済み。**スキルの語彙は変更しない**
- 読み取り契約の実装（shell）: `scripts/entry_triage.sh`。ドロワーは `asks` 等のサブコマンドで確認できる
- 設計文書: `docs/agent_ready_plugin_notes.md`、`docs/nightly_routing_design.md`
- 実行例としての entry: `issues/` にサンプル entry がある（frontmatter の request、Questions 節の yaml、thread 履歴を含む）

## 開発セッションが最初に読むもの

1. 本書
2. 設計 2 文書（上記）
3. `agents/skills/issue-rules/SKILL.md` — frontmatter の `request`、Questions 節の field、会話スレッドの規則の定義。読み取りparserはこれが仕様
4. `scripts/entry_triage.sh` — 固定文言の実装済み正準。parser はこの出力と一致しなければならない
5. DSH のプラグイン機構（スケジュール起動、プラグインの lifecycle、セッション生成と prompt 配送、UI への質問提示）は `dsh-doc` スキルを読んで確認する。**本書は機構の API 名を記載しない** — 開発セッションがその時点の版で確認し、決定を開発ログに記録すること

## 外部開発モード（リファレンス clone 形式）

プラグイン開発がこのリポジトリの外で行われる場合の約束。

- 契約のリファレンスとして本リポジトリを clone し、レイアウトの定位置に置く（例: `reference/issue-skills/`）。本書と設計 2 文書内の相対パス（`docs/`、`scripts/`、`issues/`、`agents/skills/`）はすべてこのリファレンス配下として読む
- **clone 時点の main の sha を契約版として記録する**（開発ログ冒頭に `contract: <sha>` の形で）。parser と比較テストはこの版に対して作る
- リファレンス clone は読み取り専用。契約（固定文言、templates、rules、scripts）へ不一致や改善点を見つけても clone 側を編集せず、報告する。変更は本リポジトリ側の判断で入る
- 契約側が更新されたら pull して比較テストを再実行し、`contract:` の sha を進める。テストが落ちたらプラグイン側の追随作業が発生したという事実
- プラグインプロジェクト自体のテストには自前の fixture entry を持たせる（リファレンスの `issues/` をコピーして固定したもの）。実行時だけリファレンス実物を読みにいく形にすると、テストがネットワークと clone 状態に依存する

## 手順

### Phase 0: 機構の確定



`dsh-doc` を使って以下を確認し、それぞれ「使う機構と理由」を開発ログ（新規 `docs/nightly_plugin_build_log.md`）に記録する。

- 決まった時刻にプラグインを起動する仕組み（scheduler か bundle の機能か）
- プラグインから別セッションを開いてメッセージを渡す仕組み
- ユーザーへ選択肢（gains / losses 付き）を提示して回答を受け取る仕組み
- プラグインの自前状態（lease registry）を保存する場所

確認が終わる前に実装を書き始めない。

### Phase 1: 読み取り parser

- frontmatter の `status` / `template-type` / `request` / `parent` / `blocked-by`、Questions 節の yaml record、thread セクションを解析する
- ドロワー分類は `entry_triage.sh` と完全一致させる
- 一致検査を開発する: 同一の `issues/` に対して parser のドロワー membership と `entry_triage.sh` の出力を突き合わせる比較テスト

### Phase 2: 夕方のダイジェスト

plugin notes §2 と nightly design「夕方のループ」の順どおりに実装する。

1. ドロワー再計算（lease registry を差し込み）
2. `user-blocked` の question を kind × shape で UI に提示（`adjudication × enumerated` は選択肢と gains / losses、`adjudication × open` は自由文、`acceptance` は宣言の有無）
3. 回答ごとに exec の question 閉鎖単位を dispatch（payload 形は次項）
4. 閉鎖後に再計算して作業提案を出す
5. 承認された dispatch を起動し、claim を記録する。同時起動の上限は既定 2

dispatch payload は最小形: entry の path、action / detail、requester persona 名、at。
rules・templates・スキル手順を payload に埋めない。実行セッションが正本を読む。

### Phase 3: lease registry

- 列: entry slug、session id、起動時刻、TTL（既定 4 時間）、解放の有無
- `active lease あり` は導出（未解放 ∧ TTL 内）。entry には書かない
- 同一 entry への二重 dispatch を claim で防ぐ
- TTL 切れは翌朝のレポートに「未完了の疑い」として載せるだけ

### Phase 4: 朝のレポート

再計算のみから、実行一覧・結果・閉じた question・設置された request・TTL 切れ・翌夕方に回った question を読み上げる。承認を取らない。

### Phase 5: 据え付け

夜間と朝の 2 時刻での起動設定。時刻・workspace パスは設定可能にする。

## 受け入れ条件

チェックできる形で満たすこと。

1. **一致**: 同一条件の下で parser のドロワー出力が `entry_triage.sh` と一致する比較テストがパスする
2. **読み取り不変**: プラグイン単体（dispatch を除く）を run した前後で、`issues/` の `git diff` が空である検査
3. **二重 dispatch 防止**: active claim のある entry へ再 dispatch しない検査
4. **TTL**: 期限切れ claim が解放扱いになり、レポートに載る検査
5. **payload 最小性**: dispatch メッセージに rules / templates の本文が含まれない検査
6. **end-to-end スモーク**: 既存 `issues/` のサンプルで、夕方 digest → 承認 1 件 → 実行 → 朝レポートの一連が手動実行で通ること

## 開発中の禁止

- entry ファイル・スキル・rules・templates の変更。契約との不一致を見つけた場合は**変更せず報告**する（不一致は設計側の決定が要る事象）
- entry にプラグイン状態を書き込むこと（lease、処理済みフラグ、消化マーカー等すべて不可）
- 機械しきい値による split 提案。split 提案は直近の polish 報告からのみ出す
- 夜間の自動実行を、ユーザー承認なしに始めること（夜間に走るものは前夜の承認分だけ）

## 完了時

開発ログと diff をユーザーに提示して終わる。ブランチへ直接コミットしてよいが、push と `plan-b-templates` への merge はユーザーの判断に委ねる。

## キックオフ用プロンプト

新しい開発セッションにそのまま貼れる開始指示。

> `@docs/nightly_plugin_playbook.md` を読んでから作業を始めてください。夜間ルーティングプラグインの開発が目的です。Phase 0 の機構確認が終わるまで実装を書かないでください。設計文書との食い違いを見つけたら変更せず報告してください。
