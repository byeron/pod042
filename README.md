# create-issue — プロジェクト内 issue フォルダ作成スキル

プロジェクト内に新規 issue を作成するスキル。
`issue を起票して`、`この件をメモに残して`などの日本語でトリガーする。
issue のフォーマットは `templates/` 内のテンプレートで定義される

## description の日本語訳（文字数制限なしの自由訳）

> このプロジェクトがリポジトリ内の `issues/` フォルダに Markdown ファイルとして issue を管理しており、かつ新しい issue を開くべき状況のときに使用してください。具体的には、ユーザーが「issue を作成して」「issue を起票して」「バグを登録して」のいずれかを言い、「機能追加したい」と要望し、あるいは作業の途中で見つかった、後で記録しておく価値のある欠陥（バグ）について「この件メモっておいて」のように記録が必要になると判断した場合です。このスキルは issue の「オープン（新規作成）」専用です。手順としては、まず issues フォルダを特定し、既存 issue と重複していないかを確認し、新しいファイルはこのスキルの `templates/` フォルダにあるテンプレートから作成します。既存 issue の編集、クローズ、トリアージ（割り当て・分類）には使用しないでください。また GitHub やそのほかの外部トラッカー（Issue Tracker API など）を対象とする作業にも使用しないでください。

## 導入方法

```bash
# 導入
npx skills add byeron/create-issue --skill create-issue
npx skills check

# 更新
npx skills update --check
npx skills update

# 削除
npx skills list
npx skills remove create-issue
```

## フォルダ構成

```text
create-issue/     # スキル導入先（例: ~/.agent/skills/create-issue/）
├── SKILL.md
├── README.md
└── templates/
    └── issue.md
```

## ファイル構成

- `SKILL.md` : スキル本体
- `README.md` : 本ファイル
- `templates/` : テンプレート置き場

## 備考
なし
