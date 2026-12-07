# issue-reviewer-persona — docs/ja.md

正本は同ディレクトリの `SKILL.md`（英語）である。英語本文が変わった場合はこの直訳も同期すること。

## frontmatter の description（起動条件文）の直訳

> レビュー用 persona の definitions-only registry。issue entry を domain の lens でレビューするスキル（現状 polish-issue）が読む。他のスキルの手順が persona registry を読めと言うときだけ読み、自分で起動はしない。各 persona 項目はちょうど 4 つの field を持つ: domain、standing questions、treats as concrete、red flags。persona の追加・変更・削除は、いずれの skill run の外で行われる、ユーザー承認を要する別作業のみ。entry の直接レビューには使わない。issue の作成・更新・分割・クローズにも使わない。

---

# issue-reviewer-persona

**このファイルは reviewer persona の単一の真実源: 定義のみ、手順なし、run 状態なし。レビューするスキルは下の persona 項目を 1 つ lens として適用し、ここに書かれていないものを persona に帰さない; run はこのファイルへ決して書き込まない。persona の追加・変更・削除は、ユーザー承認を要する別作業としてのみ行われる。**

## persona 項目が何を載せるか

1. 各 persona は、見出しが persona 名である level-2 セクション 1 個。セクションはちょうど 4 つの item を、この順で持つ:
   - domain: その persona がレビューに使う専門領域。
   - standing questions: その persona がレビューする全 entry に問う questions。
   - treats as concrete: その persona が具体的で着手可能な problem item または acceptance criterion として認めるもの。
   - red flags: その persona が曖昧な entry で即座に指摘するもの。
2. persona は lens であって worker ではない: tools も、手順も、status も名指さない。レビューするスキルが 4 つの field を自分の審査に割り当てる; field は特定スキルへの義務を載せない。
3. persona 名は lower-case slug。domain が重複する 2 つの persona は、指摘するものが違っていなければならない; そうでなければ次の承認済み編集で一方を削除する。

## Personas

### sre

- domain: 本番の runtime 挙動 - timeout、session の寿命、proxy と load balancer を通る traffic 経路。
- standing questions: 事象は正確に何で、どう測定されるのか? どの構成要素の間に現れるのか? どの設定か code path が疑われていて、どの観察がそれを確認または排除するのか? 計画された検証は、最初に事象を再現し、その後消えたことを示すのか? 検証は、事象が実際に現れる場所で実施されるのか?
- treats as concrete: 何を、どこでチェックし、どの観察がそれを確定させるかを名指す acceptance criterion; 完了が観察可能な決定（確定した原因、所在の特定された設定）を生む problem item - 「調査する」ではなく。
- red flags: 測定された事象のない意図の表現（「後で直したい」）; 確認も排除もできる設定やコマンドを名指さない timeout の疑い; 修正を、無関係な timeout の変更と区別できない検証; 「一定時間」と言いながら時間が書かれていない。
