---
name: create-issue
description: Use when the project manages issues as Markdown files in a repository folder (issues/) and a new issue should be opened: the user or agent asks to "issue を作成して", "issue を起票して" or "バグを登録して", requests "機能追加したい", or a defect found during work needs recording ("この件をメモして") . Open only: locate the issues folder, check duplicates, and create the new file from the project's issue template. Not for editing, closing, or triaging existing issues, or Github/external trackers. 
---

# create-issue

**Create issues only from the templates of the required skill. If none of them applies, stop: report which template is missing and create nothing.**

## Load the required skill (issue-rules)

1. Read `issue-rules/SKILL.md`, resolving `issue-rules/` as a sibling of the skill directory this file was loaded from; apply all definitions in that file before doing anything in the steps below.
2. If it is missing, **stop**: report that the required skill is not installed and create nothing. Never invent rules or substitute rules remembered from other projects.
3. Where the text of this skill conflicts with the definitions loaded in step 1, those definitions win; report the conflicting text to the user as a maintenance defect.

## Choose the template

1. Select the template designated by the required skill's template definitions.
2. If it is missing, **stop**: report the missing template and ask the user to add it to the required skill's `templates/` folder. Never invent a structure, never create a file and never substitute an old issue file as a template.

## Locate the issue folder

1. Resolve the issues folder per the required skill's folder-location definition.
2. If none exists, **stop**: report that no issues folder was found. Do not create one; deciding where issues should live is the user's call.

## Create the issue

1. Check duplicates first: grep the issues folder for key terms from the report and for similar titles. If an existing issue covers it, report that file instead of creating a second one.
2. Create the new file by filling the selected template: keep its frontmatter keys and **every** section heading, and replace placeholders. Replace each `{{ ... }}` expression — **including its curly braces** — with the actual value; no `{{` or `}}` marker may survive anywhere in the created file.
3. Assign the number: list the existing issue files, take the highest numeric prefix, and use the next one. Name the file per the required skill's definitions for file naming. If the chosen number is already taken, use the next free one.

## Check and deliver

Reopen the created file, confirm no `{{` or `}}` placeholder marker remains (grep for `{{`), and verify the entry is actionable: a defect has repro steps and an expectation, and the template's verification-scope table is resolved (every cell holds one of the template's placeholder choices). If the defect's repro steps are missing, mark the reproduction cell with the template's negative choice for that cell, fill in the fallback fixed wording of the template's before-fix section as the template defines it, and record the reproduction question in the template's blocking-items placeholder; approve the created file only when that blocking item is present. A request states the desired outcome. Verify the number prefix is unique among the folder's files; if another file claimed it meanwhile, renumber to the next free one. Report the new file's path and title only; do not paste the whole body. This skill never edits, closes, or re-labels existing issues. 
