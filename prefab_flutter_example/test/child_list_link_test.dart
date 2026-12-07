import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prefab_flutter_example/main.dart';
import 'package:prefab_flutter_example/mock_backend.dart';
import 'package:prefab_flutter_example/reply.prefab.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

void main() {
  testWidgets(
      'PF-35 the detail screen of a review links to the list of its replies '
      '(a child declared in another file)', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefabDioProvider.overrideWithValue(createMockDio())],
        child: const ExampleApp(initialLocation: '/products/2/reviews/10'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    expect(find.byType(ReplyListScreen), findsOneWidget);
    expect(find.byType(PrefabBreadcrumbBar), findsOneWidget);
  });
}
