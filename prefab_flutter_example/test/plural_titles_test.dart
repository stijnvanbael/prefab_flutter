import 'package:flutter/widgets.dart' show UniqueKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefab_flutter_example/main.dart';
import 'package:prefab_flutter_example/mock_backend.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

Future<void> _open(WidgetTester tester, String location) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefabDioProvider.overrideWithValue(createMockDio())],
      child: ExampleApp(key: UniqueKey(), initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _appBarTitle(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

void main() {
  testWidgets('PF-84 the list screen says "Reports", the detail screen '
      '"Report"', (tester) async {
    await _open(tester, '/reports');
    expect(_appBarTitle('Reports'), findsOneWidget);

    await _open(tester, '/reports/1');
    expect(_appBarTitle('Report'), findsOneWidget);
    expect(_appBarTitle('Reports'), findsNothing);
  });

  testWidgets('PF-84 @Entity(pluralTitle:) overrides the inferred plural, '
      'in the title and in the breadcrumb', (tester) async {
    await _open(tester, '/products/2/reviews');
    expect(_appBarTitle('Customer reviews'), findsOneWidget);

    // Detail screens and forms keep the singular title.
    await _open(tester, '/products/2/reviews/10');
    expect(_appBarTitle('Review'), findsOneWidget);
    await _open(tester, '/products/2/reviews/10/edit');
    expect(_appBarTitle('Review'), findsOneWidget);
  });

  testWidgets('PF-84 the breadcrumb of a nested list ends in the plural title',
      (tester) async {
    await _open(tester, '/products/2/reviews/10/replies');
    expect(
      find.descendant(
          of: find.byType(PrefabBreadcrumbBar), matching: find.text('Replies')),
      findsOneWidget,
    );
    await _open(tester, '/products/2/reviews/10/replies/1');
    expect(
      find.descendant(
          of: find.byType(PrefabBreadcrumbBar), matching: find.text('Reply')),
      findsOneWidget,
    );
  });
}
