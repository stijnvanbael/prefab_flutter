import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prefab_flutter_example/main.dart';
import 'package:prefab_flutter_example/mock_backend.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

void main() {
  testWidgets('PF-82 the landing says the data is a mock and opens the list',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefabDioProvider.overrideWithValue(createMockDio())],
        child: const ExampleApp(initialLocation: '/'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('reloading the page resets it'), findsOneWidget);
    expect(find.text(LandingScreen.repositoryUrl), findsOneWidget);

    await tester.tap(find.text('Open the demo'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.more_vert), findsWidgets);
  });
}
