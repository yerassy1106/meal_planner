import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_notifier.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_screen.dart';

import 'support/host_app.dart';
import 'support/stubs.dart';

void main() {
  testWidgets('503 shows error, Retry loads the plan', (tester) async {
    final repo = StubPlanRepository()..error = const ServerException('503');
    await tester.pumpWidget(
      hostApp(home: const MealPlanScreen(), plan: MealPlanNotifier(repo)),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('The server has a problem. Try again later.'),
      findsOneWidget,
    );
    repo.error = null;
    repo.items.add(makeEntry('1'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Handi'), findsOneWidget);
  });

  testWidgets('empty plan shows the empty message', (tester) async {
    await tester.pumpWidget(
      hostApp(
        home: const MealPlanScreen(),
        plan: MealPlanNotifier(StubPlanRepository()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your plan is empty'), findsOneWidget);
  });
}