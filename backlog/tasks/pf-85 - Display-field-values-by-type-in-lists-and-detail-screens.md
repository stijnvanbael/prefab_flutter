---
id: PF-85
title: Display field values by type in lists and detail screens
status: To Do
assignee: []
created_date: '2026-12-07 10:00'
labels: []
milestone: m-3
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Lists and detail screens show values with `toString()`: a bool shows as "true"/"false", an enum as its Dart name ("electronics"), a price as "49.9" and "199", a date in ISO form. Display each field by its type: a bool as an icon or Yes/No, an enum by a label (inferred from the name, overridable), numbers and dates in the current locale through `intl`, with a `@Field` parameter for a number format (e.g. fixed decimals). Money and quantities with units (M3 field types) build on this.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Bool, enum, int, double, DateTime and Duration fields have a type-specific display in list items and detail screens
- [ ] #2 Number and date formats follow the app locale; a `@Field` parameter sets decimals or a format pattern
- [ ] #3 Enum labels are inferred from the value name ("inStock" → "In stock") and can be overridden
- [ ] #4 Snapshot and example widget tests cover each type; the field widgets page of the user guide is updated
<!-- AC:END -->
