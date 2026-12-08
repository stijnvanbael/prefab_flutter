---
id: decision-3
title: Scaffold annotated models from a Prefab OpenAPI document
date: '2026-11-20'
status: proposed
---

## Context

PF-58 asks whether annotated Dart models can be derived from the OpenAPI
document of a Prefab service. The first version of the table below was derived
from Prefab's documented REST conventions (`backlog/docs/feature-guides.md`
7.1, 7.17, 7.18). PF-78 checked it against the document of a running Prefab
service: a small service (`Category`, `Product` with validators, an enum, a date,
filters and an extra `@Update`, and `Review` nested under a product) on Prefab
`main` (Spring Boot 4, SpringDoc, OpenAPI 3.1, PostgreSQL), exported from
`/v3/api-docs`. The service, the document and the output of `scaffold` are kept
in `prototypes/pf-78-openapi-probe/` (throwaway). Not run: the Kafka showcase
(the Confluent repository is not reachable from the build environment), views
(`@ViewOf`), `@Streaming` and binary downloads.

## What can be derived

"Verified" is what the real document showed. Names in brackets are what the
document contains literally.

| Annotation / parameter | Derivable | Verified against a real document |
|---|---|---|
| `@Entity(path)` | yes | **Yes.** Collection path (`/products`). A nested collection is `/products/{productId}/reviews` |
| `@Entity(title)` | yes | **Corrected.** The schema is named `<Aggregate>Response` (`ProductResponse`), not the aggregate. Strip the `Response` suffix. The `tags` of every operation hold the plain aggregate name (`Product`) |
| `@Entity(paged)` | yes | **Corrected.** Every `GET` list is paged: a `pageable` query parameter (`$ref` to `Pageable`: `page`, `size`, `sort`) and a `PagedModel<Name>Response` answer (`content`, `page`). Plain arrays do not occur. `/<field>/autocomplete` is not a list of entities, see below |
| `@Create`, `@Update`, `@Delete` | yes | **Yes.** `POST /products`, `PUT /products/{id}`, `DELETE /products/{id}`. The default `@Update` is the `PUT` on the item. `operationId` is the method name, with `_1`, `_2` for duplicates (`getList_1`): do not use it |
| `@Update(path:)` (PF-54) | yes | **Yes, and always `PUT`.** `PUT /products/{id}/price`. The request body schema is `<Aggregate><Method>Request` (`ProductRepriceRequest`) |
| `@Id` | partly | **Yes.** `{id}` path parameter, `type: string` with no `format` (a `Reference`) |
| `@Version` | partly | **Partly.** `version` (`integer`, `int64`) is in the response schema only, never in a request |
| `@Field` and Dart type | yes | **Yes.** `integer` (`int32`/`int64`), `number` (also `BigDecimal`: no `format`), `boolean`, `string` + `format: date`, enum as `enum`. A `Reference<T>` is a plain `string` (the target is not in the document). A `Product.status` enum is inline, not a component |
| Nullable / required | yes | **Corrected.** `required` exists in request schemas only and lists properties with `@NotNull`/`@NotBlank` (not `@Min`, not primitives). Response schemas have no `required` and no `nullable`: every response property is optional. SpringDoc does not write `nullable` |
| `readOnly` | yes | **Corrected.** `readOnly: true` is never written. A property that is in the response but in no request body (`active`, `version`) is the only signal |
| Create vs. update shapes (PF-53) | yes | **Yes.** Separate schemas: `Create<Aggregate>Request` and `<Aggregate><Method>Request` |
| `FormOptions(on:)` | yes | **Yes.** Fields in only one request schema |
| `@Parent` | yes | **Yes, with a duplicate.** Nested path with the parent id as `{productId}`. The parent reference is **not** in the create request body (it comes from the path) but is a property of the response (`product`) |
| `@Filter` (PF-55) | likely | **Corrected.** Filters are query parameters on the list operation, named by the filter's `parameter` or by the field plus the operator (`brand`, `category`, `priceGreaterThanOrEqual`, `priceLessThanOrEqual`, `query` for `FULL_TEXT`). All are listed as `required: true` (a SpringDoc quirk) |
| `sortable` | partly | **No.** `sort` is a property of the `Pageable` schema, an array of free strings, with no `enum` |
| validators | partly | **Yes.** `@Size` is `maxLength` with `minLength: 0`, `@Min`/`@Max` are `minimum`/`maximum`, `@Positive` is `exclusiveMinimum: 0`, `@Email` is `format: email` (plus the default `maxLength: 255`). A `Reference` gets `maxLength: 255` |
| `FieldWidget` | partly | **Yes.** Enum, date, boolean as listed. `@Text` is not visible (a plain `string` without `maxLength`) |
| `searchable` | no | **Confirmed.** `query` filters only exist when the aggregate declares `FULL_TEXT` |
| `label`, `on:` places, item title field | no | **Confirmed.** Not in the document |
| `displayBuilder`, `builder` | no | **Confirmed.** Hand-written code |
| Aggregate grouping | no | **Corrected: yes.** Every operation has one `tag`: the aggregate name. No extension is needed for grouping |
| Autocomplete | | New: `GET /<collection>/<field>/autocomplete?query=&page=&limit=` answers a list of strings. It is not an entity |

## Missing in the document (candidates for the Prefab side)

- Which operations belong to one entity: the `tags` hold the aggregate name,
  but `x-prefab-aggregate` still gives a stable link between the aggregate and
  its `<Name>Response` schema (see decision-4).
- Searchable fields, default sort and the title field.
- Human-readable labels (`title` on properties).
- Internal (`Exposure.INTERNAL`) aggregates and `@ViewOf` views appear as
  plain read endpoints; views have no link to their aggregate.

## Options

**A. One-off scaffolding command** that writes `.dart` models once. The
developer owns the file afterwards.

**B. Build step** that regenerates models on every build.

## Decision (proposed)

**A, scaffold once**, plus an optional `--check` mode that reports drift
between the Dart models and the document without writing. Vision principles
3 (promotion: the developer takes over) and 4 (plain readable code) favour a
file that the developer edits; a build step would overwrite labels, widgets and
validators that cannot be derived. Everything not derivable gets the defaults
of `@Field()`.

## Consequences

- Follow-up: PF-78 (verify against a real document), PF-75 (scaffolding
  command), PF-76 (drift check), PF-77 (Prefab-side metadata, proposed in
  decision-4).
- PF-75 implements option A as `dart run prefab_flutter_generator:scaffold`
  (user guide: "Scaffolding models from an OpenAPI document"). It derives
  what the table lists. PF-79 added arrays of strings and enums (edited as
  chips), objects with properties (embedded classes, shown in the detail
  screen) and a note for probable `Reference<T>` strings; free-form objects
  and nested arrays stay without `@Field`. Editing embedded objects is PF-90,
  reference pickers are PF-91.
- PF-76 implements the `--check` mode (`scaffold <document> --out <models>
  --check`): it reads the models as syntax, compares entities, fields,
  operations and parameters with what the document derives, writes nothing and
  exits with 1 on drift.
- PF-78 verified the table against a real document (acceptance criterion #2 of
  PF-58). Running `scaffold` on it showed defects, fixed by PF-89: class names
  keep the `Response` suffix, `/<collection>/<field>/autocomplete` becomes an
  entity, a nested entity gets the parent twice (`productId` and the
  read-only `product`), list filters other than equality are lost
  (`priceGreaterThanOrEqual`, `query`), and `sortable` can never be derived.
