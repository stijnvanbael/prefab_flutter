# prefab_flutter_generator

> Part of [Prefab Flutter](https://github.com/stijnvanbael/prefab_flutter/blob/main/README.md). See the [user guide](https://github.com/stijnvanbael/prefab_flutter/blob/main/docs/user_guide.md) for the full reference and the [developer guide](https://github.com/stijnvanbael/prefab_flutter/blob/main/docs/developer_guide.md) for contributing.
> pub.dev badge: added once the package is published (not yet on pub.dev).

Code generator for [`prefab_flutter`](https://pub.dev/packages/prefab_flutter). Reads
`@Entity`-annotated Dart classes and emits **one** library per source file:

| Builder factory | Output extension | Description |
|-----------------|------------------|-------------|
| `prefabBuilder` | `.prefab.dart`   | Detail, list and form screens, Riverpod providers, Dio API client and GoRouter routes for every `@Entity` class in the file |

## Usage

Add to your app's `pubspec.yaml`:

```yaml
dependencies:
  prefab_flutter: ^0.1.0

dev_dependencies:
  build_runner: ^2.4.0
  prefab_flutter_generator: ^0.1.0
```

Annotate your entity:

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

  @Field(label: 'Price')
  final double price;

  Product({this.id, required this.name, required this.price});
}
```

Run the generator:

```bash
dart run build_runner build
```

This produces `product.prefab.dart` alongside `product.dart`.

## Commands

| Command | Purpose |
|---|---|
| `dart run prefab_flutter_generator:promote <Name>` | Writes the generated code of one artifact to a file you own and marks it `@Promoted()` ([Promoting](https://github.com/stijnvanbael/prefab_flutter/blob/main/docs/user_guide/promoting.md)) |
| `dart run prefab_flutter_generator:scaffold <file-or-url>` | Writes annotated models once from an OpenAPI 3 document, or with `--check` reports where they differ from it ([Scaffolding](https://github.com/stijnvanbael/prefab_flutter/blob/main/docs/user_guide/scaffolding.md)) |

## Running tests

```bash
cd prefab_flutter_generator
dart pub get
dart test
```
