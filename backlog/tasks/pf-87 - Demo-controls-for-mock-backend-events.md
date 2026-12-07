---
id: PF-87
title: Demo controls for mock backend events
status: To Do
assignee: []
created_date: '2026-12-07 10:00'
labels: []
dependencies: [PF-82]
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Several features only show when the server does something: live updates (PF-56) need another client to change data, catch-up (PF-74) needs a dropped stream, and an edit conflict (PF-53) needs a concurrent update. `MockBackendAdapter` already has `emitProductEvent`, `dropProductStreams` and `changeProductSilently`, but only tests call them. Add a small, clearly separate demo panel to the example app (not to the generated screens) to trigger these, so visitors of the live demo can see each feature.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A demo panel in the example app can: change a product as another user (live update), drop the streams, change a product silently (catch-up), and bump a product's version (edit conflict on the next save)
- [ ] #2 The panel is hand-written example code, kept apart from the generated screens, and can be hidden
- [ ] #3 A widget test covers each control; the example README describes how to try each feature with it
<!-- AC:END -->
