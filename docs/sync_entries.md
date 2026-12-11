# 既存 entry を現行テンプレへ同期する手順

`agents/skills/issue-rules/SKILL.md`（rules）か `templates/` のセクションや frontmatter キーを変えたとき、既存 entry は旧構造のまま残る。この doc はその差分（drift）を機械的に洗い出し、**挿入だけで**現行構造へ寄せる手順を持つ。置き場所はリポジトリルートの `docs/` だが、作業対象は `templates/` ではなく `issues/` である。

`templates/` 同士の複製同期を調べる手順は `add_new_template.md`（テンプレ追加手順の側）。本 doc はその後の entry 側を担う。

この doc は rules の自動ロードでは読まれない。読む起点は (1) テンプレを変えた依頼の流れ（`add_new_template.md` 末尾の連鎖）、(2) ユーザーがパスを渡す、のいずれか。consumer skill から本 doc への参照は無い（skill は doc を参照しない）。

## 自動でよい操作と、判断を要る操作

自動適用は **挿入のみ**。既存の本文や検証記録を 1 行も削除しない。git を要求しない環境で roll-back 無しに走らせてよい根拠はこれだけである。

| 観測 | 意味 | 動作 |
|---|---|---|
| 見出し scan の `<` 行 | 現行テンプレにあるセクションが entry に無い | **挿入**。見出し 1 行 + 文言 1 行（rules `Fixed wording` の優先順: 当該 entry の状態に対する case 文言 > fallback）。テンプレのプレースホルダ本文を entry に写してはいけない |
| キー scan の `<` 行 | 現行テンプレにある frontmatter キーが entry に無い | **挿入**。値は rules `frontmatter default values` 節 item 2 の既定値 |
| どちらの scan の `>` 行 | entry にあるが現行テンプレに無い | **報告のみ**。本文も値も content。削除は明示的なユーザー指示によってのみ |
| 同一位置に並ぶ `<` と `>` の対 | 改名の候補 | **報告のみ**。どちらがどちらかは人間しか決められない。自動変換しない |
| `status` 等がテンプレ placeholder の choices 外 | 旧 choices 由来の値 | **報告のみ**。どの現行 choice へ写すかはユーザー判断 |
| `template-type` が rules kind 表に無い | kind 自体が未定義 | **その entry を停止**。kind の確定や変更はユーザー決定（rules `Templates` 節 item 4） |
| ファイル名が rules `File naming` 節 item 1 の形で無い | 命名不備 | **報告のみ**。番号の振り直しはユーザー決定（同節 item 2）。改名は `parent` link の書き換えを伴う |
| entry 内に `{{` が残っている | created 時の欠陥。drift ではない | **報告のみ**（rule 変更が原因でない操作は本手順の範囲外） |
| セクションの並び順だけが違う | 外見 | drift としない |

`status` は絶対に変わらない。起きるのは `updated` の更新だけである。

## 開始前: 定義側の同期を確認する

テンプレ同士の base 複製がずれていると「現行構造」が一意に決まらない。この run は成立しないので、先にテンプレ側を確認して止まる。

```bash
T=agents/skills/issue-rules/templates
for f in "$T"/*.md; do [ "$f" = "$T/issue.md" ] && continue
  echo "== $f"; diff <(grep '^## ' "$T/issue.md") <(grep '^## ' "$f"); done
```

脱落（`<` 行）が 0 行でなければならない。追加（`>` 行）は kind 固有セクションのみ。`add_new_template.md` の「手順 4（同期検査）」と同じ判定。

## 手順 1: scan（読み取りのみ。書き込みなし）

リポジトリルートから実行する。`$T` は rules の `templates/` を指す。issues フォルダは rules `Issue folder location` の定義で解決する。

`template-type` の値からテンプレ ファイル名を導くのはファイル名規則ではなく rules kind 表である（`base` のテンプレは `issue.md`。kind 表に行が増えれば `tmpl` もその行に従う）。

```bash
T=agents/skills/issue-rules/templates
tmpl() { case "$1" in base) echo "$T/issue.md";; *) echo "$T/$1.md";; esac; }
for f in issues/*.md; do k=$(sed -n 's/^template-type: *//p' "$f")
  echo "== $f [$k]"
  diff <(grep '^## ' "$(tmpl "$k")") <(grep '^## ' "$f")
done
for f in issues/*.md; do k=$(sed -n 's/^template-type: *//p' "$f")
  echo "== $f"
  diff <(awk '/^---$/{n++} n==1' "$(tmpl "$k")" | grep -E '^[a-z-]+:' | cut -d: -f1) \
       <(awk '/^---$/{n++} n==1' "$f"          | grep -E '^[a-z-]+:' | cut -d: -f1)
done
for f in issues/*.md; do b=$(basename "$f")
  case "$b" in [0-9][0-9][0-9][0-9]-*.md) :;; *) echo "$f: File naming item 1 に不符";; esac
done
grep -l '{{' issues/*.md
```

何も出ない entry は適合。`grep -l '{{'` のヒットなしが正常。`template-type` が読めない entry、kind 表に無い `template-type` の entry は scan 失敗として報告し、触らない。

この scan だけでは決まらないもの（kind 表に在るか、`status` の choices 適合、挿入時に選ぶべき case 文言）は、後述のチェック用プロンプトが 1 回の読み取りで報告させる。

## 手順 2: 挿入を適用する（entry 単位）

`<` 行だけを対象に、entry ごとに次を行う。

1. 欠けている frontmatter キーを rules `frontmatter default values` 節 item 2 の既定値で追加する。挿す位置はテンプレでの並びに従う。
   - `created` が欠けている場合、実作成日は誰にも分からない。rules の既定どおり今日の日を入れ、**推定で埋めた旨を報告**する。既存の `created` 値は絶対に変わらない。
2. 欠けているセクション見出しをテンプレでの並び順どおりに挿入し、本文は rules `Fixed wording` の優先順で埋める。当該 entry の状態に対してテンプレ placeholder が case 文言を指定している場合はそれ（例: open な dev の修正後セクション → `修正待ち`）、指定が無い場合か case の選択に entry の状態判断が要る場合は fallback 文言。プレースホルダ本文を写してはいけない。case 文言を選ぶ行為は読み取り側の判断であり、kind 固有文言はテンプレの散文にしか存在しない。
3. 挿入したセクションは必ず **content pending** として報告する。挿入された文言は証拠ではなく、done ゲートの根拠にならない。done を主張する entry に証拠系セクションを挿入した場合は、その entry が証拠なしで done を主張している事も同時に報告する（`status` は変えない）。
4. `updated` を今日の日にする（`updated` 自体が欠けていればこの節 item 1 で挿入済み）。
5. 書き戻した同じ entry で scan を再実行し、`<` 行が消えたことを確認する。消えていなければその entry を停止して報告する（他の entry の run は続ける）。

挿入以外の操作（削除、改名、並び換え、本文の書き換え）はこの手順に存在しない。

## 手順 3: 冪等確認（全体）

手順 1 を全 entry で再実行し、`<` 行が消えたことを確認する。残ってよい `<` 行は、改名候補として報告した対（同一位置に並ぶ `<` と `>`）に限る。あそこは自動で埋めてはいけない場所である。それ以外の `<` 行が残っていれば挿入が効いていない証拠なので失敗として報告する。`>` 行、choices 外の値、命名不備が残ったままなのは正常（報告対象であって未解決の backlog）。

## 手順 4: 報告する

entry ごとに次を出す。

- 挿入した frontmatter キーとセクション見出しの一覧
- 挿入したが内容が空のセクション（content pending）。記入は update 系 skill かユーザーの領域
- 削除候補、改名候補、choices 外の値、命名不備（判断依頼。ここでは何も変えていない）
- 停止した entry とその理由
- `status` を一切変えていないこと、`updated` を更新した entry があること

## 停止条件

- rules（`agents/skills/issue-rules/SKILL.md`）か `templates/` が読めない → 全体停止
- 開始前のテンプレ複製同期検査が通らない → 全体停止（現行構造が一意に決まらない）
- issues フォルダが rules の定義位置に無い → 作らずに停止（create 系と同じ）
- entry の `template-type` が読めない、または対応テンプレが無い → その entry だけ停止して報告、run は続ける

## 判定を要る箇所では必ずユーザーに確認を取る

削除候補（`>` 行）、改名候補、choices 外の値、命名不備、`parent` link を伴う改名。判断が確定するまで何も変更しない。挿入は判断を要さない。

## チェック用プロンプト

変更後にエージェントへ検査させるための指示プロンプト。そのまま貼り付けて使用する。

```text
docs/sync_entries.md を読み、その読み取り手順のみを実施せよ。
ファイルの作成や編集や削除は一切行ってはならない。

対象: issues/ 配下の全 .md。各ファイルの template-type から現行テンプレを解決する。

開始前にテンプレ側の同期検査（doc の該当ブロック）を走らせ、脱落があれば全体を停止する。

各 entry について報告:
1. 見出し scan: `<` 行 = 挿入可の欠落 / `>` 行 = 残存（削除候補）/
   同一位置に並ぶ対 = 改名候補
2. frontmatter キー scan: 同上
3. template-type が rules kind 表に在るか。status がテンプレ placeholder の choices 内か
4. ファイル名が rules `File naming` 節 item 1 の形か。`{{` の残存はあるか
5. 挿入予定のセクションに kind 固有の条件文言が必要か（判定はしない。要確認として報告）

報告形式: 1 entry 1 行（conformant / 挿入可 N 件 / 判断要 N 件 / 停止 + 理由）。
判断要と停止にはファイル名と該当行を添える。
```
