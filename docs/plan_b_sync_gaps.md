# 案 B 化同期ギャップ（issue-rules × 新テンプレ）

`plan-b-templates` ブランチの新テンプレ（案 B 形）と `issue-rules/SKILL.md`（現行定義）の食い違い一覧。rules 側は Reference contract により唯一の正本であり、この状態で consumer が動作すれば rules が勝つ (= 新テンプレは現状まだ定義に守られていない)。rules 側同期のチェックリストとして使う。

## 食い違い一覧

| # | rules 位置 | rules の記述 | 新テンプレ | 対応 |
|---|---|---|---|---|
| 1 | frontmatter 表 L53・L61 | title = 計算値、Goal の短縮形、作成時計算キー | キー廃止（表示名は Goal から導出、アドレスは slug） | 表から削除 + 導出の定義へ移す |
| 2 | frontmatter 表 L59 | owner = 担当者。consumer が自律的に割当・再割当可 | キー廃止（claim event / lease に置換予定） | 削除 + 「割り当ての意味論」条項を新設（persona は行動者の位置のみ、lease は TTL 付き event） |
| 3 | frontmatter 表 | blocked-by・request が無い | 新設 | 表に行を新設。blocked-by は意思表明の保存（導出状態の保存禁止との整合を明記）、request は単一スロットの書き換え式 + 移動履歴は thread |
| 4 | File naming L42・L61 | `<NNNN>` 4 桁ゼロ埋め、番号は作成時計算 | placeholder は `NNN-<slug>`、「CLI が採番」 | 桁数を統一（4 桁に寄せる）+ 採番主体の記述を統一 |
| 5 | frontmatter 表 | id キーが存在しない | 新設 | 表に新設（ファイル名と一致する不変の番号。重複定義か廃止かは要決断） |
| 6 | Status L68-69 / Blocking items L85 | blocked/ready 導出の水源は Blocking Items 節の未解決行 | 節が Questions yaml block に置換 | 導出規則を question の state 基準へ書き換え（open question ゼロ = ready、adjudication open = ユーザー待ち） |
| 7 | Blocking items L86 | 保存標識は `user: ` 接頭辞のみ。軸の保存は古くなる | kind / shape / state を yaml に保存 | 方針転換の明記。item が行から実体になったため分類標識は entity の field であり drift しない、という根拠を条項に書く |
| 8 | Blocking items L107・L109 | 着手権限条件 (b) と着手待ちは「最新の `Next: ` 依頼」参照 | `Next: ` 廃止、baton = frontmatter request | 参照先を request に付替。着手待ちの保持は「request null / 不一致」で表現され、`user: ` 行による解放の手順を削除 |
| 9 | Thread L121・L123 | thread はハンドオフログ、作業単位は依頼接頭辞付きコメントで締める | thread は純履歴、baton 移動は request | 「次の編集者」概念を削除、依頼コメント締めの義務を削除。baton 移動の記録義務に置換 |
| 10 | Fixed wording L133-138 | `stale:` 標識・research 固定 AC 行（unchecked 意味論）・`Next: `・`user: ` がインターフェース | 4 つとも消滅 | stale は evidence 時刻 × reopen 時刻の導出に置換。research 固定 AC は「全変数が閉じるか acceptance 済み」の導出に置換。`Next: `/`user: ` 行を削除 |
| 11 | Fixed wording L130 | 空セクションは固定文言（`Not applicable` / `none`）で埋める | 空欄の語が新設: questions の `[]`、request の `null`、Evidence の記載方法 | 空欄規約に questions / request を追加 |
| 12 | Status L81 | 子を持つ entry の done は機械ゲートの対象外、ユーザー決定のまま | 案 B ワークフローでは「親 done = 全子終端 ∧ 全 AC に reopen 後 evidence」の導出ゲート | 逆向きの条項。decomp / done 条項を導出側に書き換える（之前保留の open 子検査ギャップの実装と同時） |

## 構造的な相違（条文更正の背景）

Invariants L146 は「frontmatter キー・固定文言・セクション見出しがインターフェース」と宣言する。案 B の方針は「インターフェースは CLI 契約（動詞 + JSON）、ファイル形式は CLI の私的ストレージ」。同期は文言更新ではなくインターフェースの座の移動であり、

- Fixed wording 節は大部分が消え、`none` / `Not applicable` / thread 行形のみが残る
- Blocking items 節は questions 実体（qid・kind・shape・state・options・answer）の定義に書き換わる
- 「保存標識の禁止」条項は「行内標識の禁止」から「派生値の保存禁止」へ意味が狭まる（question state は保存してよい — 実体の lifecycle だから）

という順で rules 本体を書き換える。consumer スキル（create / exec / polish / split。update は exec に、decomp は split にリネーム済み）と entry_triage.sh は rules 同期後に追随させる。

## 旧 ver. との対応（運用メモ）

rules 確定版には置かず、旧形の entry を読む・移行する運用の参照としてここに置く。

| 旧 ver. の標識 | 新 ver. での受け皿 | 旧形 entry を読むときの規則 |
|---|---|---|
| `- [ ] AC1: ...` checkbox | AC 行 + check event（読み取り時は Evidence と reopen 時刻の比較で導出） | `[x]` は参考表示。done ゲートには evidence 時刻で判定し、check 自体は旧 thread から拾う |
| `stale: pre-reopen record...` 標識 | 標識廃止。Evidence 日付 × 直近 reopen 日付の比較 | 標識付き行はそのまま Evidence として読み、比較で有効性を決める |
| `Next: ` 依頼コメント（thread 末尾） | frontmatter `request`（単一スロット・書き換え式） | 移行時は thread 末尾の `Next: ` 行から request を復元する |
| `user: ` 接頭辞（Blocking Items 行） | question 実体の `kind: adjudication` ∧ `state: open` | 旧 Blocking Items 行は question に翻訳して yaml へ。種別が読めない行は `kind: verification` 相当の open として置き、裁定は question にしない規則で拾う |
| `owner:` frontmatter | 廃止（実行者は dispatch の瞬間に決まり、thread と Evidence の筆者に残る） | 旧 owner は作業履歴の一部として thread の筆者位置へ写す |
| `title:` frontmatter | 廃止（表示名は Goal から導出、アドレスは filename slug） | slug が無い旧ファイル名は移行時に slug を決める |
| Blocking Items 節（行 list） | Questions 節（yaml block） | 節名置換。旧行のテキストは question の `ask` へ |
| research 固定 AC 項目 | 全 question が閉じるか acceptance 済みの導出 | 固定 AC 行は無視して導出で置き換える |
| 「子を持つ entry の done はユーザー決定」 | 親 done = 全子終端 ∧ 親 AC へ reopen 後 evidence の機械ゲート | 旧運用で手動 done された親は、evidence が揃っていれば新ゲートでも通る |
