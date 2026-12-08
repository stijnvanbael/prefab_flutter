[← User guide](../user_guide.md)

# Scaffolding models from an OpenAPI document

If your backend publishes an OpenAPI 3 document (a Prefab service does, through
SpringDoc at `/v3/api-docs`), you do not have to write the annotated models
from scratch. The `scaffold` command reads the document and writes the Dart
models **once**, with `@Entity`, `@Field`, `@Id`, `@Parent`, `@Create`,
`@Update`, `@Delete` and validators already filled in
([decision-3](../../backlog/decisions/decision-3%20-%20OpenAPI-model-scaffolding.md)).
From then on the files are yours: edit labels, widgets and validators freely.
The command is not a build step and never overwrites a file that exists.

```bash
dart run prefab_flutter_generator:scaffold http://localhost:8080/v3/api-docs
dart run prefab_flutter_generator:scaffold openapi.yaml --out lib/models --only Product,Order
dart run build_runner build
```

Run it in the root of your package. The scaffolded models use
`json_serializable` (`@JsonSerializable()`, `part '<name>.g.dart'`), so your
app needs `json_annotation` and, as a dev dependency, `json_serializable`
(see the [quick start](../../README.md#quick-start)).

| Option | Meaning |
|---|---|
| `<file-or-url>` | The document, JSON or YAML, a file or an `http(s)` URL. OpenAPI 3 only (not Swagger 2); only local `$ref`s are followed |
| `--out <dir>` | Where to write the models (default `lib/models`) |
| `--only <names>` | Only these entities (comma separated class names, path segments or collection paths) and their parents |
| `--dry-run` | Print the files that would be written, write nothing |
| `--force` | Overwrite files that exist (your edits are lost) |
| `--check` | Write nothing: report where the models in `--out` differ from the document ([below](#checking-for-drift)) |

The command prints a `note:` for everything it skipped or could not derive
(see below). Existing files are reported as `kept`.

## What is derived

An **entity** is a collection path with its item path: `/products` and
`/products/{id}`. The class is named after the schema of the item response
(`Product`), or after the singular of the path segment when the schema has no
name. Documents of Prefab services name the schema `ProductResponse`; the
suffix is not removed yet (see [known limitations](known-limitations.md)).

| Written | From the document |
|---|---|
| `@Entity(path:)` | The last segment of the collection path, only when it differs from the default (the kebab-case plural of the class name) |
| `@Entity(paged: false)` | A list that answers a plain array. A page object (`content`, as Spring's `PagedModel`) is the default |
| `@Create`, `@Update`, `@Delete` | `POST` on the collection, `PUT` or `PATCH` on the item, `DELETE` on the item |
| `@Update(path:, parameters:)` | A `POST`, `PUT` or `PATCH` on `/{collection}/{id}/<name>`. A request body with properties becomes a parameters class `<Entity><Name>Parameters` in the same file (a `PUT`/`PATCH` operation also needs `PrefabBackend.operationMethod`; the command notes it) |
| `@Streaming` | A `GET /{collection}/stream` that answers `text/event-stream` |
| `@Id` | The `{id}` path parameter: a property of that name gets `@Id()` (a property called `id` needs none). The Dart type (`int` or `String`) comes from the parameter |
| `@Version` | An integer property named `version` |
| `@Parent(Entity)` | A nested path (`/posts/{postId}/comments`) whose parent has an item path. The field is named after the path parameter |
| `@Field` and the Dart type | Each property: `integer` is `int`, `number` is `double`, `boolean` is `bool`, `string` with `format: date` or `date-time` is `DateTime`, other strings are `String`. `$ref`, `allOf` and the nullable spellings of OpenAPI 3.0 (`nullable`) and 3.1 (`type: [x, 'null']`) are resolved |
| Optional or required | A property in `required` is a `required` constructor parameter with a non-null type, every other one is nullable |
| `@Field(readOnly: true)` | `readOnly: true`, or a property that is in none of the request bodies (set by the server) |
| `FormOptions(on: {FormMode.create})` | A property in the create request body but not in the update request body (and the other way round for `update`) |
| `Validator.required` | A property that is `required` in the request body (not for `bool`) |
| `Validator.min`, `max`, `positive`, `nonNegative` | `minimum`, `maximum`; a minimum of 0 is `nonNegative`, an exclusive minimum of 0 is `positive` |
| `Validator.minLength`, `maxLength`, `pattern`, `email`, `url` | `minLength`, `maxLength`, `pattern`, `format: email`, `format: uri` |
| `FieldWidget.multilineText`, `password` | `maxLength` above 255 or `format: textarea`; `format: password` |
| `@Field(on: {Place.detail, Place.form})` on a `List<String>` | An `array` of strings. The form edits it as chips (`tags`, see [Lists](field-widgets.md#lists)); `minItems` of at least 1 adds `Validator.required` |
| `@Field(on: {Place.detail, Place.form})` on a `List<Enum>` | An `array` of an enum (inline or component): the enum is written like any other, the form shows filter chips (`multiSelect`) |
| `@Field(on: {Place.detail})` on a class | An `object` with `properties` becomes a class without `@Entity`: `<Entity><Property>` in the entity file for an inline schema, or the schema name in `embedded.dart` for a component schema (every entity file that uses one imports it). It has `@JsonSerializable()`, `final` fields without `@Field`, a `const` constructor and a `toString()` that joins the values, which is what the detail screen shows. Nested objects, arrays and enums are mapped the same way; a schema that refers to itself is one class. A component schema that is also an entity (`Category`) gets the class name `CategoryValue` |
| `@Field(on: {Place.detail})` on a `List<int>`, `List<Class>`, ... | An `array` of anything else is shown as chips and kept when a form saves the entity (not edited: PF-90) |
| `readOnly: true` on those | The property is in no request body (or `readOnly: true`): it is never sent |
| Dart `enum` | A string property with `enum`. The Dart names are camelCase, with `@JsonValue('ON_HOLD')` where they differ from the JSON value. An inline enum is declared in the entity file as `<Entity><Property>`; an enum that is a component schema goes to `enums.dart`, which every entity file re-exports (the generated `.prefab.dart` imports only the entity file) |
| `@JsonKey(name:)` | A property name that is not a Dart identifier in camelCase (`payment_terms_days` becomes `paymentTermsDays`) |
| `@Field(filterable: true)` | A `String`, `bool`, `DateTime` or enum property that is also a query parameter of the list operation (`status`, or `releasedOnFrom` / `releasedOnTo` for dates) |
| `@Field(sortable: true)` | A property named in the `enum` of the `sort` parameter (`name,asc`) |
| Doc comments | `description` of the schema and of the properties |

## What is not derived

Labels, `searchable`, the `on:` places, the item title field, `displayBuilder`
and `builder` are not in an OpenAPI document; the defaults of `@Field()` apply.
Add them to the scaffolded file by hand.

An `object` without `properties` (free-form), an array without `items`
and an array of arrays are kept in the model so the JSON round-trips
(`Map<String, dynamic>?`, `List<Object>?`, `List<List<String>>?`), but they have
**no `@Field`**: the generated screens do not show or edit them. Write a widget
for them as in [Field widgets](field-widgets.md#custom-widgets-for-one-field).

An embedded object, a list of objects and a list of numbers get `@Field(on:
{Place.detail})`: the detail screen shows them, the forms do not edit them (the
edit screen keeps what the server sent; planned in PF-90). A note names each
one.

**References.** A Prefab `Reference<T>` is a plain `string` in the document;
the target is not in it. A string property that is named after an entity of
the document (`category`, `categoryId`) stays a normal `String` field and
`scaffold` adds a note that it looks like a reference. A picker for it is
planned in PF-91.

A path the command cannot map to an entity (a path with parameters but no
parent collection, two paths that produce the same class name, a collection
without any schema) is skipped, with a note.

## Checking for drift

The backend keeps changing after the models are scaffolded. `--check` compares
the annotated models in `--out` with the document and lists the differences,
without writing a file. Run it in CI, or after the backend changed:

```bash
dart run prefab_flutter_generator:scaffold http://localhost:8080/v3/api-docs --out lib/models --check
```

```text
Product
  - property sku (String?) is in the document, but not in the model
  - price: the document says double, the model says String
  - the model has @Delete, but the document has no delete (DELETE on the item path)
  - operation discount, parameters ProductDiscountParameters: property reason (String?) is in the document, but not in the model
Review: is in the document (/products/{productId}/reviews) but has no model
4 differences between the models and the document.
```

The exit code is `0` when the models match and `1` when they differ (`64` for
wrong arguments), so a CI step fails on drift. The document is the reference.
The check reports:

| Difference | Example |
|---|---|
| An entity on one side only | A path with no model, or a model (`@Entity`) that is not in the document. Entities are matched by class name, then by path, so a renamed class is found. With `--only`, models outside the selection are not reported |
| Entity | `@Entity(path:)` and `paged:`, the `@Parent`, `@Create`, `@Update`, `@Delete` and `@Streaming` that the document does or does not support |
| Fields | A property that is not a field of the model, a field that is not a property, a different type, a nullable property whose field is not nullable (or the other way round). Fields are matched by their JSON name (`@JsonKey(name:)` or `fieldRename:`), and a field with `includeFromJson: false` and `includeToJson: false` is ignored |
| Operations | A named operation (`@Update(path:)`) that is missing on one side |
| Parameters | The fields of the parameters class of a named operation, compared like the fields of an entity; a request body without a parameters class, or the other way round |

What is yours to change is not drift: labels, widgets, validators, `searchable`,
the `on:` places, `readOnly`, and the names of your own classes and enums. The
type of an `object` or `array` property, and of an enum, may be your own class
or enum; a `num` field matches `int` and `double`. The check reads the model
files as source (`.g.dart` and `.prefab.dart` files are skipped) and does not
need `build_runner`.

## Example

`prefab_flutter_example/openapi/suppliers.json` is a small document in the style
SpringDoc writes. `prefab_flutter_example/lib/suppliers/` holds what the
command wrote from it, unchanged (an `Address` object in `embedded.dart`, a
`tags` array, a `channels` array of an enum, an inline `audit` object):

```bash
cd prefab_flutter_example
dart run prefab_flutter_generator:scaffold openapi/suppliers.json --out lib/suppliers
```

A test (`test/scaffold_test.dart`) checks that the committed files are the
command's output and drives the generated screens of the `Supplier` entity, its
nested `Contact` entity and its `block` operation. A second test
(`test/scaffold_check_test.dart`) runs `--check` on them: they match the document,
and a copy of the document with a new property and without `DELETE` is reported.
