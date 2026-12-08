---
id: PF-89
title: Fix scaffold defects found on a real Prefab document
status: To Do
assignee: []
created_date: '2026-12-08 13:00'
labels: []
milestone: m-2
dependencies:
  - PF-78
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
PF-78 ran `scaffold` on the document of a real Prefab service (`prototypes/pf-78-openapi-probe/openapi.json`, expected output to be compared with `scaffold-output/`). Fix what it showed: strip the `Response` suffix from class names (`ProductResponse` is `Product`, also for `--check`); do not treat `/<collection>/<field>/autocomplete` as an entity; for a nested entity do not write the parent twice (the path parameter `productId` and the read-only response property `product`); derive filters from query parameters named `<field><Operator>` (`priceGreaterThanOrEqual`) and from `query`; read the page parameters from the `pageable` object; do not expect an `enum` on `sort` (`sortable` cannot be derived). Add the real document as a fixture and a test per defect.
<!-- SECTION:DESCRIPTION:END -->
