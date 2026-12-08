/// Configures the navigation destination of an entity in the app shell.
///
/// Every top-level entity (one without [@Parent]) is a destination of the
/// shell with no configuration: its title as the label and a generic icon.
/// Add `@Destination` to change that, or to leave the entity out:
///
/// ```dart
/// @Entity()
/// @Destination(icon: 'inventory_2', order: 1)
/// class Product { ... }
///
/// @Entity()
/// @Destination(enabled: false) // reachable by its route, not in the menu
/// class AuditLogEntry { ... }
/// ```
class Destination {
  const Destination({
    this.icon,
    this.label,
    this.order = 0,
    this.enabled = true,
  });

  /// Name of a member of Flutter's `Icons` class (`'inventory_2'` for
  /// `Icons.inventory_2`); `Icons.folder_outlined` by default.
  final String? icon;

  /// Text of the destination. Defaults to the entity's title.
  final String? label;

  /// Destinations are sorted by [order]; destinations with the same order stay
  /// in the order the app lists them (declaration order within one file).
  final int order;

  /// Whether the entity is a destination. With `false` the entity stays
  /// reachable by its routes but is not in the navigation.
  final bool enabled;
}
