---
id: PF-90
title: Edit embedded objects and lists of objects in forms
status: To Do
assignee: []
created_date: '2026-12-08 14:00'
labels: []
milestone: m-3
dependencies:
  - PF-79
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`scaffold` (PF-79) writes an object schema as an embedded class and shows it in the detail screen with its `toString()`, but the forms do not edit it: the field is `@Field(on: {Place.detail})` and the edit screen keeps the stored value. The same holds for a list of objects and a list of numbers or dates. Let the forms edit them: a group of fields for an object (the embedded class's own `@Field`s, labels, validators, server errors under the right JSON path such as `address.city`), and a repeatable group (add and remove) for a list of objects, and chips or number inputs for lists of numbers. Decide whether `scaffold` then writes `@Field`s on the embedded class and drops the `on:` restriction.
<!-- SECTION:DESCRIPTION:END -->
