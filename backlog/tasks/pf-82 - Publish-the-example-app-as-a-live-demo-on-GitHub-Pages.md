---
id: PF-82
title: Publish the example app as a live demo on GitHub Pages
status: In Progress
assignee: []
created_date: '2026-12-07 10:00'
labels: []
dependencies: [PF-80]
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Anyone should be able to try the generated user interfaces without installing Flutter. The example app already runs against the in-memory `MockBackendAdapter`, so a static web build is a complete demo. Deploy it to GitHub Pages (`https://stijnvanbael.github.io/prefab_flutter/`) on every push to `main`.

Notes:
- Build with `flutter build web --release --base-href /prefab_flutter/`; the default hash URL strategy keeps deep links working on Pages without a 404 fallback.
- Deploy with `actions/upload-pages-artifact` and `actions/deploy-pages` in a separate workflow (`.github/workflows/demo.yml`) with `pages: write` and `id-token: write` only on that job; the CI workflow keeps `contents: read`.
- The repository owner has to set Settings → Pages → Source to "GitHub Actions" once; agents cannot do this.
- The mock backend keeps data in memory: a reload resets it. Say so in the app.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A workflow builds the example for the web and deploys it to GitHub Pages on push to `main` and on manual dispatch
- [x] #2 Pull requests build the example for the web (no deploy), so a broken web build fails CI
- [x] #3 The demo opens on a landing that says the data is a mock and resets on reload, and links to the repository
- [x] #4 `README.md` and `prefab_flutter_example/README.md` link to the live demo; the developer guide documents the one-time Pages setting
- [ ] #5 The deployed demo is checked by hand on a phone and a desktop browser; findings become tasks
<!-- AC:END -->

<!-- SECTION:NOTES:BEGIN -->
Implemented: `.github/workflows/demo.yml` (build + deploy), a web build step in the CI example job, `LandingScreen` at `/` (the demo's initial route; `ExampleApp` keeps `/products` as default for tests), README and developer guide updates.
#5 is open: it needs the deployed site, which exists only after the owner sets Settings -> Pages -> Source to "GitHub Actions" and this is merged. The task stays In Progress until the manual phone and desktop check is done.
<!-- SECTION:NOTES:END -->
