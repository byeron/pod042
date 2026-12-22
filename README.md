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

## スキル更新手順（プロジェクト側のスキルをこのリポジトリ最新版へ合わせる）

Setup でスキルを導入したプロジェクトで、展開済みのスキル群をこのリポジトリの最新へ更新する手順。
プロジェクトのルートで、エージェントに次の Prompt を渡して進める。

```Prompt
プロジェクトのルートで、https://github.com/byeron/pod042 の README の「スキル更新手順」節に従い、展開済みスキルを最新 main へ更新する。
上書き前にスキルごとに差分を取り、プロジェクト内で局所的に編集されたスキルは項目単位でユーザーに確認する。
```

手元で進めるときは次の順で行う。展開位置は DSH では `.agents/skills/`、他の環境では Setup が置いた場所である。

1. **版を取得する**: このリポジトリを一時 clone し、適用する main の sha を記録する。更新後、プロジェクト側の記録（AGENTS.md の Lessons 節など、プロジェクトの慣習のある場所）に「適用済みスキル版: <sha>」を 1 行残す。この sha が夜間プラグイン等の契約版番号になる
2. **スキルごとに差分を取る**: 展開済みディレクトリと `agents/skills/` をスキル単位で比較する（`issue-rules/` は `templates/` もろごと 1 スキル）。差分のないスキルの名を列挙し、変更・追加・削除・リネームされたスキルだけを後続で扱う
3. **ローカル編集を判定する**: 変更された各スキルについて、差分が上流由来かプロジェクト内の局所編集かを見る。局所編集があるスキルは**自動で融合しない**。差分をユーザーに提示し、項目単位で「上流を採用 / ローカルを残す / 手動で融合」を選ぶ。判断材料として、そのスキルが読む rules・templates との整合も添える
4. **リネームを処理する**: 旧名ディレクトリを消し、新名を追加する。プロジェクト内の旧名参照（AGENTS.md、docs、よく使う Prompt）を grep で追う。例: `update-issue → exec-issue`、`decomp-issue → split-issue`
5. **entry 側を同期する**: 差分に templates や固定文言の変更を含む場合、プロジェクトの `issues/` を `docs/sync_entries.md` の手順で現行形へ強制変換する。テンプレ追加があれば `docs/add_new_template.md` の検査をプロジェクト側で走らせる。entry の変換はスキル更新と同じ作業単位で完了させ、形と手順がズレた状態を翌日に残さない
6. **scripts を同期する**: プロジェクトが `scripts/entry_triage.sh` を使っているなら現行版へ更新する。triage を自作している場合は、差分に含まれる固定文言の変化を grep して追従させる
7. **検証する**: プロジェクトの全 entry に対して `scripts/entry_triage.sh` がエラーなく走ること。差分で消えた旧語（キー名、セクション名、固定文言）が project 側に残存していないことを grep で確認する。より厳密にやるなら `docs/test_issue_creation.md` の dry-run を project の sandbox で実行する
8. **報告する**: 適用したスキル一覧、保留したローカル編集、変換した entry 数、適用済み sha をまとめて報告する

なお、このリポジトリ側のスキル定義自体を変える開発の手順は本書の対象外である。その手順は docs に蓄積する。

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
