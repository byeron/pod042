---
name: create-issue-research
description: >-
  research-kind half of issue creation, run by `create-issue` when the router assigns research:
  applies `create-issue`'s common pipeline, then fills and checks the research template's
  conclusion section. Not the entry point; kind assignment lives in `create-issue`'s
  `Choose the kind` procedure.
---

# create-issue-research

**Fill and check only the research template's kind-specific section; the common pipeline stays in create-issue.**

## Load the required skills

1. Read `issue-rules/SKILL.md` and `create-issue/SKILL.md`, resolving both as siblings of the skill directory this file was loaded from; apply their definitions and pipeline as written.
2. If either is missing, **stop** and report the missing dependency. Never act on remembered procedures.

## Confirm the kind

1. Assign the entry kind following `create-issue`'s `Choose the kind` procedure. If the result is not research, **stop** and hand the entry back to `create-issue`; this skill never acts for another kind.

## Run the common pipeline

1. Apply `create-issue`'s `Locate the issue folder` and `Common pipeline` steps with the research template, filling only the sections the base template defines; leave the research-specific placeholder untouched.

## Fill the research section

1. Fill the conclusion section with the creation wording the template defines for it; the real conclusion is written later, when the research completes.

## Check and deliver

1. Verify the entry is actionable: the Problem list is filled, and every problem-and-approach acceptance criterion item carries its approach with procedure sub-items. The fixed uncertainty-resolution item (issue-rules `Fixed wording`) must be present verbatim as an acceptance criterion; it takes no approach sub-items.
2. Then apply `create-issue`'s `Common check and deliver` steps to the completed file.
