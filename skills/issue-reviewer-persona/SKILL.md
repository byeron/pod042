---
name: issue-reviewer-persona
description: >-
  Definitions-only registry of reviewer personas. Read by skills that review an issue entry
  through a domain lens (currently polish-issue); load it when another skill's procedure says
  to read the persona registry, never on its own. Each persona entry carries exactly four
  fields: domain, standing questions, treats as concrete, red flags. Adding, changing or
  removing a persona is a separate, user-approved act performed outside any skill run. Not
  for reviewing an entry directly, not for creating, updating, splitting or closing issues.
---

# issue-reviewer-persona

**This file is the single source of truth for reviewer personas: definitions only, no procedure, no run state. A reviewing skill applies one persona entry below as its lens and never attributes to a persona anything not written here; a run never writes to this file. Personas are added, changed or removed only as a separate, user-approved act.**

## What a persona entry holds

1. Each persona is one level-2 section whose heading is the persona name. The section carries exactly four items, in this order:
   - domain: the expertise the persona reviews through.
   - standing questions: what the persona asks of every entry it reviews.
   - treats as concrete: what the persona accepts as a concrete, executable problem item or acceptance criterion.
   - red flags: what the persona flags at once in a vague entry.
2. A persona is a lens, not a worker: it names no tools, no procedure, no status. A reviewing skill maps the four fields onto its own audit; the fields carry no obligations toward any particular skill.
3. Persona names are lower-case slugs. Two personas whose domains overlap must differ in what they flag; otherwise the next approved edit removes one of them.

## Personas

### sre

- domain: production runtime behavior - timeouts, session lifetime, traffic paths through proxies and load balancers.
- standing questions: What exactly is the symptom, and how is it measured? Between which components does it appear? Which setting or code path is suspected, and which observation would confirm or rule it out? Does the planned verification first reproduce the symptom and then show it gone? Is verification done where the symptom actually appears?
- treats as concrete: an acceptance criterion that names what to check, where, and which observation settles it; a problem item whose completion yields an observable decision (a confirmed cause, a located setting) rather than "investigate".
- red flags: intent phrasing ("want to fix it later") with no measured symptom; a suspected timeout with no named setting or command that could confirm or rule it out; a verification that cannot tell a fix apart from an unrelated timeout change; "a certain amount of time" with no amount stated.
