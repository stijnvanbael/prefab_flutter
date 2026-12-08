---
id: PF-79
title: 'Scaffold nested objects, arrays and references'
status: Done
assignee: []
created_date: '2026-12-07 12:00'
labels: []
milestone: m-2
dependencies:
  - PF-75
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The `scaffold` command (PF-75) keeps properties of type `object` and `array` in the model (`Map<String, dynamic>?`, `List<String>?`) without `@Field`, so the generated screens neither show nor edit them. Derive more from the document: an object schema as an embedded Dart class, arrays of strings or enums as a field the screens can show, and string ids of other entities (Prefab `Reference<T>`, PF-50) as references. Decide first which of the field widgets and displays the generator needs for them.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The field widgets and displays needed for lists, embedded objects and references are decided and written down (implementation notes)
- [x] #2 A `List<String>` and a `List` of an enum are edited in the create and edit screens (`FieldWidget.tags`, `multiSelect`, inferred from the type) and shown as chips in the detail screen and list tile
- [x] #3 `scaffold` writes arrays of strings and enums as such fields, objects with properties as embedded classes (inline or in `embedded.dart`), and arrays of anything else as display-only fields; `--check` accepts them
- [x] #4 `scaffold` notes the string properties that look like references to another entity
- [x] #5 The example app uses the new widgets and displays (scaffolded `Supplier`), with widget tests; user guide, README and changelog fragments are updated
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
**Decision (principle 2, infer first; principle 4, plain Flutter).**

- **Arrays of strings and enums**: two new `FieldWidget` values, `tags` (`PrefabTagsField`, chips of free text) and `multiSelect` (`PrefabMultiSelectField`, filter chips), both inferred from the type, so `@Field() final List<String>? tags;` is enough. The display is `PrefabChipList` for every `List` field (also `List<int>`), in the detail screen and in the list tile. An empty list is a value: a nullable field saves `null`, a non-nullable one an empty list; only `Validator.required` (scaffold: `minItems` of 1) asks for a value.
- **Objects**: `scaffold` writes an *embedded class* (new term in decision-2): `@JsonSerializable()`, plain fields, a `toString()` that joins the values. The screens show it through that `toString()`, so no new display is needed. It is `@Field(on: {Place.detail})`, so the forms leave it out and the edit screen keeps the stored value. Free-form objects (no `properties`) and arrays of arrays stay without `@Field`.
- **References**: the document does not say that a string is an id (decision-3: a `Reference<T>` is a plain `string`). The generator has no relation support yet, so `scaffold` only notes the probable references (property named like an entity, with or without `Id`); the field stays a plain `String`.
- Not done, as new tasks: editing embedded objects, lists of objects and lists of numbers in the forms (**PF-90**); a picker and link for reference fields (**PF-91**, M3 relations).
- Scaffold details: a component schema that is also an entity gets the class name `<Name>Value`; `readOnly: true` (or no request body) puts `readOnly: true` on the field, so a server-set object is never sent back. Fields in a parameters class are a form only: lists of strings and enums become chips there, objects have no `@Field`.
- `PrefabTagsField` and `PrefabMultiSelectField` follow a new `initialValue` of the parent (the edit screen refills the form after a conflict).
- Generated forms with a `List<String>` field that was kept out of the form by hand before this change now get the chips widget unless `on:` leaves out `Place.form`.
<!-- SECTION:NOTES:END -->
