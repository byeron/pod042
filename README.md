# Pod042

エージェントを用いた執筆・開発環境を提供するリポジトリ。
現在は、`AGENTS.md.example` と以下のスキルで構成されている。

- issue 管理スキル
  - issue 作成
  - issue 実行（着手入口・記録・遷移）
  - issue の精緻化
  - issue の分割
- 文章校正スキル
  - (外部依存) 文章校正: `japanese-tech-writing`
  - (外部依存) 文章のリズムを調整: `cognitive-rhythm-writing`
  - 自分用の 文章校正ルール: `personal-proofreading`（定義と読書順、引き算、2 つの文章スキルとの関係表）
- 会話要約スキル
  - 会話の流れを 3 行で要約: `imakita-3gyo`
- 開発支援スキル
  - (外部依存) ソフトウェア仕様のたたき上げ: `grill-me`
  - (外部依存) Webページの fetch: `ax`

## Setup

エージェントに一連の手順をやらせるときは、プロジェクトのルートで次の Prompt を渡す。

```Prompt
プロジェクトのルートで、https://github.com/byeron/pod042 の README の Setup 節に従い、AGENTS.md の配置とスキルの導入を上から順に実行する。
`AGENTS.md` がすでに存在する場合、それを `AGENTS.md.bk` としてバックアップし、pod042 の `AGENTS.md.example` を `AGENTS.md` として新規に配置する。
`AGENTS.md.bk` にプロジェクト固有のルールがある場合、継承すべきと判断したものを `Lessons` 節へ追記する。
スキルディレクトリがすでに存在する場合、スキルをそのディレクトリに追加する。
重複するスキルがある場合、ユーザーに問い合わせる。
```

手動で進めるときは、プロジェクトのルートに移動して、以下を実行する。

### git init の実行

プロジェクトルートが git で管理されていない場合、`git init` する。

### AGENTS.md のコピー

```bash
curl -fsSL "https://raw.githubusercontent.com/byeron/pod042/main/AGENTS.md.example" -o AGENTS.md
```

### このプロジェクトのスキルの導入

```bash
npx skills add https://github.com/byeron/pod042/agents/skills --list
npx skills add https://github.com/byeron/pod042/agents/skills --skill "*" -a universal
```

機械 triage のスクリプト（`entry_triage.sh`）は `issue-rules` の配下に同行しており、この導入でコピー先に `skills/issue-rules/scripts/entry_triage.sh` として置かれる。別途コピーする必要はない。

### issue 管理ディレクトリの作成
プロジェクトのルートに issue 管理用のディレクトリを作成する

```
mkdir $PROJECT_ROOT/issues
```

### 外部スキルの導入

#### japanese-tech-writing と cognitive-rhythm-writing

```Prompt
下記の2つのスキルをこのワークスペースにインストールしてください。
https://gist.githubusercontent.com/k16shikano/fd287c3133457c4fd8f5601d34aa817d/raw/8f2d57610a73efc97d743c9b0b0ecb1002e09fa4/SKILL.md
https://gist.githubusercontent.com/k16shikano/eb2929f13ed19c97188393d297be8432/raw/a3b1e26beced71d582e13314fb6f5b179b023c76/SKILL.md
```

#### grill-me

```bash
npx skills add https://github.com/mattpocock/skills --skill grill-me -a universal
```

#### ax

```bash
curl -fsSL https://ax.yusuke.run/install | sh
npx skills add yusukebe/ax -a universal
```

## Development

```bash
# リポジトリをクローンする
git clone https://github.com/byeron/pod042.git
```

以下は、運用に関わるディレクトリである。
各スキルは、以下のドキュメントを直接参照してはいけない。
ユーザーが手順を指定した場合のみ、参照を許可される。
- `docs/`: 運用方法や検証手順などを格納する
- `scripts/`: 決定論的に検証可能な作業（定型なテスト）のためのスクリプトを格納する。スキル運用に必要で配布もしたいスクリプトは根の `scripts/` ではなくそのスキルの `scripts/` 配下に置く（展開先に自動同行するため）
- `sandbox/`: 動作検証用の使い捨てのサンドボックス

スキルの運用手順 / スキルの検証・デバッグ手順の内、よく再利用されるものは `docs/` に格納する。
スキルの運用とは、スキル本文に書くべきではないが第三者がオペレーションを知る時に必要な手順である。
特にスキル間の連携の文脈を補完するためにドキュメントとして残す。
例えば、`「既存の issue を現行の issue のテンプレートのフォーマットに強制的に変換する」`のような手順は、`docs/`に置く。

スキルの運用について、決定論的に検証可能な作業はスクリプト化する。
スキルが運用時に必ず必要になるスクリプトは、そのスキルの `scripts/` 配下に置く（セットアップで展開先へ自動同行するため）。リポジトリの運用手順（docs など）からのみを参照されるスクリプトは根の `scripts/` に置いてよい。

## スキル更新手順（プロジェクト側のスキルをこのリポジトリ最新版へ合わせる）

Setup でスキルを導入したプロジェクトで、展開済みのスキル群をこのリポジトリの最新へ更新する手順。
手順の本体は `docs/update_skills.md` にある。プロジェクトのルートで、エージェントに次の Prompt を貼るだけで実行できる。エージェントは `update_skills.md` を読むためにリポジトリを clone するので、doc を現地に置く準備は要らない。

```Prompt
このプロジェクトに https://github.com/byeron/pod042 から導入済みのスキル群を、最新 main へ更新する。このリポジトリを一時ディレクトリへ clone し、その clone 内の `docs/update_skills.md` を上から順に実行する。同ファイルの手順 3 以外ではユーザーに尋ねない。
```

補足（設計の要点のみ。細目は `docs/update_skills.md` の補足節にある）。

- この手順が最後に書く記録「適用済みスキル版: <sha>」は夜間プラグイン等の契約版番号を兼ね、次回更新のリネーム検知の機械的な起点になる
- 手順 3 が唯一ユーザーに尋ねる箇所（ローカル編集の項目単位採否）。ここ以外は無介入で通る

すでに最新かどうかだけを確かめたいときは、`docs/check_skill_freshness.md`（読み取り専用の監査）を走らせる。本書の Prompt はその判定で「最新でない」と出た後の手順である。

なお、このリポジトリ側のスキル定義自体を変える開発の手順は本書の対象外である。

## リポジトリ構成

```text
AGENTS.md.example      運用憲法の seed（追跡）。コピー先で AGENTS.md になり、Lessons は現地で育つ
agents/skills/         管理の置き場（目に見える名前）。デプロイ時はコピー先で .agents/skills になる
├── create-issue/
├── create-issue-dev/
├── create-issue-research/
├── split-issue/
├── polish-issue/
├── exec-issue/
├── issue-reviewer-persona/
├── personal-proofreading/     自分用の文章校正ルール（追跡して置く。定義と読書順、引き算）
├── imakita-3gyo/              会話の流れを3行で要約（トリガー: 今北産業）
└── issue-rules/
    ├── SKILL.md
    ├── templates/
    └── scripts/
        └── entry_triage.sh   固定文言の機械 triage（issue-rules と一緒に配布される）
.agents/skills/        DSH の読み込み位置（隠し名、gitignore）。外部依存の文章スキルを現地に置く
docs/
├── add_new_template.md        テンプレ追加時の entry 側同期検査手順
├── agent_ready_plugin_notes.md 夜間プラグインの読み取り契約とドロワー定義
├── check_skill_freshness.md   導入済みスキルが最新かの判定（読み取り専用監査: 内容一致・残存なし・リネーム反映）
├── issue_skills.md            issue スキル群の案内（役割表、ライフサイクル、設定、共通検査）
├── plan_b_example.md          案 B の entry 実例
├── sync_entries.md            既存 entry を現行テンプレへ強制変換する手順
├── test_issue_creation.md     dry-run の公式手順（sandbox/ を使って実測する）
└── update_skills.md           スキル更新手順の本体（README の Prompt はこれを読ませて実行させる）
sandbox/                       gitignore。dry-run の作業場、検証後に捨ててよい
```

## とりあえず万能な開発環境を急いで整えたいとき

開発をサポートする万能なスキル群が存在する。
このリポジトリを用いた開発がうまくいかないときにこちらを試す（どれか一つでよい）。

- [ponytail](https://github.com/DietrichGebert/ponytail) の導入
  - 有名な開発サポートスキル
- [AIHero](https://www.aihero.dev/skills) のスキルとワークフロー
  - [mattpocock/skills](https://www.skills.sh/mattpocock/skills)
  - `grill-me` はこのプロジェクトのスキル（環境に依存せずに仕様を固める）
- addyosmani のスキルとワークフロー
  - [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills)
  - README に従いコマンドを実行することで開発プロセスを進めることができる
- pstack
  - [pstack](https://github.com/cursor/plugins/tree/main/pstack)
  - 雑なslop コードの生成を防ぎながらコードを生成するスキル
  - 紹介: https://singularitysociety.org/articles/tech-blog/2026-11-26-pstack-guide/
- [Context7](https://github.com/upstash/context7)
  - 開発ツールの最新情報を取得する

  ```bash
  npx ctx7 setup
  ```

## Reference
- [japanese-tech-writing/SKILL](https://gist.github.com/k16shikano/fd287c3133457c4fd8f5601d34aa817d)
- [cognitive-rhythm-writing/SKILL.md](https://gist.github.com/k16shikano/eb2929f13ed19c97188393d297be8432)
- [grill-me](https://www.skills.sh/mattpocock/skills/grill-me)
- [ax](https://github.com/yusukebe/ax)
