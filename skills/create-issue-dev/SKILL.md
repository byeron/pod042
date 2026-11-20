---
name: create-issue-dev
description: >-
  dev-kind half of issue creation, run by `create-issue` when the router assigns dev: applies
  `create-issue`'s common pipeline, then fills and checks the dev template's verification
  sections. Not the entry point; kind assignment lives in `create-issue`'s `Choose the kind`
  procedure.
---

# create-issue-dev

**Fill and check only the dev template's kind-specific sections; the common pipeline stays in create-issue.**

## Load the required skills

1. Read `issue-rules/SKILL.md` and `create-issue/SKILL.md`, resolving both as siblings of the skill directory this file was loaded from; apply their definitions and pipeline as written.
2. If either is missing, **stop** and report the missing dependency. Never act on remembered procedures.

## Confirm the kind

1. Assign the entry kind following `create-issue`'s `Choose the kind` procedure. If the result is not dev, **stop** and hand the entry back to `create-issue`; this skill never acts for another kind.

## Run the common pipeline

1. Apply `create-issue`'s `Locate the issue folder` and `Common pipeline` steps with the dev template, filling only the sections the base template defines; leave the dev-specific placeholders untouched.

## Fill the dev sections

1. Resolve the verification-scope table: every cell holds one of the template's placeholder choices.
2. Fill the verification-commands, before-fix and after-fix sections with the fallback fixed wordings the template defines for the resolved cells; at creation the after-fix section holds the template's open-state wording.

## Check and deliver

1. Verify the entry is actionable: a defect has repro steps and an expectation, and the verification-scope table is resolved. If the defect's repro steps are missing, mark the reproduction cell with the template's negative choice for that cell, fill in the fallback fixed wording of the template's before-fix section as the template defines it, and record the reproduction question in the template's blocking-items placeholder; approve the created file only when that blocking item is present. A request states the desired outcome.
2. Then apply `create-issue`'s `Common check and deliver` steps to the completed file.
