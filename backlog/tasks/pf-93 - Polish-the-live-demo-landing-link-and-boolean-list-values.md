---
id: PF-93
title: 'Polish the live demo: clickable source link and boolean list values'
status: To Do
assignee: []
created_date: '2026-12-08 15:00'
labels: []
dependencies: [PF-82]
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Findings from the web build of PF-82: (1) the landing screen shows the repository URL as plain text, so it cannot be tapped or clicked; make it a link (this needs a way to open URLs, e.g. `url_launcher`, in the example only). (2) The generated list shows an `In Stock` boolean as the bare text `true` / `false` next to the row, without a label or icon, which is unclear on the demo; decide whether the generated list item should render booleans as a check/cross icon or labelled value (generator feature, see `docs/developer_guide.md` "Adding a feature").
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The landing screen's source link opens the repository
- [ ] #2 Boolean fields in generated list items are readable without knowing the field name, or the decision not to change is recorded
- [ ] #3 Example widget tests cover both
<!-- AC:END -->
