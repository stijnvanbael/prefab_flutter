import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

enum Color { red, green, blue }

Widget _app(Widget child) =>
    MaterialApp(home: Scaffold(body: Form(child: child)));

void main() {
  group('PrefabTagsField (PF-79)', () {
    testWidgets('adds a tag with Enter and with the add button, once',
        (tester) async {
      var value = <String>['a'];
      await tester.pumpWidget(_app(PrefabTagsField(
        label: 'Tags',
        initialValue: value,
        onChanged: (v) => value = v,
      )));
      expect(find.widgetWithText(InputChip, 'a'), findsOneWidget);

      await tester.enterText(find.byType(TextField), ' b ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(value, ['a', 'b']);

      await tester.enterText(find.byType(TextField), 'c');
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(value, ['a', 'b', 'c']);

      await tester.enterText(find.byType(TextField), 'a');
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(value, ['a', 'b', 'c']);
    });

    testWidgets('removes a tag with its delete icon', (tester) async {
      var value = <String>['a', 'b'];
      await tester.pumpWidget(_app(PrefabTagsField(
        label: 'Tags',
        initialValue: value,
        onChanged: (v) => value = v,
      )));
      await tester.tap(find.descendant(
        of: find.widgetWithText(InputChip, 'a'),
        matching: find.byTooltip('Delete'),
      ));
      await tester.pump();
      expect(value, ['b']);
      expect(find.widgetWithText(InputChip, 'a'), findsNothing);
    });

    testWidgets('follows a new initial value of the parent', (tester) async {
      Widget field(List<String> v) => _app(
          PrefabTagsField(label: 'Tags', initialValue: v, onChanged: (_) {}));
      await tester.pumpWidget(field(['a']));
      expect(find.widgetWithText(InputChip, 'a'), findsOneWidget);
      await tester.pumpWidget(field(['x', 'y']));
      expect(find.widgetWithText(InputChip, 'a'), findsNothing);
      expect(find.widgetWithText(InputChip, 'y'), findsOneWidget);
    });

    testWidgets('shows the validator message', (tester) async {
      final key = GlobalKey<FormState>();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Form(
            key: key,
            child: PrefabTagsField(
              label: 'Tags',
              initialValue: const [],
              onChanged: (_) {},
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
          ),
        ),
      ));
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
    });
  });

  group('PrefabMultiSelectField (PF-79)', () {
    testWidgets('selects values in the order of the options', (tester) async {
      var value = <Color>[];
      await tester.pumpWidget(_app(PrefabMultiSelectField<Color>(
        label: 'Colors',
        options: Color.values,
        initialValue: value,
        onChanged: (v) => value = v,
        labelOf: (c) => c.name,
      )));
      await tester.tap(find.text('blue'));
      await tester.pump();
      await tester.tap(find.text('red'));
      await tester.pump();
      expect(value, [Color.red, Color.blue]);

      await tester.tap(find.text('blue'));
      await tester.pump();
      expect(value, [Color.red]);
    });

    testWidgets('marks the initial values as selected', (tester) async {
      await tester.pumpWidget(_app(PrefabMultiSelectField<Color>(
        label: 'Colors',
        options: Color.values,
        initialValue: const [Color.green],
        onChanged: (_) {},
        labelOf: (c) => c.name,
      )));
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'green'))
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'red'))
            .selected,
        isFalse,
      );
    });
  });

  group('PrefabChipList (PF-79)', () {
    testWidgets('shows a chip per value', (tester) async {
      await tester.pumpWidget(_app(const PrefabChipList(values: ['x', 'y'])));
      expect(find.byType(Chip), findsNWidgets(2));
    });

    testWidgets('shows an em dash for an empty or null list', (tester) async {
      await tester.pumpWidget(_app(const PrefabChipList(values: [])));
      expect(find.text('—'), findsOneWidget);
      await tester.pumpWidget(_app(const PrefabChipList(values: null)));
      expect(find.text('—'), findsOneWidget);
    });
  });
}
