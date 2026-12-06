# polish-issue 全文直訳（日本語）

正本は同ディレクトリの `SKILL.md`（英語）である。英語本文が変わった場合はこの直訳も同期すること。

## Load the required skill (issue-rules)

いずれかの操作を行う前に、兄弟スキル `issue-rules` を読み、その定義を終始適用する。

## Locate the target entry

1. ユーザーが対象 entry（パスまたは番号）を名乗る。番号はファイル名プレフィックスの照合で解決する。0 個または複数のファイルがマッチする場合は尋ねる。
2. entry を読み、`template-type` キーからその kind を取る。
3. 磨くのは open な entry のみである: done または closed の entry は報告し、何も変えない。その Goal と証拠は一体であり、一方の書き換えは黙ったままにもう一方が検証した内容を書き換えることになる。
4. 1 つの依頼が複数の entry にまたがる場合、1 本ずつ順に処理し、それぞれ個別に報告する。

## Tell the three lanes apart before editing

1. 意味を変える改善がこのスキルのレーンであり、それが唯一の変更対象である。
2. 意味を一切変えない修正（綴り、言い回し、書式、変わっていない Goal と合わなくなった `title`）と、現行テンプレが要求する構造の修理（欠けたセクション、欠けた frontmatter キー、残存プレースホルダマーカー、誤った条件文言が入ったセクション、形に合わないファイル名）はこのスキルのレーンではない: それを担うスキルはまだ存在しない。そうした発見は 1 件ごとに報告し、その点については何も変えない。
3. 状態や記録の変更（status、検証記録、blocking item の回答）は `update-issue` の領分である: 報告し、決して行為しない。

## Build the improvement table before editing

1. kind のテンプレの案内に照らして、Goal、Background、すべての Problem 項目とすべての Acceptance Criterion 項目を監査する: Goal は期待される終端状態を述べ、Problem 項目は実行可能な作業単位であり、すべての acceptance criterion は手順のサブ項目を従えた具体的な課題とアプローチの組である。
2. ファイルに触る前に、計画した変更 1 件につき 1 行の表を書く: 項目、その現在の文言、提案文言、そして根拠 - 暗に含んだ意味を載せている entry 自身の文か、この run で記録されたユーザーの回答。
3. 改善が entry の支持できない決定を要求するとき（どのアプローチか、スコープを広げるのか狭めるのか）、その決定を名指しでユーザーに尋ね、回答をその行の根拠として記録する。尋ねた後もなお根拠を欠く行は落とす: 項目はそのまま残り、報告される。
4. 元の Problem 項目と Acceptance Criterion 項目は、表にちょうど 1 回、継承（保持または書き換え）・分割（分割後の子を行の中で名指しする 1 行）・未変更のいずれかとして現れる。元項目は絶対に消えない。新しい項目は、それ自身の行とそれ自身の根拠によってのみ追加される。

## Apply the table

1. 表が名乗る項目だけを、表の提案文言で書き換える。`updated` を更新する。
2. `title` は Goal が変わったときだけ変更し、Goal の短縮形に保つ（rules `frontmatter default values`）。
3. 絶対に触らない: `status`、`created`、`commit`、`parent`、`template-type`。ファイル名と番号。kind の証拠系セクションとその固定文言（dev: 検証スコープ表と 3 つの検証記録セクション。research: 結論。base: 無し）。チェックが入った acceptance-criterion 項目とそのサブ項目 - checked 項目は検証済み作業の記録である。
4. research entry について、監査が未確認の仮定や未検証の点を表面化させた場合、research テンプレの当該列挙の要求に従い、未確認と明示した上でそれらを blocking-items セクションへ加える。各追加は監査を根拠とする表の行である。その解決はこのスキルの課題ではない。
5. セクションを追加も削除もしない。採番し直さない、改名しない: 構造と命名はこのレーンではない。

## Check and deliver

1. 適用後、次を検査する: 触れないキーとファイル名が 1 バイトも変わらないこと。セクション見出しの集合がまさに編集前と同じであること。checked の acceptance-criterion 項目が無変更であり、表が触った unchecked 項目はまだすべて unchecked であること。research entry では固定の不確定項目（rules `Fixed wording`）がなお逐語で存在すること。この run が書き換えた項目の中に `{{` マーカーが生き残っていないこと。
2. ファイルパス、適用後の improvement table（各行: before、after、根拠）、および報告したが変えなかったレーン外の発見を報告する。
