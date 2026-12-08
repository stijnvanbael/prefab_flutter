# Prefab Flutter

Generate CRUD screens for Flutter from annotated Dart classes.

Annotate an entity class, run `build_runner`, and Prefab Flutter generates:

- a **list screen**, a **detail screen** and **create / edit form screens**,
- **Riverpod providers** that load and mutate the data,
- a **Dio API client** for a REST backend (a Prefab backend works with zero configuration; other backends need only a `PrefabBackend` adapter, see the [REST contract](docs/user_guide/rest-contract.md)),
- **GoRouter routes** that tie the screens together.

> **Status: pre-release (0.1.0, not yet on pub.dev).** The generated code
> compiles and runs end to end in the [example app](prefab_flutter_example), but
> some features are still missing; see
> [Known limitations](docs/user_guide/known-limitations.md). Work is tracked in
> [`backlog/tasks`](backlog/tasks).

## Packages

| Package | Kind | Role |
|---|---|---|
| [`prefab_flutter`](prefab_flutter) | Dart | Annotations (`@Entity`, `@Field`, `@Create`, `@Update`, `@Delete`, `@Streaming`, `@JobStatus`, `@Parent`, `@Id`, `@EntityAction`, `@Promoted`) and enums |
| [`prefab_flutter_generator`](prefab_flutter_generator) | Dart, dev dependency | `build_runner` generators, the `promote` command and the `scaffold` command (annotated models from an OpenAPI document) |
| [`prefab_flutter_widgets`](prefab_flutter_widgets) | Flutter | Runtime widgets used by generated code (delete dialog, search bar, sort menu, filters, pagination bar) |
| [`prefab_flutter_example`](prefab_flutter_example) | Flutter app | Runnable example with a `Product`, a nested `Review` and a doubly nested `Reply` entity, plus a `Supplier` with `Contact`s scaffolded from an OpenAPI document, against an in-memory mock backend |

## Quick start

### 1. Add dependencies

The packages are not published yet, so reference them by git or path:
Requires Flutter 3.47 or newer (`material_ui` replaces `flutter/material.dart`).


```yaml
dependencies:
  flutter:
    sdk: flutter
  dio: ^5.4.0
  flutter_riverpod: ^2.5.0 # supported range: >=2.5.0 <3.0.0
  go_router: ^14.0.0
  json_annotation: ^4.9.0
  material_ui: ^1.11.1
  prefab_flutter:
    git:
      url: https://github.com/stijnvanbael/prefab_flutter
      path: prefab_flutter
  prefab_flutter_widgets:
    git:
      url: https://github.com/stijnvanbael/prefab_flutter
      path: prefab_flutter_widgets

dev_dependencies:
  build_runner: ^2.4.0
  json_serializable: ^6.8.0
  prefab_flutter_generator:
    git:
      url: https://github.com/stijnvanbael/prefab_flutter
      path: prefab_flutter_generator

flutter:
  uses-material-design: true # bundles the icon font the generated screens use
```

The `uses-material-design: true` setting is required: without it the
MaterialIcons font is not bundled and every icon (pagination, search, menus,
the create button) renders as an empty box. Widget tests do not notice.

### 2. Annotate a model

```dart
// lib/product.dart
import 'package:json_annotation/json_annotation.dart';
import 'package:prefab_flutter/prefab_flutter.dart';

part 'product.g.dart';

@JsonSerializable()
@Entity(title: 'Product', path: 'products')
@Create()
@Update()
@Delete()
class Product {
  final int? id;

  @Field(form: FormOptions(validators: [Validator.required]))
  final String name;

  @Field(label: 'Price (EUR)', form: FormOptions(validators: [Validator.positive]))
  final double price;

  @Field()
  final bool inStock;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.inStock,
  });

  // Required by the generated API client (see the user guide).
  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
  Map<String, dynamic> toJson() => _$ProductToJson(this);
}
```

### 3. Run the generator

```bash
dart run build_runner build --delete-conflicting-outputs
```

This writes a single file, `product.prefab.dart`, next to `product.dart`.

### 4. Register the routes

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

import 'product.prefab.dart';

final router = GoRouter(initialLocation: '/products', routes: $productRoutes);

void main() => runApp(
      ProviderScope(
        overrides: [
          prefabDioProvider.overrideWithValue(
            Dio(BaseOptions(baseUrl: 'https://api.example.com')),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
```

To get a navigation bar (phones) or rail (wider screens) with one destination per
top-level entity, wrap the routes in `prefabShellRoute(destinations:
$productDestinations, routes: $productRoutes)`; see
[Routes](docs/user_guide/routes.md#app-shell).

Generated API clients read their Dio instance from `prefabDioProvider`
(exported by `prefab_flutter_widgets`). Override it in the root `ProviderScope`
to set the base URL, authentication and interceptors; see
[Configuring the HTTP client](docs/user_guide/http-client.md).

## Documentation

- [Vision, principles and roadmap](docs/vision.md): where the project is
  going and the principles behind design decisions.
- [User guide](docs/user_guide.md): every annotation, field widget and
  validator, the generated files and routes, and the current limitations.
- [Developer guide](docs/developer_guide.md): package layout, adding a
  generator, running tests and the publishing checklist.
- [Backlog](backlog/tasks): planned and in-progress work.

## Development

Each package is tested on its own:

```bash
cd prefab_flutter_generator && dart pub get && dart test
```

```bash
cd prefab_flutter_widgets && flutter pub get && flutter test
```

**Live demo:** <https://stijnvanbael.github.io/prefab_flutter/> (in-memory mock data, resets on reload).

To run the example app, see [`prefab_flutter_example`](prefab_flutter_example/README.md). Its `lib/product_stats_screen.dart` is the reference for a hand-written screen built on generated providers, runtime widgets and navigation.

CI (`.github/workflows/ci.yml`) runs `analyze --fatal-infos` and the tests for
all packages. For the example app it also runs `build_runner` and analyses the
generated code, so generated code that does not compile fails the build.
