/// Marks a class as an entity: Prefab Flutter generates its screens,
/// providers, API client and routes.
///
/// Example:
/// ```dart
/// @Entity()
/// class Product { ... }
///
/// @Entity(title: 'Product', path: 'products') // explicit, same result
/// class Product { ... }
/// ```
class Entity {
  /// Human-readable name shown in the AppBar and other UI surfaces. Defaults
  /// to the class name in title case (`ProductOrder` → `Product Order`).
  final String? title;

  /// Plural of [title], shown in the AppBar and breadcrumb of the list
  /// screen (the detail screen and the forms use [title]). Inferred from the
  /// title: consonant + `y` → `ies` (`Category` → `Categories`); ending in
  /// `s`, `x`, `z`, `ch` or `sh` → `es` (`Box` → `Boxes`); otherwise `s` is
  /// appended (`Product` → `Products`). Irregular plurals (`Person`) need
  /// this parameter.
  final String? pluralTitle;

  /// URL path segment used for routing. Defaults to the kebab-case plural of
  /// the class name: `ProductOrder` → `product-orders`. The last word is
  /// pluralised with a small rule: consonant + `y` → `ies` (`Category` →
  /// `categories`); ending in `s`, `x`, `z`, `ch` or `sh` → `es` (`Box` →
  /// `boxes`); otherwise `s` is appended. Irregular plurals (`Person`) need an
  /// explicit path.
  final String? path;

  /// Whether the list is paged server-side (default `true`). A paged list
  /// sends `page` and `size` query parameters and shows a pagination bar;
  /// with `false` the list is requested in one go and has no pagination bar.
  final bool paged;

  const Entity({this.title, this.pluralTitle, this.path, this.paged = true});
}
