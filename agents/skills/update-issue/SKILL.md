---
name: update-issue
description: >-
  既存の Markdown issue の状態と記録の変更: status 遷移、reopen、検証記録、blocking items の解決。
  文章の磨きや分割には使わない（polish-issue、decomp-issue）。
---

# update-issue

## Load the required skills

操作を始める前に必ず、以下のスキルを読む (このファイルが読み込まれたスキルディレクトリの兄弟として解決する)
- `issue-rules/SKILL.md`：その定義を終始適用する。

## Locate the target issue

1. ユーザーが対象 issue（パスまたは番号）を指定する。
   番号はファイル名プレフィックスの照合で解決する。
   一致するファイルが 0 件または複数の場合は、編集を始める前にどれを指すのか尋ねる。
2. ファイルを読み、`template-type` キーから kind を取り、その kind を保つ。
   kind の変更はこのスキルの範囲外である（issue-rules `Templates` 項 4）。
3. 1 つの依頼が複数の issue にまたがる場合は、1 本ずつ処理し、個別に報告する。

## Transition the status

kind ごとの機械的ゲート:

| kind | 機械的 done のゲート |
|---|---|
| dev | 検証スコープ表が解決済みで、〇 と印された各条件についてその証拠が記録されている。機械的検証 〇: After Fix セクションに実際のコマンドと実際の出力がある。再現 〇: Before Fix セクションに実測の再現トランスクリプトがある |
| research | Conclusion セクションが pending 文言以外の答えを保持している。すべての Acceptance Criteria 項目にチェックがある |
| base | 機械的遷移はない。全 Acceptance Criteria 項目にチェックがあり、未解決の blocking item がなければ、entry を done 候補として報告し、判断をユーザーに残す |

1. entry のゲートが充足しているとき、status を done に設定し、`updated` を更新し、ゲートを充足していることを報告する。
   充足していないときは未充足の箇所を報告し、何も変えない。
2. closed を独断で設定してはならない。entry の状態を報告して尋ねる。
   ユーザーの明示的な指示によってのみ設定し、`updated` を更新する。
3. 子を持つ entry（他の entry の `parent` がこのファイルを指す）には機械的 done が適用されない。
   その done は明示的なユーザー指示を要する。

## Reopen an entry

1. done または closed の entry を open に戻すのは、明示的なユーザー指示によってのみ行う。
   `updated` を更新する。
2. issue-rules で定義されたマーカー（`stale: pre-reopen record, not evidence for the done gate`）を、kind の証拠セクションの行頭に接頭する（dev: After Fix セクション、research: Conclusion セクション、base: マーカーなし）。
   他のすべての記録と `commit` キーは触らない。
3. entry の `parent` が closed の entry を指すとき、その closed の親を reopen のときに報告する。

## Record the resolving commit

entry の裏にある作業が commit に載ったとき、その commit のハッシュを `commit` キーに書く。
commit の欠如は完了を絶対に妨げない。
キーは参照記録であり、ゲートではない。

## Record verification

open な entry の作業が進行しているあいだ、kind の検証系セクションの誠実さを保つ。
実際実行されたコマンドと実際の出力を記録する。
一度も実行されていない実行の出力を、それらのセクションに書いてはならない。
stale マーカーを持つ行があるセクションへ記録するとき、新しい証拠でその行を置換する（マーカーだけを外して行を残すことはしない）。
新しい証拠がまだ存在しないあいだ、stale 行はそのまま残る。

## Resolve blocking items

ユーザーが blocking item に答えたとき、その決定を該当するセクションに書き、尋ねられた内容を決定文の中で再掲し、その後で item を削除する。

## Close the work unit

1. このスキルが作業単位で issue ファイルへ何かを書いた後、会話スレッドセクションに issue-rules `Conversation thread` に従ってコメントを追記する。
   コメントは今回の作業単位で何が変わったかを記録し、追記列は `Next: ` の依頼コメントで締める。
   依頼の中身は結果に応じて選ぶ:
   - done 遷移: entry は終端状態に達し、この entry に次の課題はないと報告する。done から先の作業は reopen（ユーザー決定）のみなので、依頼には検証記録に疑義が出るか Goal への新しい作業が生じたときの reopen 依頼を書く
   - ゲート不成立: 充足しなかった項目を指定した補充依頼
   - reopen: 証拠の取り直し依頼
   - 記録のみ（commit、検証、blocking 解決のいずれか）: その記録で可能になった次作業への依頼

## Check and deliver

1. すべての編集の後で、この編集が壊し得たものを検査する:
   - 編集前に存在したすべてのセクションとすべての frontmatter キーが今も存在していること
   - placeholder マーカーが残っていないこと
   - entry が done を主張しているあいだに stale マーカーが残っていないこと
   - 今回の作業単位のコメントが追記されており、`Next: ` の依頼コメントで締まっていること
2. 現行テンプレが持つのに entry が持たないセクションまたはキー、逆に entry が持つのに現行テンプレがもはや持たないセクションまたはキーは、この編集より前から存在する。
   それを定義保守の条件として報告し、ここでは何も修理しない。
3. ファイル名と番号はこのスキルで絶対に変わらない。`title` は変化した Goal に追随するときだけ変える。
4. ファイルパスと何が変わったかを報告し、すべての遷移については、そのゲートの証拠か、それを承認したユーザー指示を報告する。
