# polish-issue — docs/ja.md

正本は同ディレクトリの `SKILL.md`（英語）である。英語本文が変わった場合はこの直訳も同期すること。

## frontmatter の description（起動条件文）の直訳

> プロジェクトがリポジトリ内のフォルダ（issues/）に Markdown ファイルとして issue を管理していて、既存の open な entry を意味のレベルで磨く必要があるとき使う: ユーザーが「issue を磨いて」「issue を磨き上げて」「issue を精緻化して」と頼むか、その Goal・Problem 項目・Acceptance Criteria が着手できないほど曖昧だ。意味を変える改善のみ — expert-persona レビューで Goal・Problem 項目・Acceptance Criteria を審査し、参照 identifier に自己完結のインライン定義を添え、トレードオフの approach 候補を段階付きでユーザーに提示する — しかも entry 自身の文・ユーザー回答・この run が実際に参照した出典で根拠づけられた変更だけを受け入れる。意味を変えない純文章修正には使わない。欠落セクションや frontmatter キーの修理には使わない。status 遷移・reopen・検証記録・blocking item への回答には使わない（update-issue）。entry の分割には使わない（decomp-issue）。issue の作成には使わない（create-issue）。GitHub や外部トラッカーには使わない。

---

# polish-issue

**entry 自身の文・ユーザー回答・この run が実際に参照した出典のいずれかで根拠づけられた場所だけの意味の変更を行い、improvement table の外側はバイト単位で不変に保つ。**

名指しされた entry に対し、このスキルは 3 つの操作を提供する: Goal・Problem 項目・Acceptance Criteria への変更を提起する expert-persona レビュー、参照 identifier を自己完結させるインライン定義、approach が互いにトレードオフのときユーザーに提示する段階付きの選択肢。

## 必須スキルを読み込む (issue-rules, issue-reviewer-persona)

1. いずれかの操作を行う前に、兄弟スキル `issue-rules` を読み、その定義を終始適用する。
2. 兄弟スキル `issue-reviewer-persona` を読む。これはレビュー用 persona の definitions-only registry である。欠落しているなら、**停止**して欠落依存を報告すること — 記憶の中の persona で代用しない。

## 対象 entry を特定する

1. ユーザーが entry を名指す（パスか番号。ファイル名頭部で解決し、一致が 0 件または複数の場合は尋ねる）。
2. entry を読み、`template-type` キーから kind を取る。
3. 磨くのは open な entry のみ: done や closed の entry は報告し、何も変えない。その Goal と証拠は一体であり、一方の書き換えはもう一方が検証した内容を黙って書き換える。
4. 1 つの依頼が複数 entry にまたがるなら、1 つずつ処理し、各々を個別に報告する。
5. 何も計画する前に、このスキルの証拠系セクション列挙（Apply: dev の verification scope table と 3 つの検証記録セクション、research: conclusion、base: なし）を、その kind の現行テンプレ定義と照合する: 列挙された全セクションが現行テンプレに存在し、内容が計画内容ではなく検証済み作業の記録である現行テンプレの全セクションが列挙されていなければならない。いずれかの方向が失敗するなら、このスキルのテキストはテンプレからずれている: 停止し、不一致を報告して、どちらが現在正しいのかユーザーに尋ねること; 回答の前に何も編集しない。

## domain expert として entry をレビューする

1. persona registry から domain が entry に適合する persona を選び、それを通して entry をレビューする。
2. registry に適合する persona がいない場合、レビューのために 1 つ作成する。作成した persona はこの run 内の使い捨てであり、ユーザーが名指しで承認した場合にのみ registry に加わる。
3. レビューは Goal・Problem 項目・Acceptance Criteria への変更候補を提起する。候補が適用可能になるのは improvement table の grounding を通じたときだけだ; 参照した出典を伴わない persona の意見は提案のまま留まる。

## 編集前に improvement table を作る

1. 以下を、rules の `Templates` にある kind のテンプレ guidance に照らして審査する — 審査基準は、審査時点でテンプレが述べている guidance のままであり、記憶したコピーではない:
   - Goal
   - Background
   - Problem 項目すべて
   - Acceptance Criteria 項目すべて
   persona の候補も同じ審査に加える。
2. 本文が他の資料で定義されている identifier（`0001-...`、条件A、…）を名乗るとき、その資料を読まずに entry を把握できるよう、初出の箇所に短い定義を追加する行を計画する。
3. ファイルに触る前、計画した変更 1 件につき table に 1 行書く: 項目、現在の文言、提案文言、そして grounding — (a) 暗示された意味を載せている entry 自身の文、(b) この run に記録したユーザー回答、(c) live citation: この run が実際に読んだ出典 — issues フォルダ内の別の entry、entry の Reference セクションが名指すか persona レビューが参照した一次情報。
4. citation で根拠づける行は出典が述べる内容を再掲し、新しい本文の中で出典を名指す（例 `0001 の条件A: ...`）。到達できない出典は報告し、記憶から言い換えない。
5. 改善が entry の本文では支持できない決定を要求するとき（どの approach か、scope を広げるか狭めるか）、その決定を名指ししてユーザーに尋ねる。決定が互いにトレードオフの approach 同士の選択なら、段階付きの選択肢を提示して 1 つを選ばせる:
   - 松: 時間・金・人のリソースが無制限で先の見通しがついている: 100% 満点の選択を提案する
   - 竹: リソースに限りがあり、調査や実装のフィードバックで計画が変わる可能性がある: より良い選択（80%）を提案する
   - 梅: 限られたリソースと情報しかない: 課題解決の最短経路を提案する（60%）。entry は修正そのものより後続 issue の礎として働くことを受け入れる
   回答はその行の grounding として記録する。尋ねた後も grounding が欠ける行は dropped: 項目はそのまま残り、報告される。
6. 元の Problem 項目と Acceptance Criteria 項目のすべてが、table に carried（保持か書き換え）、split（分割後の children を名指す 1 行）、untouched のいずれかとしてちょうど 1 度現れる; 元の項目は決して消えない。新しい項目は独自の grounding を持つ独自の行でのみ追加する。

## table を適用する

1. table が名指す項目だけを、table の提案文言で書き換える。`updated` を更新する。
2. `title` は Goal が変わったときだけ変え、Goal の短縮形のままでいるようにする（rules `frontmatter default values`）。
3. 決して触らない: `status`、`created`、`commit`、`parent`、`template-type`; ファイル名と番号; kind の証拠系セクションとその固定文言（dev: verification scope table と 3 つの検証記録セクション、research: conclusion、base: なし）。チェック済みの acceptance-criterion 項目とその sub-item — checked 項目は検証済み作業の記録である。
4. run の中に persona registry へ決して書き込まない; persona の追加はユーザー承認を要う別作業だ。
5. research entry では、審査が未確認の仮定や未検証の点を表面化させたら、research テンプレの該列挙要求に従い、それを未確認と明示して blocking-items セクションに加える; 各追加は審査を grounding とする table の行である。その解消はこのスキルの任務ではない。
6. セクションを追加せず削除せず、決して連番を振り直しせず、改名しない。

## チェックして納品する

1. 適用後、チェックする: 触れないキーとファイル名がバイト単位で不変。セクション見出しの集合が以前のものとぴったり一致。チェック済み acceptance-criterion 項目が不変で、table が触れた unchecked 項目はすべてまだ unchecked。research entry なら固定不確実項目（rules `Fixed wording`）がまだ逐語で存在。この run が書き換えた項目の中に `{{` マーカーが残存していない。
2. grounding の連鎖をチェックする: 適用した全行が grounding を名指す（entry 本文、ユーザー回答、citation）。citation はこの run で実際に参照した出典を名指す。インライン定義はすべて出典を名指す。承認なしに persona が registry に入っていない。
3. ファイルパス、適用後の improvement table（各行: before、after、grounding）、使用または作成した persona、そして見つけたが変更しなかった所見すべて（綴り、テンプレ適合、状態の異常 — 純文章修正と構造修理はまだ存在しない skill の領分、状態と記録の変更は `update-issue` の領分）を報告する。
