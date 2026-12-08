import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prefab_flutter_example/main.dart';
import 'package:prefab_flutter_example/mock_backend.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

void main() {
  for (final location in ['/products/abc', '/products/2/reviews/abc']) {
    testWidgets('PF-81 $location shows not-found instead of throwing',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [prefabDioProvider.overrideWithValue(createMockDio())],
          child: ExampleApp(initialLocation: location),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(PrefabNotFoundScreen), findsOneWidget);
      expect(find.text('Not found'), findsOneWidget);
    });
  }
}
