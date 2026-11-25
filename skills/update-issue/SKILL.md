---
name: update-issue
description: >-
  Update and maintain existing Markdown issue files: status transitions, reopens,
  verification records, and blocking item resolution.
---

# update-issue

## Load the required skill (issue-rules)

Read the sibling skill `issue-rules` before any action and apply its definitions throughout.

## Locate the target issue

1. The user names the target issue (a path or a number). Resolve a number by matching its
   file-name prefix; when zero or several files match, ask which one before editing anything.
2. Read the file, take its kind from the `template-type` key, and keep that kind: changing the
   kind is out of scope for this skill (`Templates` item 4 in the rules).
3. When one request spans several issues, process them one at a time and report each one
   separately.

## Transition the status

The mechanical gates, by kind:

| kind | gate for a mechanical done |
|---|---|
| dev | the verification scope table is resolved, and for every condition marked 〇 its evidence is recorded: mechanical verification 〇 - the after-fix section holds a real command with real output; reproduction 〇 - the before-fix section holds a real reproduction transcript |
| research | the conclusion holds an answer other than the pending wording, including the answer that the question cannot be answered as asked or is not answerable today |
| base | no mechanical transition; when every acceptance criterion is checked and no blocking item is unresolved, report the entry as a done candidate and leave the decision to the user |

1. When the entry's gate is satisfied, set status to done, refresh `updated`, and report the
   facts that satisfy the gate; otherwise report the unmet parts and change nothing.
2. Never set closed on your own: report the entry's state and ask; set it only on explicit
   user instruction, refreshing `updated`.
3. An entry that has children - another entry's `parent` names this file - takes no mechanical
   done: its done requires explicit user instruction.

## Reopen an entry

1. Return a done or closed entry to open only on explicit user instruction; refresh `updated`.
2. Prefix the marker defined in the rules (`stale: pre-reopen record, not evidence for the done gate`)
   to the kind's evidence section (dev: the after-fix section; research: the
   conclusion; base: no marker). Leave all other records and the `commit` key untouched.
3. When the entry's `parent` names a closed entry, report that closed parent alongside the
   reopen.

## Record the resolving commit

When the work behind an entry lands in a commit, write that commit's hash into the `commit`
key. A missing commit never blocks completion: the key is a reference record, not a gate.

## Record verification

While work on an open entry proceeds, keep the kind's verification sections honest: record the
commands actually run and their real output. Output of a run that was never executed never
belongs in those sections.

## Resolve blocking items

When the user answers a blocking item, write their decision into the section it belongs to,
restating what was asked inside the decision sentence, and then remove the item.

## Check and deliver

After every edit, check what this edit could have broken: every section and every frontmatter key
that existed before the edit still exists; no placeholder marker remains; no stale marker remains
while the entry claims done. A section or a key that the current template holds and the entry
lacks, or that the entry holds and the template no longer holds, predates this edit: report it as
a definition-maintenance condition and repair nothing here. The file name and number never change
in this skill; change `title` only to follow a changed Goal. Report the file path, what changed,
and for every transition the gate evidence or the user instruction that authorized it.
