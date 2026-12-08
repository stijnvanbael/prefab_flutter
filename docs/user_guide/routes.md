[← User guide](../user_guide.md)

# Routes

For `@Entity(path: 'products')` with `@Create` and `@Update` (the `create` route needs `@Create`, the `edit` route needs `@Update`):

| Path | Screen |
|---|---|
| `/products` | `ProductListScreen` |
| `/products/create` | `ProductCreateScreen` |
| `/products/:id` | `ProductDetailScreen` |
| `/products/:id/edit` | `ProductEditScreen` |
| `/products/:id/discount` | `ProductDiscountScreen`, one per [named operation](annotations.md#named-operations-update-path-) with `parameters` |

Register them with:

```dart
GoRouter(routes: $productRoutes)
```

The getter name is derived from the source file name: `product.dart` gives
`$productRoutes`, `user_account.dart` gives `$userAccountRoutes`. Because every
file has a unique name, an app with entities in several source files can import
all the routes files without prefixes and concatenate the lists:

```dart
import 'product.prefab.dart';
import 'customer.prefab.dart';

final router = GoRouter(
  routes: [...$productRoutes, ...$customerRoutes],
);
```

## App shell

Generated screens are reached by their paths. The app shell puts them behind a
navigation menu: a bottom `NavigationBar` below 600 logical pixels of width
(phones) and a `NavigationRail` from there on (tablets and desktops; with
labels beside the icons from 1200 pixels). Each source file gets a getter with
one destination per top-level entity, named like the routes getter:
`product.dart` gives `$productDestinations`, a `List<PrefabDestination>`.
Nested entities (with `@Parent`) are never destinations; the destination of
their top-level ancestor stays selected on their screens.

Pass the destinations and routes of all files to `prefabShellRoute` (from
`prefab_flutter_widgets`):

```dart
final router = GoRouter(
  routes: [
    prefabShellRoute(
      destinations: [...$productDestinations, ...$customerDestinations],
      routes: [...$productRoutes, ...$customerRoutes],
    ),
  ],
);
```

A destination's label is the entity's `title`, its icon `Icons.folder_outlined`
and its position the order of the list (then sorted by `order`). Change them
with [`@Destination`](annotations.md#destination-class) (`icon`, `label`,
`order`), or leave an entity out with `@Destination(enabled: false)`.

- **Hand-written screens join** with a `PrefabDestination(label:, icon:, path:,
  order:)` in the list: put the screen's route into the shell's `routes` and
  the destination is selected on its path and every path below it. The
  destinations of the entities and your own are sorted together by `order`.
- **Screens leave** by being outside the shell: a route that is not in `routes`
  (a login or landing screen, for instance) is shown without navigation, as is
  any location that matches no destination. A destination left out of the
  list is simply not shown.
- **Without the shell** the generated routes work as before:
  `GoRouter(routes: $productRoutes)`. The destinations getter is optional.
- **Promoted routes** (`$productRoutes` taken over by hand) keep their
  destinations: the getter is a separate [artifact](promoting.md)
  (`$productDestinations`) and can be promoted on its own.

`PrefabShell` is the widget behind the route (destinations, current location,
a selection callback and the child) for apps that build their own router
setup. The shell shows no navigation with fewer than two destinations.

## Invalid ids in a URL

An `int` id (the entity's own or an ancestor's) that does not parse, such as
`/products/abc` or `/products/2/reviews/abc`, does not throw: the route shows
`PrefabNotFoundScreen`, which renders `PrefabTheme.notFoundBuilder` (the same
state as an unknown id). Its back action goes one path segment up. `String`
ids always parse.

## Hand-written screens below an entity

Some screens belong to an entity but are too specific to generate: live energy
flow of a site, a study session of a course. Declare them with
`@EntityScreen(Entity, path: ..., title: ...)` on a widget class whose
constructor takes the entity's id (and the ids of its ancestors, for nested
entities) as named parameters:

```dart
@EntityScreen(Site, path: 'live', title: 'Live')
class SiteLiveScreen extends ConsumerWidget {
  const SiteLiveScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(
          title: const Text('Live'),
          bottom: siteBreadcrumbs(context, ref, title: 'Live', id: id),
        ),
        body: ...,
      );
}
```

The class may be anywhere under `lib/`; the declaring file does not have to be
the entity's file. The generator then

- adds `GoRoute(path: 'live', ...)` below the detail route, so the screen is
  reached at `/sites/:id/live`; the route passes `id` and, for an entity with a
  `@Parent`, every ancestor id as named arguments, converted to the id types
  like the generated screens do (`/orders/:orderId/lines/:id/picking` passes
  `id` and `orderId`);
- adds a tile with the `title` to the entity's detail screen (not when the
  detail screen is [promoted](promoting.md)) that opens the screen;
- adds an entry with the `title` to the item menu of the list screen (not when
  the list screen is promoted), one per screen, with the item's id and its
  ancestor ids in the route. The entries come before the
  [`@EntityAction`s](annotations.md) of `Place.item` and look like them;
- generates `siteBreadcrumbs(context, ref, {title, id, ...ancestor ids})`, which
  returns the breadcrumb bar of the generated screens: the ancestors, the
  entity (labelled with its first visible field) and `title`. Use it as
  `AppBar.bottom`. It is a generated artifact like the others and can be
  [promoted](promoting.md).

| Parameter | Meaning |
|---|---|
| entity (first argument) | The `@Entity` class the screen belongs to |
| `path` | One route segment (letters, digits, `-`, `_`); not `edit` and not the path of a nested entity |
| `title` | Label of the link and last breadcrumb; defaults to `path` in sentence case (`study-session` gives `Study session`) |

The build fails with a readable message when the constructor does not fit:
a missing or positional `id` or ancestor id parameter, a different id type, a
required parameter the route cannot pass, a path that is already taken, or an
entity that is not an `@Entity` class (with a "did you mean" hint). Optional
parameters such as `super.key` are fine.

The declarations are found without resolving generated code, through a
`prefab_declarations` builder that writes a small `.prefab_declarations.json`
next to each file with an `@EntityScreen` (like `@Promoted`, see [Promoting generated
code](promoting.md)).
