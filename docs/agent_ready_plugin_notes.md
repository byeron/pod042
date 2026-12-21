# agent-ready 次アクション抽出プラグインへの設計メモ

issue 管理スキル群（Pod042）で確定した設計のうち、「DSH のログや issue から agent-ready な次アクションを抽出し、ユーザーに実行可否を問い合わせるプラグイン」に直接関係する結論だけを転記する。定義の正本は常に `agents/skills/issue-rules/SKILL.md` であり、このメモは案内で、食い違えば rules が勝つ。

## 1. 抽出の入力は issue ファイルの固定文言であり、ログではない

agent-ready の真実は entry の保存値からだけ導出できる。DSH ログは「何が起きたか」の記録で、「何を今してよいか」の真実ではない。抽出は必ず `scripts/entry_triage.sh` のドロワー（または同じ固定文言契約を読むこと）を通す。独自パーサを作らない。

| ドロワー | 導出（open 前提） | 意味 |
|---|---|---|
| `ready` | 未解決 blocking 行なし ∧ 最新 `Next: ` あり ∧ `owner` 設定済み | エージェントが今実行できる作業 |
| `user-blocked` | Blocking Items 節に `user: ` 行 | ユーザーの裁定待ち。質問が実在するのはここだけ |
| `verify-pending` | Blocking Items 節に `user: ` 以外の未解決行 | 検証の実測で閉じる作業。ユーザーへの質問はゼロ |
| `unpolished` | 最新 `Next: ` 行なし | 手渡し漏れ。polish で ready か user: 質問へ変換する |

## 2. 「やる/やらない」を質問にしてはいけない

残タスクを 1 種類の「実行しますか?」質問に潰すと、失敗する。実測済みの失敗で、ストリームごとに質問の形が違う:

- `ready` → 質問ではない。バトンは既に entry 内にある。プラグインの提示は「実行しますか?」でなく「**dispatch しますか**」（実行の可否ではなく誰に走らせるかの確認）
- `verify-pending` → 質問ではない。検証実行の dispatch 提案
- `unpolished` → 質問ではない。polish の dispatch 提案
- `user-blocked` → ここだけユーザー質問。ただし形は「やる/やらない」ではなく、`user: ` 行の本文（選択肢と各選択肢の得・失が載っているはず）を**そのまま**提示する

`user: ` 行に選択肢が載っていない古い entry は、基準不足として polish に回すのが筋で、プラグイン側が質問文を発明しない。

## 3. 着手の権限（rules `Blocking items` 条項 5・6）

既存 entry への作業は次のいずれかでのみ行ってよい:

1. ユーザーが entry と作業を明示的に指示している
2. 読み取り時に entry が ready であり、その作業が最新の `Next: ` 依頼と一致している

プラグインがユーザーの「実行して」を得て dispatch する場合、その dispatch は条件 1 を満たしたことになる。ただしプラグイン自身は entry を編集しない。entry への書き込みはスキルを持つセッション（update / polish / decomp）に dispatch して行わせる。

## 4. 状態とビューの区別（プラグインはビュー側 only）

保存される状態は `status`（open / done / closed）と固定文言の行だけ。ready / blocked / settled / 各ドロワーは全部**保存してはいけないビュー**（読み取り時に再計算）。プラグインが判定結果を entry やキャッシュに書き戻した瞬間に設計のシンプルさは壊れる。digest も毎回ドロワーから再計算する。

## 5. blocking item の 2 軸（UI の形を決めるrouting key）

- 選択肢の形: `enumerated`（2 つ以上列挙）/ `open`
- 決定様式（何が item を閉じるか）: `verification`（証拠が閉じる）/ `adjudication`（ユーザー裁定、`user: ` 行）/ `acceptance`（未確定のまま維持する決定。待機状態としては現れない）

プラグインの質問 UI への写像: `adjudication` × `enumerated` は選択肢提示の選択 UI（トレードオフ表示付き）、`adjudication` × `open` は自由記述、`verification` は UI を出さず検証 dispatch。`acceptance` を選ぶユーザーには現れない。

## 6. 回答の戻し方

ユーザーが adjudication に答えたら、答えは entry の決定文として記録され（update-issue の手順）、`user: ` 行は削除される。プラグインは回答の収集だけを担い、entry への適用は update に dispatch する。回答の待機を status やマーカーで保存しない。待っていることは `user: ` 行そのものが表している。
