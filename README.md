# issue スキル開発ワークスペース（issue-rules / create-issue / create-issue-dev / create-issue-research / update-issue / decomp-issue）

複数のスキルを独立リポジトリへ分割するまでの間、整合性を保ちながら開発するための一時ワークスペース。

## スキルの状態

| スキル | 状態 | 役割 |
|---|---|---|
| issue-rules | 開発中 | issue 運用の定義をすべて持つ（フォルダ位置・kind 表・テンプレート3種・命名・frontmatter・固定文言・Invariant） |
| create-issue | 開発中 | 入口: kind の割当と kind skill への dispatch、共通パイプライン（base kind は自前で作成） |
| create-issue-dev | 開発中 | dev kind: 検証系セクションの記入と check |
| create-issue-research | 開発中 | research kind: Conclusion セクションの記入と check |
| update-issue | 開発中（手順実装済み・sandbox 検証済み） | issue の更新・status 遷移・reopen・検証記録・blocking item 解決の手順を持つ（kind promotion の担当は未定） |
| decomp-issue | 開発中（手順実装済み・sandbox 検証済み） | open な親 entry を独立した子 entry 群へ分割: mapping 表による 100%担保、create 手順の委譲、`parent` による链接 |

## 配置の制約

導入時はすべてのスキルを **同じ skills フォルダに並列**に配置する（例: `~/.agent/skills/`）。
スキル間は sibling 解決で依存し合う:

- create-issue は issue-rules と kind skills（create-issue-dev / create-issue-research）を解決する
- create-issue-dev / create-issue-research は issue-rules と create-issue を解決する
- update-issue と decomp-issue は issue-rules を解決する（decomp-issue はさらに create-issue を解決する）

依存が欠けている場合、各スキルは停止し、何も作成しない。

## 現在のフォルダ構成

```text
doc/
└── test_issue_creation.md   (作成連鎖の検証手順とテスト課題・プロンプト)
skills/
├── create-issue/
│   └── SKILL.md
├── create-issue-dev/
│   └── SKILL.md
├── create-issue-research/
│   └── SKILL.md
├── update-issue/
│   ├── SKILL.md
│   └── docs/
│       └── ja.md            (全文直訳)
├── decomp-issue/
│   ├── SKILL.md
│   └── docs/
│       └── ja.md            (全文直訳)
└── issue-rules/
    ├── SKILL.md
    ├── doc/
    │   └── add_new_template.md
    └── templates/
        ├── issue.md      (base)
        ├── dev.md        (base + 検証系4セクション)
        └── research.md   (base + Conclusion)
```

## リポジトリ分割の計画

- `skills/` というフォルダ名は `npx skills` の標準発見位置に基づく（この中ならどの深さでも発見される）
- 最終的に各スキルは独立リポジトリへ分割する（create 系の分割粒度 — create-issue と kind skills を同一リポジトリにまとめるかは分割時に決定）
- 各リポジトリに同一 format の README を配置する
  （format: タイトル / 概要 / description と日本語自由訳 / 導入方法 / フォルダ構成 / ファイル構成 / 備考）
- 導入方法には依存スキルの導入を併記する枠を format 側に定型化する
- 導入コマンド・リポジトリ名は分割時に各リポジトリの README へ確定記載する（本ワークスペースのREADMEには置かない）

## description の日本語訳（create-issue・文字数制限なしの自由訳）

> このプロジェクトがリポジトリ内の `issues/` フォルダに Markdown ファイルとして issue を管理しており、かつ新しい issue を開くべき状況のときに使用してください。具体的には、ユーザーが「issue を作成して」「issue を起票して」「バグを登録して」のいずれかを言い、「機能追加したい」と要望し、あるいは作業の途中で見つかった、後で記録しておく価値のある欠陥（バグ）について「この件メモっておいて」のように記録が必要になると判断した場合です。このスキルは issue の「オープン（新規作成）」専用です。手順としては、まず entry の kind（dev / research / base）を割り当てて対応する kind skill へ振り向け、issues フォルダを特定し、既存 issue と重複していないかを確認し、新しいファイルはプロジェクトの issue テンプレートから作成します。既存 issue の編集、クローズ、トリアージ（割り当て・分類）には使用しないでください。また GitHub やそのほかの外部トラッカー（Issue Tracker API など）を対象とする作業にも使用しないでください。

（分割時に create-issue の README へ移す）
