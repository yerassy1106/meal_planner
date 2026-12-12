import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/today/today_notifier.dart';
import 'package:meal_planner/features/today/today_screen.dart';

import 'support/host_app.dart';
import 'support/stubs.dart';

void main() {
  testWidgets('503 shows error, Retry shows today meals', (tester) async {
    final plan = StubPlanRepository()..error = const ServerException('503');
    final recipes = StubRecipeRepository(items: [makeRecipe('1')]);
    await tester.pumpWidget(
      hostApp(home: const TodayScreen(), today: TodayNotifier(plan, recipes)),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('The server has a problem. Try again later.'),
      findsOneWidget,
    );
    plan.error = null;
    plan.items.add(makeEntry('1'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Handi'), findsOneWidget);
  });
}