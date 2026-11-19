---
name: issue-rules
description: Definitions-only reference for Markdown issue files in the repository; consult it when creating or editing issues.
---

# issue-rules

## Reference contract

1. This file and the `templates/` folder are the single source of truth for every definition about issue files. Consumer skills - skills that create or edit issue files, such as create-issue - must apply all definitions in this file as written, without filtering.
2. A consumer skill must load this file before acting, resolving `issue-rules/` as a sibling of its own skill directory; if it is missing, **stop** and report the missing dependency. Never act on remembered or invented rules.
3. Consumer skills carry procedures only. A definition restated inside a consumer skill is a maintenance defect: on conflict this file wins, and the conflicting text must be reported to the user.
4. New definitions belong in this file, never in consumer skills. This skill performs no actions itself; editing these definitions is the user's task.

## Issue folder location

1. The issues folder is `issues/` at the project root: use only this exact folder name; `issue/`, `todos/` or other variants do not count.

## Templates

Templates live in this skill's own `templates/` folder (resolve the path against the skill directory this file was loaded from)

1. `templates/issue.md` is the template to fill

## File naming

1. Name the file `<NNNN>-<kebab-slug>.md` with the number zero-padded to 4 digits (e.g. `0012-login-timeout.md`); the slug is a short ASCII kebab-case summary.
2. The number a file was created with never changes afterwards; renumbering is a user decision.

## frontmatter default values

1. The template is the source of the key list and, inside each placeholder, of the allowed choices. This section is the source of default values. Consumers fill placeholders using the default for that key unless told otherwise; literal keys keep their literal.
2. Keys and defaults:

| key | default at creation | meaning |
|---|---|---|
| title | computed | one line stating the expected end state; short form of the Goal section |
| status | `open` | allowed choices live in the template placeholder; new choices are added only by editing the template |
| created / updated | computed `YYYY-MM-DD` | creation date / date of the last edit |
| commit | `""` | the commit that carries this issue's changes; choices live in the template placeholder |

3. At creation, the computed keys are title, created and updated, plus the number in the file name.

## Fixed wording

Never omit a template section - where one does not apply, write in it the fixed wording the template specifies for that case instead of removing it; if the template specifies no such wording, write *Not applicable*.

## Invariants

Match the body language to the selected template: write the body in the template's language, regardless of the language of the folder's existing files.

Do not add sections the template lacks; ask the user first and add one only with their approval.
