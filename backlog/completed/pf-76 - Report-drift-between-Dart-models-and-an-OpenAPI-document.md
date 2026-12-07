---
id: PF-76
title: Report drift between Dart models and an OpenAPI document
status: Done
assignee: []
created_date: '2026-11-20 12:00'
labels: []
milestone: m-2
dependencies:
  - PF-75
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A `--check` mode of the scaffolding command that lists fields, operations and parameters that differ between the annotated models and the document, without writing files.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `dart run prefab_flutter_generator:scaffold <file-or-url> --out <models> --check` lists the entities, fields, operations and parameters that differ between the annotated models and the document, writes no file, and exits with 1 when they differ and 0 when they match
- [x] #2 What the developer owns (labels, widgets, validators, `on:` places, names of their own classes and enums, `@JsonKey` names) is not reported as drift; `--only` limits the check
- [x] #3 Tests cover the comparison and the command
- [x] #4 The example app uses the check (a test against the committed models and a drifted copy of the document) and the documentation describes it
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Implemented in `prefab_flutter_generator/lib/src/scaffold/check.dart` (`readModelSources`, `checkDrift`, `DriftReport`) and the `--check` option of `command.dart`; user guide section "Checking for drift" in `docs/user_guide/scaffolding.md`.

Decisions (vision principles 2 and 3: the developer owns the model, the document is the reference):
- The models are read as unresolved syntax (`parseString`), so `--check` needs neither `build_runner` nor compiling the models. `check.dart` is a deferred import, so `scaffold` without `--check` still does not load the analyzer.
- The models folder is `--out` (default `lib/models`), the same folder the command writes to.
- Only what the document can know is compared: entity path/paging/parent, `@Create`/`@Update`/`@Delete`/`@Streaming`, named operations, and fields and parameters (name by JSON name, type, nullability). Types of objects, arrays and enums are compared loosely, since the developer replaces them with their own classes and enums (PF-79 will derive them).
- `--check` combined with `--force` or `--dry-run` is an argument error (exit code 64).

Not done: validators, `readOnly`, `filterable`/`sortable` and `FormOptions(on:)` are not compared (they are UI choices the developer edits). Like PF-75, the check is not verified against the document of a real Prefab service (PF-78).
<!-- SECTION:NOTES:END -->
