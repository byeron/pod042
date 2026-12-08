# polish-issue — docs/ja.md

正本は同ディレクトリの `SKILL.md`（英語）である。英語本文が変わった場合はこの直訳も同期すること。

## frontmatter の description（起動条件文）の直訳

> プロジェクトがリポジトリ内のフォルダ（issues/）に Markdown ファイルとして issue を管理していて、既存の open な entry を意味のレベルで磨く必要があるとき使う: ユーザーが「issue を磨いて」「issue を磨き上げて」「issue を精緻化して」と頼むか、その Goal・Problem 項目・Acceptance Criteria が着手できないほど曖昧だ。意味を変える改善のみ — expert-persona レビューで Goal・Problem 項目・Acceptance Criteria を審査し、参照 identifier に自己完結のインライン定義を添え、トレードオフの approach 候補を段階付きでユーザーに提示する — しかも entry 自身の文・ユーザー回答・この run が実際に参照した出典で根拠づけられた変更だけを受け入れる。意味を変えない純文章修正には使わない。欠落セクションや frontmatter キーの修理には使わない。status 遷移・reopen・検証記録・blocking item への回答には使わない（update-issue）。entry の分割には使わない（decomp-issue）。issue の作成には使わない（create-issue）。GitHub や外部トラッカーには使わない。

---

# polish-issue

**entry 自身の文・ユーザー回答・この run が実際に参照した出典のいずれかで根拠づけられた場所だけの意味の変更を行い、improvement table の行と `updated` と `title` の更新と `owner` のバトン渡しとその会話スレッドへのコメント群の追記以外では entry をバイト単位で不変に保つ。**

対象 entry に対し、このスキルは 3 つの操作を提供する: Goal・Problem 項目・Acceptance Criteria への変更候補を提起する expert-persona レビュー、参照 identifier を自己完結させるインライン定義、approach が互いにトレードオフのときユーザーに提示する段階付きの選択肢。

## 必須スキルを読み込む (issue-rules, issue-reviewer-persona)

1. いずれかの操作を行う前に、兄弟スキル `issue-rules` を読み、その定義を終始適用する。
2. 兄弟スキル `issue-reviewer-persona` を読む。これはレビュー用 persona の definitions-only registry である。欠落しているなら、**停止**して欠落依存を報告すること — 記憶の中の persona で代用しない。

## 対象 entry を特定する

1. ユーザーが entry を名指す（パスか番号。むき出しの番号はまず rules `File naming` に従いフォルダの桁幅に zero-pad してからファイル名頭部で解決し、一致が 0 件または複数の場合は尋ねる）。
2. entry を読み、`template-type` キーから kind を取る。
3. 磨くのは open な entry のみ: done や closed の entry は報告し、何も変えない。その Goal と証拠は一体であり、一方の書き換えはもう一方が検証した内容を黙って書き換える。
4. 1 つの依頼が複数 entry にまたがるなら、1 つずつ処理し、各々を個別に報告する。
5. 何も計画する前に、このスキルの証拠系セクション列挙（Apply item 3: dev の Verification Scope table と Verification Commands・Before Fix・After Fix セクション、research: Conclusion セクション、base: なし）を、その kind の現行テンプレ定義と照合する: 列挙された全セクションが現行テンプレに存在し、Goal の検証を記録する現行テンプレの全セクション - 検証出力、トランスクリプト、結論 - が列挙されていなければならない。Goal の検証を記録しないセクション（触ったファイルの記録、参照資料の記録）は照合の対象外。いずれかの方向が失敗するなら、このスキルのテキストはテンプレからずれている: 停止し、不一致を報告して、どちらが現在正しいのかユーザーに尋ねること; 回答の前に何も編集しない。

## domain expert として entry をレビューする

1. entry の `owner` キーを読む。registry で定義されている persona を名指しているなら、その persona がレビュワーである: それを通して entry をレビューする。`""` は未割当を意味する - item 2 が選ぶ。`owner` が registry の定義していない名を名指しているなら、不一致を報告し、item 2 に選ばせる; 未定義の名を起動してはならない。
2. persona registry から domain が entry に適合する persona を選び、それを通して entry をレビューする。
3. registry に適合する persona がいない場合、レビューのために 1 つ作成する。作成した persona はこの run 内の使い捨てであり、ユーザーが名指しで承認した場合にのみ registry に加わる。
4. レビューは Goal・Problem 項目・Acceptance Criteria への変更候補を提起する。候補は審査に加わり、他のすべてと同じく grounding を必要とする; 尋ねた後も grounding が欠ける候補は dropped される。

## 編集前に improvement table を作る

1. 以下を、kind のテンプレ guidance - rules `Templates` が指すテンプレの guidance 本文 - 審査時点のままの正確な形で審査する。記憶したコピーではない:
   - Goal
   - Background
   - Problem 項目すべて
   - Acceptance Criteria 項目すべて（checked 項目は記録である: 計上されても書き換えられることはない）
   persona の候補も同じ審査に加える。Background は根拠を供給するために審査される; 書き換え対象では決してない（Apply item 1）。ただしインライン定義の挿入（item 2）は中に着地してよい。
2. 本文の中で他の資料により定義されている identifier（`0001-...`、条件A、…）が名指されるとき、その資料を読まずに entry を把握できるよう、初出の箇所に短い定義を追加する行を計画する。初出が Apply item 3 の触ることを禁じるテキストの中にあるなら、定義を最初に許される箇所に計画する。
3. ファイルに触る前、計画した変更 1 件につき table に 1 行書く: 項目、現在の文言、提案文言、そして grounding — (a) 暗示された意味を載せている entry 自身の文、(b) この run に記録したユーザー回答または明示的な指示、(c) live citation: この run が実際に読んだ出典 — issues フォルダ内の別の entry、entry の Reference セクションが名指すか persona レビューが参照した一次情報。
4. citation で根拠づける行は出典が述べる内容を再掲し、新しい本文の中で出典を名指す（例 `0001 の条件A: ...`）。到達できない出典は報告し、記憶から言い換えない。
5. 改善が entry では support できない決定を要求するとき（どの approach か、scope を広げるか狭めるか）、その決定を名指ししてユーザーに尋ねる。段階付けの前に、entry の問題をこの skill の `複雑さの基準` で分類する: 自明な問題には段階付けるトレードオフが残らない - ベストプラクティスの行は、尋ねられる場合でも graded な選択肢なしで尋ねられる; 複合な問題は、変わりうる箇所を後の改訂に対して改善可能な状態に各選択肢がどこまで保つかで段階付ける; 混沌な問題はその節が緊急重大バグに限定しており、graded set ではなく entry が動く最短の修正だけを尋ねる。決定が互いにトレードオフの approach 同士の選択なら、段階付きの選択肢を提示して 1 つを選ばせる:
   - 松: 時間・金・人のリソースが無制限で先の見通しがついている: 100% 満点の選択を提案する
   - 竹: リソースに限りがあり、調査や実装のフィードバックで計画が変わる可能性がある: より良い選択（80%）を提案する
   - 梅: 限られたリソースと情報しかない: 課題解決の最短経路を提案する（60%）。entry は修正そのものより後続 issue の礎として働くことを受け入れる
   回答はその行の grounding として記録する。尋ねた後も grounding が欠ける行は dropped: 項目はそのまま残り、報告される。
6. 元の Problem 項目と元の unchecked な Acceptance Criteria 項目のすべてが、table に carried（保持か書き換え）、split（分割後の children を名指す 1 行）、untouched（提案文言も grounding もない bookkeeping 行）のいずれかとしてちょうど 1 度計上される; 元の項目は決して消えない。checked な acceptance-criterion 項目は行ではない: entry にそのまま触れず残る（Apply item 3）。item 5 で dropped された候補も行ではない - 項目はそのまま残り、dropped 候補の元の項目は untouched として計上され、dropped 候補は Check item 3 で報告される。新しい項目は独自の grounding を持つ独自の行でのみ追加する。

## table を適用する

1. table が名指す項目だけを、table の提案文言で書き換える; Background は決して書き換えない - インライン定義の挿入だけが中に着地してよい。書き換え行とインライン定義行が同じテキストを名指すなら、書き換えを先に適用し、定義を書き換え後のテキストに置く。`updated` は、carried か added の行が実際に 1 つ以上適用されたときだけ更新する; bookkeeping 行と dropped 候補は引き金を引かない。
2. `title` は Goal が変わったときだけ変え、Goal の短縮形のままでいるようにする（rules `frontmatter default values`）。
3. 決して触らない: `status`、`created`、`commit`、`parent`、`template-type`; ファイル名と番号; kind の証拠系セクションとその固定文言（dev: Verification Scope table と Verification Commands・Before Fix・After Fix セクション、research: Conclusion セクション、base: なし）; Target Files セクションと Reference セクション - これらは entry が作業対象にしたものと参照した資料の記録であり、意味を磨く run はどちらも変えない; チェック済みの acceptance-criterion 項目とその sub-item - checked 項目は検証済み作業の記録である; research entry の固定不確実項目（rules `Fixed wording`）- そしてこの run の前にすでに欠落しているなら欠落のまま（報告のみの所見であり、決して追加ではない）。
4. run の中に persona registry へ決して書き込まない; persona の追加はユーザー承認を要する別作業だ。
5. research entry では、審査が未確認の仮定や未検証の点を表面化させたら、research テンプレの該当する列挙要求に従い、それを未確認と明示して blocking-items セクションに加える。同様に、Build item 5 の問いが答えられないまま run を出る場合、開いた決定を blocking-items セクションに接頭 `user: `（rules `Fixed wording`）つきの行として加える; まだ開いた決定と、それが止めているものを含む言い回しに書く。答えられた決定がこの行になることは決してない。両方の追加には同じ record-only 規則が及ぶ: table の行ではなく、提起したものを 1 文で明示し、報告に載せ、項目の解消はこのスキルの任務ではない。
6. セクションを追加せず削除せず、決して連番を振り直しせず、改名しない。
7. バトンを渡す: carried か added の行が実際に 1 つ以上適用されたとき、まず conversation-thread セクションに rules `Conversation thread` に沿ってこの run のコメントを追記する: 運ぶ価値のある決まった変更・発見 1 件につき 1 件、全行の作者はこの run のレビュー用 persona、そして追記群の最後の 1 件は次編集者にやってほしいことを書いた依頼行で閉じる。その後、この entry の次編集者を選ぶ: persona registry から、entry の今後の work - unchecked に残る Acceptance Criteria とユーザーが選んだ approach が指す work - に domain が fit する persona; レビューに使った persona とは別人になりうる。その persona 名を `owner` に書く: registry で定義された名のみが適合するので、ユーザーが registry に承認しなかったレビュー用 persona は `owner` の値には決してならない。今後の work に fit する定義済み persona がいない場合、`owner` を変えず、渡せなかった handover を報告する - 依頼行は書いたまま、引き取る者宛てに残す。

## チェックして納品する

1. 適用後、チェックする: この run の前の entry テキストと比べ、差分があるのは適用された行が名指す項目、`updated` キー、Apply item 2 で変えた `title`、Apply item 5 で追記した blocking item、Apply item 7 で書いた `owner`、Apply item 7 で追記した会話スレッドのコメント群だけだ - 会話スレッド セクションではこの run 前からあった行はすべてバイト単位で不変。触れないキーとファイル名がバイト単位で不変。セクション見出しの集合が以前のものとぴったり一致。チェック済み acceptance-criterion 項目が不変で、table が触れた unchecked 項目はすべてまだ unchecked。research entry なら、固定不確実項目（rules `Fixed wording`）がまだ逐語で存在する - そしてこの run の前にすでに欠落していたなら、その欠落は既存のものだ: 何も失敗させず、Check item 3 で報告され、ここで修理されることはない。この run が書き換えた項目の中に `{{` マーカーが残存していない。
2. grounding の連鎖をチェックする: 適用した全行が grounding を名指す（entry 本文、ユーザー回答、citation）。citation はこの run で実際に参照した出典を名指す。インライン定義はすべて出典を名指す。承認なしに persona が registry に入っていない。
3. ファイルパス、適用後の improvement table（意味行: before、after、grounding; bookkeeping 行: 項目と状態のみ）、dropped 候補を別に、`複雑さの基準` に基づく entry の問題の分類、使用または作成した persona、適用した `owner` のバトン渡し（前の値、新しい値、選定根拠となった fit; または渡せなかった handover）、追記した会話スレッドのコメント群（依頼行を含む）、そして見つけたが変更しなかった所見すべて（綴り、テンプレ適合、状態の異常、1 つの entry が持つ相互に独立な課題 - 分割候補: 純文章修正と構造修理はまだ存在しない skill の領分、状態と記録の変更は `update-issue` の領分、entry の分割は `decomp-issue` の領分）を報告する。

## 複雑さの基準
複雑さはサイネフィンフレームワークに基づいて評価ができる。
解決すべき問題は以下に分類される
- 自明
- 煩雑
- 複合
- 混沌

### 自明
自明な問題とは、仕様から明らかになる問題がすべて単純で、ベストプラクティスで示された解決策を適用するだけで解決する問題である。

### 煩雑
煩雑な問題とは、ベターな選択のために分析が必要な問題である。煩雑な問題は、専門家の分析に基づいてトレードオフを評価し、グッドプラクティスを導入する。

### 複合
複合な問題とは、煩雑な問題のうち時間的に状況が変動するためグッドプラクティスが変わる問題である。基本的にはある時点までの情報に基づき煩雑な問題として処理し、変化が起こりうる箇所を改善可能な状態にすることで対応する。

### 混沌
混沌な問題とは、あらゆる予測が不可能で場当たり的なプラクティスが選択される問題である。混沌な問題として扱う対象は、急いで修正する必要がある重大なバグです（最初に提案された解決策が最良とは限らないが、動作するには十分の修正を行う必要がある）。基本的には entry の問題を混沌に分類せず、混沌として扱うのはこの緊急重大バグの場合に限る。
