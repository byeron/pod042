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

**Change the meaning of an entry only where the entry's own text, a user answer, or a source this run actually consulted grounds the change; beyond the improvement table's rows, the `updated` and `title` refreshes and the `owner` handover with its conversation-thread comments, the entry stays byte-for-byte untouched.**

Against the named entry this skill offers three operations: an expert-persona review raising candidate changes to the Goal, the Problem items and the Acceptance Criteria; inline definitions making referenced identifiers self-contained; and graded approach options offered to the user when approaches trade off against each other.

## Load the required skills (issue-rules, issue-reviewer-persona)

1. Read the sibling skill `issue-rules` before any action and apply its definitions throughout.
2. Read the sibling skill `issue-reviewer-persona`, a definitions-only registry of reviewer personas; if it is missing, **stop** and report the missing dependency - do not substitute remembered personas.

## Locate the target entry

1. The user names the entry (a path or a number, resolved by file-name prefix; pad a bare number to the folder's digit width first, per rules `File naming`; ask when zero or several files match).
2. Read the entry and take its kind from the `template-type` key.
3. Only an open entry is polished: report a done or closed entry and change nothing. Its Goal and its evidence belong together, and rewording one silently rewrites what the other verified.
4. When one request spans several entries, process them one at a time and report each one separately.
5. Before planning anything, reconcile this skill's evidence-section enumeration (Apply item 3: dev's Verification Scope table and the Verification Commands, Before Fix and After Fix sections; research: the Conclusion section; base: none) against that kind's current template definition: every enumerated section must exist in the current template, and every template section that records verification of the goal - verification output, transcripts, or conclusions - must be enumerated. Record sections that are not verification of the goal (a list of files touched, a list of consulted material) are outside this reconciliation. If either direction fails, this skill's text has drifted from the template: stop, report the mismatch and ask the user which is current; edit nothing before an answer.

## Review the entry as a domain expert

1. Read the entry's `owner` key. When it names a persona defined in the registry, that persona is the reviewer: review the entry through it. `""` means unassigned - item 2 chooses instead. When `owner` names a name the registry does not define, report the mismatch and let item 2 choose; never invoke an undefined name.
2. Pick from the persona registry the persona whose domain fits the entry, and review the entry through it.
3. When the registry holds no fitting persona, create one for the review; it is throwaway in this run and joins the registry only when the user approves it by name.
4. The review raises candidate changes to the Goal, the Problem items and the Acceptance Criteria. Candidates join the audit and are grounded like everything else; a candidate still lacking grounding after the asking is dropped.

## Build the improvement table before editing

1. Audit the following against the kind's template guidance - the guidance text of the templates that rules `Templates` points to, exactly as it stands at audit time, never a remembered copy:
   - the Goal
   - the Background
   - every Problem item
   - every Acceptance Criterion item (checked items are records: they may be accounted for but never rewritten)
   Add the persona's candidates to the same audit. The Background is audited to supply grounding; it is never a rewrite target (Apply item 1), though inline-definition insertions (item 2) may still land inside it.
2. When the body names an identifier defined in other material (`0001-...`, 条件A, ...), plan a row adding its short definition at the first occurrence, so the entry can be understood without reading that material. If the first occurrence lies inside text that Apply item 3 forbids touching, plan the definition for the first permitted occurrence.
3. Before touching the file, write one table row per planned change: the item, its current text, the proposed text, and the grounding - (a) the entry's own sentences that carry the implied meaning, (b) a user answer or explicit instruction recorded in this run, or (c) a live citation: a source this run actually read - another entry in the issues folder, or a primary source named by the entry's Reference section or consulted by the persona review.
4. A row grounded on a citation restates what the source states and names the source inside the new text (e.g. `0001 の条件A: ...`); a source that cannot be reached is reported, never paraphrased from memory.
5. When an improvement needs a decision the entry cannot support (which approach, whether the scope widens or narrows), ask the user that decision by name. Before grading, classify the entry's problem under this skill's `Complexity criteria`: an obvious problem leaves no tradeoff to grade - its best-practice row is asked, when asked at all, without graded options; a complex problem grades by how far each option keeps the parts that may change open to later revision; a chaotic problem, reserved by that section for urgent severe bugs, asks only for the shortest fix that makes the entry work, not a graded set. When the decision is a choice between approaches that trade off against each other, offer the graded options and ask the user to pick one:
   - 松 (pine): resources - time, money, people - are unlimited and the outlook is clear: propose the perfect (100%) choice
   - 竹 (bamboo): resources are limited and investigation or implementation feedback may change the plan: propose the better choice (80%)
   - 梅 (plum): only scarce resources and information; propose the shortest path to solving the problem (60%), accepting that the entry then serves more as a foundation for follow-up issues than as the fix itself
   Record the answer as the row's grounding. A row still lacking its grounding after the asking is dropped: the item stays as it is and is reported.
6. Every original Problem item and every original unchecked Acceptance Criterion item is accounted for in the table exactly once as carried (kept or rewritten), split (one row naming the split children), or untouched (a bookkeeping row with no proposed text and no grounding); an original item never disappears. Checked acceptance-criterion items are not rows: they stay in the entry untouched (Apply item 3). A candidate dropped under item 5 is not a row either - the item stays as it is, an original item under a dropped candidate is accounted for as untouched, and the dropped candidate is reported under Check item 3. A new item is added only through its own row with its own grounding.

## Apply the table

1. Rewrite only the items the table names, with the table's proposed text; the Background is never rewritten - only inline-definition insertions may land inside it. Where a rewrite row and an inline-definition row name the same text, apply the rewrite first and place the definition against the rewritten text. Refresh `updated` only if at least one carried or added row was actually applied; bookkeeping rows and dropped candidates never trigger it.
2. Change `title` only when the Goal changed, so that it stays the short form of the Goal (rules `frontmatter default values`).
3. Never touch: `status`, `created`, `commit`, `parent`, `template-type`; the file name and number; the kind's evidence sections and their fixed wordings (dev: the Verification Scope table and the Verification Commands, Before Fix and After Fix sections; research: the Conclusion section; base: none); the Target Files and Reference sections - they record what the entry worked on and consulted, and a meaning-polishing run changes neither; any checked acceptance-criterion item and its sub-items - a checked item is a record of verified work; a research entry's fixed uncertainty item (rules `Fixed wording`), and if it is already absent before this run it stays absent (a report-only finding, never an addition).
4. Never write to the persona registry during the run; adding a persona is a separate, user-approved act.
5. In a research entry, when the audit surfaces an unconfirmed assumption or unverified point, add it to the blocking-items section explicitly marked as unconfirmed, per the research template's requirement for that enumeration. Likewise, when a Build item 5 question leaves the run without an answer, add the open decision to the blocking-items section as a line carrying the fixed `user: ` prefix (rules `Fixed wording`), phrased as the decision still open and what it blocks; an answered decision never becomes such a line. The same record-only rule governs both additions: not a table row, one sentence naming what raised it, listed in the report, and resolving the item is never this skill's task.
6. Add no section and remove none, never renumber, never rename.
7. Hand over the baton: when at least one carried or added row was applied, first append this run's comments to the conversation-thread section per rules `Conversation thread`: one comment per settled change or surfaced finding worth carrying, every comment authored by this run's review persona, and the sequence closes with the request comment naming what this run asks the next editor to do. Then choose the next editor of this entry: from the persona registry, the persona whose domain fits the entry's upcoming work - its remaining unchecked Acceptance Criteria and any approach the user picked; the next editor may differ from the review persona. Write that persona's name into `owner`: only registry-defined names qualify, so a review persona the user did not approve into the registry is never an `owner` value. When no defined persona fits the upcoming work, change no `owner` and report the missed handover - the request comment is still written, addressed to whoever takes the entry.

## Check and deliver

1. After applying, check: compared against the entry text as it was before this run, nothing differs except the items the applied rows name, the `updated` key, a `title` changed under Apply item 2, a blocking item appended under Apply item 5, an `owner` written under Apply item 7, and the comments appended under Apply item 7 - inside the conversation-thread section every line that existed before this run is byte-for-byte unchanged; every untouchable key and the file name are byte-for-byte unchanged; the set of section headings is exactly what it was; every checked acceptance-criterion item is unchanged, and every unchecked item the table touched is still unchecked; for a research entry, the fixed uncertainty item (rules `Fixed wording`) is still present verbatim - and if it was already absent before this run, that absence is pre-existing: it fails nothing, it is reported under Check item 3, and it is never repaired here; no `{{` marker survives inside any item this run rewrote.
2. Check the grounding trail: every applied row names its grounding (entry text, user answer, or citation); every citation names a source actually consulted in this run; every inline definition names its source; no persona entered the registry without approval.
3. Report the file path, the improvement table as applied (meaning rows: before, after, grounding; bookkeeping rows: item and status only), the dropped candidates separately, the entry's problem classification under `Complexity criteria`, the persona used or created, the `owner` handover as applied (previous value, new value and the fit that selected it) or the missed handover, the conversation-thread comments as appended (the request comment among them), and every finding noticed but not changed (spelling, template-conformance, state anomalies, mutually independent concerns that one entry holds - a split candidate: wording-only fixes and structural repairs belong to skills that do not exist yet, state and record changes to `update-issue`, and splitting the entry belongs to `decomp-issue`).

## Complexity criteria
Complexity can be evaluated on the basis of the Cynefin framework.
The problems to be solved are classified as follows:
- obvious
- complicated
- complex
- chaotic

### obvious
An obvious problem is one in which everything the specification makes plain is simple, and applying the solution shown by best practice alone solves it.

### complicated
A complicated problem is one that requires analysis to make the better choice: it is handled by evaluating trade-offs on the basis of expert analysis and introducing good practice.

### complex
A complex problem is one of the complicated problems whose situation fluctuates over time, so the good practice for it changes. In principle it is processed as a complicated problem on the basis of the information available up to that point, and coped with by keeping the places where change can occur in a state open to later improvement.

### chaotic
A chaotic problem is one in which all prediction is impossible and a makeshift practice is chosen. What is treated as a chaotic problem is a severe bug that must be fixed quickly (the first proposed fix is not necessarily the best, but the fix must be sufficient for things to work). In principle an entry's problem is not classified as chaotic; treating a problem as chaotic is limited to this urgent severe-bug case.
