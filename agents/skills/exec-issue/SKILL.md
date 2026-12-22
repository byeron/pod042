---
name: exec-issue
description: >-
  既存の Markdown issue の作業単位を引き受ける契約: 「着手して」「進めて」「実測して」に応えて作業し、
  検証 evidence を記録し、questions を閉じ、結果として status を更新する。
  閉じる・reopen・question への回答の依頼もゼロ作業量の作業単位としてここで処理する。
  文章の磨きや分割には使わない（polish-issue、decomp-issue）。起票には使わない（create-issue）。
---

# exec-issue

**1 つの entry に対して 1 つの作業単位を引き受け、単位が終わった時点で entry を読み取り真実の状態へ置く。作業そのもの（実装、実測、調査）は実行 agent の通常能力であり、このスキルが定義するのは作業を記録へ結びつける契約だけである。**

## Load the required skills

作業を始める前に必ず、以下のスキルを読む (このファイルが読み込まれたスキルディレクトリの兄弟として解決する)
- `issue-rules/SKILL.md`：その定義を終始適用する。

## Take the work unit

1. ユーザーが対象 issue（パスまたは番号）を指定する。
   番号はファイル名プレフィックスの照合で解決する。
   一致するファイルが 0 件または複数の場合は、作業を始める前にどれを指すのか尋ねる。
2. ファイルを読み、`template-type` キーから kind を取り、その kind を保つ。
   kind の変更はこのスキルの範囲外である（issue-rules `Templates` 項 4）。
3. 1 つの依頼が複数の issue にまたがる場合は、1 本ずつ処理し、個別に報告する。
4. 着手の権限を確認する（issue-rules Questions 節 条項 5）。既存 entry への作業は、(a) ユーザーが entry と作業を明示的に指示しているか、(b) 読み取り時に entry が ready であり作業が entry の `request` と一致しているかのどちらかが成立するときだけ引き受ける。
   どちらも成立しないなら、ready でない理由（open question の存在）と `request` の不在または不一致を添えて報告し、何も変更しない。
5. 閉じる・reopen・question への回答だけの依頼は、ゼロ作業量の作業単位である。同じ契約で引き受け、閉じる手続き（Transition the status の closed 条項、Reopen an entry、Close questions）へ進む。

## Record evidence

作業単位の実施中、Evidence block の誠実さを保つ。
1 証拠につき 1 record（`- EVn 日付 persona → AC id / qid` + cmd / before / after）とし、実際実行されたコマンドと実際の出力だけを記録する。
一度も実行されていない実行の出力を書いてはならない。
evidence の有効性は本文に書かない。読み取り時の日付比較で決まる。
新しい証拠が存在するあいだ、旧 record を消したり編集したりしない。新しい record を追記する。

## Close questions

1. ユーザーが `adjudication` の question に答えたとき、決定を該当するセクションへ決定文として書き、尋ねられた内容を決定文の中で再掲する。その後 question record を消さず `state: closed` に変え、`resolved_by: answer (日付 persona)` を追記する。
2. ユーザーが `verification` の question に手順や情報を与えても、question は閉じない。閉じる主体は実測である。与えられた手順で検証を実行し、EV record（cmd / before / after）を記録したうえで `state: closed` と `resolved_by: EVn` を書く。実測できないときは question を open のまま、待っている内容を会話スレッドの履歴行か `adjudication` question の変換として顕在化させ、ユーザーに報告する。
3. `acceptance` の question は、未確定のまま維持するユーザーの宣言でのみ閉じる。`state: closed` と `resolved_by: accept` を書き、維持宣言を対応するセクションに決定文として残す。
4. 閉じた question の record は削除しない。閉経路は entry の読み取り可能な記録として残る。

## Record the resolving commit

entry の裏にある作業が commit に載ったとき、その commit のハッシュを `commit` キーに書く。
commit の欠如は完了を絶対に妨げない。
キーは参照記録であり、ゲートではない。

## Transition the status

作業単位の締めとして、done ゲートを読み取り確認する（定義の正本は issue-rules Status 節とテンプレ。表は手順用の再掲であり、食い違えば rules が勝つ）:

| kind | done の機械ゲート |
|---|---|
| dev | Verification Scope の 〇 印の各条件に実測の証拠がある。機械的検証 〇: EV record の after に実際のコマンドと実際の出力がある。再現 〇: EV record の before に実測の再現トランスクリプトがある。全 AC を支える evidence が直近の reopen 以降にあり、その commit に属する |
| research | Conclusion セクションが pending 文言以外の答えを保持している |
| base | 機械的遷移はない。AC の目処と共通条件が満たされたとき done 候補として報告し、判断をユーザーに残す |

どの kind にも done ゲートの共通条件が重なる: Questions 節に state が `open` の question がゼロであること。

1. entry のゲートが充足しているとき、status を done に設定し、`updated` を更新し、ゲートを充足していることを報告する。
   充足していないときは未充足の箇所を報告し、何も変えない。
2. kind の検証ゲートが問われる done 遷移の直前に、変更を commit し hash を `commit` キーへ書き込み、その commit に属する検証 evidence を記録する。コード変更を伴わない親 entry は commit 要求の対象外である。
3. closed を独断で設定してはならない。entry の状態を報告して尋ねる。
   ユーザーの明示的な指示によってのみ設定し、`updated` を更新する。
4. 子 entry を持つ entry の done ゲートも機械ゲートである。link 検索で導出される全子が `done` であること、親が所有する各 AC に直近の reopen 以降の evidence があること、共通条件が成立することが読み取り時に確認できるなら、ユーザー指示を待たずに done にできる。
   `closed` の子が 1 つでもあればゲートは成立しない。そのときは出口が 3 つあることを報告する: 子 reopen、AC を親に戻して親が証明、Goal と AC の書き換え後の閉じ直し。出口の選択はユーザー決定である。
5. open 子を残したまま親を done / closed にする操作は、open 子とその status を添えてユーザーへ報告したあとだけに通る。

## Reopen an entry

1. done または closed の entry を open に戻すのは、明示的なユーザー指示によってのみ行う。
   `updated` を更新する。
2. reopen で標識は打たない。done 中に載っていた evidence と記録はそのまま残る。
   reopen より前の evidence は読み取り時の日付比較で done ゲートから自動的に外れるので、本文に有効・無効を書かない。
3. 子を自動 reopen しない。link 検索で導出される子の status を読み取り、open / closed の子が残っているときは現状を報告する。子の再開・AC の戻し・閉じ直しは出口 3 路としてユーザーに委ねる。
4. entry の `parent` が closed の entry を指すとき、その closed の親を reopen のときに報告する。

## Place and hand the request

1. frontmatter の `request` が唯一の baton である。書き換え自体が手渡しで、その事実の記録 1 行だけを会話スレッドに追記する。
2. 作業単位を終えるとき、次作業が決まっているなら request をその内容で書き換える（action / detail / requester / at。requester は baton を置いた行動者 persona）。次作業が無い判定（done 遷移・終端報告）では request を `null` に戻す。
3. 次作業の実行者は request に書かない。request は作業の内容だけを表し、誰が走らせるかは dispatch の瞬間に決まる。

## Close the work unit

1. このスキルが作業単位で issue ファイルへ何かを書いた後、会話スレッドセクションに issue-rules `Conversation thread` に従ってコメントを追記する。
   コメントは今回の作業単位で何が変わったかを記録する。会話スレッドは純履歴で、依頼文をここに書かない。依頼は frontmatter の request に載り、手渡しの事実だけが履歴行になる。
2. 結果に応じた request の形:
   - done 遷移: request を `null` に戻し、終端に達した旨を履歴行に残す。done から先の作業は reopen（ユーザー決定）のみである
   - ゲート不成立: 充足しなかった項目を action と detail に指定した補充 request を置く
   - reopen: 証拠の取り直しを action と detail に指定した request を置く
   - 記録のみ（commit、evidence、question 閉鎖のいずれか）: その記録で可能になった次作業の request を置く

## Check and deliver

1. すべての編集の後で、この編集が壊し得たものを検査する:
   - 編集前に存在したすべてのセクションとすべての frontmatter キーが今も存在していること
   - placeholder マーカーが残っていないこと
   - entry が done のあいだに state が `open` の question が残っていないこと
   - 閉じた question record に `resolved_by` 行があること
   - request を書き換えたなら、その事実の履歴行が会話スレッドに追記されていること
2. 現行テンプレが持つのに entry が持たないセクションまたはキー、逆に entry が持つのに現行テンプレがもはや持たないセクションまたはキーは、この編集より前から存在する。
   それを定義保守の条件として報告し、ここでは何も修理しない。
3. ファイル名、slug、番号はこのスキルで絶対に変わらない。
4. ファイルパスと何が変わったかを報告し、すべての遷移については、そのゲートの証拠か、それを承認したユーザー指示を報告する。
