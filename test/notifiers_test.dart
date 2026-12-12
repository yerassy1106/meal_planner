import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_notifier.dart';
import 'package:meal_planner/features/recipes/recipe_result.dart';
import 'package:meal_planner/features/recipes/recipes_notifier.dart';
import 'package:meal_planner/features/today/today_notifier.dart';

import 'support/stubs.dart';

void main() {
  group('MealPlanNotifier', () {
    test('failed load sets error and stops loading', () async {
      final repo = StubPlanRepository()..error = const NoConnectionException();
      final n = MealPlanNotifier(repo);
      await n.load();
      expect(n.error, isA<NoConnectionException>());
      expect(n.loading, isFalse);
    });

    test('failed remove keeps the item and returns the error', () async {
      final repo = StubPlanRepository(items: [makeEntry('1')]);
      final n = MealPlanNotifier(repo);
      await n.load();
      repo.error = const ServerException();
      final result = await n.remove(n.items.first);
      expect(result, isA<ServerException>());
      expect(n.items, hasLength(1));
    });

    test('remove with 404 counts as success and drops the item', () async {
      final repo = StubPlanRepository(items: [makeEntry('1')]);
      final n = MealPlanNotifier(repo);
      await n.load();
      repo.error = const NotFoundException();
      final result = await n.remove(n.items.first);
      expect(result, isNull);
      expect(n.items, isEmpty);
    });

    test('edit with 404 drops the item and returns NotFound', () async {
      final repo = StubPlanRepository(items: [makeEntry('1')]);
      final n = MealPlanNotifier(repo);
      await n.load();
      repo.error = const NotFoundException();
      final result = await n.edit(n.items.first.copyWith(servings: 3));
      expect(result, isA<NotFoundException>());
      expect(n.items, isEmpty);
    });
  });

  group('RecipesNotifier', () {
    test('error is stored and stale mark is cleared', () async {
      final repo = StubRecipeRepository()..error = const ServerException();
      final n = RecipesNotifier(repo);
      await n.load();
      expect(n.error, isA<ServerException>());
      expect(n.staleSince, isNull);
    });

    test('result from cache sets staleSince', () async {
      final saved = DateTime(2026, 12, 10, 8);
      final repo = StubRecipeRepository()
        ..onSearch = (_) async =>
            RecipeResult(items: [makeRecipe('1')], savedAt: saved);
      final n = RecipesNotifier(repo);
      await n.load();
      expect(n.staleSince, saved);
      expect(n.items, hasLength(1));
    });

    test('late answer of an old request is ignored', () async {
      final first = Completer<RecipeResult>();
      final repo = StubRecipeRepository()
        ..onSearch = (q) => q == 'a'
            ? first.future
            : Future.value(RecipeResult(items: [makeRecipe('2')]));
      final n = RecipesNotifier(repo);
      final slow = n.load('a');
      await n.load('b');
      first.complete(RecipeResult(items: [makeRecipe('1')]));
      await slow;
      expect(n.items.single.id, '2');
    });
  });

  group('TodayNotifier', () {
    test('joins today entries with recipes, ignores other days', () async {
      final now = DateTime(2026, 12, 10, 12);
      final plan = StubPlanRepository(
        items: [
          makeEntry('1', day: now),
          makeEntry('2', recipeId: '99', day: now),
          makeEntry('3', day: DateTime(2020)),
        ],
      );
      final recipes = StubRecipeRepository(items: [makeRecipe('1')]);
      final n = TodayNotifier(plan, recipes, clock: () => now);
      await n.load();
      expect(n.items, hasLength(2));
      expect(n.items.firstWhere((i) => i.entry.id == '1').recipe, isNotNull);
    });

    test('recipe missing in catalog is not an error', () async {
      final now = DateTime(2026, 12, 10, 12);
      final plan = StubPlanRepository(
        items: [makeEntry('2', recipeId: '99', day: now)],
      );
      final n = TodayNotifier(plan, StubRecipeRepository(), clock: () => now);
      await n.load();
      expect(n.error, isNull);
      expect(n.items.single.recipe, isNull);
    });

    test('plan error is stored', () async {
      final plan = StubPlanRepository()..error = const ServerException();
      final n = TodayNotifier(plan, StubRecipeRepository());
      await n.load();
      expect(n.error, isA<ServerException>());
    });
  });
}