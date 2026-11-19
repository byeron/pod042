---
name: issue-rules
description: Definitions-only reference for Markdown issue files in the repository; consult it when creating or editing issues.
---

# issue-rules

## Reference contract

## Issue folder location

1. The issues folder is `issues/` at the project root: use only this exact folder name; `issue/`, `todos/` or other variants do not count.

## Templates

Templates live in this skill's own `templates/` folder (resolve the path against the skill directory this file was loaded from)

1. `templates/issue.md` is the template to fill

## File naming

## frontmatter values

## Fixed wording

Never omit a template section - where one does not apply, write in it the fixed wording the template specifies for that case instead of removing it; if the template specifies no such wording, write *Not applicable*.

## Invariants

Match the body language to the selected template: write the body in the template's language, regardless of the language of the folder's existing files.

Do not add sections the template lacks; ask the user first and add one only with their approval.
