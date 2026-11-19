---
name: create-issue
description: Use when the project manages issues as Markdown files in a repository folder (issues/) and a new issue should be opened: the user or agent asks to "issue を作成して", "issue を起票して" or "バグを登録して", requests "機能追加したい", or a defect found during work needs recording ("この件をメモして") . Open only: locate the issues folder, check duplicates, and create the new file from a template in this skill's templates/ folder. Not for editing, closing, or triaging existing issues, or Github/external trackers. 
---

# create-issue

**Create issues only from templates in this skill's `templates/` folder. If that folder holds no applicable template, stop: report which template is missing and create nothing.**

## Choose the template

Templates live in this skill's own `templates/` folder (resolve the path against the skill directory this file was loaded from)

1. `templates/issue.md` is the template to fill
2. if it is missing, **stop**: report the missing template and ask the user to add it under `create-issue/templates/`. Never invent a structure, never create a file and never substitute an old issue file as a template.

## Locate the issue folder

1. The issues folder is `issues/` at the project root: use only this exact folder name; `issue/`, `todos/` or other variants do not count.
2. if none exists, **stop**: report that no issues folder was found. Do not create one; deciding where issues should live is the user's call.
 
## Create the issue

1. Check duplicates first: grep the issues folder for key terms from the report and for similar titles. If an existing issue covers it, report that file instead of creating a second one.
2. Create the new file by filling the selected template: keep its frontmatter keys and **every** section heading, and replace placeholders. Replace each `{{ ... }}` expression — **including its curly braces** — with the actual value; no `{{` or `}}` marker may survive anywhere in the created file. Never omit a template section - where one does not apply, write in it the fixed wording the template specifies for that case instead of removing it; if the template specifies no such wording, write *Not applicable*. Do not add sections the template lacks; ask the user first and add one only with their approval. Match the body language to the selected template: write the body in the template's language, regardless of the language of the folder's existing files.
3. Assign the number: list the existing issue files, take the highest numeric prefix, and use the next one. Name the file `<NNNN>-<kebab-slug>.md` with the number zero-padded to 4 digits (e.g. `0012-login-timeout.md`); the slug is a short ASCII kebab-case summary. If the chosen number is already taken, use the next free one.

## Check and deliver

Reopen the created file, confirm no `{{` or `}}` placeholder marker remains (grep for `{{`), and verify the entry is actionable: a defect has repro steps and expectation, a request states the desired outcome. Verify the number prefix is unique among the folder's files; if another file claimed it meanwhile, renumber to the next free one. Report the new file's path and title only; do not paste the whole body. This skill never edits, closes, or re-labels existing issues. 
