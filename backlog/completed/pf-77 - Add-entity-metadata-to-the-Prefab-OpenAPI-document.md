---
id: PF-77
title: Add entity metadata to the Prefab OpenAPI document
status: Done
assignee: []
created_date: '2026-11-20 12:00'
labels: []
milestone: m-2
dependencies:
  - PF-78
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Prefab-side change (in stijnvanbael/prefab, not this repository): propose vendor extensions for the aggregate grouping, searchable fields, title field and labels so the scaffolding can derive more. Track the proposal here and link the Prefab issue.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The proposed extensions (aggregate grouping, searchable fields, title field, labels) are written down, ready to paste into a Prefab issue (decision-4)
- [x] #2 The Prefab issue exists and is linked here: https://github.com/stijnvanbael/prefab/issues/376
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Proposal: `backlog/decisions/decision-4 - Prefab-OpenAPI-vendor-extensions.md`. Reading the extensions in `scaffold` is PF-88. Prefab issue: https://github.com/stijnvanbael/prefab/issues/376. No generator or user-guide change, so no changelog fragment or example-app change.
<!-- SECTION:NOTES:END -->
