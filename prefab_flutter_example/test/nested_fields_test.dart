import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefab_flutter_example/main.dart';
import 'package:prefab_flutter_example/mock_backend.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

/// PF-79: the scaffolded `Supplier` has a list of strings (`tags`), a list of
/// enum values (`channels`), a list of numbers and two objects. The lists of
/// strings and enums are edited as chips; the rest is shown, and kept when the
/// form saves.
Future<void> _pumpApp(WidgetTester tester, String location) async {
  // Tall enough for the whole form: a ListView builds only what is visible.
  tester.view
    ..physicalSize = const Size(800, 3000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefabDioProvider.overrideWithValue(createMockDio())],
      child: ExampleApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _chip(String label) => find.widgetWithText(Chip, label);

void main() {
  testWidgets('PF-79 the detail screen shows lists as chips and objects as '
      'text', (tester) async {
    await _pumpApp(tester, '/suppliers/1');
    expect(_chip('tools'), findsOneWidget);
    expect(_chip('preferred'), findsOneWidget);
    expect(_chip('email'), findsOneWidget);
    expect(_chip('phone'), findsOneWidget);
    expect(_chip('4'), findsOneWidget);
    // The embedded classes show their values in one line.
    expect(find.text('Main Street 1, Brussels'), findsOneWidget);
    expect(find.text('Bureau Veritas, true'), findsOneWidget);
  });

  testWidgets('PF-79 an empty list and a missing object show an em dash',
      (tester) async {
    await _pumpApp(tester, '/suppliers/2');
    expect(find.text('—'), findsWidgets);
    expect(find.byType(Chip), findsNothing);
  });

  testWidgets('PF-79 the edit form edits tags and channels and keeps the '
      'objects', (tester) async {
    await _pumpApp(tester, '/suppliers/1/edit');
    // Prefilled chips.
    expect(find.widgetWithText(InputChip, 'tools'), findsOneWidget);
    expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'email'))
        .selected, isTrue);
    // No form field for what is only shown.
    expect(find.text('Address'), findsNothing);
    expect(find.text('Quality Scores'), findsNothing);

    await tester.enterText(find.widgetWithText(TextField, 'Tags'), 'urgent');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.widgetWithText(InputChip, 'tools'),
      matching: find.byTooltip('Delete'),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'portal'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'phone'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // The detail screen shows the saved lists.
    expect(_chip('urgent'), findsOneWidget);
    expect(_chip('tools'), findsNothing);
    expect(_chip('portal'), findsOneWidget);
    expect(_chip('email'), findsOneWidget);
    expect(_chip('phone'), findsNothing);
  });

  testWidgets('PF-79 a saved supplier keeps its address and audit',
      (tester) async {
    await _pumpApp(tester, '/suppliers/1/edit');
    await tester.enterText(find.widgetWithText(TextField, 'Tags'), 'urgent');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Back on the detail screen.
    expect(_chip('urgent'), findsOneWidget);
    expect(_chip('tools'), findsOneWidget);
    expect(find.text('Main Street 1, Brussels'), findsOneWidget);
    expect(find.text('Bureau Veritas, true'), findsOneWidget);
  });

  testWidgets('PF-79 the create form has the chips, not the objects',
      (tester) async {
    await _pumpApp(tester, '/suppliers/create');
    expect(find.widgetWithText(TextField, 'Tags'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'portal'), findsOneWidget);
    expect(find.text('Address'), findsNothing);
  });
}
