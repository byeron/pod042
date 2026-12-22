---
name: decomp-issue
description: >-
  open な issue entry を独立した子 entry 群へ分割する依頼（「この issue を分割して」「この entry をいくつかに分けて」）に使う。
  分割を伴わない起票には使わない（create-issue）。文章の磨きや曖昧さ除去には使わない（polish-issue）。status 遷移、reopen、検証記録には使わない（exec-issue）。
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
4. mapping を始める前に、分割可能性のゲートを通す。すべての Acceptance Criteria 行が主張と `approach:` を持ち、work stream（「他に何も待たずに done を宣言できる組」）への grouping が親の記録だけから決まること。このゲートは entry の状態に対する条件であり、他のスキルの実行履歴やフラグは参照しない。
   決まらないなら停止し、grouping を決めている AC と、決まらない理由（approach 未定、AC の範囲未確定、state `open` の question が grouping を塞いでいるならその qid）を報告する。次作業が明確なときだけ、それを内容とする request を置いてよく（requester はこの run の行動者 persona）、手渡しの事実の履歴行 1 本を会話スレッドに残す。何も置いていないなら、何も置かないで報告する。

## Map the parent's work onto children

1. 分割単位は AC グループ（work stream）である。グループとは「他に何も待たずに done を宣言できる」AC の組であり、1 つのグループが 1 つの子 entry になる。
   子は自己完結した entry として設計する: 子それぞれの Problem と Acceptance Criteria は、親を読まなくても実行可能でなければならない。
2. ファイルを作成する前に mapping table を作る: 親の Problem 項目すべてと親の Acceptance Criteria 項目すべてについて、子（ドラフトの slug で十分）と、それを受けるその子内の項目を指定する。
3. どの子も受けない親の項目はギャップである: ユーザーに質問し、すべてのギャップが解決されるまで何も作成しない。
   1 AC はちょうど 1 つの子だけが受け取る（issue-rules `Parent link` の 1 AC 1 所有。移動であってコピーではない）。2 つの子が同じ AC を求めたら、片方に割り当て、重複をどう解決したか報告する。
4. 親 Questions 節の state が `open` の question 各々も mapping table に載せる。行き先は閉じる主体が決める。
   - `adjudication` は随行する AC に従い、その AC を受け取る子へ移る
   - `verification` は実測を観察する子へ移る
   - 随行先が決まらない question はギャップとして扱い、item 3 の手順で尋ねる
5. 一度の分割がつくる階層は 1 階層である: 子は後で別の依頼により分割されうる。
6. 分割で兄弟が互いに完了を待つ関係が生じるとき、待つ側の子の `blocked-by` に待たせる子のパスを記録する。充足は読み取り時の導出であり、このスキルは充足状態をどこにも書かない。

## Create the children

1. `create-issue` の手順とそれが割り当てる kind skill に従って子各々を作成する。その手順には、ファイル名付け、番号の連鎖、すべての既存 entry（兄弟を含む）に対する重複検出も含む。重複検出が分割元の親 entry にヒットするのは分割で必至の状態で、そのヒットは作成を止めず、報告に加える。
2. 作成の後、子各々に次の設定を行う:
   - `parent` キーを親ファイルのパスに設定する
   - 随行した question を子の Questions 節に書く。qid は子の中で新たに採番し、provenance に行き先の由来（元 entry の slug と元 qid）を記録する
   - 兄弟待ちがある子の `blocked-by` を設定する（item 6 で決まった分だけ）
   子について他は何も変えない。
3. 運ばれた AC を親から外す。移動であってコピーではないので、運ばれた AC 行は親ファイルから削除する。
4. 随行した adjudication question の親側 record を閉じる。record を消さず `state: closed` に変え、`resolved_by: moved (<子の slug>)` を追記する。
5. 分割マッピング（どの AC がどの slug へ移ったか、どの question が随行したか）を 1 行の履歴として親の会話スレッドセクションに追記する。依頼文は書かない。
6. 親ファイルへの変更は item 3〜5 に限定する。Goal、Background、Problem、Evidence、残った AC 行、他の frontmatter キーは変えない。

## Check and deliver

1. mapping table を、作成されたファイルと子各々の kind、question の随行一覧とともに報告する。
2. 検査する:
   - 作成された子各々の `parent` が親ファイルのパスを指すこと
   - 親がまだ open であること
   - 親ファイルの差分が item 3〜5 の whitelist（運ばれた AC 行の削除、随行 question record の `moved` 閉鎖、会話スレッドの履歴行 1 本）だけであること
   - 運ばれずに残った親の項目がないこと（Goal と Background は残ってよい）
   - 運ばれた AC 行が親に残存していないこと、子側にだけ存在すること
   - 随行した question が親側で `moved` により閉じられ、子側に新 qid + provenance で存在すること
   - 1 つの AC がちょうど 1 つの entry だけが所有していること（全 entry を cross-read して検査する）
   番号の連鎖と entry の検査は `create-issue` の成果物として成立していなければならない。
