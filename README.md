# issue スキル開発ワークスペース（issue-rules / create-issue / update-issue）

3つのスキルを独立リポジトリへ分割するまでの間、整合性を保ちながら開発するための一時ワークスペース。

## スキルの状態

| スキル | 状態 | 役割 |
|---|---|---|
| issue-rules | 開発中 | issue 運用の定義をすべて持つ（フォルダ位置・テンプレート・命名・frontmatter・固定文言・公式Invariant） |
| create-issue | 開発中 | issue の新規作成手順のみを持つ |
| update-issue（仮称） | 計画中 | issue の更新・status 遷移・検証記録の手順を持つ |

## 配置の制約

導入時は create-issue と issue-rules を **同じ skills フォルダに並列**に配置する
（例: `~/.agent/skills/`）。
create-issue は sibling として issue-rules を解決して定義を読み込むため、
issue-rules が無い場合 create-issue は停止し、何も作成しない。

## 現在のフォルダ構成

```text
.agent/
├── create-issue/
│   └── SKILL.md
└── issue-rules/
    ├── SKILL.md
    └── templates/
        └── issue.md
```

## リポジトリ分割の計画

- 最終的に 3 スキルはそれぞれ独立リポジトリへ分割する
- 各リポジトリに同一 format の README を配置する
  （format: タイトル / 概要 / description と日本語自由訳 / 導入方法 / フォルダ構成 / ファイル構成 / 備考）
- 導入方法には依存スキルの導入を併記する枠を format 側に定型化する
- 導入コマンド・リポジトリ名は分割時に各リポジトリの README へ確定記載する（本ワークスペースのREADMEには置かない）

## description の日本語訳（create-issue・文字数制限なしの自由訳）

> このプロジェクトがリポジトリ内の `issues/` フォルダに Markdown ファイルとして issue を管理しており、かつ新しい issue を開くべき状況のときに使用してください。具体的には、ユーザーが「issue を作成して」「issue を起票して」「バグを登録して」のいずれかを言い、「機能追加したい」と要望し、あるいは作業の途中で見つかった、後で記録しておく価値のある欠陥（バグ）について「この件メモっておいて」のように記録が必要になると判断した場合です。このスキルは issue の「オープン（新規作成）」専用です。手順としては、まず issues フォルダを特定し、既存 issue と重複していないかを確認し、新しいファイルはプロジェクトの issue テンプレートから作成します。既存 issue の編集、クローズ、トリアージ（割り当て・分類）には使用しないでください。また GitHub やそのほかの外部トラッカー（Issue Tracker API など）を対象とする作業にも使用しないでください。

（分割時に create-issue の README へ移す）
