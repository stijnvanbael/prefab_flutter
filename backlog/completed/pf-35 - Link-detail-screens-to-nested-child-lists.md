---
id: PF-35
title: Link detail screens to nested child lists
status: Done
assignee: []
created_date: '2026-11-19 10:00'
labels: []
milestone: m-3
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A parent's detail screen does not link to the lists of its nested (`@Parent`) child entities, so users reach `/products/1/reviews` only by URL or a hand-written link. The detail screen should offer a navigation entry per child entity. Left open after PF-19 (multi-level nesting and breadcrumbs).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The detail screen of an entity shows one navigation entry per child entity (`@Parent` pointing at it), labelled with the child's title, that pushes the nested list route
- [x] #2 Works for children declared in another source file and at every nesting depth
- [x] #3 Generator tests cover zero, one and several child entities
- [x] #4 The Known limitations row in docs/user_guide/known-limitations.md is removed
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `features/nested_resources/` contributes one `ListTile` per child to the new `detailScreen.afterFields` order 5 (before the `@EntityScreen` links at 10). Children of the same file come from the manifests; children declared in other files are read by the new `ChildEntitiesScanner` (`childEntities` key of the `prefab_declarations` summary), matched to the parent with `targetsEntity` like `@EntityScreen`.
- The tile label is the child's `@Entity.title` (singular, e.g. "Review"), as the acceptance criteria ask.
- A `@Promoted` detail screen is not changed; the build warns, as for `@EntityScreen`. `promote` includes the links in the written screen (`scanPackageContributions` returns `childEntities`).
- Example app: the generated `ReviewDetailScreen` links to the `Reply` list (child in another file), see `test/child_list_link_test.dart`.
<!-- SECTION:NOTES:END -->
