---
id: PF-91
title: Reference fields with a picker and a link to the target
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
A property that holds the id of another entity (a Prefab `Reference<T>`: a `String`, or an `int`) is a plain text field today. Let the model say which entity it points to (a parameter of `@Field`, named in the vocabulary of decision-2) and generate a picker in the forms (search in the target's list, show its label instead of the id), a display that shows the label and links to the target's detail screen, and an API call that resolves the label. `scaffold` (PF-79 notes probable references) writes the parameter once the document or a vendor extension (PF-88) names the target; decide how a target without a title field is labelled.
<!-- SECTION:DESCRIPTION:END -->
