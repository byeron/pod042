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

1. The `templates/` folder contains self-contained issue templates; each lists its own frontmatter keys and sections, and its `template-type` key names its kind.
2. `templates/issue.md` is the base: it holds the sections common to every kind, and it also serves entries that fit neither other kind. The other templates repeat the base's common content on purpose; the sections each adds over the base are that kind's specific interface.
3. The defined kinds, their templates and what each covers:

| kind | template | covers |
|---|---|---|
| dev | `dev.md` | work that changes state (fixing a defect, implementing a request) |
| research | `research.md` | knowledge acquisition as the goal |
| base | `issue.md` | entries that fit neither other kind, and entries of unclear nature |

The table declares what each kind covers; deciding which kind an entry gets is the assigning skill's procedure.

4. When the kind of a base entry becomes settled later, settling it is a user decision; the entry is then updated by changing its `template-type` key and inserting that kind's specific sections. No skill owns this task yet - until one does, the update is performed on explicit user instruction.
5. A new entry kind is added by adding a template with its own `template-type` value and a row in this table; consumer skills need no edit beyond the entry router picking the new row up.
6. The intentional base duplication must be kept in sync: whenever the base or a derived template changes, compare their `## ` section headings and report the differences in both directions.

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
| template-type | each template's own literal | the kind of the entry; set at creation; changing it later is a user decision |
| created / updated | computed `YYYY-MM-DD` | creation date / date of the last edit |
| commit | `""` | the commit that carries this issue's changes; choices live in the template placeholder |
| parent | `""` | path of the parent issue file when this entry is a component of another entry; recorded on the child only, and the set of children is always derived by searching links. `""` means no parent |
| owner | `""` | the entry's responsible party: a persona name defined outside this file, never named here. `""` means unassigned; consumer skills assign and reassign it autonomously — editing owner never requires a user decision |

3. At creation, the computed keys are title, created and updated, plus the number in the file name.

## Status

| status | meaning |
|---|---|
| open | the Goal's end state has not been reached or verified; the entry represents work that can be pursued |
| done | the Goal's end state has been verified as achieved; the verification lives inside the entry itself |
| closed | no further work occurs on this entry. It says nothing about whether the Goal was achieved. Reaching it is always a user decision: rejecting an entry, moving its work to child entries, or retiring the record of a done entry |

done is evidence-based; closed is bookkeeping-based. A closed entry that never went through done records a decision not to pursue, not a completion.

done transitions when the entry kind's verification gate is satisfied; the gate is a mechanical check, so an agent may make the transition and must report it. An entry that has child entries is excluded: its done stays a user decision. closed transitions only on explicit user instruction, and the agent may only report the conditions.

## Parent link

- The link lives on the child side only: a child's `parent` key names the path of the parent file. A parent entry holds no child fields.
- The set of children of any entry is always derived: search all issue files for `parent` values naming that entry's path. Child lists are never stored.
- File names carry no hierarchy (`File naming`): parent and child files sit side by side in the same folder; hierarchy exists only inside links.
- Parent and child are independent entries: their statuses move independently. A closed parent with open children is a legal state that reopen and close procedures must report.
- A parent link is created only when a child is created, only under a parent that is not done or closed, and an entry must never become its own ancestor through links.

## Conversation thread

- The thread is the entry's append-only handoff log: its comments record what was just done to the entry and what the next editor is asked to do. The comment line form and the thread's fixed wordings are interface (`Fixed wording`).
- Appending is the only write the thread accepts: an existing comment is never edited, reordered or deleted; changing one is a user decision a skill may carry only on explicit instruction.
- A unit of work appends as many comments as it has outcomes worth carrying: one comment per settled change or surfaced finding is the norm, and several per unit is normal. The unit's comments close with exactly one request comment carrying the fixed request prefix, naming what the next editor is asked to do - written even when the handover itself misses.
- A comment's author is the persona that performed the work; unlike `owner`, an author may be a throwaway persona, because a comment records who acted, not who is assigned.
- Comments are never evidence: they satisfy no done gate, carry no stale marker and move no status; they only inform whoever takes the entry next.
- Which skill appends and what its comments say beyond the request line is consumer procedure.

## Fixed wording

Never omit a template section - where one does not apply, write in it the fixed wording the template specifies for that case instead of removing it; if the template specifies no such wording, use the fallback below.

- `Not applicable`: the fallback wording for a section whose template specifies no case wording
- `stale: pre-reopen record, not evidence for the done gate`: marks a record that predates a reopen, so it no longer counts as done-gate evidence; new evidence written after the reopen replaces it by removing the marker
- `Blocking Items に列挙された確証のない事項がすべて「ユーザーへの問い合わせにより確定」または「未確定のまま維持」と決定されている`: the fixed Acceptance Criteria item the research template always carries; the wording is interface, so consumer checks may name it verbatim. A research entry cannot pass its done gate while this item is unchecked
- `- YYYY-MM-DD persona名: comment`: the fixed line form of every conversation-thread comment; the date is the work's date, the name the acting persona's
- `none`: the wording of a conversation thread that holds no comments
- `Next: `: the fixed prefix of the request comment that closes a unit of work's comments; its text states what the next editor is asked to do
- `user: `: the fixed prefix of a blocking-items line that awaits a user decision. Whether an entry waits on no user decision is derived by reading the section at query time; it is never stored as a marker, comment or status, because a stored claim of readiness goes stale on the next edit

## Invariants

Match the body language to the selected template: write the body in the template's language, regardless of the language of the folder's existing files.

Do not add sections the template lacks; ask the user first and add one only with their approval.

Frontmatter keys and fixed wordings are the reference interface: consumer procedures may name them directly. Sections are referenced descriptively only, never by exact heading.
