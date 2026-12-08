import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefab_flutter_example/main.dart';
import 'package:prefab_flutter_example/product.prefab.dart';
import 'package:prefab_flutter_example/report.prefab.dart';
import 'package:prefab_flutter_example/mock_backend.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

Future<void> _pump(WidgetTester tester, Size size,
    {String initialLocation = '/products'}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefabDioProvider.overrideWithValue(createMockDio())],
      child: ExampleApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('PF-83 app shell', () {
    testWidgets(
        'AC#1/AC#2 a phone shows a bottom bar with the top-level entities, '
        'not the nested ones', (tester) async {
      await _pump(tester, const Size(400, 800));

      expect(find.byType(NavigationRail), findsNothing);
      final labels = tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((d) => d.label)
          .toList();
      // About (hand-written, order -1), Products and Suppliers (order 0, in
      // the order of the list), Reports (order 1).
      expect(labels, ['About', 'Products', 'Supplier', 'Reports']);
      expect(find.byIcon(Icons.inventory_2), findsOneWidget);
      expect(find.byIcon(Icons.folder_outlined), findsOneWidget);
    });

    testWidgets('AC#2 a desktop shows a navigation rail', (tester) async {
      await _pump(tester, const Size(1400, 900));

      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(NavigationRail), findsOneWidget);
    });

    testWidgets('the destinations lead to the generated lists',
        (tester) async {
      await _pump(tester, const Size(400, 800));

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(find.byType(ReportListScreen), findsOneWidget);

      await tester.tap(find.text('Products'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductListScreen), findsOneWidget);

      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(find.byType(LandingScreen), findsOneWidget);
    });

    testWidgets('a nested screen keeps its top-level destination selected',
        (tester) async {
      await _pump(tester, const Size(400, 800),
          initialLocation: '/products/1/reviews');

      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 1);
    });
  });
}
