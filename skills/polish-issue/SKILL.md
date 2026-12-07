---
name: polish-issue
description: >-
  Use when the project manages issues as Markdown files in a repository folder (issues/) and an
  existing open entry should be refined in meaning: the user asks to "issue を磨いて",
  "issue を磨き上げて" or "issue を精緻化して", or its Goal, Problem items or Acceptance
  Criteria are too vague to execute. Meaning-changing improvements only - an expert-persona
  review of the Goal, Problem items and Acceptance Criteria, self-contained inline definitions
  for identifiers the body borrows from other material, and graded approach options offered to
  the user - and only where the entry's own text, a user answer, or a source this run actually
  consulted grounds the change. Not for wording-only fixes that change no meaning, not for
  repairing missing sections or frontmatter keys, not for status transitions, reopens,
  verification records or blocking-item resolution (update-issue), not for splitting entries
  (decomp-issue), not for creating issues (create-issue), and not for GitHub or external
  trackers.
---

# polish-issue

**Change the meaning of an entry only where the entry's own text, a user answer, or a source this run actually consulted grounds the change; everything outside the improvement table stays byte-for-byte untouched.**

Against the named entry this skill offers three operations: an expert-persona review raising changes to the Goal, the Problem items and the Acceptance Criteria; inline definitions making referenced identifiers self-contained; and graded approach options offered to the user when approaches trade off against each other.

## Load the required skills (issue-rules, issue-reviewer-persona)

1. Read the sibling skill `issue-rules` before any action and apply its definitions throughout.
2. Read the sibling skill `issue-reviewer-persona`, a definitions-only registry of reviewer personas; if it is missing, **stop** and report the missing dependency - do not substitute remembered personas.

## Locate the target entry

1. The user names the entry (a path or a number, resolved by file-name prefix; ask when zero or several files match).
2. Read the entry and take its kind from the `template-type` key.
3. Only an open entry is polished: report a done or closed entry and change nothing. Its Goal and its evidence belong together, and rewording one silently rewrites what the other verified.
4. When one request spans several entries, process them one at a time and report each one separately.
5. Before planning anything, reconcile this skill's evidence-section enumeration (Apply: dev's verification-scope table and three verification record sections; research: the conclusion; base: none) against that kind's current template definition: every enumerated section must exist in the current template, and every template section whose content is a record of verified work rather than planned content must be enumerated. If either direction fails, this skill's text has drifted from the template: stop, report the mismatch and ask the user which is current; edit nothing before an answer.

## Review the entry as a domain expert

1. Pick from the persona registry the persona whose domain fits the entry, and review the entry through it.
2. When the registry holds no fitting persona, create one for the review; it is throwaway in this run and joins the registry only when the user approves it by name.
3. The review raises candidate changes to the Goal, the Problem items and the Acceptance Criteria. A candidate becomes applicable only through the improvement table's grounding; a persona's opinion without a consulted source stays a proposal.

## Build the improvement table before editing

1. Audit the following against the kind's template guidance in the rules (`Templates`) - the audit criterion is that guidance exactly as the templates state it at audit time, never a remembered copy:
   - the Goal
   - the Background
   - every Problem item
   - every Acceptance Criterion item
   Add the persona's candidates to the same audit.
2. When the body names an identifier defined in other material (`0001-...`, 条件A, ...), plan a row adding its short definition at the first occurrence, so the entry can be understood without reading that material.
3. Before touching the file, write one table row per planned change: the item, its current text, the proposed text, and the grounding - (a) the entry's own sentences that carry the implied meaning, (b) a user answer recorded in this run, or (c) a live citation: a source this run actually read - another entry in the issues folder, or a primary source named by the entry's Reference section or consulted by the persona review.
4. A row grounded on a citation restates what the source states and names the source inside the new text (e.g. `0001 の条件A: ...`); a source that cannot be reached is reported, never paraphrased from memory.
5. When an improvement needs a decision the entry cannot support (which approach, whether the scope widens or narrows), ask the user that decision by name. When the decision is a choice between approaches that trade off against each other, offer the graded options and ask the user to pick one:
   - 松 (pine): resources - time, money, people - are unlimited and the outlook is clear: propose the 100% choice
   - 竹 (bamboo): resources are limited and investigation or implementation feedback may change the plan: propose the better choice (80%)
   - 梅 (plum): only scarce resources and information; propose the shortest path to solving the problem (60%), accepting that the entry then serves more as a stepping stone for follow-up issues than as the fix itself
   Record the answer as the row's grounding. A row still lacking its grounding after the asking is dropped: the item stays as it is and is reported.
6. Every original Problem item and Acceptance Criterion item appears in the table exactly once as carried (kept or rewritten), split (one row naming the split children), or untouched; an original item never disappears. A new item is added only through its own row with its own grounding.

## Apply the table

1. Rewrite only the items the table names, with the table's proposed text. Refresh `updated`.
2. Change `title` only when the Goal changed, so that it stays the short form of the Goal (rules `frontmatter default values`).
3. Never touch: `status`, `created`, `commit`, `parent`, `template-type`; the file name and number; the kind's evidence sections and their fixed wordings (dev: the verification-scope table and the three verification record sections; research: the conclusion; base: none); any checked acceptance-criterion item and its sub-items - a checked item is a record of verified work.
4. Never write to the persona registry during the run; adding a persona is a separate, user-approved act.
5. In a research entry, when the audit surfaces an unconfirmed assumption or unverified point, add it to the blocking-items section explicitly marked as unconfirmed, per the research template's requirement for that enumeration; each addition is a table row grounded in the audit. Resolving it is not this skill's task.
6. Add no section and remove none, never renumber, never rename.

## Check and deliver

1. After applying, check: every untouchable key and the file name are byte-for-byte unchanged; the set of section headings is exactly what it was; every checked acceptance-criterion item is unchanged, and every unchecked item the table touched is still unchecked; for a research entry the fixed uncertainty item (rules `Fixed wording`) is still present verbatim; no `{{` marker survives inside any item this run rewrote.
2. Check the grounding trail: every applied row names its grounding (entry text, user answer, or citation); every citation names a source actually consulted in this run; every inline definition names its source; no persona entered the registry without approval.
3. Report the file path, the improvement table as applied (each row: before, after, grounding), the persona used or created, and every finding noticed but not changed (spelling, template-conformance, state anomalies: wording-only fixes and structural repairs belong to skills that do not exist yet, and state and record changes to `update-issue`).
