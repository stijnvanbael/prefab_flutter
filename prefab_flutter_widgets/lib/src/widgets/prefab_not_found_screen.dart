import 'package:material_ui/material_ui.dart';

import 'prefab_theme.dart';

/// Full-screen not-found state shown by generated routes whose id path
/// parameter cannot be parsed (e.g. `/products/abc` for an `int` id). It uses
/// [PrefabTheme.notFoundBuilder], like the detail and edit screens do for an
/// unknown id.
class PrefabNotFoundScreen extends StatelessWidget {
  const PrefabNotFoundScreen({super.key, required this.onBack});

  /// Called by the "back" action of the not-found state.
  final VoidCallback onBack;

  /// The location one segment above [location] (`/products/abc` ->
  /// `/products`), or `/` for a top-level location.
  static String parentOf(String location) {
    final i = location.lastIndexOf('/');
    return i <= 0 ? '/' : location.substring(0, i);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: PrefabTheme.of(context).notFoundBuilder(context, onBack),
      );
}
