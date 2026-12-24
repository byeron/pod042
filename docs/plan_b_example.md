# 案 B の具体例: entry 042 の一生

案 B のプリミティブと物理エンコーディングを、架空の entry 1 本で示す。テーマは実運用と地続きにして、agent-ready 夜間仕組みのプラグイン開発 entry にした。

## 登場人物と道具

- `issue` CLI が唯一の書き込み口（`ask / answer / observe / check / request / reopen / claim`）
- ファイルは CLI の私的ストレージ。人間は読めるが、書くのは原則 CLI
- ファイルに保存してあるのは **身元・意思・履歴**だけ。チェックボックス、ready、stale、ユーザー待ちの有無はどれも保存されていない

## ファイル 1 点（2026-12-19 時点）

````markdown
# issues/042.md

---
id: "042"
kind: dev
status: open
parent: issues/038.md
blocked-by:
  - issues/039.md        # これは done。依存は満たされている
request:
  action: implement
  detail: Q2 の実測結果を dispatch 判定に反映する
  requester: polisher
  at: 2026-12-19T22:10+09:00
---

## Goal

agent-ready 抽出プラグインが 4 ドロワー分流で dispatch 提案まで到達する。

## Acceptance Criteria

- AC1: ready / user-blocked / verify-pending / unpolished の 4 分流が実データで分かれる
- AC2: ユーザー回答が question id 1 個の動詞呼び出しで entry に記録される

## Questions

```yaml
- qid: Q1
  kind: adjudication
  shape: enumerated
  state: answered
  ask: 夜間 digest を保存するか毎晩再計算か
  options:
    - label: 保存しない（毎晩再計算）
      gains: ビュー非保存の原則が壊れない
      losses: 晩ごとの比較がその場ではできない
    - label: JSONL に保存する
      gains: 比較と監査ができる
      losses: 保存ビューの stale 問題が設計に再発する
  answer:
    choice: 保存しない（毎晩再計算）
    rationale: 比較は event ログから再構成できるため保存は不要
    by: user
    at: 2026-12-18T21:02+09:00
- qid: Q2
  kind: verification
  shape: open
  state: open
  ask: 実セッション 10 晩で誤 dispatch がゼロか
```

## Evidence

- EV1  2026-12-17  codex    4 ドロワーのフィクスチャ分流実験ログ        → AC1
- EV2  2026-12-15  polisher 旧方式 digest の誤質問率メモ                → Q2

## Thread

- 2026-12-15T14:02 polisher: EV2 のメモを残す
- 2026-12-17T09:11 codex: check AC1 --evidence EV1
- 2026-12-18T20:40 user: reopen（Q1 の前提が変わったため）
- 2026-12-18T21:02 user: answer Q1 --choice 保存しない
- 2026-12-19T22:10 polisher: request --action implement（Q2 反映のため）
````

## この時点で CLI が導出するもの

```console
$ issue status 042
open / blocked

$ issue ready 042
false:
  - Q2 が open（verification）→ 検証 dispatch で閉じられる
  - AC1 の check は reopen(12-18 20:40) より前の証拠 EV1 に依存 → 再検証待ち
  - blocked-by 039 は done → 依存は満たす

$ issue ask-user 042
（質問なし）
  Q1 は answered。Q2 は verification なのでユーザーへの質問ではない。
  night digest に「やる/やらない」は 1 件も出ない。

$ issue next 042
verify Q2 → dispatch 可（実測 10 晩のログ収集タスクとして実行できる）
```

`stale` に注目したい。現行では `stale: pre-reopen record, not evidence...` という文字列標識を書き、全編集者が維護する責任を負う。案 B では reopen が event、証拠が timestamp 付き record なので、`EV1.created_at < reopen_at` という**比較**だけで同じことが決まり、標識そのものが消えている。AC1 のチェック状態も保存されていない — ファイルの AC 節には checkbox が無く、check は event に過ぎない。

## 夜一晚の物語

1. 夜間仕組みが `issue next 042` を読む。ユーザー質問ゼロ、verify dispatch 1 件。「実行しますか?」ではなく**検証 dispatch の提案 1 行**だけが通知に出る
2. 実測が終わり `issue observe 042 Q2 --evidence EV3` を実行。Q2 の state が evidence 由来で閉じる
3. 同じ導出が `ready: true` に反転。`request`（12-19 の implement 依頼）と owner が揃っているので、次晩の仕組みは「codex に dispatch しますか?」と聞く — やる/やらないではなく、**誰に走らせるか**の確認
3. 同じ導出が `ready: true` に反転。`request`（12-19 の implement 依頼）は未 claim（active lease なし）なので、次晩の仕組みは「誰に走らせるか」を確認する — やる/やらないではなく、実行者の選択。承認されれば `issue claim 042 --persona codex` が lease を残す
4. AC1 の再検証は別途 `issue check 042 AC1 --evidence EV4`。EV4 は reopen 後なのでゲートに算入される

## 読み取りの住み分け（復習）

| 保存（ファイルに書く） | 導出（CLI が計算） |
|---|---|
| status・owner・parent・blocked-by・request | ready / blocked / settled |
| question の構造と state（answered は回答という事実） | ユーザー待ちの有無（open adjudication 数） |
| evidence の timestamp と参照 | stale（reopen との比較） |
| thread の追記行 | AC の check 有効性、done ゲート |

この entry に `user: ` も `Next: ` も `stale:` も `- [ ]` も無い。固定文言が 4 つ減り、それぞれが「実体 + 比較」に置き換わっているのが案 B の中身である。

## 割り当ての意味論

`request` に実行者は入らない。request が表すのは intent（action・detail・requester）だけで、せいぜい capability 制約（「リポジトリ書き込み権が必要」）まで許す。persona 名を intent に混ぜないのは、現行規則の「コメントが記録するのは誰が行動したかであり、誰に割り当てられたかではない」を保存層でも守るためだ。

実行者は dispatch の瞬間に決まる。仕組みまたはユーザーが実行者を選び、`issue claim <id> --persona <name>` が session id と TTL を持つ lease event を残す。クラッシュすれば TTL 切れで自動解放され、「active lease あり」のビューが二重 dispatch を防ぐ。現行の `owner`（割り当ての保存）は不要になる。lease の実態は event であり、frontmatter に cache した瞬間に TTL 切れで frontmatter が嘘を書く stale 問題が再発する。active lease は「最後の claim が released でも TTL 切れでもないか」の導出で足りる。

persona の不変条件は「**行動者の位置にだけ出現する**」ことだ。出現箇所は `request.requester`（バトンを置いた者）、evidence の筆者、`answer.by`（裁定者）、claim lease、thread の各行の 5 種で、全部「誰がそれをやったか」の位置である。assignee、つまり「誰がやるべきか」「誰がやる予定か」を問う位置は設計中にどこにも存在しない。

## ユーザーの手書き面

案 B ではユーザーの形式的な行為（answer・accept・reopen・close）も全部動詞経由になる。これは事故ではなく狙いで、ユーザーの行為は entry 上で最も価値の高い状態遷移であり、「いつ・誰が・什么の rationale で」が正確に記録される必要がある。決定が thread の行間に埋もれるのが現行の一番壊れやすい点だった。

手書きの席は残る。Goal と AC の文言は純粋な散文で、goal 編集がユーザーのみという現行の帰属そのままに、ユーザーの手になる席である。question の ask 本文や option の得・失も散文スロットで、CLI が作っても文は人間の言葉だ。thread の 1 行 append は行形が単純なので手で追記でき、lint が読み取り時に形を検証する。

線引きの結論: 散文スロットは手書き可、event・lease・question state・参照リンクは動詞必須。後者は timestamps と atomicity を人間の手が持てない性質だからである。実運用ではユーザーはすでにエージェント経由で書くので、「手で書く」の大半は「自分の言葉を動詞の引数に載せる」ことへ移行し、プラグインの回答フォームがその席になる。

人間用フォーマットの運用もこの路線で足りる。人間は free-form のメモを書く（現行なら kind `issue` のテンプレがそのまま受け皿で、案 B では `issue note` の引用付き event）。定型へ書き換えるのはスキル側で、現行の polish がまさにその動詞、`unpolished` ドロワーが「まだ人間用フォーマットのまま」の振り分けになっている。書き換えが安全になる条件は 2 つ:

- 変換は意図を発明しない。導出できない曖昧所は `user: ` 質問として立ち返す（adjudication の導出可能性条項そのもの）
- 原文は thread に引用で残し、変換後の構造が provenance で参照する。entry が人間の言葉を吞み込むと「言ってない」問題が起きる

## 現行フォーマットとの差分

表の「出どころ」列にある案 A は、2026-12 の再設計議論で案 B と同時に出た対案（現行実装の段階的進化）を指す。採用されたのは案 B で、検討記録（`docs/redesign_proposals.md`）は移行完了に伴い docs から削除済み。「案 A の 1」などの番号は、その検討記録の提案番号への歴史的な参照として残している。

| 現行 | 案 B | 出どころ |
|---|---|---|
| （なし） | `blocked-by` frontmatter（意思の表明なので保存してよい） | 案 A の 3。段階導入可 |
| thread 末尾の `Next: ` 検索 | `request` frontmatter（1 件の書き換え式レコード） | 案 A の 1。段階導入可 |
| Blocking Items 節の `user: ` 行 | questions（qid 付き yaml） | 案 A の 2 + 実体化 |
| AC の `- [ ]` checkbox | check は event。AC 節に保存しない | 案 B のみ |
| `stale: pre-reopen` 標識 | 消滅。reopen event と evidence timestamp の比較で導出 | 案 B のみ |
| `owner`（割り当ての保存） | claim event（lease。session id + TTL）。active lease は導出 | 案 B のみ |
| `title`（期待状態型の見出し） | 廃止。表示名は `issue ls` 等で Goal から導出（list なら先頭 + 件数）、アドレス性は filename slug が担う。title は現行テンプレで Goal と placeholder が同一の第二の真実で、goal 改訂や reopen のたびに最も古くなる値 | 案 B のみ |
| status / parent / kind / thread | そのまま | 核 |

frontmatter に増える 2 つは案 A からも個別に载せられる互換追加で、消える 3 つ（`user: `・`Next: `・`stale:`）の方が案 B 固有の決断である。案 A は足すだけ、案 B は足したうえで固定文言を退蔵する、という境界がこの表に一致する。
