import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:meal_planner/core/storage/memory_token_storage.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_notifier.dart';
import 'package:meal_planner/features/profile/auth_gate.dart';
import 'package:meal_planner/features/profile/auth_notifier.dart';
import 'package:meal_planner/features/profile/fake_auth_repository.dart';
import 'package:meal_planner/features/profile/login_screen.dart';
import 'package:meal_planner/features/recipes/recipes_notifier.dart';
import 'package:meal_planner/features/recipes/recipes_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/host_app.dart';
import 'support/stubs.dart';

void main() {
  late SharedPreferences prefs;
  late MemoryTokenStorage storage;
  late AuthNotifier auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    storage = MemoryTokenStorage();
    auth = AuthNotifier(FakeAuthRepository(), storage, prefs);
  });

  Widget gate() => hostApp(
        home: const AuthGate(),
        auth: auth,
        recipes: RecipesNotifier(StubRecipeRepository()),
        plan: MealPlanNotifier(StubPlanRepository()),
      );

  testWidgets('no token: login screen', (tester) async {
    await tester.pumpWidget(gate());
    await auth.restore();
    await tester.pump();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('token saved: recipes screen', (tester) async {
    await storage.write('token');
    await tester.pumpWidget(gate());
    await auth.restore();
    await tester.pumpAndSettle();
    expect(find.byType(RecipesScreen), findsOneWidget);
  });

  testWidgets('login form validates empty fields', (tester) async {
    await tester.pumpWidget(gate());
    await auth.restore();
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('At least 6 characters'), findsOneWidget);
  });
}