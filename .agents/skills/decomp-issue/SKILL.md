---
name: decomp-issue
description: >-
  open な issue entry を独立した子 entry 群へ分割する依頼（「この issue を分割して」「この entry をいくつかに分けて」）に使う。
  分割を伴わない起票には使わない（create-issue）。文章の磨きや曖昧さ除去には使わない（polish-issue）。status 遷移、reopen、検証記録には使わない（update-issue）。
---

# decomp-issue

## Load the required skills

操作を始める前に必ず、以下のスキルを読む (両方このファイルが読み込まれたスキルディレクトリの兄弟として解決する)
- `issue-rules/SKILL.md`
- `create-issue/SKILL.md`

`create-issue` の手順（およびそれが導く kind skill）が entry の作成方法を定義している。
このスキルはその手順を再掲せず再利用する。

## Locate the parent entry

1. ユーザーが entry を指定する（パスか番号で、ファイル名のプレフィックスで解決する）。0 件または複数のファイルが一致する場合は質問する。
2. entry とその status を読む: done か closed の entry は子を取らない（`Parent link` の規則）。
   status が該当したら、分割できないことを報告して停止する。
3. `Parent link` の規則に従い、既存の子を導出して報告する。分割は既存の子の集合への追加として進む。

## Map the parent's work onto children

1. 親の Problem 項目と Acceptance Criteria 項目が、運び出すべき作業の単位である。
   子は自己完結した entry として設計する: 子それぞれの Problem と Acceptance Criteria は、親を読まなくても実行可能でなければならない。
2. ファイルを作成する前に mapping table を作る: 親の Problem 項目すべてと親の Acceptance Criteria 項目すべてについて、子（ドラフトの title で十分）と、それを受けるその子内の項目を指定する。
3. どの子も受けない親の項目はギャップである: ユーザーに質問し、すべてのギャップが解決されるまで何も作成しない。
   2 つの子が同じ項目を受けようとする場合は、項目を 2 つの子のどちらかに割り当て、重複をどう解決したか報告する。
4. 一度の分割がつくる階層は 1 階層である: 子は後で別の依頼により分割されうる。

## Create the children

1. `create-issue` の手順とそれが割り当てる kind skill に従って子各々を作成する。その手順には、ファイル名付け、番号の連鎖、すべての既存 entry（兄弟を含む）に対する重複検出も含む。重複検出が分割元の親 entry にヒットするのは分割で必至の状態で、そのヒットは作成を止めず、報告に加える。
2. 作成の後、子各々の `parent` キーを親ファイルのパスに設定する。子についてそれ以外は何も変えない。
3. どの段階でも親ファイルを決して編集しない。

## Check and deliver

1. mapping table を、作成されたファイルと子各々の kind とともに報告する。
2. 検査する:
   - 作成された子各々の `parent` が親ファイルのパスを指すこと
   - 親がまだ open であること
   - 親ファイルがバイト単位で不変であること
   - 運ばれずに残った親の項目がないこと
   番号の連鎖と entry の検査は `create-issue` の成果物として成立していなければならない。
