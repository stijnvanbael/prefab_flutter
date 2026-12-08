# Developer guide

For contributors to Prefab Flutter. Users of the library should read the
[user guide](user_guide.md) instead.

## Repository layout

The repository holds four packages. Each has its own `pubspec.yaml` and is
analysed and tested on its own.

| Package | Kind | Role |
|---|---|---|
| `prefab_flutter` | Pure Dart | The public annotations (`@Entity`, `@Field`, `@Update`, `@Delete`, `@Parent`, `@Id`) and the `FieldWidget`/`Validator` types. It has no dependencies, so generator and app can both import it. |
| `prefab_flutter_generator` | Pure Dart, `dev_dependency` of apps | The `build_runner` builder. It reads the annotations with the analyzer and `source_gen`, and writes one `<file>.prefab.dart` per annotated source file. |
| `prefab_flutter_widgets` | Flutter | Runtime widgets and helpers that generated code calls (`PrefabDeleteDialog`, `PrefabSearchBar`, `PrefabSortMenu`, `PrefabPaginationBar`, `PrefabBackend`, `prefabDioProvider`). |
| `prefab_flutter_example` | Flutter app | A runnable app with an in-memory mock backend. CI runs the generator on it and analyses the output, so it proves that the generated code compiles. |

Data flows in one direction: **annotations -> generator -> generated code ->
runtime widgets**. Generated code may import `prefab_flutter_widgets`; the
generator must never import it (it is pure Dart).

### Generator internals

```
prefab_flutter_generator/
  build.yaml                        # registers prefab_builder
  lib/builder.dart                  # builder factories
  lib/src/manifest/                 # annotation -> plain Dart model
    entity_manifest.dart            #   EntityManifest, constructor params
    field_manifest.dart             #   FieldManifest
    entity_paths.dart               #   route and file path helpers
  lib/src/core/                     # the generator core (no feature knowledge)
    code.dart                       #   Code, Libs, Imports
    artifact.dart                   #   Artifact, ArtifactId, ArtifactKind
    entity_context.dart             #   EntityContext (reads @Entity classes), ArtifactSet
    extension_point.dart            #   ExtensionPoint (ordered, optionally single-valued)
    feature.dart                    #   Feature (feature module contract)
    library_emitter.dart            #   LibraryEmitter: assembles a .prefab.dart
    format.dart                     #   formatGenerated: dart_style step
    artifact_generator.dart         #   ArtifactGenerator: source_gen wrapper
    field_registries.dart           #   FieldEmitter, ValidatorEmitter, FieldDisplay + registries
  lib/src/features/                 # feature modules, one directory each
    features.dart                   #   registeredFeatures (alphabetical)
    breadcrumbs/                    #   breadcrumb row of deeply nested screens
    entity_screens/                 #   @EntityScreen: hand-written child screens
    list_query/                     #   search, sort and pagination
    navigation/                     #   @Destination: DestinationsArtifact, the app shell's destinations
    nested_resources/               #   @Parent: ancestor ids, nested routes, links to child lists
  lib/src/generators/               # the artifacts, one file per output kind
    api_client_generator.dart       #   ApiClientArtifact
    provider_generator.dart         #   DetailProvider-, ListProvider-, ApiClientProviderArtifact
    detail_screen_generator.dart    #   DetailScreenArtifact
    list_screen_generator.dart      #   ListScreenArtifact
    form_screen_generator.dart      #   CreateScreenArtifact, EditScreenArtifact
    routes_generator.dart           #   RoutesArtifact (one per source file)
    prefab_generator.dart           #   PrefabGenerator: all artifact factories
  bin/promote.dart, bin/scaffold.dart  # the commands (`dart run prefab_flutter_generator:<name>`)
  lib/src/scaffold/                 # the scaffold command (PF-75), no build_runner
    openapi_document.dart           #   OpenApiDocument, Schema: $ref, allOf, nullable
    derive.dart                     #   deriveModels: paths -> entities, fields, validators
    render.dart                     #   renderModels: entities -> formatted Dart files
    scaffold.dart                   #   scaffoldModels, readOpenApiDocument, writeScaffold
    command.dart                    #   runScaffoldCommand: the arguments of bin/scaffold.dart
    check.dart                      #   checkDrift (--check, PF-76): models read as syntax, compared with the derived entities; loaded lazily
  test/                             # one test file per generator, plus feature tests
```

The architecture is decided in
[decision-1](../backlog/decisions/decision-1%20-%20Generator-architecture.md):
structured templates per artifact, extension points that feature modules
contribute to, and an import collector. There is no `code_builder`.

Names follow the vocabulary in
[decision-2](../backlog/decisions/decision-2%20-%20Vocabulary.md): entity,
field, place, action, builder, artifact and the naming rules for annotations,
parameters and generated names. Name a new annotation or parameter from that
list, or add the term to the record in the same pull request.

1. **Entities.** `EntityContext.readAll` finds the `@Entity` classes of a source
   file with a `TypeChecker` and builds an `EntityManifest` per class from the
   analyzer elements. Read annotations through the manifest
   (`EntityManifest`, `FieldManifest`), not directly in a template, so every
   artifact sees the same defaults and inference.
2. **Artifacts.** An `Artifact` is one independently emitted unit: an API
   client, a provider, a screen, the routes. It has an `ArtifactId` (kind and
   entity), a `primaryName` (`ProductDetailScreen`), the `declaredNames` it
   introduces, and `emit()`, which returns a `Code`: the text of the
   artifact plus the libraries (`Libs.materialUi`, a relative file name, ...)
   it needs. Each artifact class owns the template of its output. An
   `ArtifactFactory` creates the artifacts of one entity.
3. **Imports.** Fragments name the libraries they need; nothing writes
   `import` lines. `LibraryEmitter` merges the imports of the artifacts it
   emits (package imports sorted, a blank line, other imports sorted). A
   library is imported only if some emitted artifact needs it. All artifacts
   of a source file live in one library, so they never import each other.
4. **Emission.** `PrefabGenerator` is an `ArtifactGenerator` with the
   factories of every kind. `LibraryEmitter.emit` creates the artifacts
   kind-major (all API clients, then all provider groups, ...; a factory may
   return several artifacts of an entity that must stay together), lets
   features contribute, emits each artifact separately and writes banner,
   imports and bodies. The emitter can skip artifacts by name
   (`LibraryEmitter.promoted`); the skipped artifact is replaced by an import
   and a re-export of the hand-written declaration. The promoted names come
   from `@Promoted` annotations through the `prefab_declarations` builder
   (see "Declarations" below), which summarises the `@Promoted` declarations of
   each file; `prefab_builder` reads them and checks that every promoted name
   is a generated artifact of some file.
   `ArtifactGenerator` then formats the assembled library with `dart_style`
   (`lib/src/core/format.dart`), so fragments need not be indented exactly; the
   builders in `lib/builder.dart` switch `source_gen`'s own formatting off so
   there is one formatter. A fragment that is not valid Dart fails the build
   with the source file name and the unformatted output.
5. **Extension points.** An `ExtensionPoint` collects `Code` contributions from
   features, rendered by `order`, then feature name, so the registration
   order of features never matters. A single-valued point
   (`maxContributions: 1`) fails with both feature names when two features
   claim it. A `ValuePoint<T>` holds typed values (`NamedArgument`,
   `QueryParameter`) that several features combine and the template renders.
   A `Feature` (`lib/src/core/feature.dart`) adds artifacts and contributes to
   the extension points of the artifacts it finds in the `ArtifactSet`; see
   "Adding a feature". The points that exist today are in the table there.
6. **Registries.** `FieldEmitters` (how a `FieldWidget` appears in the forms),
   `ValidatorEmitters` (the check a `Validator` adds) and `FieldDisplays` (how a
   value is shown in detail screens and list tiles) look up the emitter by the
   annotation value. Field widgets are one `FormFieldEmitter` class each in
   `lib/src/features/field_widgets/` (state declaration, prefill, form field,
   value expression); the registry is `formFieldEmitters`. The validators are
   one class per `Validator` in `lib/src/features/validators/` (PF-60). The
   places (which fields the list item and detail screen show, `@Field.on`)
   are in `lib/src/features/places/` (PF-64, PF-73); create, update and delete are in
   `lib/src/features/create/`, `update/` and `delete/` (PF-63).
7. **Tests.** The per-kind generators (`ApiClientGenerator`, ...,
   `RoutesGenerator`) are `ArtifactGenerator`s with the factories of one kind.
   They back the per-kind builders in `lib/builder.dart` that unit tests use;
   their output is one library with exactly the imports of its artifacts.

## Adding an artifact

Say you want to generate `{Entity}Foo` classes.

1. **Write the artifact.** Create `lib/src/generators/foo_generator.dart` with
   a class `FooArtifact extends Artifact` that takes an `EntityContext`.
   Implement `id`, `primaryName` and `emit()`: write the template (from the
   manifest) and return `Code(text.trim(), imports: {...})` with every library
   the text uses (`Libs.*`, `entity.sourceFileName`). Add a factory
   (`static Iterable<Artifact> create(EntityContext entity)`) that returns an
   empty list when the entity has no `Foo`. Add a value to `ArtifactKind`.
2. **Register it in `PrefabGenerator`.** Add `FooArtifact.create` to the list
   in `lib/src/generators/prefab_generator.dart`. The order of the list is the
   order of the output.
3. **Add a test builder in `lib/builder.dart`.** Add a `FooGenerator extends
   ArtifactGenerator` with `FooArtifact.create` and a factory such as
   `Builder fooBuilder(BuilderOptions options) => LibraryBuilder(FooGenerator(), generatedExtension: '.foo.dart');`.
   This is only for unit tests, which exercise one kind in isolation.
4. **Keep `build.yaml` unchanged.** Only `prefab_builder` (`.dart` ->
   `.prefab.dart`, `auto_apply: dependents`, `build_to: source`) is registered,
   and it covers every artifact through `PrefabGenerator`. Edit `build.yaml`
   only to add a new *builder* with a different output extension; then list its
   factory under `builder_factories` and its `build_extensions`, and note the
   new file in the user guide.
5. **Write tests** (see below), then update the
   [user guide](user_guide.md) (generated files and classes) and the root
   `README.md` if the output changes.

## Declarations

Hand-written declarations (`@Promoted`, `@EntityAction`, `@EntityScreen`) are
read from the unresolved syntax tree, so the scan does not depend on generated
code. One builder, `prefab_declarations` (`DeclarationsBuilder`,
`lib/src/core/declarations.dart`), parses each file once, runs the
`DeclarationScanner`s that the feature modules register and writes one
`<file>.prefab_declarations.json` (a JSON object with the entries of each
scanner under its `key`; no file when nothing was found). `prefab_builder`
requires `.prefab_declarations.json` and reads all summaries with
`Declarations.read(buildStep)`, then `declarations.of(scanner)` gives the typed
list of one kind.

## Adding a feature

A feature is behaviour declared on the model (search, sort, create, ...). It
lives in a **feature module** and adds code to the artifacts through extension
points, so adding or changing it does not touch the other features. Search,
sort and pagination (`lib/src/features/list_query/`) are the reference module.

1. **Create the module.** `lib/src/features/<feature>/<feature>_feature.dart`
   with a `const` class extending `Feature`. `name` is the directory name.
   `contribute(entity, artifacts)` looks up the artifacts it needs with
   `artifacts.get<ListScreenArtifact>(ArtifactKind.listScreen, entityName)`.
   The lookup returns `null` when the artifact is not generated or is promoted:
   skip it then, and never write to hand-written code.
2. **Contribute through points.** Add `Code` (written at column 0; the point
   indents it) with `point.add(name, Code(text, imports: {...}), order: n)`.
   Name every library the text uses in `imports`; never write `import` lines.
   Use a distinct `order` per contribution; ties are broken by feature name.
   Typed points (`ValuePoint<T>`) take values instead of code. Code that
   depends on what another feature adds to the same artifact (the `familyKey`
   ids of nested resources) goes in with `point.addLazy(name, () => Code(...))`:
   features run in no fixed order, and the function runs when the artifact is
   emitted.
3. **Declare what it scans for** (only for a feature with a new kind of
   hand-written declaration). Write a `DeclarationScanner<T>` (`key`, `marker`
   (a text the file must contain, usually the annotation name), `scan`,
   `toJson`, `fromJson`), expose it as a `static const instance`, and return it
   from `declarationScanners` in the feature. Read the declarations with
   `declarations.of(MyScanner.instance)` where `ArtifactGenerator` assembles
   the entities. `build.yaml` and `DeclarationsBuilder` stay unchanged. A
   scanner that throws fails the build with its message.
4. **Register it.** Add one line to `registeredFeatures` in
   `lib/src/features/features.dart`, kept alphabetical. The order has no
   meaning.
5. **Test it.** One test file per feature (`test/<feature>_test.dart`), plus a
   snapshot fixture for new output (see "Snapshot tests").
6. **Document it** in the user guide page of its topic.

What a module may touch: its own directory, its own test file and
documentation, and its one registry line. It reads annotation data from the
manifest (`EntityContext.manifest`); data that only the feature uses is read
inside the module (for list query: the `ListQueryManifest` extension). If it
needs an extension point that does not exist, add the point to the artifact as
a separate, small change (the artifact owns its skeleton and renders the
point). It may not edit another feature's directory or the templates beyond
adding a point.

`FieldManifest` and the raw flags (`searchable`, `sortable`, `@Entity.paged`)
stay in `lib/src/manifest/`: they are read in one place with the defaults and
inference of every field (principle 2), and several features look at the same
field. Derived getters used by one feature move into its module.

Extension points that exist today (all contributions are at column 0):

| Artifact | Point | Holds | Orders in use |
|---|---|---|---|
| detail screen | `beforeFields` (indent 12) | `Code` | 10 job status |
| detail screen | `afterFields` (indent 12) | `Code` | 10 entity screens |
| routes | `detailChildRoutes` (screens below the detail route) | `ValuePoint<DetailChildRoute>` | 5 update (edit), 6 operations, 10 entity screens |
| routes | `listChildRoutes` (screens below the list route, before the detail route) | `ValuePoint<ListChildRoute>` | 10 create |
| list screen | `buildStatements` (indent 4) | `Code` | 10 list query |
| list screen | `appBarActions`, `aboveList`, `belowList` (indent 10; `aboveList` replaces `{{providerRef}}`) | `Code` | 10 list query (`appBarActions`), 50 actions; 20 streaming (`aboveList`) |
| list screen | `itemStatus` (widget expression shown in front of the trailing slot of each item, single-valued) | `Code` | 10 job status |
| list screen | `floatingActionButton` (indent 6, one widget expression, single-valued) | `Code` | 10 create |
| list screen | `itemActions` (indent 14, `PopupMenuEntry<void>` expressions) | `Code` | 40 operations, 50 actions |
| detail screen | `appBarActions` (indent 10) | `Code` | 10 update (Edit), 20 delete, 40 operations, 50 actions |
| list screen, detail screen | `appBarBottom` (indent 8, single-valued `bottom:` argument) | `Code` | breadcrumbs |
| API client, detail provider, list provider, list screen, detail screen | `familyKey` (the ids of the owning resources, outermost first; `FamilyKey` renders them) | `ValuePoint<FamilyId>` | nested resources (order = depth) |
| routes | `routes` (top-level route of an entity with `@Parent`), `childRoutes` (routes inside a parent's detail route), `screenArguments` (extra screen arguments) | `ValuePoint<RouteSpec>`, `ValuePoint<Function>` | nested resources |
| list screen | `itemTile` | `ValuePoint<FieldManifest>` (title, subtitle, trailing) | 10 places |
| detail screen | `detailFields` | `ValuePoint<FieldManifest>` | 10 places |
| list screen, detail screen | `fieldValue` | `ValuePoint<FieldValue>` | 10 nullable fields |
| list notifier | `state`, `onBuild`, `methods` (indent 2, 4, 2) | `Code` | 10 list query (`state`, `onBuild`); 20 job status (`state`, `onBuild`); 50 streaming (`onBuild`); `methods`: 10 list query, 20 create, 30 update, 40 delete, 50 operations, 50 streaming, 60 job status |
| detail provider | `declaration` (replaces the whole provider, single-valued) | `Code` | 10 streaming, 20 job status (not for a `@Streaming` entity) |
| list notifier | `fetchArguments` | `ValuePoint<NamedArgument>` | 10 search, 20 sort, 30 descending, 40 page, 50 page size |
| API client | `methods` (indent 2, after `getById`; use `addLazy`, the `familyKey` is added by another feature) | `Code` | 10 create, 20 update, 30 delete, 40 operations, 50 streaming |
| API client | `listQueryParameters` | `ValuePoint<QueryParameter>` | 10 search, 20 sort, 30 descending, 40 page, 50 page size |

The create, update and delete features (PF-63) also add artifacts: a feature
lists its artifact factories in `Feature.artifacts` (`CreateScreenArtifact`,
`EditScreenArtifact`). The emitter writes artifacts grouped by kind, so a
feature's artifacts take their place in the output and not the end. The
per-kind generators (`ApiClientGenerator`, ...) register every feature for its
contributions but pass `kinds`, so they only emit artifacts of their own kind.
The form state template the two screens share stays in
`generators/form_screen_generator.dart`. `@Create`, `@Update` and `@Delete`
stay in the manifest as plain flags (`hasCreate`, ...): they are read once with
the other annotations (principle 2) and the form screens, routes and
providers of several features look at them. The API client's `delete` is
generated for every entity, with or without `@Delete`, as before the migration.

Field widgets (PF-59) need no point: the form screens ask the
`formFieldEmitters` registry, so a new `FieldWidget` is one new emitter class
and one line in that list. `List` fields (`tags`, `multiSelect`, PF-79) share
`ListFieldEmitter`; their display is `ListFieldDisplay` in `fieldDisplays`.

### Testing a generator

Generator tests use `build_test`'s `testBuilder`. They run the builder on
in-memory sources and assert on the generated text:

```dart
await testBuilder(
  fooBuilder(BuilderOptions.empty),
  {...prefabSources, 'a|lib/product.dart': productSource},
  outputs: {
    'a|lib/product.foo.dart': decodedMatches(contains('class ProductFoo')),
  },
);
```

- Import `support/prefab_sources.dart` and use `prefabSources`. It reads the
  real annotation files under `prefab_flutter/lib/` at test time, so tests
  always see the shipped annotations. Never copy annotation sources into a
  test file; when you add an annotation or parameter, nothing in the tests
  needs to change.
- Name tests after the backlog task and acceptance criterion they cover
  (`'PF-20 AC#4 - ...'`).
- To test the merged output, use `prefabBuilder` and `.prefab.dart`
  (`prefab_generator_test.dart`).
- For anything that must *compile*, add or extend an entity in
  `prefab_flutter_example`: CI generates its code and runs `flutter analyze
  --fatal-infos` on it.

### Snapshot tests

`test/snapshots_test.dart` runs `prefabBuilder` on every file in
`test/snapshots/fixtures/` and compares the **complete** generated output with
`test/snapshots/expected/<fixture>.prefab.dart`. A mismatch fails the test and
prints a line diff (`-` expected, `+` actual). Snapshots are the safety net for
refactoring the generator: output must not change by accident.

- **Add a fixture:** create `test/snapshots/fixtures/<scenario>.dart` with one
  entity scenario (it imports `package:prefab_flutter/prefab_flutter.dart`),
  then run the update command below and review the new expected file. Prefer a
  new fixture over changing an existing one, so parallel branches do not
  conflict.
- **Update snapshots** after an intended output change:

  ```bash
  cd prefab_flutter_generator
  UPDATE_SNAPSHOTS=1 dart test test/snapshots_test.dart
  ```

  Then read `git diff test/snapshots/expected` before committing.
- **Merge conflicts** in expected files: take `main`'s version, regenerate with
  the command above, and review the diff.
- Fixtures and expected files are excluded from `dart analyze`.

### Public API summary

`test/api_summary_test.dart` extracts the public declarations and signatures
(no bodies, no private names) from the generated output of every fixture and
compares them with `test/api/<fixture>.api.txt`. These summaries are the
public API that hand-written code builds on (see the user guide page "Using
generated code"). A change to them is a **breaking change**: regenerate with

```bash
cd prefab_flutter_generator
UPDATE_SNAPSHOTS=1 dart test test/api_summary_test.dart
```

review `git diff test/api`, update the user guide page, and add a changelog
fragment that names the change as breaking. Output changes that leave the
summaries untouched (layout, private members) need none of this.

## Running tests

Run these from the repository root. All packages must be green before a pull
request is ready.

| Package | Commands |
|---|---|
| `prefab_flutter` | `cd prefab_flutter && dart pub get && dart analyze --fatal-infos` |
| `prefab_flutter_generator` | `cd prefab_flutter_generator && dart pub get && dart analyze --fatal-infos && dart test` |
| `prefab_flutter_widgets` | `cd prefab_flutter_widgets && flutter pub get && flutter analyze --fatal-infos && flutter test` |
| `prefab_flutter_example` | `cd prefab_flutter_example && flutter pub get && dart run build_runner build --delete-conflicting-outputs && flutter analyze --fatal-infos && flutter test` |

To run a single generator test file: `dart test test/routes_generator_test.dart`.
The CI workflow (`.github/workflows/ci.yml`) runs the same commands. Generated
`*.prefab.dart` files in the example are not committed; do not add them.

## Live demo (GitHub Pages)

`.github/workflows/demo.yml` builds the example for the web and deploys it to
`https://stijnvanbael.github.io/prefab_flutter/` on every push to `main` (and on
manual dispatch). CI builds the same web bundle on pull requests without
deploying. The repository owner has to set **Settings → Pages → Source** to
"GitHub Actions" once; the first deploy fails until then.

## Publishing checklist

The packages are not on pub.dev yet. Publish in dependency order:
`prefab_flutter`, then `prefab_flutter_generator` and `prefab_flutter_widgets`.
The example app is never published.

1. All CI jobs are green on `main`.
2. Bump `version` in each package's `pubspec.yaml`. In `CHANGELOG.md`, add
   the bullets of every fragment in the package's `changelog.d/` to
   "Unreleased", rename "Unreleased" to the new version with a date, and
   delete the merged fragment files.
3. Make versions consistent: the `^x.y.z` constraints that
   `prefab_flutter_generator` has on `prefab_flutter`, and the version in the
   dependency snippets of the root `README.md` and package READMEs.
4. Remove the `dependency_overrides` block from
   `prefab_flutter_generator/pubspec.yaml` (it points at `../prefab_flutter`)
   and, once published, replace the git/path references in the README quick
   start with the pub.dev version constraints. Update the "pre-release" status
   notes.
5. Check the documentation: root README, `docs/user_guide/` (including the
   Known limitations page), package READMEs, and backlog task status.
6. In each package, run `dart pub publish --dry-run` (`flutter pub publish
   --dry-run` for `prefab_flutter_widgets`) and fix every warning.
7. Publish with `dart pub publish` in the order above, wait until each package
   appears on pub.dev before publishing the next, and tag the release in git
   (`git tag v0.1.0 && git push --tags`).
8. Add the pub.dev badges to the package READMEs (see below) if not present.

## Documentation conventions

- `README.md` and the pages in `docs/user_guide/` describe what the code does today.
  Planned behaviour is mentioned only with its backlog task id.
- Every user-visible change updates the matching user guide page in the same
  pull request. `docs/user_guide.md` is only the index; add a page there (and
  to the index) only for a new topic.
- Backlog tasks live in `backlog/tasks`; move a task to `backlog/completed`
  with `git mv` once its status is `Done`.
  `tool/check_backlog.sh` (also run in CI) checks this and the other backlog
  rules.
- Changelog entries are written as fragments in `<package>/changelog.d/<task-id>.md`
  instead of editing `CHANGELOG.md`, so parallel branches do not conflict.
  They are merged into `CHANGELOG.md` when releasing.
