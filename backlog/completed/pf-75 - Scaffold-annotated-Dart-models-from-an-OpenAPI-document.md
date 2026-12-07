---
id: PF-75
title: Scaffold annotated Dart models from an OpenAPI document
status: Done
assignee: []
created_date: '2026-11-20 12:00'
labels: []
milestone: m-2
dependencies:
  - PF-78
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A command that reads an OpenAPI document (file or URL) and writes annotated Dart models once, as decided in decision-3. Includes the example app and docs.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `dart run prefab_flutter_generator:scaffold <file-or-url>` reads an OpenAPI 3 document (JSON or YAML, a file or an http(s) URL) and writes one annotated Dart model per entity once, as decided in decision-3
- [x] #2 It derives the annotations of the decision-3 table that are derivable (`@Entity`, `@Create`, `@Update`, `@Delete`, `@Update(path:)`, `@Id`, `@Version`, `@Parent`, `@Field`, `readOnly`, `FormOptions(on:)`, `filterable`, `sortable`, validators, field widgets); everything else gets the defaults of `@Field()`
- [x] #3 An existing file is never overwritten unless `--force` is given; `--only`, `--out` and `--dry-run` work
- [x] #4 Tests cover the derivation and the command
- [x] #5 The example app uses the command (a document, the scaffolded models, a widget test) and the documentation describes it
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Implemented in `prefab_flutter_generator/lib/src/scaffold/` and `bin/scaffold.dart`; user guide page "Scaffolding models from an OpenAPI document". The command does not use `build_runner` and does not load the analyzer, so it starts quickly.

Example app: `openapi/suppliers.json`, the scaffolded `lib/suppliers/` and `test/scaffold_test.dart`, which also checks that the committed files are the command's output. The mock backend serves `/suppliers` and its nested contacts.

Decisions made on the way (vision principles 2 and 3: infer first, the developer owns the file):
- The generated `.prefab.dart` imports only the entity's own source file, so a field type must be declared there. Enums that are component schemas live in `enums.dart`, which each entity file re-exports.
- `@Field(readOnly: true)` is also written for a property that is in no request body, as the server sets it (PF-53). `Validator.required` is not written for `bool`.
- A `PUT`/`PATCH` named operation is derived, with a note that `PrefabBackend.operationMethod` must be set; both presets send `POST`.
- Path parameters are matched without their names (`/suppliers/{id}` and `/suppliers/{supplierId}/contacts`), as SpringDoc names them per path.

Not done:
- The derivation table of decision-3 is still not checked against the document of a real Prefab service (PF-78, which this task depended on). The command was developed against documents written from the documented Prefab conventions and against `openapi/suppliers.json`; schema names such as `ProductResponse` are used as they are. Open item in the known limitations.
- Objects, arrays and references are kept without `@Field`: PF-79.
- `--check` (drift report): PF-76. Prefab-side metadata (labels, searchable, groups): PF-77.
<!-- SECTION:NOTES:END -->
