---
name: create-issue
description: >-
  Use when the project manages issues as Markdown files in a repository folder (issues/) and a
  new issue should be opened: the user or agent asks to "issue を作成して", "issue を起票して" or
  "バグを登録して", requests "機能追加したい", or a defect found during work needs recording
  ("この件をメモして") . Open only: assign the entry kind, locate the issues folder, check duplicates,
  and create the new file from the project's issue template. Not for editing, closing, or triaging
  existing issues, or Github/external trackers.
---

# create-issue

**Create issues only from the templates of the required skill. If none of them applies, stop: report which template is missing and create nothing.**

## Load the required skill (issue-rules)

1. Read `issue-rules/SKILL.md`, resolving `issue-rules/` as a sibling of the skill directory this file was loaded from; apply all definitions in that file before doing anything in the steps below.
2. If it is missing, **stop**: report that the required skill is not installed and create nothing. Never invent rules or substitute rules remembered from other projects.
3. Where the text of this skill conflicts with the definitions loaded in step 1, those definitions win; report the conflicting text to the user as a maintenance defect.

## Choose the kind

1. Read the required skill's kind table and assign the kind that covers the entry's nature; when neither of the other kinds covers it, or the nature is unclear, assign base.
2. Dispatch by kind:
   - `dev` → apply the full procedure of the sibling skill `create-issue-dev`
   - `research` → apply the full procedure of the sibling skill `create-issue-research`
   - `base` → run the sections below (Locate the issue folder, Common pipeline, Common check and deliver)

   Kind skills are resolved as siblings of the skill directory this file was loaded from; if the kind skill is missing, **stop**: report the missing skill and create nothing.

## Locate the issue folder

1. Resolve the issues folder per the required skill's folder-location definition.
2. If none exists, **stop**: report that no issues folder was found. Do not create one; deciding where issues should live is the user's call.

## Common pipeline

1. Check duplicates first: grep the issues folder for key terms from the report and for similar titles. If an existing issue covers it, report that file instead of creating a second one.
2. Read the template assigned to the kind from the required skill's `templates/` folder. If it is missing, **stop**: report the missing template and ask the user to add it to the required skill's `templates/` folder. Never invent a structure, never create a file and never substitute an old issue file as a template.
3. Create the new file by filling that template: keep its frontmatter keys and **every** section heading, and replace placeholders. Replace each `{{ ... }}` expression — **including its curly braces** — with the actual value; no `{{` or `}}` marker may survive anywhere in the created file.
4. For kinds with kind-specific sections, this pipeline fills only the sections the base template defines and leaves the kind-specific placeholders for the kind skill, which fills them next.
5. Assign the number: list the existing issue files, take the highest numeric prefix, and use the next one. Name the file per the required skill's definitions for file naming. If the chosen number is already taken, use the next free one.

## Common check and deliver

Reopen the created file, confirm no `{{` or `}}` placeholder marker remains (grep for `{{`). Verify the number prefix is unique among the folder's files; if another file claimed it meanwhile, renumber to the next free one. Report the new file's path and title only; do not paste the whole body. This skill never edits, closes, or re-labels existing issues.
