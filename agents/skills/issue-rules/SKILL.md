---
name: issue-rules
description: >-
  Markdown の issue ファイルに関する定義専用のリファレンス。issue の作成や編集の際に参照すること。
---

# issue-rules

## Reference contract

1. このファイルと `templates/` フォルダは、issue ファイルに関するあらゆる定義の唯一の正本である。consumer スキル（issue ファイルの作成や編集を担うスキル。create-issue など）は、このファイルの全定義を選別せずに文言どおり適用しなければならない。
2. consumer スキルは作業を始める前に必ずこのファイルを読み込む。読み込み時は `issue-rules/` を自分のスキルディレクトリの兄弟として解決し、存在しない場合は **停止** して不足を報告する。記憶した規則や発明した規則で作業してはならない。
3. consumer スキルが持ってよいのは手順だけである。consumer スキルの中で定義を再掲するのはメンテナンス欠陥だ。食い違えばこのファイルが勝ち、食い違った文章はユーザーへ報告しなければならない。
4. 新しい定義は常にこのファイルへ書き、consumer スキルへは書かない。このスキル自体はいかなる操作も実行しない。これらの定義の編集はユーザーの仕事である。

## Issue folder location

1. issues フォルダはプロジェクトルートの `issues/` である。フォルダ名はこの正確な文字列に限る。`issue/`、`todos/` などの変種は認めない。

## Templates

テンプレはこのスキル自身の `templates/` フォルダに置く（パスはこのファイルが読み込まれたスキルディレクトリを基準に解決する）

1. `templates/` フォルダには自己完結の issue テンプレが入る。各テンプレは自身の frontmatter キーとセクションを列挙し、`template-type` キーが自身の kind を示す。
2. `templates/issue.md` が base である。全 kind 共通のセクションを含み、他のどちらの kind にも当てはまらない entry にも使う。他のテンプレは base の共通内容を意図的に複製している。base に対して各テンプレが追加するセクションこそが、その kind 固有のインターフェースである。
3. 定義済み kind、そのテンプレ、各自がカバーする対象:

| kind | template | covers |
|---|---|---|
| dev | `dev.md` | 状態を変える作業（不具合の修正、依頼の実装） |
| research | `research.md` | 知識の獲得そのものを目的とする作業 |
| base | `issue.md` | 他のどちらの kind にも当てはまらない entry と、性質が不明な entry |

この表は各 kind のカバー範囲を宣言する。entry にどの kind を割り当てるかの決定は、kind を割り当てる側スキルの手順である。

4. base entry の kind が後から確定したときは、その確定はユーザー決定である。entry は `template-type` キーの書き換えと、その kind 固有セクションの挿入で更新する。この作業を担うスキルはまだない。担い手が現れるまでは、ユーザーの明示的な指示でのみ更新を行う。
5. 新しい entry kind は、固有の `template-type` 値を持つテンプレとこの表の行を追加することで導入する。
6. base の意図的な複製は同期を保たなければならない。base か派生テンプレが変わるたびに、両者の `## ` セクション見出しを突き合わせ、差分を双方向で報告する。

## File naming

1. ファイル名は `<NNNN>-<kebab-slug>.md`。番号は 4 桁ゼロ埋め（例 `0012-login-timeout.md`）、slug は短い ASCII の kebab-case の要約である。slug は entry のアドレスであり、作成後に変えない。
2. 作成時に付いた番号はその後絶対に変わらない。番号の振り直しはユーザー決定である。entry は番号キーを frontmatter に持たない。番号はファイル名から読む。
3. 項目 1 の形は entry ファイルを規定する。`issues/` 内には entry でないファイルも合法に置かれてよい。それはいかなる手順の採番にも数えられず、スキルは明示的なユーザー指示なしにそれを書き換えない。

## frontmatter default values

1. キー一覧の正本はテンプレであり、各 placeholder 内の許される choices もテンプレが持つ。既定値の正本はこの節である。consumer は、別段の指示がない限り placeholder にそのキーの既定値を埋める。literal キーは literal を保つ。
2. キーと既定値:

| key | 作成時の既定 | 意味 |
|---|---|---|
| status | `open` | 許される choices はテンプレの placeholder が正本。新しい choices はテンプレ編集によってのみ追加される |
| template-type | 各テンプレ自身の literal | entry の kind。作成時に設定し、後から変えるのはユーザー決定 |
| created / updated | 計算値の `YYYY-MM-DD` | 作成日 / 最終編集日 |
| commit | `""` | この issue の変更を載せる commit。choices はテンプレの placeholder に置く |
| parent | `""` | この entry が別 entry の構成要素であるときの親 entry のパス。子側にだけ記録し、子の集合は常に link 検索から導出する。`""` は親なしを表す |
| blocked-by | `[]` | この entry の着手の前に完了を待つ entry のパス (list)。保存されるのは意思の表明であり、参照先が終端 status に達しているか否かは読み取り時に導出する。`[]` は依存なし |
| request | `null` | 唯一の現在の依頼（baton）。あるときは action (次動作) / detail (依頼の詳細) / requester (baton を置いた persona) / at (baton を置いた時刻) の map。書き換え自体が手渡しで、その事実の記録だけが会話スレッドに載る。実行者の指定はここに持たない |

3. 作成時に計算されるキーは created、updated、そしてファイル名の番号である。
4. entry は割り当てのキーを持たない。実行者の割当は保存しない。dispatch の瞬間に決まり、行動した persona はコメントと evidence の筆者位置に記録される。persona は「誰がそれをやったか」の位置にだけ出現し、「誰がやるべきか」を問う位置は設計中に存在しない。

## Status

issue は 3 区分に分ける。区分名は固定のインターフェース用語で `blocked`（まだ着手できない）、`ready`（着手可能な）、`settled`（終了）である。status と 3 区分の対応は下の表の区分列が正本で、1 つの status が複数の区分を跨いでよい。
区分の成否は保持せず、読み取り時に導出する:

- `blocked`: open の entry で、読み取り時に Questions 節に state が `open` の question を 1 つ以上持つもの。kind が `adjudication` の open question は、特にユーザーの決定を待っていることを示す
- `ready`: open の entry で、読み取り時に Questions 節に state が `open` の question を持たないもの
- `settled`: status が done または closed の entry。done は証拠に基づく決着、closed は事務に基づく決着で、区分は Goal の達成を主張せず追及の終了だけを主張する

| status | 区分 | 意味 |
|---|---|---|
| open | `blocked` / `ready` | Goal の終端状態にまだ到達も検証もされていない。entry はまだ追及されている作業を表す。2 区分のどちらにいるかは保持せず、読み取り時に Questions 節から導出する |
| done | `settled` | Goal の終端状態が達成済みと検証された。検証記録（Evidence）は entry 自身の中に載る |
| closed | `settled` | この entry では以後作業を行わない。Goal が達成されたか否かは何も主張しない。到達は常にユーザー決定である。entry の却下、作業を子 entry 群へ移すこと |

done への遷移は entry の kind の検証ゲートが満たされたとき機械的に起き、機械的チェックは担当エージェントの仕事として留める。kind の検証ゲートが問われる done 遷移の直前に、担当エージェントは変更を commit し hash を entry の `commit` key に書き込み、その commit の変更であることを示す検証 evidence を entry に記録しなければならない。コード変更を伴わない親 entry はこの commit 要求の対象外で、commit キーは空のままでもよい。
base kind は機械的検証を持たない。base entry の done は機械的に起こさず、AC の目処と共通条件が満たされたとき担当エージェントが done 候補として報告し、遷移はユーザーの明示的な指示でのみ行う。
どの entry の done ゲートにも共通条件として、Questions 節に state が `open` の question がゼロでなければならない。leaf も親も同じ条件を負う。
子 entry を持つ entry の done ゲートは、読み取り時に次のすべてが成り立つとき満たされる。
(a) link 検索で導出される全ての子が `done` である。`closed` の子は認められず、1 つでもあればゲートは成立しない。
(b) 親がまだ所有している各 AC を支える evidence が、親の直近の reopen 以降に存在する。
このゲートは他の kind と同じ機械ゲートで、例外を持たない。
closed の子がいてゲートが成立しないときの出口は 3 つある。子 reopen する、AC を親に戻して親が証明する、Goal と AC を書き換えてから閉じ直す。いずれもユーザー決定である。
open 子を残したまま親を done / closed にする操作は、open 子とその status を添えてユーザーへ報告したあとだけに通る。

closed への遷移はユーザーの明示的な指示でのみ到達でき、エージェントは遷移条件を報告するだけで自分では行えない。done から closed への直接遷移は禁止で、まず open へ reopen してから閉じ直す。

done / closed からの復帰は reopen でだけでき、open に戻す。終端の出口は reopen のみ。
evidence の有効性は標識では保持しない。読み取り時に、evidence の日付と直近の reopen の日付を比較して決まる（直近の reopen より前の evidence は done ゲートに算入されない）。

## Questions (blocking items)

1. question は entry の AC の主張の中に残った未知変数である。entry を ready にしてよいのは、state が `open` の question の数がゼロのときに限る（導出規則は Status 節）。置き場は entry 本文の Questions 節の yaml block で、行形はテンプレが定義する。
2. 各 question はつぎの field を持つ:
   - `kind`（何によって question が閉じるか）: `verification`（実測の証拠が閉じる）/ `adjudication`（ユーザーの決定が閉じる）/ `acceptance`（未確定のまま維持する決定が閉じる）
   - `shape`（答えの形式）: `enumerated`（2 つ以上の選択肢が列挙できる）/ `open`（列挙できない）
   - `state`: 初期値は `open`。閉じた状態への変遷は操作結果（answer、accept、evidence による observe）でのみ起き、`state` を手で書き換えない。閉じた question は record を消さず `state` を `closed` に変え、閉じた経路を `resolved_by` 行として添える（`verification` は EV 参照、`adjudication` は `answer (日付 persona)`、`acceptance` は `accept`、随行による移住は `moved (<移動先の entry アドレス>)`）
   - `qid`: entry 内で一意の番号。evidence と決定文が引くための本文内参照で、ファイル横断のアドレスではない。entry をまたいで同一 qid が存在してよい

   これらの field は保存する。分類標識を行に打って浮かべると、次の編集で漂う。question は qid で一意に名付けられた実体であり、更新はその実体にだけ向かうので、漂いは構造的に起きない。

3. 記録と検証結果から導出できる問いは question にせず、結論を対応するセクションへ決定文として記録する。この規則は kind によらず成立する。`adjudication` は、entry の記録と検証結果から導出できないときだけ成立する。`verification` は機械的検証を持つ kind（dev）の entry で最も自然に出現するが、この条項の成立条件は kind と無関係である。
4. `enumerated` の question は `options` に選択肢とその `gains` / `losses` を添える。選択肢と、各選択肢が得させるものと失わせるものまでが提示の材料で、重み付けはユーザーの判断に属する。トレードオフの数式化は試みず、プロンプトやスキルへ持ち込まない。
5. 着手の権限: 既存 entry に対する作業操作（polish、split、exec、既存 entry を対象とする create の dispatch）は、つぎのどちらかが成立するときだけ行ってよい。
   (a) ユーザーが entry と作業を明示的に指示している。
   (b) 読み取り時に entry が ready であり、その作業が entry の `request` と一致している。
   どちらもない操作は、ready でない理由（open question の存在）と `request` の不在または不一致を添えて報告してからでないと着手できない。open であることは ready を意味しない。
6. 着手待ち: 保持に専用の標識は不要で、一致する `request` のない entry は読み取り時に自動的に着手権限の外にある。何が待たれているのかを読み手が知らないと困るときは、理由を会話スレッドに履歴行として残すか、待つ内容そのものを `adjudication` の question として Questions 節に載せる。着手待ちの解放は、新しい request を置くかユーザーの指示で起きる。

## Parent link

1. 親子の link は子 entry 自身の frontmatter key `parent` だけに保存される。親 entry は child link を一切持たない。子の集合は読み取り時の link 検索からだけ導出される。
2. 親 entry は open / done / closed のどの status でも、open な子を持ち続けてよい。親 closed × 子 open の共存は不変条件に違反しない。
3. open 子を残したまま親を done / closed にする操作は、open 子とその status を添えてユーザーへ報告したあとだけに通る。報告なしの操作は禁止。
4. 1 つの AC は同じ時点でちょうど 1 つの entry が所有する。所有とはその AC 行が載る entry に存在することで、AC 行は 2 つの entry に同時に現れない。分割での AC の子はへの受け渡しは移動であってコピーではない（親から行を消し、子へ載せる）。3 出口の「AC を親に戻す」も同じ移動の逆向きである。

## Conversation thread

- 会話スレッドは entry の追記専用の履歴である。コメントは entry に対して直前に何がされたかと、request の移動のような手渡しの事実を記録する。バトンそのものはここに置かず、frontmatter の `request` が持つ。
- 追記は受け付ける唯一の書き込みである。追記されたコメントを編集・削除してはならない。
- 作業単位は、後続の担当者が読む価値のある成果物として残すべき発見または変更 1 件につき 1 件のコメントを残す。
- コメントの筆者は実際に行動した persona である。persona は使い捨てでもよく、筆者が記録するのは「誰がそれをやったか」だけである。entry が今誰の作業かは、筆者でも frontmatter でもなく request と読み取り時の導出が決める。
- コメントは決して evidence ではなく、status を動かすことも evidence を成立させることもできない。
- consumer の手順が、どのスキルがコメントを追記し何を書くかを決める。

## Fixed wording

固定文言はテンプレの placeholder とこの節の両方で定義される。テンプレ placeholder の選択肢に含まれる語は placeholder がその場での正本で、この節が定義するのは entry 間で意味を共有する固定の語と行形だけである。

- `Not applicable`: 空セクションの fallback。本文を持たないテンプレセクションに決まった空欄文言が無いときは、この固定文言だけを置く。セクションの削除は依然として禁止
- `[]`: frontmatter の空欄文言。blocked-by 無し、Questions 節の変数無し
- `null`: request 無し（baton が置かれていない）
- `- YYYY-MM-DD persona名: comment`: 会話スレッドの全コメントの固定行形。date は作業の日付、persona名 は行動した persona 名
- `none`: コメントを 1 件も持たない会話スレッドの文言
- `pending`: research の Conclusion がまだ結論を持たないことの作成時標識

撤去した固定文言（案 A 形との差分）: `stale: pre-reopen record...` は evidence 日付と reopen 日付の読み取り時比較に置換、`Next: ` は frontmatter request に置換、`user: ` は question の kind 表現に置換、research の固定 AC 項目は「全 question が閉じるか acceptance 済み」の導出に置換。

## Scripts

このスキル自身の `scripts/` フォルダには、このファイルの定義の機械的導出物だけを置く（パスは `templates/` と同じく、このファイルが読み込まれたスキルディレクトリを基準に解決する）。

1. `scripts/entry_triage.sh` は Status 節・Questions 節・Fixed wording 節の導出ビュー（ドロワー: `user-blocked` / `verify-pending` / `ready` / `awaiting-request` / `unpolished` / `asks`）の唯一の機械的実装である。既定の issues フォルダはプロジェクトルートの `issues/` で、第 2 引数で変えられる。
2. ドロワーを導出する consumer・プラグイン・運用手順は `scripts/` 内のスクリプトを実行して導出し、独自パーサを作ってはならない。スクリプトは読み取り専用で、entry を編集しない。
3. Status・Questions・Fixed wording の定義が変わるときは、同じ変更単位でこのスクリプトを追従させなければならない。実行時にエラーや結果のズレが出たら定義とスクリプトのメンテナンス欠陥としてユーザーへ報告する。

この節はスクリプトの存在と契約を定めるだけで、issue-rules 自身のいかなる操作も実行しない（Reference contract 条項 4）。

## Invariants

本文の言語は選択したテンプレに合わせる。本文はテンプレの言語で書き、フォルダ内の既存ファイルの言語に左右されない。

テンプレにないセクションを追加してはならない。まずユーザーへ尋ね、承認を得たときだけ追加できる。

frontmatter キー、固定文言、およびテンプレのセクション見出しはリファレンスとしてのインターフェースである。consumer の手順はこれらを直接名乗ってよい。名指しの権威は常に読み込まれた現在のテンプレであり、記憶した見出しに依ってはならない。

consumer スキルは他のスキルをスキル名と成果物でのみ参照し、他のスキルの手順の節や item を住所にしない。
 consumer は機械的導出をスキル名と成果物（`issue-rules` の `scripts/` など）で名乗ってよい。それは住所禁止が禁じている節・item への参照ではない。
