---
id: PF-78
title: Verify OpenAPI derivation against a real Prefab service
status: Done
assignee: []
created_date: '2026-11-20 12:00'
labels: []
milestone: m-2
dependencies:
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Run a real Prefab service (for example the Kafka example or the self-study backend), export its OpenAPI document and check each row of the derivation table in decision-3 against it. Correct the decision record and keep a throwaway prototype under a clearly marked directory. Completes acceptance criterion #2 of PF-58.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A real Prefab service is run and its OpenAPI document exported
- [x] #2 Each row of the derivation table in decision-3 is checked against it and corrected
- [x] #3 The prototype is kept under a clearly marked throwaway directory (`prototypes/pf-78-openapi-probe/`)
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Ran a small purpose-built Prefab service (not the Kafka showcase: the Confluent Maven repository is not reachable from the build environment, so only `core`, `annotation-processor`, `rest`, `openapi` and `postgres` were built) on a local PostgreSQL, and exported `/v3/api-docs`. Decision-3 now has a "Verified" column; the main corrections are: schemas are named `<Aggregate>Response`, every list is paged through a `pageable` object, `readOnly: true` is never written, response schemas have no `required`/`nullable`, `sort` has no `enum`, filters appear as `priceGreaterThanOrEqual`-style query parameters, and operations carry the aggregate name as `tag`. Running `scaffold` on the document showed defects, tracked in PF-89. Not covered: `@ViewOf` views, `@Streaming`, binary downloads, security schemes. No generator change, so no changelog fragment or example-app change.
<!-- SECTION:NOTES:END -->
