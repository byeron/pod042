# issue スキル群

リポジトリ内の `issues/` フォルダに Markdown ファイルとして issue を管理するためのスキル 8 個。git も外部トラッカーも要求しない。
定義の正本は `agents/skills/issue-rules/SKILL.md` と `templates/`、その機械的導出（`scripts/entry_triage.sh`）にあり、他のスキルは手順だけを持つ。
GitHub issue と Issue Tracker API など外部トラッカーを対象とする作業は本スコープ外。

## スキルの使い方

issue の操作は、次のスキル表の役割分担で実行される。
kind は entry の分類で、値は dev / research / base の 3 種であり、定義は `issue-rules` の kind 表が正本である。

| スキル | 役割 | 詳細 |
|---|---|---|
| `issue-rules` | issue ファイルの規則を定義する | 定義の正本。フォルダ位置、kind 表、テンプレ 3 種、命名、frontmatter、Status、Questions、Parent link、Conversation thread、固定文言、Invariants を定める。単独では起動せず、他スキルが参照する |
| `issue-reviewer-persona` | レビュー用 persona を定義する | definitions-only registry。各 persona は lower-case slug 見出しで domain と character の 2 フィールドを持つ（character は entry の決め事に対して作用し、実装ではない）。単独では起動せず、レビュー用 lens を求めるスキルが読む。persona の追加、変更、削除はユーザー承認を要する別作業 |
| `create-issue` | issue の作成を行う | 入口。entry に kind を割当して対応する kind skill へ dispatch する。base kind は自前で作成 |
| `create-issue-dev` | dev kind の作成を行う | Verification Scope 表と Evidence block の最初の証拠記録の記入と check を行う |
| `create-issue-research` | research kind の作成を行う | Conclusion セクションの記入と check を行う |
| `polish-issue` | open な entry の意味の磨き上げを行う | reviewer persona は run ごとに見立てる（persona は使い捨てで、保存されない）。persona レビューで Goal と Problem と Acceptance Criteria の候補を出し、improvement table で根拠づけ適用する（根拠は entry 本文、ユーザー回答、この run が読んだ出典の 3 種）。曖昧な箇所は question として顕在化させる。隠れた分割候補は報告のみ。分割の実行は split-issue の領分 |
| `split-issue` | open な親の分割を行う | 独立着手できる子 entry 群へ分割する。分割可能性ゲートで groupability を検査し、mapping 表で網羅を担保し、create 手順を委譲し、子側に `parent` を記録する。分割単位は AC グループ（work stream） |
| `exec-issue` | 既存 entry の作業単位を引き受ける | 「着手して」「進めて」に応えて作業し、evidence を記録し、questions を閉じ、結果として status を更新する。閉じる・reopen・回答の依頼はゼロ作業量の作業単位として同じ契約で処理する |

## ライフサイクル

entry の status は open、done、closed の 3 種のいずれかである。
3 区分（`blocked` まだ着手できない / `ready` 着手可能な / `settled` 終了）との対応は rules の Status 節の区分列が正本で、open は `blocked` と `ready` を跨ぎ、区分は保持されず読み取り時に Questions 節から導出される。
status は done または closed へ遷移し、必要なら reopen を経つ。
done と closed は open からの並列な終端で、done から closed への遷移は存在しない。
status の意味と遷移規則の正本は `agents/skills/issue-rules/SKILL.md` の Status 節であり、この節は案内である。
食い違えば rules が勝つ。

- 作成。create-issue が entry を作成し、初期 status は open である。空の AC 集合は不受理。
- 磨き上げ。polish-issue は open の entry の意味を精緻化し、曖昧な箇所を question として Questions 節に顕在化させる。会話スレッドに発見の履歴を残し、次作業が決まっていれば request を置く。
- 分割。1 entry に課題が多すぎるときは、split-issue が open な親を子 entry 群へ分ける。分割単位は AC グループで、1 AC は 1 つの子だけが付携できる。grouping が記録から決まらない entry は分割可能性ゲートで止まり、磨き直しが次作業として見える。子を持つ entry の done も機械ゲート（全子 done、closed 子は不成立、AC の reopen 後 evidence、open question ゼロ）で、例外は持たない。
- 進行。進行は exec-issue が進める。作業の引き受けは着手の権限（ユーザー明示指示、または entry が ready で作業が `request` と一致）でのみ成立する。baton は frontmatter の `request` だけが行き、閉じるのは questions の state 実体である。kind は答えの形式（`enumerated` / `open`）と閉じる主体（`verification` / `adjudication` / `acceptance`）の 2 軸で定義され、正本は rules の Questions 節である。
- 完了。done は entry の kind の検証ゲートと共通条件が成立し、検証 evidence が entry 自身に載って初めて遷移する。コード変更を伴わない親 entry は commit キー不要。
- 終止。closed は以後作業を行わないという事務の決定で、Goal の成否を主張せず、到達には常にユーザー決定を要する。
- reopen。開き直しで標識は打たない。reopen より前の evidence は読み取り時の日付比較で done ゲートから自動的に外れる。子は自動で reopen されず、出口 3 路（子 reopen / AC を親に戻す / Goal・AC 書き換え後の閉じ直し）はユーザー決定である。

`agents/skills/issue-rules/scripts/entry_triage.sh` は 6 つの引き出しを持つ。open question がゼロの ready entry、ready なのに request が無い entry、kind が verification 以外の open question を持つ entry、verification の open question だけの entry、placeholder 残置の entry、open entry の request block である。
スクリプトは `issue-rules` と一緒に配布される（導入済みプロジェクトでは展開済みスキルディレクトリの `issue-rules/scripts/entry_triage.sh`。例: DSH では `.agents/skills/issue-rules/scripts/entry_triage.sh`）。
subcommand はそれぞれ `ready`、`awaiting-request`、`user-blocked`、`verify-pending`、`unpolished`、`asks`。

## 設定

設定項目は frontmatter の既定値のみ。
既定値の正本は `agents/skills/issue-rules/SKILL.md` の `frontmatter default values` 節であり、この表は案内である。
食い違えば rules が勝つ。

| Field | Default | Meaning |
|---|---|---|
| `status` | `open` | 許される choices はテンプレ placeholder が正本。choices の追加はテンプレ編集によってのみ行われる |
| `template-type` | 各テンプレ自身の literal | entry の kind。作成時に設定し、以後の変更はユーザー決定 |
| `created` / `updated` | 計算値 `YYYY-MM-DD` | 作成日 / 最終編集日 |
| `commit` | `""` | この issue の変更を載せる commit の参考記録。done のゲートではない |
| `parent` | `""` | 親 entry のパス。子側にだけ記録し、子集合は link 検索から導出する。`""` は親なし |
| `blocked-by` | `[]` | 着手の前に完了を待つ entry のパス (list)。充足は参照先の終端 status から読み取り時に導出する |
| `request` | `null` | 唯一の現在の依頼（baton）。action / detail / requester / at の map。書き換え自体が手渡しで、実行者の指定は持たない |

title と owner キーは廃止済みである。entry のアドレスはファイル名の slug と番号で、担当の保存は存在しない（実行者は dispatch の瞬間に決まり、行動者はコメントと evidence の筆者位置にだけ記録される）。

issues フォルダの位置はプロジェクトルートの `issues/` 固定（`issue/` や `todos/` は不可）で、設定項目はない。

## 開発

作成物の共通検査:

```bash
ls issues/                     # 0001-... 0002-... 0003-... と連番、1 ファイル 1 kind
grep -l '{{' issues/*.md       # どのファイルでもヒットなしが正常
grep -n 'template-type' issues/*.md
grep -n '^status' issues/*.md  # 作成直後は全て open
```

dry-run の公式手順は `docs/test_issue_creation.md` にある。
