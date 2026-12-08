# prefab_flutter

> Part of [Prefab Flutter](https://github.com/stijnvanbael/prefab_flutter/blob/main/README.md). See the [user guide](https://github.com/stijnvanbael/prefab_flutter/blob/main/docs/user_guide.md) for the full reference.
> pub.dev badge: added once the package is published (not yet on pub.dev).

Annotations for the `prefab_flutter` code generator.

Apply these annotations to your Dart entity classes and run `build_runner` to generate list screens, detail screens, form screens, Riverpod providers, Dio API clients, and GoRouter routes.

## Annotations

| Annotation | Description |
|---|---|
| `@Entity` | Marks a class as a prefab entity and drives all code generation |
| `@Create` | Generates the create screen, route, list-screen create button and `create()` methods |
| `@Update` | Generates the edit screen and route, an **Edit** action on the detail screen and `update()` methods. With `path:` it declares a named operation (`POST {path}/{id}/send`) as a button or a parameter form instead |
| `@Delete` | Adds a **Delete** action backed by a confirmation dialog |
| `@Field` | Marks a field for inclusion in generated form and detail screens |
| `@Parent(Type)` | Marks a field as a reference to the parent entity `Type` (nested resource) |
| `@Id` | Marks the entity's identifier field (defaults to a field named `id`) |
| `@EntityAction(Type, label:)` | Adds a hand-written function as an action (detail AppBar, list AppBar or list item menu); see the user guide page "Actions" |
| `@Promoted` | Replaces one generated artifact with hand-written code |

## Enums

| Enum | Values |
|---|---|
| `Place` | `detail`, `list`, `item` (where an `@EntityAction` appears) |
| `Validator` | `required`, `email`, `url`, `positive`, `nonNegative`, `min(n)`, `max(n)`, `minLength(n)`, `maxLength(n)`, `pattern(regex)` |
| `FieldWidget` | `auto`, `multilineText`, `password`, `datePicker`, `timePicker`, `dateTimePicker`, `dropdown`, `toggle`, `tags`, `multiSelect` |

## Usage

Add to your app's `pubspec.yaml`:

```yaml
dependencies:
  prefab_flutter: ^0.1.0

dev_dependencies:
  build_runner: ^2.4.0
  prefab_flutter_generator: ^0.1.0
```

Annotate your entity class:

```dart
import 'package:prefab_flutter/prefab_flutter.dart';

@Entity(title: 'Product', path: 'products')
@Create()
@Update()
@Delete()
class Product {
  final int? id;

  @Field(label: 'Name', form: FormOptions(validators: [Validator.required]))
  final String name;

  @Field(label: 'Price', form: FormOptions(validators: [Validator.positive]))
  final double price;

  Product({this.id, required this.name, required this.price});
}
```

Run the generator:

```bash
dart run build_runner build
```

## Related packages

| Package | Description |
|---|---|
| [`prefab_flutter_generator`](https://pub.dev/packages/prefab_flutter_generator) | `build_runner` code generator |
| [`prefab_flutter_widgets`](https://pub.dev/packages/prefab_flutter_widgets) | Runtime Flutter widgets used by generated code |
