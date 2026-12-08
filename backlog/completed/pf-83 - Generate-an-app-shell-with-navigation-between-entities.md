---
id: PF-83
title: Generate an app shell with navigation between top-level entities
status: Done
assignee: []
created_date: '2026-12-07 10:00'
labels: []
milestone: m-3
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Generated screens have no navigation between top-level entities: in the example app, Reports is reachable only by typing `/reports`. M3 scope asks for an app shell (navigation menu or rail). Generate a shell route that wraps the top-level list routes with a navigation bar on phones and a navigation rail or drawer on wider screens, with one destination per top-level entity (title and an icon). Hand-written screens (`@EntityScreen`) and promoted routes must be able to join or leave it. The demo (PF-82) needs it so visitors find every feature.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A generated shell route lists every top-level entity as a destination; nested entities are not destinations
- [x] #2 Phone width shows a bottom navigation bar, tablet and desktop widths a navigation rail
- [x] #3 An annotation parameter sets a destination's icon and order and can leave an entity out; the defaults need no configuration
- [x] #4 Hand-written routes can be added as destinations, and an app can use the generated routes without the shell
- [x] #5 The example app uses the shell; widget tests cover phone and desktop widths; the user guide (routes, generated files) is updated
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Generated per source file: `$<file>Destinations` (`List<PrefabDestination>`), a new promotable artifact kind `destinations` from the `navigation` feature. The shell itself is runtime code in `prefab_flutter_widgets` (`prefabShellRoute`, `PrefabShell`, `PrefabDestination`), because the generator sees one source file at a time and cannot list the entities of the whole app. The app passes the destinations and routes of all its files to `prefabShellRoute`. Choosing this over a generated shell route keeps the shell independent of how routes are generated or promoted (principles 3 and 4).
- `@Destination(icon:, label:, order:, enabled:)` is a new annotation (term added to decision-2). `enabled: false` is a parameter of its own, not `on:`, because it says whether the entity is in the shell at all and not where it appears inside a screen (naming rule 4 was clarified).
- Default label is the entity `title` (the list screen's title), default icon `Icons.folder_outlined`; the entity order is the order of the list the app builds, then `order`. The shell shows no navigation on locations that match no destination and with fewer than two destinations.
- `prefab_flutter_widgets` now depends on `go_router` (generated code already needed it in the app).
- The example uses the shell with the hand-written `aboutDestination`; `@Destination(enabled: false)` has no entity in the example (every top-level entity belongs in the demo's menu) and is covered by `prefab_flutter_generator/test/navigation_feature_test.dart`. The scaffolded `Supplier` is left unannotated on purpose (its test requires the files to be the scaffold output).
- Follow-up in PF-86 (depends on this task): master-detail layout on wide screens.
<!-- SECTION:NOTES:END -->
