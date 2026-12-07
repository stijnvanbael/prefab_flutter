---
id: PF-86
title: Use the width of desktop and web screens
status: To Do
assignee: []
created_date: '2026-12-07 10:00'
labels: []
milestone: m-3
dependencies: [PF-83]
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
On a 1280-pixel window the generated screens look like a stretched phone app: list items span the full width with the trailing value at the far right, the filter bar wraps and centers awkwardly, and forms and detail screens run edge to edge. M3 asks for a responsive layout for tablet, desktop and web. Add breakpoints (via `PrefabTheme`): a maximum content width for detail screens and forms, a table layout for lists on wide screens (columns from the list place fields, sortable headers), and a master-detail layout where the detail opens beside the list.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Breakpoints and the maximum content width are set through `PrefabTheme`, with sensible defaults
- [ ] #2 On wide screens the list shows a table with one column per list field and sortable column headers; on phones it stays a list
- [ ] #3 On wide screens, selecting an item shows its detail next to the list; the URL still changes so deep links work
- [ ] #4 Example widget tests cover phone, tablet and desktop widths; the runtime widgets and generated files pages of the user guide are updated
<!-- AC:END -->
