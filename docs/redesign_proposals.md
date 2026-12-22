# issue 管理の再設計 2 案

2026-12-21 の議論で出た再設計案を 2 つ残す。案 A は現行実装の段階的進化、案 B は 0 からの作り直し（ツール仲介版）である。定義の正本は `agents/skills/issue-rules/SKILL.md` のままで、この文書は案内であり、食い違えば rules が勝つ。

## 両案に共通する核

どちらの案でも変えないもの。セッション中の議論で一度も揺れなかったのは ontology 側で、揺れたのは全部実装層（近似、文字列照合、行の住所）だった。

- status は 3 値（open / done / closed）。done と closed は open からの並列な終端で、終端からの唯一の出口は reopen
- 導出できる状態は保存しない（ready / blocked / 3 区分 / 親 closed × 子 open の共存）
- blocking item の 2 軸（選択肢の形 `enumerated` / `open`、決定様式 `verification` / `adjudication` / `acceptance`）と、トレードオフの重み付けはユーザーの所有という原則
- ファイル基盤（1 entry 1 ファイル、git で diff review 可能、エージェントの worktree 並列、人間の可読）。DB への置換はエージェント第一の利点を失うため採らない

## 案 A: 現行実装の段階的進化

現行フォーマットを保ったまま、見えた縫い目だけを切り替える 4 点。

### 1. バトンをログから状態に昇格させる

現行の「現在の依頼」は thread の末尾から最新の `Next: ` 行を**検索**して得る。追記専用ログの性質は正しいが、バトンは「今誰が何をするべきか」という単一の値であり、履歴の末尾に匿まうのは不自然だった。

変更: `## Request` のような節を別に持ち、現在の依頼 1 件だけを書く。引き継ぎはこの節の書き換えで、thread は純粋な歴史になる。

得: ready 導出と asks 抽出が O(1)。「どの `Next: ` が有効か」を文章から読む誤読が消える。

コスト: 「追記以外は編集しない」不変性が thread に限定的になる。

### 2. blocking item に安定 ID を与える

item は行なので、通知して回答を回収する往復で「どの行に対する答えか」を日本語で指すことになる。2 軸分類やトレードオフの定義が充実するほど、この住所の曖昧さが効いてくる。

変更: `- B1: user: …` のように行内 ID を固定文言に含める。決定文の再掲、part resolution、通知の deeplink が ID で結ばれる。

コスト: インターフェース変更。ただし ID は身元の標識で状態ではないので、非保存原則は壊れない。

### 3. entry 間の依存エッジを持つ

現行の link は分割（親→子）だけで、「この entry は別の entry の完了を待つ」が表現できない。着手ゲート条項はバトンでこれを近似したが、近似であることを認めたままだった。

変更: `blocked-by: <path>` を frontmatter に追加し、ready 導出に「blocked-by の非終端 entry なし」の項を入れる。

注意: これは保存だが**意思の表明**であって派生状態ではないので、非保存原則とは矛盾しない。宙吊りの「着手したくない」の半分以上はこの関係のことと思われる。

### 4. 導出関数の単一実装を持つ

triage スクリプトのヘッダの「ready は合成近似」という表記が設計の匂いだった。rules の文章導出とスクリプトの機械導出が二実装で、既に少しずれていた（`user: ` 以外の blocking 行）のはこの構造の必然である。

変更: rules の Status / Blocking items 節の導出規則を「`triage` CLI の出力契約の記述」として書き、スキルは文言から自前導出せず常に CLI を読む。定義の正本は rules のまま、実装権だけを CLI に寄せる。プラグインも夜間仕組みも同じ口を使い、互換が自動で守られる。

## 案 B: 0 からの作り直し（ツール仲介版）

同じ ontology を、実体と動詞で直接符号化できる基盤の上に置き直す。

### 中心の反転: 散文の慣習から「実体と動詞」へ

固定文言（`user: `、`Next: `、`stale: `、`none`）は、実体 ID とイベントがないことに払っている**エンコーディング税**だった。0 からならプリミティブは 5 つだけにする。

- **entry**: goal（ユーザーのみ編集可）、acceptance criteria（チェック項目に ID）、status（3 値のまま）
- **question**: blocking item を第一級の記録に昇格。ID 付きで `{kind: verification|adjudication, shape: enumerated|open, options: [{label, 得, 失}], state: open|answered|accepted}`。adjudication の成立条件（記録から導出不能なときだけ作れる）は `issue ask` の引数検証として載る
- **request**: 現在の依頼 1 件を実体として保存（entry に 1 つ、書き換え式）。thread は純粋なイベントログ
- **evidence**: 検証記録。AC id か question id に紐づく
- **event**: 追記専用の履歴（reopen、answer、check、dispatch）。現行の thread 形式が既にほぼこれ

書き込みはすべて小さな CLI の動詞経由（`issue new / ask / answer <id> / accept <id> / check <ac-id> / request / claim / close / reopen`）。スキルの手順は「どの動詞をいつ呼ぶか」になり、行の日本語を組み立てる責任が消える。書き込み時に検証が走る構造で、規則の drift（triage が rules の合成近似になる問題）を原理的に防ぐ。

### 物理エンコーディング

プリミティブが従う契約は CLI の入出力スキーマであり、ファイル形式は CLI の内部実装としてバージョン管理と移行の対象になる。現行システムで frontmatter キーと固定文言が consumer の直接のインターフェースであるのに対し、案 B では frontmatter は CLI の私的ストレージ形式に降格する。同じ frontmatter でも、所有権が違う。

entry 1 ファイル基盤は維持し、中に住み分ける。

| 構造 | 置き場所 |
|---|---|
| status / owner / kind / parent / blocked-by | frontmatter（スカラーと参照リストのみ） |
| question（options・得・失・回答の rationale） | 本文の構造化セクション（frontmatter に吞ませると散文と人間可読が壊れる） |
| request（現在の依頼 1 件） | frontmatter か専用セクション |
| evidence | 検証セクション + AC / question id への参照 |
| event | thread の追記行（現行形式がほぼそのまま機械解析可） |

却下した代替: question の独立ファイル化（entry の body から分断され、1 entry 1 ファイルの review 単位が壊れる）、SQLite（git diff と worktree 並列を失う）。

### AC と question、そして分割単位

AC は達成の主張、question はその主張の中に残った未知変数である。変数には 3 種あり、verification は世界の事実の穴（実測が閉じる）、adjudication は意志の穴（決定が閉じる）、acceptance は穴のまま置く宣言（宣言自体が閉じるが、AC の主張をその変数に依存しない形に書き直す義務を生む）。done ゲートは「全 AC の全変数が埋まったか acceptance されたか」の同値変形で、現行 research テンプレの固定 gate 行はこの条文化である。

分割単位は AC（課題 + アプローチの組）のグループで、「他に何も待たずに done を宣言できる単位」が child entry を持つ。トリガーは並列 dispatch・ゲート独立・kind/検証 scope 差（同居不可なので強制）・owner 境界・context 予算。1 AC はちょうど 1 entry が所有し、移動であってコピーではない。

question は AC の内部なので単独で issue にならない。adjudication は AC に随行して子の新 qid（provenance 付き）に生まれ変わり、verification の qid は使い手の entry に残り、重い測定を担う research child の evidence を observe で参照して閉じる。goal・thread・時間帯は分割しない。

### 消えるもの

- `stale: pre-reopen` マーカーは不要。reopen がイベントなので stale は `evidence.created < last_reopen_ts` の比較で導出
- `user: ` プレフィックスは不要。「ユーザー待ち」は entry の open question 数として問える。保存標識が 1 個すら減る
- `Next: ` の末尾検索は不要。request が 1 対 1 の実体
- プラグインは CLI の薄いクライアントになる。回答の回収が `issue answer <question-id> --rationale …` の 1 発で、日本語の往復住所が消える
- fixed wording 節がほぼ空になり、インターフェースは CLI の契約（JSON スキーマ）に移る

### 支払い

- 書き込みがツール従属になる。ツールを通さない手編集が野良書き込みになり、検証をバイパスされる（lint の再実行義務で防ぐ）
- schema のバージョン管理と移行責任が生まれる
- 「とりあえず本文に一行書く」軽快さが減る。entry 数が少ない個人運用では儀式が過剰になりうる

## 分岐点と導入順

案 A の 2（item ID）と 4（CLI 単一実装）は、案 B の段階的導入として載せられる。両案の分岐点は**動詞層を置くかどうかの 1 択**に集約される。

推奨する順序: まず案 A を適用し、agent-ready 抽出プラグイン（`docs/agent_ready_plugin_notes.md`）が動いてから案 B の採用を判断する。捨て値が高いのは固定文言の文字列照合を内部実装から追い出す決断で、それはスキルの書き直しを伴うため、プラグインの実測が判断材料になる。
