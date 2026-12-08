---
id: PF-92
title: Check the deployed live demo on a phone and a desktop browser
status: To Do
assignee: []
created_date: '2026-12-08 15:00'
labels: []
dependencies: [PF-82]
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The demo from PF-82 is only deployed once the repository owner has set Settings -> Pages -> Source to "GitHub Actions" (the Demo workflow already succeeds on `main`). Open `https://stijnvanbael.github.io/prefab_flutter/` on a real phone and a desktop browser, click through the landing, the products list, a create form and a deep link opened in a fresh tab, and turn every finding into a task. A local web build served under `/prefab_flutter/` was already checked in a headless browser at 390x844 and 1280x800 without console errors; it is not a substitute for the deployed site and a real device.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The Pages source is set to "GitHub Actions" and the demo URL opens
- [ ] #2 The demo is checked on a phone and on a desktop browser (landing, list, create form, deep link in a fresh tab)
- [ ] #3 Findings are recorded as tasks
<!-- AC:END -->
