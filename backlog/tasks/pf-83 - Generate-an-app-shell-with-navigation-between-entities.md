---
id: PF-83
title: Generate an app shell with navigation between top-level entities
status: To Do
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
- [ ] #1 A generated shell route lists every top-level entity as a destination; nested entities are not destinations
- [ ] #2 Phone width shows a bottom navigation bar, tablet and desktop widths a navigation rail
- [ ] #3 An annotation parameter sets a destination's icon and order and can leave an entity out; the defaults need no configuration
- [ ] #4 Hand-written routes can be added as destinations, and an app can use the generated routes without the shell
- [ ] #5 The example app uses the shell; widget tests cover phone and desktop widths; the user guide (routes, generated files) is updated
<!-- AC:END -->
