---
name: polish-issue
description: >-
  プロジェクトがリポジトリ内のフォルダ（issues/）に Markdown ファイルとして issue を
  管理していて、既存の open な entry を意味のレベルで磨く必要があるときに使う:
  ユーザーが「issue を磨いて」「issue を磨き上げて」または「issue を精緻化して」と
  頼むか、その Goal、Problem 項目または Acceptance Criteria が着手できないほど曖昧だ。
  意味を変える改善のみ。Goal、Problem 項目、Acceptance Criteria の expert-persona レビュー
  による審査、本文が他の資料から借用した識別子に対する自己完結のインライン定義、approach が
  互いにトレードオフのときにユーザーへ提示する段階付きの approach 選択肢。しかも変更は
  entry 自身の本文、ユーザー回答、この run が実際に参照した出典によってのみ根拠づけられる。
  意味を変えない文章のみの修正には使わない。欠落したセクションや frontmatter キーの修理には
  使わない。status 遷移、reopen、検証記録、Blocking Items 項目の解決には使わない
  （update-issue）。entry の分割には使わない（decomp-issue）。issue の作成には使わない
  （create-issue）。GitHub や外部トラッカーには使わない。
---

# polish-issue

**entry 自身の本文、ユーザー回答、またはこの run が実際に参照した出典によって根拠づけられた場所でだけ entry の意味を変える変更を行い、improvement table の行、`updated` と `title` の更新、およびその会話スレッドコメントを含む `owner` のバトン渡しを除いて、entry はバイト単位で不変のまま保たれる。**

このスキルは名指しされた entry に対して 3 つの操作を提供する。Goal、Problem 項目、Acceptance Criteria への変更候補を提起する expert-persona レビュー、参照された識別子を自己完結させるインライン定義、approach が互いにトレードオフになるときにユーザーへ提示する段階付きの approach 選択肢。

## Load the required skills

いずれの操作の前に、以下のスキルを読む (両方このファイルが読み込まれたスキルディレクトリの兄弟として解決する)
- `issue-rules/SKILL.md` : その定義を終始適用する。
- `issue-reviewer-persona/SKILL.md` : reviewer persona の definitions-only registry である。欠落していたら **停止** して欠落した依存を報告すること。記憶した persona で代用しない。

## Locate the target entry

1. ユーザーが entry を名指す（パスか番号。ファイル名頭部の一致で解決する。むき出しの番号はまず issue-rules `File naming` に従ってフォルダの桁幅にゼロ埋めしてから解決し、一致が 0 件または複数のときに尋ねる）。
2. entry を読み、`template-type` キーから kind を取る。
3. 磨くのは open な entry だけである。done や closed の entry は報告し、何も変えない。その Goal とその証拠は一体であり、一方の書き換えはもう一方が検証した内容を黙って書き換えてしまう。
4. 1 つの依頼が複数の entry にまたがるときは、1 つずつ処理し、各々を個別に報告する。
5. 何も計画する前に、このスキルの証拠系セクションの列挙（Apply item 3: dev の Verification Scope table と Verification Commands、Before Fix、After Fix 各セクション。research は Conclusion セクション。base はなし）を、その kind の現行テンプレ定義と照合する。列挙された全セクションが現行テンプレに存在していなければならず、Goal の検証を記録する現行テンプレの全セクション（検証出力、文字起こし、結論）も列挙されていなければならない。Goal の検証を記録しないセクション（触れたファイルのリスト、参照した資料のリスト）はこの照合の対象外である。いずれかの方向が失敗するなら、このスキルのテキストはテンプレからずれている。停止し、不一致を報告して、どちらが現在正しいのかユーザーに尋ねること。回答の前に何も編集しない。

## Review the entry as a domain expert

1. entry の `owner` キーを読む。それが registry で定義されている persona を名指しているなら、その persona が reviewer である。それを通して entry をレビューする。`""` は未割当を意味し、item 2 が代わりに選ぶ。`owner` が registry が定義していない名を名指しているなら、不一致を報告して item 2 に選ばせる。定義されていない名を呼び出してはならない。
2. persona registry から、専門領域が entry に適合する persona を選び、それを通して entry をレビューする。
3. registry に適合する persona がいないときは、レビューのために 1 つ作成する。作成した persona はこの run 内の使い捨てであり、ユーザーが名指しで承認した場合にのみ registry に加わる。
4. レビューは Goal、Problem 項目、Acceptance Criteria への変更候補を提起する。候補は審査に加えられ、他のすべてと同じく根拠づけを必要とする。尋ねた後も根拠づけが欠けている候補は却下される。

## Build the improvement table before editing

1. 以下を、kind のテンプレ指針（issue-rules `Templates` が指すテンプレの指針本文）に対して審査する。審査時点に存在するそのままの形であり、記憶したコピーではない:
   - Goal
   - Background
   - すべての Problem 項目
   - すべての Acceptance Criteria 項目（checked 項目は記録である。計上されても書き換えられることはない）
   persona の候補も同じ審査に加える。Background は根拠づけを供給するために審査される。書き換え対象では決してない（Apply item 1）が、インライン定義の挿入（item 2）は中に着地してよい。
2. 本文が他の資料で定義されている識別子（`0001-...`、条件A、...）を名指しているとき、その資料を読まずに entry を理解できるように、初出の箇所に短い定義を追加する行を計画する。初出が Apply item 3 の触ることを禁じるテキストの中にあるなら、定義を最初に許される箇所に計画する。
3. ファイルに触れる前に、計画した変更 1 件につき table に 1 行書く。項目、その現在の文言、提案文言、そして根拠づけ。根拠づけは (a) 暗示された意味を載せている entry 自身の文、(b) この run に記録されたユーザー回答または明示的な指示、(c) 直接引用（この run が実際に読んだ出典。issues フォルダ内の別の entry、entry の Reference セクションが名指すか persona レビューが参照した一次情報）のいずれかである。
4. 引用で根拠づける行は、出典が述べる内容を再掲し、新しい本文の中で出典を名指す（例 `0001 の条件A: ...`）。到達できない出典は報告し、記憶から言い換えない。
5. 改善が entry だけでは支持できない決定を必要とするとき（どの approach か、範囲を広げるか狭めるか）、その決定を名指してユーザーに尋ねる。段階付けの前に、entry の問題をこのスキルの `Complexity criteria` で分類する。obvious な問題には段階付けるトレードオフが残らない。best practice の行は、尋ねられるにせよ段階付き選択肢なしで尋ねられる。complex な問題は、変わりうる箇所を後の改訂に対して開いた状態に各選択肢がどこまで保つかで段階付けられる。chaotic な問題は、その節が緊急重大バグに限定して用いるもので、entry が動く最短の修正だけを尋ねる。段階付き選択肢の組ではない。決定が互いにトレードオフになる approach 同士の選択であるとき、段階付き選択肢を提示してユーザーに 1 つを選ばせる:
   - 松 (pine): リソース（時間、金、人員）が無制限で見通しが明確である。完璧（100%）の選択を提案する
   - 竹 (bamboo): リソースに限りがあり、調査や実装のフィードバックで計画が変わりうる。より良い選択（80%）を提案する
   - 梅 (plum): 希少なリソースと情報しかない。問題解決への最短経路を提案する（60%）。entry はその場合、修正そのものよりも後続 issue の基盤として働くことを受け入れる
   回答はその行の根拠づけとして記録する。尋ねた後も根拠づけが欠けている行は却下される。項目はそのまま残り、報告される。
6. すべての元の Problem 項目と、元の unchecked な Acceptance Criteria 項目のすべては、table に carried（保持か書き換え）、split（分割で生じた子項目を名指す 1 行）、untouched（提案文言も根拠づけもない bookkeeping 行）のいずれかとしてちょうど 1 度計上される。元の項目は決して消えない。checked な Acceptance Criteria 項目は行ではない。entry にそのまま触れずに残る（Apply item 3）。item 5 で却下された候補も行ではない。項目はそのまま残り、却下された候補下の元の項目は untouched として計上され、却下された候補は Check item 3 で報告される。新しい項目は、独自の根拠づけを持つ独自の行でのみ追加する。

## Apply the table

1. table が名指す項目だけを、table の提案文言で書き換える。Background は決して書き換えない。中に着地してよいのはインライン定義の挿入だけである。書き換え行とインライン定義行が同じテキストを名指すとき、書き換えを先に適用し、定義を書き換え後のテキストに対して置く。`updated` の更新は、carried または added の行が実際に 1 つ以上適用されたときにだけ行う。bookkeeping 行と却下された候補は更新の引き金にならない。
2. `title` は Goal が変わったときだけ変え、Goal の短縮形のままでいられるようにする（issue-rules `frontmatter default values`）。
3. 決して触らない: `status`、`created`、`commit`、`parent`、`template-type`。ファイル名と番号。kind の証拠系セクションとその固定文言（dev: Verification Scope table と Verification Commands、Before Fix、After Fix 各セクション。research: Conclusion セクション。base: なし）。Target Files セクションと Reference セクション。これらは entry が作業した対象と参照した資料の記録であり、意味を磨く run はどちらも変えない。checked な Acceptance Criteria 項目とその下位項目。checked 項目は検証済み作業の記録である。research entry の固定不確実項目（issue-rules `Fixed wording`）。そしてこの run の前にすでに欠落しているなら欠落のままにする（報告のみの所見であり、追加では決してない）。
4. run の途中で persona registry へ決して書き込まない。persona の追加はユーザー承認を要する別作業である。
5. research entry において、審査が未確認の仮定や未検証の点を顕在化させたら、research テンプレのその列挙に対する要求に従い、それを未確認と明示したうえで Blocking Items セクションに加える。同様に、Build item 5 の問いが答えのないまま run を出るとき、未解決の決定を Blocking Items セクションに固定の接頭辞 `user: `（issue-rules `Fixed wording`）を携えた行として加え、まだ決まっていない決定とそれが止めているものを言い回しに書く。答えられた決定がそのような行になることはない。両方の追加には同じ記録専用規則が及ぶ。table の行にしないこと、提起したものを 1 文で名指すこと、報告に載せること、そして項目の解消はこのスキルの任務ではない。
6. セクションを追加せず削除せず、連番を決して振り直しせず、決して改名しない。
7. バトンを渡す: carried または added の行が実際に 1 つ以上適用されたとき、まず issue-rules `Conversation thread` に従ってこの run のコメントを会話スレッドセクションに追記する。運ぶ価値のある確定した変更または顕在化した発見 1 件につき 1 コメント。全コメントの筆者はこの run のレビュー persona であり、追記列は、この run が次の編集者にやってほしいことを名指す依頼コメントで締める。次に、この entry の次の編集者を選ぶ。persona registry から、entry の今後の作業（残っている unchecked の Acceptance Criteria とユーザーが選んだ approach）に専門領域が適合する persona を選ぶ。次の編集者はレビュー persona と異なってよい。その persona の名を `owner` に書く。registry で定義された名だけが該当するので、ユーザーが registry へ承認しなかったレビュー persona は `owner` の値には決してならない。今後の作業に適合する定義済み persona がいないとき、`owner` を変えず、渡せなかったバトン渡しを報告する。依頼コメントは依然として書き込まれ、entry を引き取る者宛てに残る。

## Check and deliver

1. 適用後、チェックする。この run 前の entry テキストと比較して、差分があるのは適用された行が名指す項目、`updated` キー、Apply item 2 で変えた `title`、Apply item 5 で追記した Blocking Items 項目、Apply item 7 で書いた `owner`、Apply item 7 で追記したコメントだけだ。会話スレッドセクションの中では、この run 前から存在したすべての行がバイト単位で不変である。触れないすべてのキーとファイル名はバイト単位で不変である。セクション見出しの集合は以前とぴったり同じである。すべての checked な Acceptance Criteria 項目は不変であり、table が触れたすべての unchecked 項目は依然 unchecked である。research entry なら、固定不確実項目（issue-rules `Fixed wording`）が依然として逐語で存在する。そしてこの run の前にすでに欠落していたなら、その欠落は既存のものである。何も失敗させず、Check item 3 で報告され、ここで修理されることはない。この run が書き換えたどの項目の中にも `{{` マーカーは残存していない。
2. 根拠づけの連鎖をチェックする。適用したすべての行が根拠づけを名指す（entry 本文、ユーザー回答、または引用）。すべての引用はこの run で実際に参照した出典を名指す。すべてのインライン定義がその出典を名指す。承認なしに persona が registry に入っていない。
3. ファイルパス、適用後の improvement table（意味の行：変更前、変更後、根拠づけ。bookkeeping 行：項目と状態のみ）、却下された候補は分けて、`Complexity criteria` に基づく entry の問題の分類、使用または作成した persona、適用された `owner` のバトン渡し（前の値、新しい値、選定根拠となった適合）または渡せなかったバトン渡し、追記された会話スレッドのコメント（依頼コメントを含む）、そして気づいたが変更しなかったすべての所見を報告する（綴り、テンプレ準拠、状態の異常、1 つの entry が抱える相互に独立な懸念、すなわち分割候補。文章のみの修正と構造的修理はまだ存在しないスキルの領域、状態と記録の変更は `update-issue` の領域、entry の分割は `decomp-issue` の領域）。

## Complexity criteria
複雑さは Cynefin フレームワークに基づいて評価できる。
解決すべき問題は以下に分類される:
- obvious
- complicated
- complex
- chaotic

### obvious
obvious な問題は、仕様が明白にするすべてが単純で、best practice が示す解決策を適用するだけで解決する問題である。

### complicated
complicated な問題は、より良い選択のために分析を必要とする問題である。専門家分析に基づいてトレードオフを評価し、good practice を導入することで対処される。

### complex
complex な問題は、complicated な問題のうち時間で状況が変動し、それゆえ good practice が変化するものである。原則としてはその時点までに入手可能な情報に基づいて complicated な問題として処理され、変化が起こりうる箇所を後の改善に対して開いた状態に保つことで対処する。

### chaotic
chaotic な問題は、あらゆる予測が不可能で、場当たり的な practice が選択される問題である。chaotic として扱われる対象は、速やかに修正すべき重大なバグである（最初に提案された修正は必ずしも最良ではないが、ものが動くには十分な修正である必要がある）。原則として entry の問題を chaotic に分類せず、問題を chaotic として扱うことはこの緊急重大バグの場合に限る。
