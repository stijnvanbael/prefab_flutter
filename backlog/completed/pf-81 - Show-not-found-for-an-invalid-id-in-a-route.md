---
id: PF-81
title: Show not-found for an invalid id in a route instead of crashing
status: Done
assignee: []
created_date: '2026-12-07 10:00'
labels: []
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Generated routes parse the id path parameter with `int.parse` (`routes_generator.dart`, `nested_resources_feature.dart`), so a URL like `/products/new` or `/products/abc` throws a `FormatException` and shows a grey error screen in release builds. On the web anyone can type such a URL. The route should show the same not-found state as an unknown numeric id (PF-51). Found by building the example for the web.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A non-parseable id in any generated route (top-level and nested, every depth) shows the not-found state instead of throwing
- [x] #2 Applies to every id type the generator supports (int, String, other parseable types)
- [x] #3 Generator snapshot or unit test covers the generated parsing; an example-app widget test opens `/products/abc` and `/products/2/reviews/abc`
- [x] #4 The routes page of the user guide describes the behaviour
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Generated builders check `int.tryParse` of every int path parameter (own id and ancestors, every depth) and return `PrefabNotFoundScreen` (new runtime widget using `PrefabTheme.notFoundBuilder`). Only `int` and `String` ids are supported by the generator; `String` always parses. Covered by regenerated snapshots and `prefab_flutter_example/test/invalid_route_id_test.dart`.
<!-- SECTION:NOTES:END -->
