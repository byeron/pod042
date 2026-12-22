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
プロジェクトのルートで、エージェントに次の Prompt を貼るだけで実行できる。手順はすべて Prompt 内にあり、README を読む必要はない。

```Prompt
このプロジェクトに展開済みの issue 管理スキル群を、https://github.com/byeron/pod042 の最新 main へ更新する。次の手順を上から順に実行し、手順 3 以外ではユーザーに尋ねない。

1. このリポジトリを一時ディレクトリへ clone し、適用対象の main の sha を記録する。以降の参照はすべてこの clone に対して行う。
2. 展開済みスキル（DSH では `.agents/skills/`、他の環境では Setup が置いた場所）と、clone の `agents/skills/` をスキル単位で比較する。`issue-rules/` は `templates/` も含めて 1 スキルとして扱う。差分のないスキルを列挙し、変更・追加・削除・リネームされたスキルだけを後続の手順で扱う。リネームの検知は、プロジェクトに前回の「適用済みスキル版: <sha>」の記録があるなら `git log --name-status <旧 sha>..<新 sha> -- agents/skills` の R エントリから行う。記録がない場合は削除名と追加名のペアを内容の類似と、上流の他のスキルが新名を参照している事実から推定し、推定であることを報告に明記する。
3. 変更された各スキルについて、差分が上流由来か、プロジェクト内の局所的な編集かを判定する。局所編集があるスキルは自動で融合しない。差分をユーザーに提示し、項目単位で「上流を採用 / ローカルを残す / 手動で融合」を選ばせる。判断材料として、そのスキルが読む rules・templates の側にも同じ変更が入っているかを添える。
4. スキルのリネームがある場合、旧名ディレクトリを削除し、新名を追加し、プロジェクト内の旧名参照（AGENTS.md、docs、よく使う Prompt）を grep で探して追従させる。
5. 差分にテンプレや固定文言の変更を含む場合、clone 内の `docs/sync_entries.md` の手順に従い、プロジェクトの `issues/` を現行形へ強制変換する。テンプレ追加があれば `docs/add_new_template.md` の検査をプロジェクト側で実行する。entry の変換はスキル更新と同じ作業単位で完了させ、形と手順がズレた状態を翌日に残さない。
6. プロジェクトが `scripts/entry_triage.sh` を使っているなら clone の現行版へ更新する。triage を自作している場合は、差分に含まれる固定文言の変化を grep し、自作側を追従させる。
7. 検証する。プロジェクトの全 entry に対して `scripts/entry_triage.sh`（または同等品）がエラーなく走ること。差分で消えた旧語（frontmatter キー、セクション名、固定文言）がプロジェクト内に残存していないことを grep で確認すること。
8. プロジェクトの記録（AGENTS.md の Lessons 節など、慣習のある場所）に「適用済みスキル版: <sha>」を 1 行追記する。最後に、適用したスキル一覧、保留したローカル編集、変換した entry 数、適用済み sha をまとめて報告する。
```

補足（手順ではなく、Prompt の設計が守っている点だけ）。

- 記録する sha は夜間プラグイン等の契約版番号を兼ねる。「適用済みスキル版: <sha>」があるプロジェクトでは、スキルの形と読み取りコードのズレがいつでも検査できる状態になる。またその sha があるからこそ、次回更新のリネーム検知が git 履歴の R エントリから機械的にできる（sha なしでは名前集合の推定に落ちる）
- リネームの実例（`update-issue → exec-issue`、`decomp-issue → split-issue`）のように、スキル名はプロンプトや AGENTS.md に増殖する。Prompt 手順 4 の grep はそれを拾うためのものである
- 局所編集の項目単位確認は、まとめて適用すると後から 1 件だけ戻せなくなる事故の再発防止である
- より厳密に検証したい場合は、clone 内の `docs/test_issue_creation.md` の dry-run をプロジェクトの sandbox で実行する（Prompt には含まれない任意手順）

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
