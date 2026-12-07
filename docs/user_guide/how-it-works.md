[← User guide](../user_guide.md)

# How it works

1. You annotate a plain Dart class with `@Entity` and its fields with
   `@Field`.
2. `build_runner` runs the Prefab builder over every library that contains a
   `@Entity` class and writes one `.prefab.dart` file next to the source file
   (see [Generated files](generated-files.md#generated-files)).
3. You register the generated routes with GoRouter and wrap the app in a
   Riverpod `ProviderScope`.

The generated code depends on `flutter_riverpod`, `go_router`, `dio`, `material_ui` (Flutter 3.47+) and
`prefab_flutter_widgets`, so your app must depend on them too.

Your app's `pubspec.yaml` must also set `flutter: uses-material-design: true`.
Without it the MaterialIcons font is not bundled and every icon in the
generated screens (pagination, search, menus, the create button, job status)
renders as an empty box. Widget tests do not notice, because they find icons by
`IconData`.
