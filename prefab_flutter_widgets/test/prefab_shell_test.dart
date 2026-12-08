import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

const _destinations = [
  PrefabDestination(label: 'Reports', icon: Icons.assessment, path: '/reports'),
  PrefabDestination(
      label: 'Products', icon: Icons.inventory_2, path: '/products', order: -1),
  PrefabDestination(label: 'Stats', icon: Icons.bar_chart, path: '/stats'),
];

Future<GoRouter> _pump(WidgetTester tester, Size size,
    {String initial = '/products'}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
          path: '/', builder: (context, state) => const Text('Landing page')),
      prefabShellRoute(destinations: _destinations, routes: [
        for (final d in _destinations)
          GoRoute(
            path: d.path,
            builder: (context, state) => Text('Screen ${d.label}'),
            routes: [
              GoRoute(
                  path: ':id',
                  builder: (context, state) =>
                      Text('Detail ${d.label} ${state.pathParameters['id']}')),
            ],
          ),
      ]),
    ],
  );
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
  return router;
}

void main() {
  group('PF-83 PrefabShell', () {
    testWidgets('AC#2 a phone width shows a bottom navigation bar',
        (tester) async {
      await _pump(tester, const Size(400, 800));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('Screen Products'), findsOneWidget);
    });

    testWidgets('AC#2 tablet and desktop widths show a navigation rail',
        (tester) async {
      await _pump(tester, const Size(800, 600));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isFalse);

      await _pump(tester, const Size(1400, 900));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isTrue);
    });

    testWidgets('destinations are sorted by order, then as given',
        (tester) async {
      await _pump(tester, const Size(400, 800));
      final labels = tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((d) => d.label)
          .toList();
      expect(labels, ['Products', 'Reports', 'Stats']);
    });

    testWidgets('tapping a destination goes to its path', (tester) async {
      final router = await _pump(tester, const Size(400, 800));
      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/reports');
      expect(find.text('Screen Reports'), findsOneWidget);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 1);
    });

    testWidgets('a path below a destination keeps it selected',
        (tester) async {
      await _pump(tester, const Size(800, 600), initial: '/stats/7');
      expect(find.text('Detail Stats 7'), findsOneWidget);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.selectedIndex, 2);
    });

    testWidgets('a location outside the destinations has no navigation',
        (tester) async {
      await _pump(tester, const Size(800, 600), initial: '/');
      expect(find.text('Landing page'), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
    });

    test('selectedIndex matches whole segments and the longest path', () {
      const sorted = [
        PrefabDestination(label: 'A', icon: Icons.add, path: '/a'),
        PrefabDestination(label: 'AB', icon: Icons.add, path: '/a/b'),
      ];
      expect(PrefabShell.selectedIndex(sorted, '/a'), 0);
      expect(PrefabShell.selectedIndex(sorted, '/a/b/1'), 1);
      expect(PrefabShell.selectedIndex(sorted, '/a/c'), 0);
      expect(PrefabShell.selectedIndex(sorted, '/ab'), -1);
    });
  });
}
