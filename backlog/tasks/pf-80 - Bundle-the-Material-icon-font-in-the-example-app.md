---
id: PF-80
title: Bundle the Material icon font in the example app
status: To Do
assignee: []
created_date: '2026-12-07 10:00'
labels: []
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Every icon in the example app (pagination, search, menus, the create button, job status) renders as an empty box: `prefab_flutter_example/pubspec.yaml` has no `flutter: uses-material-design: true`, so the MaterialIcons font is not bundled. Widget tests find icons by `IconData` and do not notice. Found by building the example for the web. Users of Prefab Flutter hit the same problem: neither `README.md` nor the getting-started part of `docs/user_guide/` says the app needs the setting.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `prefab_flutter_example/pubspec.yaml` declares `uses-material-design: true` and `flutter build web` bundles `MaterialIcons-Regular.otf`
- [ ] #2 The quick start in `README.md` and the setup section of the user guide list `uses-material-design: true` as a requirement
- [ ] #3 A check guards against regressions (e.g. a test that the example's pubspec has the setting, or CI asserting the font is in the web build)
<!-- AC:END -->
