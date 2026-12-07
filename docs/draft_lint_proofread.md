# 検討（草稿・未決定）: proofreading-issue と lint-issue は要るか

polish-issue 実装に伴い、「純文章修正」と「構造修理」を報告-only のレーン外として空席にした。この 2 つをスキルとして作るべきかの検討メモ。決着したら本 doc は削除し、結論を README・rules・各 skill に反映する。

## 台帳: 3 レーンの現 owner と需要の発生源

| レーン | 内容 | 現 owner | 需要の発生源（実在の確認済みもの） |
|---|---|---|---|
| 構造修理 | 欠落セクション / 欠落 frontmatter キー / `{{` 残存 / 誤った条件文言 / 命名不備 | **無し**。update-issue と polish-issue は報告-only。`issue-rules/docs/sync_entries.md` は保守者 doc で、起点が「テンプレ変更の連鎖」と「ユーザーがパスを渡す」に限られ、依頼語では起動しない | update/polish が毎 run 報告する byproduct。sandbox の 0002-drift が実例（余剰セクション・research 固定 AC 項目の欠落） |
| 純文章（意味を変えない） | 綴り・言い回し・書式 / Goal を変えない `title` 同期 / 本文のテンプレ言語統一 | **無し**。update は「Goal が変わったときだけ title を追随」 | done entry での title 同期が concrete case（0007 検証で「Goal と title の対応は報告のみ」と確認） |
| 意味変更 | Goal/Problem/AC の精緻化 | `polish-issue`（open のみ・improvement table で根拠づけ） | 実装済み |

## 分割の原則: status ゲートの非対称がレーンを分ける

安全性の境界は「意味を変えないか」に尽きる。

- 意味を変えない修正（挿入のみ・綴り・Goal への同期）は done/closed でも安全。entry が検証した内容を書き換えないから。
- 意味を変える修正は open のみ。done entry の Goal・AC と証拠は一体で、片方の書き換えが黙ったままにもう片方の検証対象を変える（polish `Locate` 項3 の根拠）。

つまり lint と proofreading は**全 status で安全**で、polish だけが open ゲートを取る。この非対称は「同一作業の強弱モード」では吸収できない: ゲートが違う以上、規律の本体が違う。よって 3 スキル分割は構造的に正しい。1 つの `tidy-issue` ルーターに寄せる案は、ゲートの違いをルーターに持たせることになり rules 側の定義になるので不採用。

## lint-issue: 必要（作るべき）

1. **報告-only の発見に引き取り手が無い**。update・polish が構造所見を報告するたび backlog が積まれ、現状それを受ける起動可能な skill が無い。lint はこの needs の直接の consumer。
2. **手順は already decided**。`sync_entries.md` の判定表（自動は挿入のみ / 削除・改名・choices 外の値は報告のみ / 挿入は case 文言 > fallback の優先順）は議論・実測済み。lint はそれを consumer skill の手順として英語正本に書き下ろすだけで、定義の正本は rules に残る（doc を skill が参照する関係は作らない。移設ではなく写設）。
3. **`{{` 残存は完全な空白**。sync_entries は「rule 変更が原因でない」と範囲外を宣言し、update は報告のみ。充填基準（既定値・固定文言のみ、プレースホルダ本文は写さない）は rules に既にある。

想定スコープ（ドラフト）:
- 起点はユーザーが entry を名指し（番号・パス）。全件 scan の連鎖用途は `sync_entries.md` のまま両立させる。
- 自動適用は挿入のみ（frontmatter キー = rules 既定値 / セクション = 並び順 + case 文言 > fallback）。`status` は絶対に changed しない。
- `{{` 残存は frontmatter 値とセクションの固定文言に限り充填。本文の `{{` は content 要求なので報告のみ。
- 削除候補・改名候補・choices 外の値・命名不備・証拠系セクション内の誤った条件文言は報告のみ（ユーザー決定）。

## proofreading-issue: 必要だが後回し可

必要な根拠（構造的）:
- status ゲートの非対称そのもの。Goal を変えない title 同期、英語本文→日本語の言語 Invariant 修理、綴り修正は done/closed で安全だが、polish は原理上できない。
- 「絶対に意味を変えない」実行の契約。ユーザーが誤字と表記だけ直したいときに、意味変更が混入しないことを保証する skill は proofreading の契約（improvement table の意味変更なし版: 項目台帳 + 純書き換え + check で意味不変を担保）でしか表現できない。polish の table に「意味変更なし」行を混ぜると、polish の契約（意味変更が本体）が濁る。

後回し可の根拠:
- 需要の発生源が薄い。create はテンプレから one-shot で書くため copy 不良は作成時にほぼ消え、残りはユーザーが直近で直す。title 同期は実務上 Goal 変更に従うケース（= update 管轄）が大半。
- 作るとしてもスコープは小さい。監査中に元文の意味自体が曖昧だと分かったら、proofreading は解消せず polish へ回す（報告して再依頼を促す）。

## 起動語の住み分け（競合回避）

| ユーザーの言い方 | 割り当て |
|---|---|
| 整えて / 型に嵌めて / テンプレ通りに | lint |
| 見直して / 誤字を直して / 表記を統一 / 日本語に統一 | proofreading |
| 磨いて / 精緻化して / 具体化して | polish |

1 依頼が複数レーンにまたがる自覚（「全体を何とかして」等）は、現状は「各 skill が自レーンだけ試し、他レーンの所見は報告する」で扱う。entry 級 router は作らない（create の router は kind という rules 側の定義に基づくが、レーンは依頼文の強弱で決まり rules に載せられない）。

## 作るときの連動修正（未実施）

- polish の Check and deliver 納品行の括弧（「まだ存在しない skill の領分」）を兄弟への handoff に置換（報告 + 再依頼の案内。実行委譲はしない — decomp が create を委譲するのとは違い、レーンは相互排他）。※三レーン判別節は削除され、報告義務は納品行のみが担う（英語正本 2026-12-07 版）。
- README: スキル表 2 行・sibling 依存（lint → issue-rules、proofreading → issue-rules）・導入個数。
- update-issue の Check and deliver の報告-only 文は変更不要（報告の行き先が変わるだけ）。

## 未決

1. lint の `{{` 充填で、frontmatter の計算値（`title`・`updated`）が残存していた場合の扱い — `title` は Goal から再計算してよいか（意味を変えない同期のはず）。
2. 証拠系セクション内の誤った条件文言（例: Before Fix が `該当なし` だがテンプレの case は `再現手順不明`）は lint の自動適用か報告のみか。挿入でなく置換であり、文言そのものが entry の主張内容なので、ドラフトでは報告のみ寄り。
3. proofreading の「本文をテンプレ言語へ統一」は翻訳であり、翻訳は意味を変えないと呼べるか。rules の Invariant が要求する正規化なのでレーン内と考えるが、境界事例は user 確認を残す。
