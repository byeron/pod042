---
created: 2026-12-22
updated: 2026-12-22
status: design
title: 夜間ルーティング設計
---

# 夜間ルーティング設計

現在のスキル群（create / exec / polish / split / issue-rules）の上で、夜間自動化プラグインが何をいつ誰に渡すかを定める。
DSH 実装機構（セッション生成、prompt 配送、preset）の検討は本書の対象外で、設計が確定してから `dsh-doc` で当たる。
プラグインの読み取り契約とドロワーの定義は `docs/agent_ready_plugin_notes.md` を正本とし、本書は重複せず時刻と承認だけを追加する。

## 承認モデル: 夜間実行・全項目対話承認

就寝前のダイジェストセッションで全項目をユーザーに確認し、承認された作業だけを夜間に走らせる。
承認は対話的であり、未承認の編集は起きない。計算リソースの空きはゼロになる。
朝のセッションは実行報告の受け取り専用にあり、新しい承認は取らない。

時間帯の区切りは次の 3 つである。

1. **夕方のダイジェスト**（ユーザー在席）: 質問の収集と、作業提案の承認。
2. **夜間**（ユーザー不在）: 承認済み dispatch の実行のみ。新規の dispatch は始まらない。
3. **朝のレポート**（ユーザー在席、任意): 実行結果と、実行が新たな質問へ変換した事実の読み上げ。承認は発生しない。

## 夕方のループ

1. ドロワーを再計算する（plugin notes §1 の読み取り契約）。プラグインが保持する lease registry だけを差し込む。
2. `user-blocked` の question から順にユーザーへ提示する。`adjudication × enumerated` は選択肢と gains / losses を載せ、`adjudication × open` は自由文を求め、`acceptance` の open は未確定宣言の有無を尋ねる。
3. 得た回答ごとに exec のゼロ作業量単位（question 閉鎖）を dispatch する。dispatch は承認そのものなので着手権限の条件 (a) を満たす。
4. 閉鎖の dispatch が終わったらドロワーを再計算する。回答が entry を ready へ移した場合、同じ夕方の後段でその entry が作業提案に現れる。
5. 作業提案を提示する。写像は plugin notes §2 のとおりで、本書は夜間固有の分を追加するだけである。
   - `ready ∧ request 一致 ∧ lease なし` → exec の dispatch 可否
   - `verify-pending` → 検証の dispatch 可否（空振りリスクは §「空振り」参照。リスクの説明を添えて聞く）
   - `awaiting-request` → 「baton を置きますか」。置くなら次作業をユーザーに尋ね、答えた内容で exec の request 設置単位を dispatch する。プラグイン自身は request を書かない
   - `unpolished` → polish の dispatch 可否
   - split の提案は §「split 提案」の条件が成立するときだけ載せる
6. 承認された dispatch を起動し、lease registry に claim を記録する。起動数はプラグインの設定上限（既定 2）で抑える。

## 夜間の約束

- 実行されるのは承認済みのセッションだけである。セッションは自分の作業単位を完了したら終わり、次の dispatch を自分では始めない。次作業の宣言は entry の `request` と thread 履歴を通じて翌夕方の提案材料になるだけである。
- 実行が再現手段の壁などに当たったら、exec の手順（Close questions item 2）で question を open のまま `adjudication` へ変換し、thread に事実を残して終わる。プラグインは理由を推定せず、翌夕方のドロワー再計算がそれを `user-blocked` として拾う。
- 実行の失敗・クラッシュは lease の TTL（実行設定 + 余裕。既定 4 時間）で解放される。TTL 切れの claim は翌夕方のレポートに「未完了の疑い」として載り、entry 側には何も書かれない。
- 夜間に新しい question が生まれた場合、閉鎖も回答も待たず、翌夕方の質問リストへ回る。

## 権限と書き込み境界

- プラグインは entry を一切編集しない。entry への書き込みはスキルを持つセッションの dispatch で行われる（plugin notes §3）。
- 承認済み dispatch は着手権限の条件 (a) そのものである。`request` の一致は (b) の代替経路であり、夜間の承認フローは (a) を使うので、dispatch 前に request を設置する必要はない。
- dispatch payload は最小限にする: entry アドレス（path または slug）、作業の action / detail、requester としての行動者 persona 名、at の日付。rules・templates・手順の本文は埋めない。実行セッションが正本を読む。
- request の設置と更新はスキル run の側で起きる（exec の Close the work unit）。プラグインは request を書かないため、バトンの履歴は entry 側に一本の線として残る。

## lease registry

- プラグインの自前状態に保持する。列は entry の slug、session id、起動時刻、TTL、解放の有無。
- `active lease あり` は読み取り時導出である（最後の claim が未解放 ∧ TTL 内）。entry ファイルには lease を書かない（plugin notes §5）。
- 同一 entry への二重 dispatch は claim の存在で防ぐ。dispatch が終わっても claim は TTL まで残し、朝の報告で解放する。
- registry を失っても entry の真実は損なわれない。再計算と thread 履歴だけで夜の結果は復元できる。

## 空振り

検証 dispatch が再現手段不足で空振りする問題は、routing に解決を置かない。
再現手段の所在は世界の実測でしか分からない。dispatch された run が壁に当たり、exec の手順で `adjudication` question へ変換する。
plugin notes §3 の「拾う前に request 一致を確認し、baton が無ければ dispatch しない」は (b) 経路（ユーザー指示なき自動拾い）に適用される約束で、夜間の承認 dispatch は (a) なのでこの条項の制約を受けない。区別を明確化するため、plugin notes §3 の該当行にこの一文を補う。

## split 提案

- split の提案は直近の polish 報告（プラグインが収集した成果物）に分割候補が載っているときに限る。
- entry 数・question 数などの機械しきい値から split を提案しない。groupability の判断は split の分割可能性ゲートが担い、夕方の dispatch でゲートが止まれば「磨き直しが次作業」として報告される。

## 朝のレポート

- 実行したセッションの一覧と結果、閉じた question、設置された request、TTL 切れの疑い、翌夕方に回った question を読む形すべて再計算から出す。
- 承認は取らない。ユーザーが朝に追加の指示を出した場合、それは通常の (a) としてどのスキルへも渡せる。

## 不変条件のまとめ

1. entry 側へ保存されるのはプラグインの状態ではないものだけ。lease・digest・報告はプラグイン側の状態に閉じる。
2. 夜間は承認済みのものだけを走る。連鎖 dispatch は無い。
3. 壁は question に落ちる。プラグインは世界を推定しない。
4. 提案は機械読取と直近のスキル報告からのみ出る。推定での提案は無い。
