# update-issue 全文直訳（日本語）

正本は同ディレクトリの `SKILL.md`（英語）である。英語本文が変わった場合はこの直訳も同期すること。

## Load the required skill (issue-rules)

いずれかの操作を行う前に、兄弟スキル `issue-rules` を読み、その定義を終始適用する。

## Locate the target issue

1. ユーザーが対象 issue（パスまたは番号）を名乗る。番号はファイル名プレフィックスの照合で解決する。0 個または複数のファイルがマッチする場合は、何も編集する前にどれかを尋ねる。
2. ファイルを読み、`template-type` キーからその kind を取り、その kind を保つ: kind の変更はこのスキルの範囲外である（rules の `Templates` 項4）。
3. 1 つの依頼が複数の issue にまたがる場合、1 本ずつ順に処理し、それぞれ個別に報告する。

## Transition the status

kind ごとの機械的ゲート:

| kind | 機械的 done のゲート |
|---|---|
| dev | 検証スコープ表が解決済みで、〇 と印された各条件に対してその証拠が記録されている: 機械的検証 〇 - 修正後セクションに実コマンドと実出力があり、stale マーカーがない。再現 〇 - 修正前セクションに実測の再現トランスクリプトがある |
| research | 結論が pending 文言以外の答えを保持している。質問をされた通りに答えられない、あるいは今日答えられないという答えを含む |
| base | 機械的遷移なし。全 acceptance criterion にチェックがあり、未解決の blocking item が無いとき、entry を done 候補として報告し、判断をユーザーに残す |

1. entry のゲートが充足しているとき、status を done にし、`updated` を更新し、ゲートを充足している事実を報告する。そうでないときは未充足の箇所を報告し、何も変えない。
2. closed を独断で set してはいけない: entry の状態を報告して尋ねる。明示的なユーザー指示によってのみ set し、`updated` を更新する。
3. 子を持つ entry - 他の entry の `parent` がこのファイルを名乗る - は機械的 done の経路を取らない: その done は明示的なユーザー指示を要する。

## Reopen an entry

1. done または closed の entry を open に戻すのは明示的なユーザー指示によってのみ。`updated` を更新する。
2. rules で定義されたマーカー（`stale: pre-reopen record, not evidence for the done gate`）を kind の証拠セクション（dev: 修正後セクション / research: 結論 / base: マーカーなし）の先頭に接頭する。他のすべての記録と `commit` キーは触らない。
3. entry の `parent` が closed entry を名乗るとき、その閉じられた親を reopen とともに報告する。

## Record the resolving commit

entry の裏にある作業がコミットに載ったとき、そのコミットのハッシュを `commit` キーに書く。コミットの欠如は完了を絶対に妨げない: キーは参照記録であり、ゲートではない。

## Record verification

open な entry の作業が進行している間、kind の検証系セクションの誠実さを保つ: 実際に実行されたコマンドと実際の出力を記録する。一度も実行されていない実行の出力は、それらのセクションに決して属さない。

## Resolve blocking items

ユーザーが blocking item に答えたとき、その決定を該当するセクションに書き、尋ねられた内容を決定文の中で再掲し、その後 item を削除する。

## Check and deliver

すべての編集の後: 全テンプレセクションがまだ存在する。frontmatter キー集合が変わっていない。プレースホルダマーカーが残っていない。entry が done を主張している間に stale マーカーが残っていない。ファイル名と番号はこのスキルで絶対に変わらない。`title` は変化した Goal に追随するときだけ変える。ファイルパス、何が変わったかを報告し、すべての遷移について、ゲートの証拠か、それを承認したユーザー指示を報告する。
