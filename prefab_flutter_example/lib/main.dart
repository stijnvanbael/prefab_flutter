import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

import 'mock_backend.dart';
import 'product.prefab.dart';
import 'reply.prefab.dart';
import 'report.prefab.dart';
import 'review.prefab.dart';
import 'suppliers/contact.prefab.dart';
import 'suppliers/supplier.prefab.dart';

GoRouter createRouter({String initialLocation = '/products'}) => GoRouter(
      initialLocation: initialLocation,
      routes: [
        // The shell shows a navigation bar (phone) or rail (wider screens)
        // with a destination per top-level entity (PF-83). The destinations
        // are generated; the app adds its own, hand-written one.
        prefabShellRoute(
          destinations: [
            ...$productDestinations,
            ...$reportDestinations,
            ...$supplierDestinations,
            aboutDestination,
          ],
          routes: [
            GoRoute(
                path: '/', builder: (context, state) => const LandingScreen()),
            ...$productRoutes,
            ...$reviewRoutes,
            ...$replyRoutes,
            ...$reportRoutes,
            ...$supplierRoutes,
            ...$contactRoutes,
          ],
        ),
      ],
    );

/// A hand-written destination of the shell: the landing screen, first in the
/// menu. Any screen of the app can join the shell like this; a route outside
/// the shell's `routes` leaves it.
const aboutDestination = PrefabDestination(
  label: 'About',
  icon: Icons.info_outline,
  path: '/',
  order: -1,
);

void main() => runApp(
      ProviderScope(
        overrides: [
          prefabDioProvider.overrideWithValue(createMockDio()),
          prefabBackendProvider.overrideWithValue(exampleBackend),
        ],
        child: const ExampleApp(initialLocation: '/'),
      ),
    );

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key, this.initialLocation = '/products', this.theme});

  final String initialLocation;

  /// Overrides the app theme (the tests use it to set a [PrefabTheme]).
  final ThemeData? theme;

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  late final GoRouter _router =
      createRouter(initialLocation: widget.initialLocation);

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Prefab Flutter Example',
        theme: widget.theme ??
            ThemeData(
              extensions: const [
                // Generated screens read their layout from PrefabTheme.
                PrefabTheme(listPadding: EdgeInsets.symmetric(vertical: 8)),
              ],
            ),
        routerConfig: _router,
      );
}

/// The first screen of the live demo: says that the data is a mock.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  static const repositoryUrl = 'https://github.com/stijnvanbael/prefab_flutter';

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Prefab Flutter demo')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Generated user interfaces',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  const Text(
                    'Every screen in this demo is generated from annotated '
                    'Dart classes. The data is a mock kept in memory: nothing '
                    'is saved on a server, and reloading the page resets it.',
                  ),
                  const SizedBox(height: 16),
                  const Text('Source code:'),
                  const SelectableText(repositoryUrl),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => context.go('/products'),
                    child: const Text('Open the demo'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
