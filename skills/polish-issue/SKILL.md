---
name: polish-issue
description: >-
  Use when the project manages issues as Markdown files in a repository folder (issues/) and an
  existing open entry should be refined in meaning: the user asks to "issue を磨いて",
  "issue を磨き上げて" or "issue を精緻化して", or its Goal, Problem items or Acceptance
  Criteria are too vague to execute. Meaning-changing improvements only - sharpen the Goal into
  an end state, make Problem items actionable, rewrite acceptance criteria into concrete
  problem-and-approach pairs - and only where the entry's own text or the user's answer grounds
  the change. Not for wording-only fixes that change no meaning, not for repairing missing
  sections or frontmatter keys, not for status transitions, reopens, verification records or
  blocking-item resolution (update-issue), not for splitting entries (decomp-issue), not for
  creating issues (create-issue), and not for GitHub or external trackers.
---

# polish-issue

**Change the meaning of an entry only where its own text or the user's answer grounds the change; everything outside the improvement table stays byte-for-byte untouched.**

## Load the required skill (issue-rules)

Read the sibling skill `issue-rules` before any action and apply its definitions throughout.

## Locate the target entry

1. The user names the entry (a path or a number, resolved by file-name prefix; ask when zero or several files match).
2. Read the entry and take its kind from the `template-type` key.
3. Only an open entry is polished: report a done or closed entry and change nothing. Its Goal and its evidence belong together, and rewording one silently rewrites what the other verified.
4. When one request spans several entries, process them one at a time and report each one separately.

## Tell the three lanes apart before editing

1. Meaning-changing improvement is this skill's lane and the only thing it changes.
2. A fix that changes no meaning (spelling, phrasing, formatting, a `title` that no longer matches its unchanged Goal) and a repair of structure the current template requires (a missing section, a missing frontmatter key, a leftover placeholder marker, a section holding the wrong case wording, a file name out of shape) are not this skill's lane: no skill owns them yet. Report each such finding and change nothing about it.
3. A state or record change (status, verification records, blocking-item answers) belongs to `update-issue`: report it, never act on it.

## Build the improvement table before editing

1. Audit the Goal, the Background, every Problem item and every Acceptance Criterion item against the kind's template guidance: the Goal states the expected end state, Problem items are actionable units of work, and every acceptance criterion is a concrete problem-and-approach pair carrying its procedure sub-items.
2. Before touching the file, write one table row per planned change: the item, its current text, the proposed text, and the grounding - the entry's own sentences that carry the implied meaning, or a user answer recorded in this run.
3. When an improvement needs a decision the entry cannot support (which approach, whether the scope widens or narrows), ask the user that decision by name and record the answer as the row's grounding. A row still lacking its grounding after the asking is dropped: the item stays as it is and is reported.
4. Every original Problem item and Acceptance Criterion item appears in the table exactly once as carried (kept or rewritten), split (one row naming the split children), or untouched; an original item never disappears. A new item is added only through its own row with its own grounding.

## Apply the table

1. Rewrite only the items the table names, with the table's proposed text. Refresh `updated`.
2. Change `title` only when the Goal changed, so that it stays the short form of the Goal (rules `frontmatter default values`).
3. Never touch: `status`, `created`, `commit`, `parent`, `template-type`; the file name and number; the kind's evidence sections and their fixed wordings (dev: the verification-scope table and the three verification record sections; research: the conclusion; base: none); any checked acceptance-criterion item and its sub-items - a checked item is a record of verified work.
4. In a research entry, when the audit surfaces an unconfirmed assumption or unverified point, add it to the blocking-items section explicitly marked as unconfirmed, per the research template's requirement for that enumeration; each addition is a table row grounded in the audit. Resolving it is not this skill's task.
5. Add no section and remove none, never renumber, never rename: structure and naming are not this lane.

## Check and deliver

1. After applying, check: every untouchable key and the file name are byte-for-byte unchanged; the set of section headings is exactly what it was; every checked acceptance-criterion item is unchanged, and every unchecked item the table touched is still unchecked; for a research entry the fixed uncertainty item (rules `Fixed wording`) is still present verbatim; no `{{` marker survives inside any item this run rewrote.
2. Report the file path, the improvement table as applied (each row: before, after, grounding), and every out-of-lane finding that was reported but not changed.
