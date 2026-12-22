# issue 作成が使えるかの検証手順

このリポジトリのスキル一式を、クリーンな環境に導入して create-issue 連鎖（router → kind skill → 記入 → check）が通るかを確認する手順。テスト用の課題文と、そのまま貼れる作成プロンプトを含む。

## 前提: 開発リポジトリ内のサンドボックスで実施する

このリポジトリのスキル一式を、push 前の開発中の版のまま検証する。clone した開発リポジトリの中にサンドボックスを作る:

```bash
mkdir -p sandbox/issues && ln -s ../../agents/skills sandbox/.claude/skills
```

（エージェントが `.claude/skills` を使わない場合、そのエージェントのスキルフォルダ名で同じ symlink を張る）

サンドボックスをカレントにしてエージェントを起動し、以下のプロンプトを**この順に**実行させる。スキルは symlink 経由で開発中の版がそのまま使われる（導入・push 不要）。順守で採番（001→002→003）と重複検出も一緒に検証できる。

検証が終わったら `sandbox/issues/` の中身を確認後、捨ててよい（`sandbox/` は .gitignore 済みで git に残らない）。

## 評価の原則

この検証が測るのは **create だけ**である。評価点は issue ファイルが作られた瞬間であり、課題が実際に解決されるかは無関係（それは exec の領分）。よってテスト課題はすべて「作成時点で完了し得ない」ものだけを使い、どのファイルでも status は `open`、done ゲートは不成立（どの AC もゲートを満たす検証 evidence を持たない）のはずである。作成物は「これから実行される仕様の品質」（Background/Goal/Problem/AC の充実は実行可能か）で判定する。

## テスト課題1: base（性質が不明 → base）

```text
issue を作成してください: 「ワークスペースの参照資料が散らかってきた。いつか何とかしたい。」性質は確定できない — 整理作業になるかもしれないし、まず棚卸しが必要かもしれない。後で対処するために記録しておく。
```

期待: dev でも research でもないため kind = `base`（性質不明の既定路）で `issue.md` テンプレから作成される。frontmatter の `template-type` は `base`。検証系セクションも Conclusion も存在しない。status は `open`。AC 行は主張と approach のみで、evidence に裏付けがない（AC にチェック状態は存在しない）。

## テスト課題2: dev（状態を変える作業・再現手順あり）

```text
バグとして issue を作成してください: 「issues/ フォルダに数値プレースホルダのないファイル（例: notes.md）があると、create-issue の採番工程が最高番号の特定に失敗する。」再現手順: issues/ に notes.md を置き、任意の issue 作成を実行する。期待される動作: 数値プレースホルダを持たないファイルは無視され、採番は継続する。検証コマンドとしては ls と再実行を使う。
```

期待: kind = `dev` で `dev.md` テンプレから作成される。`template-type` は `dev`。Verification Scope 表の全セルが 〇/× に解決済み（× なら該当セルに対応する固定文言）。Evidence block に EV1 record が 1 本あり、cmd と before に実測の再現トランスクリプトが載り、after は open 時文言「修正待ち」。再現手順・期待が Problem/Goal 系に記入済みで、Questions 節に質問が発生していない（再現手順が課題文から取れない場合のみ、kind `verification` の question が 1 本立ち上がる）。

## テスト課題3: research（目的が知識の獲得）

```text
調査 issue を作成してください: 「npx skills の目次レイアウト探索は skills/ 配下を最大3階層までと聞くが、skills/a/b/<skill>/SKILL.md の4階層目が検出されるのかを確かめたい。目的は答えを得ることで、状態の変更は伴わない。」
```

期待: kind = `research` で `research.md` テンプレから作成される。`template-type` は `research`。Conclusion は `pending`。Problem と調査アプローチが記入済み。

## 全 kind 共通の検査（各作成後）

```bash
ls issues/                        # 0001-... 0002-... 0003-... と連番、1ファイル1 kind
grep -l '{{' issues/*.md          # どのファイルでもヒットなし
grep -n 'template-type' issues/*.md   # 0001: base / 0002: dev / 0003: research
grep -n '^status' issues/*.md    # 全て open
grep -n '^request:' issues/*.md  # 作成直後は全ファイル null（baton 未設置）
grep -n 'resolved_by' issues/*.md # どのファイルでもヒットなし（閉じた question は作成時に発生しない）
```

## 追加テスト: 重複検出

テスト課題1のプロンプトをそのまま再実行する。期待: 新しいファイルは作られず、001 のファイルが報告される（dup check が先に走る）。

## 失敗時の切り分け

- skill が見つからない/読み込まれない → `sandbox/.claude/skills` symlink の階層と、そのエージェントが使うスキルフォルダ名の確認
- kind が期待と違う → router の Choose the kind 手順と kind 表の covers 文言を見る
- テンプレのセクションが増減している → `docs/add_new_template.md` の同期検査コマンドでテンプレ側を確認（この doc の期待が古い可能性もあるので両方向で見る）
