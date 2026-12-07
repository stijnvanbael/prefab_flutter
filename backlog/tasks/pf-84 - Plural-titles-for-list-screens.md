---
id: PF-84
title: Plural titles for list screens
status: To Do
assignee: []
created_date: '2026-12-07 10:00'
labels: []
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
List screens show the entity title in the singular ("Product", "Report", "Review"), because they use `@Entity(title:)`. A list is a collection and should say "Products". Infer the plural from the title in English (simple rules: `y` → `ies`, `s/x/ch/sh` → `es`, otherwise `s`) and add a `pluralTitle` parameter to override it (Infer first, configure second). Localisation of titles (M3) builds on this.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 List screens and their breadcrumbs use the plural title, detail screens and forms the singular
- [ ] #2 `@Entity(pluralTitle:)` overrides the inferred plural; the vocabulary record is updated if a new term is needed
- [ ] #3 Generator tests cover the inference rules and the override
- [ ] #4 The annotations page of the user guide documents the parameter; the example uses it once
<!-- AC:END -->
