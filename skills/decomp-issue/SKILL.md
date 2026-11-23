---
name: decomp-issue
description: >-
  Decompose an open issue entry into independent child entries: mapping the parent's problem
  and acceptance criteria onto self-contained children, creating them through the create
  pipeline and linking them by the parent key.
---

# decomp-issue

## Load the required skills (issue-rules, create-issue)

Read the sibling skills `issue-rules` and `create-issue` before any action. The `create-issue`
procedure (and the kind skill it directs to) defines how an entry is created; this skill reuses
it instead of restating it.

## Locate the parent entry

1. The user names the entry (a path or a number, resolved by file-name prefix; ask when zero or
   several files match).
2. Read the entry and its status: an entry that is done or closed takes no children (the
   `Parent link` rules). Report and stop.
3. Derive the existing children as the rules describe and report them; decomposition continues
   as an addition to that set.

## Map the parent's work onto children

1. The parent's Problem items and its Acceptance Criteria items are the units of work to carry.
   Design children as self-contained entries: each child's own Problem and Acceptance Criteria
   must be executable without reading the parent.
2. Produce the mapping table before creating any file: for every parent Problem item and every
   parent Acceptance Criterion, name the child (a draft title is enough) and its item that will
   carry it.
3. A parent item that no child carries is a gap: ask the user, and create nothing until every
   gap is resolved. When two children would carry the same item, give it one owner and report
   how the split was resolved.
4. One decomposition creates one level: a child may be decomposed later by a separate request.

## Create the children

1. Create each child following the `create-issue` procedure and the kind skill it assigns,
   including file naming, the numbering chain, and duplicate detection against every existing
   entry (siblings included).
2. After creation, set each child's `parent` key to the path of the parent file. Change nothing
   else about the child.
3. Never edit the parent file at any step.

## Check and deliver

Report the mapping table with the created files and each child's kind. Check: every created
child's `parent` names the parent file's path; the parent is still open; the parent file is
byte-for-byte unchanged; no parent item is left uncarried. The numbering chain and the entry
checks belong to the create procedure and must already hold.
