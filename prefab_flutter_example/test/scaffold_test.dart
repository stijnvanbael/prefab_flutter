import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefab_flutter_example/main.dart';
import 'package:prefab_flutter_example/mock_backend.dart';
import 'package:prefab_flutter_generator/src/scaffold/scaffold.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

/// PF-75: `lib/suppliers/` was scaffolded from `openapi/suppliers.json` with
/// `dart run prefab_flutter_generator:scaffold`.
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

void main() {
  test('PF-75 the models in lib/suppliers are what the command writes', () {
    final scaffold = scaffoldModels(
      File('openapi/suppliers.json').readAsStringSync(),
    );
    expect(scaffold.files.map((f) => f.name),
        unorderedEquals(
            ['supplier.dart', 'contact.dart', 'enums.dart', 'embedded.dart']));
    for (final f in scaffold.files) {
      expect(File('lib/suppliers/${f.name}').readAsStringSync(), f.content,
          reason: '${f.name} drifted from the scaffold output; regenerate it '
              'with: dart run prefab_flutter_generator:scaffold '
              'openapi/suppliers.json --out lib/suppliers --force');
    }
  });

  testWidgets('PF-75 the scaffolded Supplier has list, create and validators',
      (tester) async {
    await _pumpApp(tester, '/suppliers');
    expect(find.text('Acme Tools'), findsOneWidget);
    expect(find.text('Globex Parts'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    // Derived from the schema: minLength 2, an enum dropdown, a create-only
    // VAT number with a pattern, no field for the server-set creation time.
    expect(find.widgetWithText(TextFormField, 'Vat Number'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Created At'), findsNothing);
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'A');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.textContaining('at least 2'), findsOneWidget);
  });

  testWidgets('PF-75 the scaffolded Contact is nested under its Supplier',
      (tester) async {
    await _pumpApp(tester, '/suppliers/1/contacts');
    expect(find.text('Wile Coyote'), findsOneWidget);
  });

  testWidgets('PF-75 the scaffolded operation opens a form of its parameters',
      (tester) async {
    await _pumpApp(tester, '/suppliers');
    // The default place of an operation is the detail screen.
    await tester.tap(find.text('Acme Tools'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Block'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Reason'), findsOneWidget);

    // minLength 5 of the document's `reason` property.
    await tester.enterText(find.widgetWithText(TextFormField, 'Reason'), 'no');
    await tester.tap(find.descendant(
        of: find.byType(Form), matching: find.text('Block')));
    await tester.pumpAndSettle();
    expect(find.textContaining('at least 5'), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Reason'), 'Late deliveries');
    await tester.tap(find.descendant(
        of: find.byType(Form), matching: find.text('Block')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Reason'), findsNothing);
  });
}
