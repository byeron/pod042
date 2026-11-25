# issue-skills

リポジトリ内の `issues/` フォルダに Markdown ファイルとして issue を管理するためのスキル群。
作成・更新・status 遷移・reopen・検証記録・分割の運用を、git 不要のファイル規則だけで行う。

## Install

```
npx skills add byeron/issue-skills --skill '*'
```

インストールされた全スキルは同一の skills フォルダ（例: `~/.agent/skills/`）に並列で配置される。スキル間は sibling 解決で依存し合うため、常にまとめて導入する（`--skill '*'` は全スキル導入）。依存が欠けている場合、各スキルは停止し、何も作成しない。

## Included skills

- issue-rules: 定義の正本（フォルダ位置・kind 表・テンプレート3種・命名・frontmatter・Status・Parent link・固定文言・Invariant）。単独では起動せず、他スキルが参照する
- create-issue: 入口。kind（dev / research / base）を割当して kind skill へ dispatch。base kind は自前で作成
- create-issue-dev: dev kind。検証系4セクション（スコープ表・検証コマンド・Before/After Fix）の記入と check
- create-issue-research: research kind。Conclusion セクションの記入と check
- update-issue: 既存 entry の更新手順（status 遷移・reopen・stale マーカー・検証記録・blocking item 解決）
- decomp-issue: open な親を独立した子 entry 群へ分割。mapping 表による 100% 担保、create 手順の委譲、`parent` キーによる链接

## 配置の制約

sibling 依存の向き: create 系 ⇄ issue-rules、update-issue → issue-rules、decomp-issue → issue-rules・create-issue。循環なし。

## ファイル interface

issue ファイルの機械的に参照される面は frontmatter キー（title / status / template-type / created / updated / commit / parent）と固定文言のみ。他は自由文。git や外部トラッカーは要求しない（`commit` キーは参考記録でありゲートではない）。

## create-issue の description 日本語自由訳

> このプロジェクトがリポジトリ内の `issues/` フォルダに Markdown ファイルとして issue を管理しており、かつ新しい issue を開くべき状況のときに使用してください。具体的には、ユーザーが「issue を作成して」「issue を起票して」「バグを登録して」のいずれかを言い、「機能追加したい」と要望し、あるいは作業の途中で見つかった、後で記録しておく価値のある欠陥（バグ）について「この件メモっておいて」のように記録が必要になると判断した場合です。このスキルは issue の「オープン（新規作成）」専用です。手順としては、まず entry の kind（dev / research / base）を割り当てて対応する kind skill へ振り向け、issues フォルダを特定し、既存 issue と重複していないかを確認し、新しいファイルはプロジェクトの issue テンプレートから作成します。既存 issue の編集、クローズ、トリアージ（割り当て・分類）には使用しないでください。また GitHub やそのほかの外部トラッカー（Issue Tracker API など）を対象とする作業にも使用しないでください。

## 保守者向け資料

- docs/test_issue_creation.md: 作成連鎖の検証手順とテスト課題・プロンプト
- docs/add_new_template.md は skills/issue-rules/docs/ にある（テンプレート追加手順）
- skills/issue-rules/docs/sync_entries.md: テンプレ変更後に既存 issue へ scan を掛け、挿入だけで現行構造へ寄せる手順（削除・改名は報告のみ。skill ではなく手順 doc で、起動はユーザー起点か add_new_template.md からの連鎖）
- skills/update-issue/docs/ja.md・skills/decomp-issue/docs/ja.md: 英語正本の全文直訳

## リポジトリ構成

```text
docs/
└── test_issue_creation.md
skills/
├── create-issue/
├── create-issue-dev/
├── create-issue-research/
├── decomp-issue/
├── update-issue/
└── issue-rules/
```
