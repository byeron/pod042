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

### AGENTS.md のコピー

```bash
curl -fsSL "https://raw.githubusercontent.com/byeron/pod042/main/AGENTS.md.example" -o AGENTS.md
```

### このプロジェクトのスキルの導入

```bash
npx skills add https://github.com/byeron/pod042/agents/skills --list
npx skills add https://github.com/byeron/pod042/agents/skills --skill "*" -a universal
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
- `scripts/`: 決定論的に検証可能な作業（定型なテスト）のためのスクリプトを格納する
- `sandbox/`: 動作検証用の使い捨てのサンドボックス

スキルの運用手順 / スキルの検証・デバッグ手順の内、よく再利用されるものは `docs/` に格納する。
スキルの運用とは、スキル本文に書くべきではないが第三者がオペレーションを知る時に必要な手順である。
特にスキル間の連携の文脈を補完するためにドキュメントとして残す。
例えば、`「既存の issue を現行の issue のテンプレートのフォーマットに強制的に変換する」`のような手順は、`docs/`に置く。

スキルの運用について、決定論的に検証可能な作業はスクリプト化し `scripts/` に格納する。

## スキル更新手順

スキル定義を変えるときの手順。根本の原則は定義の一元化である。
語彙と不変条件は `issue-rules`、entry の形と固定文言は `issue-rules/templates/`、手順だけが consumer スキル（create 系 / exec / polish / split）にある。
同じ定義を 2 箇所に書かない。consumer 側の手順用の再掲は最小にとどめ、正本への参照で足りるものは再掲しない。

変更の単位ごとに次の順で進める。

1. **変更の所在を決める**: 定義（rules）か、形（templates）か、手順（consumer）か。判断基準は「他のスキルも同じ語で参照するか」。参照される語なら rules / templates の側で変える
2. **rules → templates → consumer の順で書く**。語彙が変わったとき、手順側の追従は語の置換に留め、手順の意味が変わった場合はその旨をユーザーに確認する
3. **全参照を grep で追従させる**: 置き換えた旧 interface の語（キー名、セクション名、固定文言、スキル名）をリポジトリ全体へ grep する。過去検討文書（`docs/redesign_proposals.md`、`docs/plan_b_*.md`）の旧語は移行記録なので触らない
4. **スキル名のリネームは 3 点セット**: ディレクトリ名（`git mv`）、SKILL.md frontmatter の `name`、全参照（description の除外句、rules、docs、README のリポジトリ構成ツリー）
5. **entry を追従させる**: 既存 entry の形を変える変更は `docs/sync_entries.md` の手順で強制変換する。テンプレ追加は `docs/add_new_template.md`
6. **scripts を追従させる**: entry の固定文言の契約を変える変更は `scripts/entry_triage.sh` の読み取り契約も同じ commit で変える。プラグインを外付けで開発している場合、変更後の main の sha が新しい契約版になるので、開発側の `contract:` pin を進めるよう報告する
7. **検証する**: 旧語の grep が過去記録文書以外ゼロであること。`scripts/entry_triage.sh` が全 entry でエラーなく走ることを smoke test で確認。dry-run 検証は `docs/test_issue_creation.md`
8. **commit は変更単位で日本語メッセージ**: 「承認項目単位」で適用し、まとめて適用すると後から 1 件だけ戻せなくなる

設計判断が変わったときは、スキル本文だけ直して過去文書を直すな。
過去文書は「その時何を決めたか」の記録であり、現行の正本は frontmatter の `status` か冒頭宣言で読み分ける。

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
    └── templates/
.agents/skills/        DSH の読み込み位置（隠し名、gitignore）。外部依存の文章スキルを現地に置く
docs/
├── add_new_template.md        テンプレ追加時の entry 側同期検査手順
├── agent_ready_plugin_notes.md 夜間プラグインの読み取り契約とドロワー定義
├── nightly_plugin_playbook.md  夜間プラグイン開発手順書（別セッション用）
├── nightly_routing_design.md   夜間ルーティング設計（承認モデル、lease、空振り）
├── issue_skills.md            issue スキル群の案内（役割表、ライフサイクル、設定、共通検査）
├── plan_b_example.md          案 B の entry 実例
├── plan_b_sync_gaps.md        案 A → 案 B のギャップと移行記録
├── redesign_proposals.md      再設計案の検討記録
├── sync_entries.md            既存 entry を現行テンプレへ強制変換する手順
└── test_issue_creation.md     dry-run の公式手順（sandbox/ を使って実測する）
scripts/
└── entry_triage.sh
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
