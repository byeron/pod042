# agent-ready 次アクション抽出プラグインへの設計メモ

issue 管理スキル群（Pod042）で確定した設計のうち、「DSH のログや issue から agent-ready な次アクションを抽出し、ユーザーに実行可否を問い合わせるプラグイン」に直接関係する結論だけを転記する。定義の正本は常に `agents/skills/issue-rules/SKILL.md` であり、このメモは案内で、食い違えば rules が勝つ。

## 1. 抽出の入力は issue ファイルの固定文言であり、ログではない

agent-ready の真実は entry の保存値からだけ導出できる。DSH ログは「何が起きたか」の記録で、「何を今してよいか」の真実ではない。抽出は必ず `entry_triage.sh` のドロワー（または同じ固定文言契約を読むこと）を通す。独自パーサを作らない。
スクリプトの所在は展開済みスキル配下の `issue-rules/scripts/entry_triage.sh`（Setup で `issue-rules` と一緒に配布される。プロジェクトルートからの例: `.agents/skills/issue-rules/scripts/entry_triage.sh`）。

| ドロワー | 導出（open 前提） | 意味 |
|---|---|---|
| `ready` | state open の question がゼロ | rules 上の着手可能。dispatch 可否は request が決める |
| `awaiting-request` | ready ∧ `request` が置かれていない | 手渡し漏れ。baton が無いので dispatch 先の作業が無い |
| `user-blocked` | state open の question で kind が verification 以外を持つ | ユーザーの決定待ち。質問 UI が出るのはここだけ |
| `verify-pending` | kind `verification` の open があり、ユーザー待ちが無い | 検証の実測で閉じる作業。ユーザーへの質問はゼロ |
| `unpolished` | ファイルに `{{ }}` placeholder が残る | 磨きが必要 |
| `asks` | open entry の `request` block | キューの中身（action / detail / requester / at） |

## 2. 「やる/やらない」を質問にしてはいけない

残タスクを 1 種類の「実行しますか?」質問に潰すと、失敗する。実測済みの失敗で、ストリームごとに提示の形が違う:

- `ready` ∧ request 一致 → 質問ではない。baton は既に entry 内にある。プラグインの提示は「実行しますか?」でなく「**dispatch しますか**」（実行の可否ではなく誰に走らせるかの確認）
- `verify-pending` → 質問ではない。検証実行の dispatch 提案
- `awaiting-request` → 質問である場合はユーザーへの「baton を置きますか」だけ。置かせないなら polish の dispatch 提案
- `user-blocked` → ここだけユーザー質問。ただし形は「やる/やらない」ではなく、question の `ask` と `options` の gains / losses を**そのまま**提示する

question に `options` が載っていない古い entry は、基準不足として polish に回すのが筋で、プラグイン側が質問文を発明しない。

## 3. 着手の権限（rules Questions 節 条項 5）

既存 entry への作業は次のいずれかでのみ行ってよい:

1. ユーザーが entry と作業を明示的に指示している
2. 読み取り時に entry が ready であり、その作業が entry の `request` と一致している

プラグインがユーザーの「実行して」を得て dispatch する場合、その dispatch は条件 1 を満たしたことになる。ただしプラグイン自身は entry を編集しない。entry への書き込みはスキルを持つセッション（exec / polish / split）に dispatch して行わせる。

verify-pending の空振り対策もこの条項の側に既にあります。再現手順が不明な bug の question は kind `verification` のまま置く（閉じる主体は再現の実測で、ユーザーの回答ではない。回答が来ても chain は「回答 → 再現実行 → EV 記録」で閉じる）。ただし agent に再現手段が無い環境限定 bug では、検証 dispatch を走らせても空振りになる。routing は拾う前に request 一致を確認し、baton が無ければ dispatch しない。kind 標識で状況を見分けるのではなく、baton の所在で止める（2026-12-22 確定）。この約束は着手権限の (b) 経路（ユーザー指示なき自動拾い）に対するもので、ユーザー承認済みの dispatch（条件 (a)）は制約を受けない。承認 dispatch で壁に当たった場合は run 側が exec の手順で question を `adjudication` へ変換して翌夕方に回す。

## 4. 状態とビューの区別（プラグインはビュー側 only）

保存される状態は `status` key、Questions yaml の question 実体（kind / shape / state / qid）、frontmatter の `request` だけ。ready / blocked / settled / 各ドロワーは全部**保存してはいけないビュー**（読み取り時に再計算）。プラグインが判定結果を entry やキャッシュに書き戻した瞬間に設計のシンプルさは壊れる。digest も毎回ドロワーから再計算する。

## 5. question の 2 軸（UI の形を決める routing key）

- 答えの形 (`shape`): `enumerated`（2 つ以上列挙）/ `open`
- 閉じる主体 (`kind`): `verification`（実測の証拠が閉じる）/ `adjudication`（ユーザーの決定が閉じる）/ `acceptance`（未確定のまま維持する宣言が閉じる）

プラグインの質問 UI への写像: `adjudication` × `enumerated` は選択肢提示の選択 UI（gains / losses 表示付き）、`adjudication` × `open` は自由記述、`verification` は UI を出さず検証 dispatch。`acceptance` の open も triage ではユーザー側に数えられる（閉じる宣言を置けるのはユーザーだけ）。lease（誰が今作業中か）は文件格式に保存されないため、ファイル読み取りだけでは導出不能。セッション側情報の席であることを routing は前提にする。

## 6. 回答の戻し方

ユーザーが adjudication に答えたら、答えは entry の決定文として記録され、question の state は操作結果（answer）として遷移する（exec-issue の手順）。プラグインは回答の収集だけを担い、entry への適用は exec に dispatch する。回答の待機を status やマーカーで別途保存しない。待っていることは `state: open` の question 実体そのものが表している。
