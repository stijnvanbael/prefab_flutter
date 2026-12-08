---
id: decision-4
title: Vendor extensions for entity metadata in the Prefab OpenAPI document
date: '2026-12-08'
status: proposed
---

## Context

decision-3 lists what `scaffold` cannot derive from a Prefab OpenAPI document
(PF-75): which operations belong to one entity, searchable fields, the default
sort and title field, labels, and the link from a view to its aggregate. The
model is the app (vision principle 1), so the model should not have to repeat
what the backend already knows. This record is the proposal for the Prefab side
(`stijnvanbael/prefab`), written so it can be copied into a Prefab issue.
The table in decision-3 was verified against a real document (PF-78). It
shows that every operation already carries the aggregate name as its `tag`, so
`x-prefab-aggregate` mainly links the aggregate to its `<Name>Response` schema
and marks internal ones; the other extensions are still not in the document.

## Proposal

Prefab adds OpenAPI [specification extensions](https://spec.openapis.org/oas/v3.1.0#specification-extensions)
(`x-` keys) to what SpringDoc already produces. All are optional; a document
without them stays valid and `scaffold` keeps today's behaviour (principle 7).

| Extension | On | Value | Lets `scaffold` write |
|---|---|---|---|
| `x-prefab-aggregate` | each operation of a collection; also on the schema | The aggregate's schema name (`Product`) | The grouping of operations into one entity, instead of guessing from paths |
| `x-prefab-kind` | the schema | `aggregate`, `view` or `internal` | A view as a read-only entity; the `Exposure.INTERNAL` ones are skipped |
| `x-prefab-view-of` | the schema of a view | The aggregate's schema name | The link from a mirrored view to its entity |
| `x-prefab-searchable` | a property | `true` | `@Field(searchable: true)` |
| `x-prefab-sortable` | a property | `true` | `@Field(sortable: true)` |
| `x-prefab-default-sort` | the schema | `name,asc` (the Spring `sort` syntax) | The default sort of the list screen |
| `x-prefab-title-field` | the schema | A property name | The property used as the item title |
| `title` (standard) | a property | Human-readable label | `@Field(label:)` |

Names follow the vocabulary of decision-2 where one exists (`aggregate`,
`view`, `searchable`, `sortable`, `label`); Prefab's own term "aggregate" is
kept because the extension lives on the Prefab side.

## Consequences

- The Prefab issue is https://github.com/stijnvanbael/prefab/issues/376.
- PF-88 teaches `scaffold` (and its `--check` mode) to read the extensions
  once Prefab publishes them.
- Nothing in the generator changes until then; the user guide documents what
  the code does today.
