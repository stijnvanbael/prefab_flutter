---
id: PF-79
title: 'Scaffold nested objects, arrays and references'
status: To Do
assignee: []
created_date: '2026-12-07 12:00'
labels: []
milestone: m-2
dependencies:
  - PF-75
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The `scaffold` command (PF-75) keeps properties of type `object` and `array` in the model (`Map<String, dynamic>?`, `List<String>?`) without `@Field`, so the generated screens neither show nor edit them. Derive more from the document: an object schema as an embedded Dart class, arrays of strings or enums as a field the screens can show, and string ids of other entities (Prefab `Reference<T>`, PF-50) as references. Decide first which of the field widgets and displays the generator needs for them.
<!-- SECTION:DESCRIPTION:END -->
