# issue-skills

リポジトリ内の `issues/` フォルダに Markdown ファイルとして issue を管理するためのスキル群。git も外部トラッカーも要求しない。

## 目次

- [概要](#概要)
- [インストール](#インストール)
- [使い方](#使い方)
- [設定](#設定)
- [開発](#開発)
- [トラブルシューティング](#トラブルシューティング)
- [関連](#関連)
- [コントリビューション](#コントリビューション)
- [ライセンス](#ライセンス)

## 概要

issue の作成・更新・status 遷移・reopen・検証記録・分割・意味の磨き上げを、ファイル規則だけで運用するスキル 8 個。入力は自然言語の依頼（「issue を作成して」等）で、出力は `issues/` に作られる番号付き Markdown entry（frontmatter とセクションを持つ）である。定義の正本は `skills/issue-rules/SKILL.md` と `templates/` にあり、他のスキルは手順だけを持つ。GitHub issue・Issue Tracker API など外部トラッカーを対象とする作業は本スコープ外。

## インストール

`npx` が使えることが前提。全スキルをまとめて導入する（スキル間は sibling 解決で依存し合うため、部分導入は依存欠落になる）。

published 済みの版を使う:

```bash
npx skills add byeron/issue-skills --skill '*'
```

clone したリポジトリのローカルフォルダから導入する（published 前の版・fork・改名した定義を試すとき）。source には skill が並んでいるフォルダを渡す — 本リポジトリでは `skills/` なので、clone 位置に応じて `path/to/skills` と書く。

```bash
npx skills add path/to/skills --skill '*' --list   # 導入前に、CLI が見つけた skill 名を確認
npx skills add path/to/skills --skill '*'
```

`--list` は導入せずに検出結果だけを出す。本リポジトリの skill は `skills/` 直下の 1 階層（`skills/issue-rules/SKILL.md` のような形）に収まっているので検出対象になるが、検出結果に納得できなければ導入しないこと。hand-written の skill を上書きされたくなるときは `--rename` を使う。

インストールは既定で project 導入（`.agents/skills/` がエージェント間で共通の置き場。エージェントを選ぶと `.claude/skills/` のようにそのエージェントの skills フォルダから共通場所へ link が張られる）にあり、全スキルは同一フォルダに並ぶ。既定は symlink で、正本 1 部へ link されるため sibling 解決が保たれる。symlink を扱えない環境は `--copy`、ユーザー側ディレクトリへ導入するのが `-g`。remote 導入では `npx skills check` で更新の有無を確認して `npx skills update` で反映する（local source の更新は同じ `add` コマンドの再実行が確実）。

CLI を使わず手動で配置することもできる。共通場所へ 8 個すべてを並べることが条件で、エージェント別のフォルダへは CLI が link を張るのと同じ形にできる。プロジェクトルートから実行する（`path/to/skills` は clone 位置の実パスに置き換える。例: `../issue-skills/skills`）:

```bash
mkdir -p .agents/skills
for d in path/to/skills/*/; do ln -sfn "$(realpath "$d")" .agents/skills/; done
```

`realpath` を噛ませるのは、source がプロジェクトの内外どちらでも link 先が絶対パスになって切れないため。`-n` は既に link が張られている実行先フォルダへ link を入れ込まないため、`-f` は再実行で既存 link を張り替えて無エラーにする（3 回実行しても 8 link のまま）。source を相対で渡しても絶対で渡しても結果は同じで、`issue-rules` を隣として読解できることを実測した。local source の link は clone を指したままなので、clone を動かすと link は切れる（実測で全 link が broken）。clone を残せない場所へ導入するなら `--copy` でコピーを張る。開発中の版を push せずに検証だけしたい場合は、[開発](#開発) のサンドボックス（リポジトリ内 symlink）を使う方が速い。

導入したかは `npx skills list` で確認する（`-g` 導入なら `npx skills list -g`）。全スキルが同一の skills フォルダに揃っていない状態でスキルが起動すると、各スキルは依存の欠落を報告して停止し、何も作成しない。

## 使い方

作成の最短例。kind（dev / research / base）の割当からファイル作成までを one-shot で行う。

```text
issue を作成してください: 「ログイン後にセッションが切れず、再読み込みが必要になる。後で直したい」
```

`issues/` に 4 桁採番の Markdown entry が 1 ファイル増える（上の例なら kind は `dev`、frontmatter の `template-type` も `dev`）。既存 entry の編集・クローズ・トリアージには作成系スキルは使われない。

更新は entry を名指しする。status 遷移・reopen・stale マーカー・検証記録・blocking item の解決は update-issue の領分。

```text
0007 の Acceptance Criteria の 1 件が成立した。検証コマンドと出力を記録して、次へ進みたい
```

分割は open な親を独立着手できる子 entry 群へ分ける。mapping 表で網羅を担保し、子側に `parent` を記録する。

```text
0003 が大きいので、独立に着手できる単位に分割して
```

磨き上げは open な entry の Goal・Problem・Acceptance Criteria の意味を精緻化する。変更は entry 自身の文・ユーザーの回答・この run が実際に参照した出典で根拠づけられるものだけ。純粋な文章修正・構造の修理（セクション欠落など）・status や検証記録は polish のレーンではない（報告のみ）。run の終わりはバトン渡しになる: 会話スレッドに変更点と `Next: ` による次編集者への依頼が追記され、`owner` に次編集者の persona 名が書かれ、次の run の reviewer になる。自分の判断待ちも引ける: Blocking Items に `user: ` 行を含む entry はあなたを待っており、行がなければ agent 着手の候補 — 待ちゼロは記載ではなく読み取り時に数える。この view は `scripts/entry_triage.sh` にまとめ済み（`user-blocked` / `ready` / `unpolished` / `asks` の 4 subcommand、既定 dir は `issues/`）。

```text
0006 は Problem が曖昧で着手できない。Goal を終端状態の表現に直し、AC を課題とアプローチの組に磨いて
```

スキルと役割:

| スキル | 役割 |
|---|---|
| `issue-rules` | 定義の正本（フォルダ位置・kind 表・テンプレ 3 種・命名・frontmatter・Status・Parent link・Conversation thread・固定文言・Invariant）。単独では起動せず、他スキルが参照する |
| `issue-reviewer-persona` | レビュー用 persona の definitions-only registry（各 persona は lower-case slug 見出しで domain・character の 2 field。character は entry の決め事に対して作用し実装ではない）。単独では起動せず、レビュー用 lens を求めるスキルが読む。persona の追加・削除はユーザー承認を要する別作業 |
| `create-issue` | 入口。kind を割当して kind skill へ dispatch。base kind は自前で作成 |
| `create-issue-dev` | dev kind。検証系 4 セクション（スコープ表・検証コマンド・Before / After Fix）の記入と check |
| `create-issue-research` | research kind。Conclusion セクションの記入と check |
| `update-issue` | 既存 entry の更新手順（status 遷移・reopen・stale マーカー・検証記録・blocking item 解決） |
| `decomp-issue` | open な親の子 entry 群への分割。mapping 表による網羅担保、create 手順の委譲、`parent` 記録 |
| `polish-issue` | open な entry の意味の磨き上げ。reviewer は entry の `owner`（バトン）から選び、persona レビューで Goal/Problem/AC の候補を出し、improvement table で根拠づけ適用（根拠は entry 本文・ユーザー回答・この run が読んだ出典の 3 種）。参照 identifier のインライン定義と、Complexity criteria（サイネフィン）で組み立てる松竹梅の approach 提示を含む。適用後、会話スレッドに変更点と `Next: ` 依頼を追記し、`owner` を次編集者へ渡す。証拠系セクションと checked AC は不変。純文章修正・構造修理・1 entry 内の複数課題（分割候補）は報告のみ — 分割の実行は decomp-issue の領分 |

sibling 依存の向きは create 系 ⇄ issue-rules、update-issue → issue-rules、decomp-issue → issue-rules・create-issue、polish-issue → issue-rules・issue-reviewer-persona。循環はない。`issue-reviewer-persona` はレビュー用 persona の definitions-only registry で、手順を持たず単独起動もしない; persona の追加・変更・削除は run の外で行うユーザー承認を要する別作業である。

issue ファイルで機械的に参照される面は frontmatter キーと固定文言のみで、本文は自由文。git や外部トラッカーは要求しない。

自動起動の条件は frontmatter の `description`（英語正本）に書いてある。create-issue の日本語自由訳は次のとおり。

> このプロジェクトがリポジトリ内の `issues/` フォルダに Markdown ファイルとして issue を管理しており、かつ新しい issue を開くべき状況のときに使用してください。具体的には、ユーザーが「issue を作成して」「issue を起票して」「バグを登録して」のいずれかを言い、「機能追加したい」と要望し、あるいは作業の途中で見つかった、後で記録しておく価値のある欠陥（バグ）について「この件メモっておいて」のように記録が必要になると判断した場合です。このスキルは issue の「オープン（新規作成）」専用です。手順としては、まず entry の kind（dev / research / base）を割り当てて対応する kind skill へ振り向け、issues フォルダを特定し、既存 issue と重複していないかを確認し、新しいファイルはプロジェクトの issue テンプレートから作成します。既存 issue の編集、クローズ、トリアージ（割り当て・分類）には使用しないでください。また GitHub やそのほかの外部トラッカー（Issue Tracker API など）を対象とする作業にも使用しないでください。

## 設定

設定項目は frontmatter の既定値のみ。既定値の正本は `skills/issue-rules/SKILL.md` の frontmatter default values 項2 であり、この表は案内である。食い違えば rules が勝つ。

| Field | Default | Meaning |
|---|---|---|
| `title` | 計算値 | 期待される終端状態を 1 行で示す Goal セクションの短縮形 |
| `status` | `open` | 許される choices はテンプレ placeholder が正本。choices の追加はテンプレ編集によってのみ行われる |
| `template-type` | 各テンプレ自身の literal | entry の kind。作成時に設定し、以後の変更はユーザー決定 |
| `created` / `updated` | 計算値 `YYYY-MM-DD` | 作成日 / 最終編集日 |
| `commit` | `""` | この issue の変更を載せる commit の参考記録。done のゲートではない |
| `parent` | `""` | 親 entry のパス。子側にだけ記録し、子集合は link 検索から導出する。`""` は親なし |
| `owner` | `""` | entry の担当を示すバトン。値は persona registry で定義された名のみ（`""` は未割当）。consumer が自律的に割り当て・引き継ぎし、編集にユーザー決定は不要。次の run の reviewer はこれを読む |

issues フォルダの位置はプロジェクトルートの `issues/` 固定（`issue/` や `todos/` は不可）で、設定項目はない。

## 開発

push 前の開発中の版を、clone 内のサンドボックスでそのまま検証する。

```bash
mkdir -p sandbox/issues && ln -s ../../skills sandbox/.claude/skills
```

`sandbox/` をカレントにしてエージェントを起動し、[docs/test_issue_creation.md](docs/test_issue_creation.md) のテスト課題プロンプトをこの順に実行させる。スキルは symlink 経由で開発中の版が使われ、導入も push も不要。エージェントが `.claude/skills` を読まない場合は、共通の `.agents/skills` などそのエージェントが読むフォルダ名で同じ symlink を張る。`sandbox/` は gitignore 済みで git に残らない。

作成物の共通検査:

```bash
ls issues/                     # 0001-... 0002-... 0003-... と連番、1 ファイル 1 kind
grep -l '{{' issues/*.md       # どのファイルでもヒットなしが正常
grep -n 'template-type' issues/*.md
grep -n '^status' issues/*.md  # 作成直後は全て open
```

保守者向け資料:

- [docs/test_issue_creation.md](docs/test_issue_creation.md): 作成連鎖の検証手順とテスト課題・プロンプト
- [docs/draft_lint_proofread.md](docs/draft_lint_proofread.md): 検討草稿（未決定）— proofreading-issue と lint-issue の需要台帳
- [skills/issue-rules/docs/add_new_template.md](skills/issue-rules/docs/add_new_template.md): テンプレート追加手順と同期検査
- [skills/issue-rules/docs/sync_entries.md](skills/issue-rules/docs/sync_entries.md): テンプレ変更後に既存 issue へ scan を掛け、挿入だけで現行構造へ寄せる手順（削除・改名は報告のみ）
- [skills/update-issue/docs/ja.md](skills/update-issue/docs/ja.md)・[skills/decomp-issue/docs/ja.md](skills/decomp-issue/docs/ja.md)・[skills/polish-issue/docs/ja.md](skills/polish-issue/docs/ja.md)・[skills/issue-reviewer-persona/docs/ja.md](skills/issue-reviewer-persona/docs/ja.md): 英語正本の全文直訳

リポジトリ構成:

```text
docs/
├── test_issue_creation.md
└── draft_lint_proofread.md
scripts/
└── entry_triage.sh
skills/
├── create-issue/
├── create-issue-dev/
├── create-issue-research/
├── decomp-issue/
├── polish-issue/
├── update-issue/
├── issue-reviewer-persona/
└── issue-rules/
    ├── SKILL.md
    ├── docs/
    └── templates/
```

## トラブルシューティング

- **skill が見つからない・読み込まれない** — `sandbox/.claude/skills` symlink の階層と、そのエージェントが使うスキルフォルダ名を確認する（`.claude/skills` を使わないエージェントには別のフォルダ名で同じ symlink を張る）
- **導入したはずのスキルが停止する** — sibling 依存の欠落。全スキルを同一の skills フォルダに揃える（共通場所なら `.agents/skills/`、まとめて導入は `--skill '*'`）。link 配置なら link 先の実体が生きているかも確認する
- **`sync_entries.md` の scan が `templates/base.md` を探して失敗する** — kind 表の解決漏れ。`base` のテンプレは `issue.md` であり、`template-type` の値をファイル名にしたものではない
- **scan の差分が全 entry で全行 `>` になる** — カレントディレクトリがリポジトリルートでない。テンプレ側が空に読めているため、doc のコマンドはルートから実行する

## 関連

- [byeron/issue-skills](https://github.com/byeron/issue-skills): 本リポジトリ
- [vercel-labs/skills](https://github.com/vercel-labs/skills): インストールに使う `npx skills` CLI
- [skills.sh / CLI](https://www.skills.sh/docs/cli): `npx skills add` のコマンドリファレンス
- [skills/docs/commands.md](https://github.com/vercel-labs/skills/blob/main/docs/commands.md): source 形式・`--skill` / `--list` / `--copy` / scope の詳細（インストール節の根拠）
- [skills/issue-rules/SKILL.md](skills/issue-rules/SKILL.md): issue ファイルの定義の正本

## コントリビューション

issue は本リポジトリ自身の `issues/` に、このスキル群で作る（dogfooding）。定義を変えるのは `skills/issue-rules/SKILL.md` と `templates/` の編集であり、それはユーザーの作業として切り出す。consumer skill には手順だけを載せる — consumer skill 内に定義を再記述した文は保守欠陥であり、競合すれば rules が勝ち、その文は報告する。英語正本（SKILL.md 本文）を変えたら、同じ commit で `docs/ja.md` の全文直訳を合わせる。`docs/ja.md` は規則変更の下書き場としても使える: skill は doc を読まないため、下書きとして直訳から逸脱しても導入済み skill の動作は変わらない。逸脱には各箇所に変更の意図を 1 行添え、確認を受けてから英語正本へ反映する — 反映したら同じ commit で直訳を正本へ戻し、下書きを解消する。英語側を変えないなら逸脱した記述を消す。直訳と正本が恒久的に食い違った状態は置かない。テンプレのセクションか frontmatter キーを変えたら、`skills/issue-rules/docs/sync_entries.md` の scan を既存 issue に走らせて插入側を揃える。

## ライセンス

`LICENSE` ファイルは同梱していない（ライセンス未定）。同梱する場合はこの節を実ファイルと矛盾しない表現に更新する。
