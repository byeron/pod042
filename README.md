# ローカル開発の運用資産

エージェントのローカル開発運用を管理するリポジトリ。運用憲法の seed（`AGENTS.md.example`）、issue 管理スキル 8 個を置く `agent/skills/`、個人文章スキルを置く `.agents/skills/`、そしてスキルの補助 docs と scripts で構成する。
管理の置き場であり、このプロジェクト自体がスキルを読み込む場所ではない。

## 追跡方針

`agent/skills/` は隠しディレクトリではなく、ファイルブラウザや差分ツールで目に見える位置に置く。
三つの状態:

- issue スキル 8 個は `agent/skills/` の下に追跡
- 個人スキル（`japanese-tech-writing`、`cognitive-rhythm-writing`）は読み込み位置 `.agents/skills/` に置かれ、gitignore で丸ごと untracked
- `AGENTS.md` 本体は各プロジェクトの現場ファイルとして git 外。追跡するのは配り用の seed `AGENTS.md.example` だけ

## 使い方

デプロイはコピー作業で、issue スキルを対象プロジェクトの `.agents/skills/`（DSH のプロジェクトスキル読込位置）へ置く。
個人スキルは読み込み位置 `.agents/skills/` に直置きする。管理するのは追跡される issue スキルと seed だけで、個人スキルは git の外で現地に置く。
`AGENTS.md.example` は対象プロジェクトのルートへ `AGENTS.md` としてコピーし、Lessons 節はその場で追記して育てる。

issue スキルの役割分担、ライフサイクル、frontmatter の既定値、dry-run 手順は `docs/issue_skills.md` にまとめた。

## リポジトリ構成

```text
AGENTS.md.example      運用憲法の seed（追跡）。コピー先で AGENTS.md になり、Lessons は現地で育つ
agent/skills/          管理の置き場（目に見える名前）。デプロイ時はコピー先で .agents/skills になる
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
.agents/skills/        DSH の読み込み位置（隠し名、gitignore）。個人スキルを現地に置く
docs/
├── issue_skills.md            issue スキル群の案内（役割表、ライフサイクル、設定、共通検査）
├── test_issue_creation.md     dry-run の公式手順（sandbox/ を使って実測する）
└── draft_lint_proofread.md
scripts/
└── entry_triage.sh
sandbox/                       gitignore。dry-run の作業場、検証後に捨ててよい
```
