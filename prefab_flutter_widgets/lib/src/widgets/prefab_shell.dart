import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One entry of the navigation of a [PrefabShell]: a top-level screen of the
/// app.
///
/// The generator writes one per top-level entity (`$productDestinations`);
/// hand-written screens add their own.
class PrefabDestination {
  const PrefabDestination({
    required this.label,
    required this.icon,
    required this.path,
    this.order = 0,
  });

  /// Text under the icon (bar) or next to it (rail).
  final String label;

  /// The icon of the destination.
  final IconData icon;

  /// The route of the destination, such as `/products`. The destination is
  /// selected on this path and on every path below it.
  final String path;

  /// Destinations are sorted by [order]; equal orders keep the given order.
  final int order;
}

/// Sorts [destinations] by their `order`, keeping the given order for equal
/// ones.
List<PrefabDestination> sortPrefabDestinations(
    Iterable<PrefabDestination> destinations) {
  final indexed = destinations.toList().asMap().entries.toList()
    ..sort((a, b) {
      final byOrder = a.value.order.compareTo(b.value.order);
      return byOrder != 0 ? byOrder : a.key.compareTo(b.key);
    });
  return [for (final e in indexed) e.value];
}

/// A [ShellRoute] that shows [routes] inside a [PrefabShell] with one
/// navigation destination per entry of [destinations].
///
/// ```dart
/// GoRouter(routes: [
///   prefabShellRoute(
///     destinations: [...$productDestinations, ...$reportDestinations],
///     routes: [...$productRoutes, ...$reportRoutes],
///   ),
/// ])
/// ```
///
/// Locations that match no destination (such as a landing page outside the
/// shell's [routes]) are shown without navigation.
ShellRoute prefabShellRoute({
  required List<PrefabDestination> destinations,
  required List<RouteBase> routes,
}) =>
    ShellRoute(
      builder: (context, state, child) => PrefabShell(
        destinations: destinations,
        location: state.uri.path,
        onDestinationSelected: (d) => context.go(d.path),
        child: child,
      ),
      routes: routes,
    );

/// The app shell: [child] with a navigation bar on phone widths and a
/// navigation rail on wider screens.
///
/// A width below [PrefabShell.railBreakpoint] gets a bottom
/// [NavigationBar]; from there on a [NavigationRail] at the start, extended
/// (with labels beside the icons) from [PrefabShell.extendedRailBreakpoint].
/// The selected destination is the one whose path is [location] or a prefix
/// of it; without a match, or with fewer than two destinations, [child] is
/// shown alone.
class PrefabShell extends StatelessWidget {
  const PrefabShell({
    super.key,
    required this.destinations,
    required this.location,
    required this.onDestinationSelected,
    required this.child,
  });

  /// Width from which the shell shows a rail instead of a bar.
  static const railBreakpoint = 600.0;

  /// Width from which the rail shows the labels beside the icons.
  static const extendedRailBreakpoint = 1200.0;

  final List<PrefabDestination> destinations;

  /// The current location, such as `/products/1`.
  final String location;

  final ValueChanged<PrefabDestination> onDestinationSelected;

  final Widget child;

  /// The index in [sorted] of the destination of [location]: the longest
  /// path that is [location] or a segment-wise prefix of it, or -1.
  static int selectedIndex(List<PrefabDestination> sorted, String location) {
    var best = -1;
    for (var i = 0; i < sorted.length; i++) {
      final path = sorted[i].path;
      final matches = location == path || location.startsWith('$path/');
      if (matches && (best < 0 || path.length > sorted[best].path.length)) {
        best = i;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final sorted = sortPrefabDestinations(destinations);
    final selected = selectedIndex(sorted, location);
    if (selected < 0 || sorted.length < 2) return child;

    final width = MediaQuery.sizeOf(context).width;
    void select(int i) => onDestinationSelected(sorted[i]);

    if (width < railBreakpoint) {
      return Scaffold(
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: select,
          destinations: [
            for (final d in sorted)
              NavigationDestination(icon: Icon(d.icon), label: d.label),
          ],
        ),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selected,
            onDestinationSelected: select,
            extended: width >= extendedRailBreakpoint,
            labelType: width >= extendedRailBreakpoint
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            destinations: [
              for (final d in sorted)
                NavigationRailDestination(
                    icon: Icon(d.icon), label: Text(d.label)),
            ],
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}
