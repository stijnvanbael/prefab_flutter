---
id: PF-84
title: Plural titles for list screens
status: Done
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
- [x] #1 List screens and their breadcrumbs use the plural title, detail screens and forms the singular
- [x] #2 `@Entity(pluralTitle:)` overrides the inferred plural; the vocabulary record is updated if a new term is needed
- [x] #3 Generator tests cover the inference rules and the override
- [x] #4 The annotations page of the user guide documents the parameter; the example uses it once
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `@Entity(pluralTitle:)` is new; without it `EntityManifest.pluralizeTitle` pluralises the last word of the title with the rule the default `path` already uses (`y` → `ies`, `s/x/z/ch/sh` → `es`, otherwise `s`), keeping the case. No new vocabulary term: `pluralTitle` is added to naming rule 3 of the vocabulary record.
- The list screen's AppBar and the last breadcrumb of the list screen use it; `BreadcrumbsFeature` now contributes separate code to the list and the detail screen. Detail, create and edit screens keep the title.
- Not changed, as the task names only list screens and their breadcrumbs: the app shell destination label (defaults to the title), the tiles linking to child lists on the detail screen, and `@EntityScreen(title:)`. Both could use the plural later.
- Example: `Review` sets `pluralTitle: 'Customer reviews'`; `test/plural_titles_test.dart` in the example and `test/plural_titles_test.dart` plus the `plural_titles` snapshot fixture in the generator cover it.
<!-- SECTION:NOTES:END -->
