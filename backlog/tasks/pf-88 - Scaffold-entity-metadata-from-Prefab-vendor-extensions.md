---
id: PF-88
title: Scaffold entity metadata from Prefab vendor extensions
status: To Do
assignee: []
created_date: '2026-12-08 12:00'
labels: []
milestone: m-2
dependencies:
  - PF-77
  - PF-75
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Once Prefab publishes the `x-prefab-*` extensions proposed in decision-4, make `scaffold` and `scaffold --check` read them: group operations by `x-prefab-aggregate`, skip internal schemas, write `searchable`, `sortable` and `label` from the property metadata, and note the title field and default sort. A document without the extensions behaves as today.
<!-- SECTION:DESCRIPTION:END -->
