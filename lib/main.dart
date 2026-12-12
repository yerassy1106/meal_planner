import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:meal_planner/app.dart';
import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/app_navigator.dart';
import 'package:meal_planner/core/env.dart';
import 'package:meal_planner/core/storage/cache_store.dart';
import 'package:meal_planner/core/storage/file_cache_store.dart';
import 'package:meal_planner/core/storage/memory_cache_store.dart';
import 'package:meal_planner/core/storage/file_photo_store.dart';
import 'package:meal_planner/core/storage/memory_photo_store.dart';
import 'package:meal_planner/core/storage/memory_token_storage.dart';
import 'package:meal_planner/core/storage/photo_store.dart';
import 'package:meal_planner/core/storage/secure_token_storage.dart';
import 'package:meal_planner/core/storage/token_storage.dart';
import 'package:meal_planner/features/meal_plan/fake_meal_plan_repository.dart';
import 'package:meal_planner/features/meal_plan/http_meal_plan_repository.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_notifier.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_repository.dart';
import 'package:meal_planner/features/profile/auth_notifier.dart';
import 'package:meal_planner/features/profile/fake_auth_repository.dart';
import 'package:meal_planner/features/profile/profile_photo_notifier.dart';
import 'package:meal_planner/features/profile/settings_notifier.dart';
import 'package:meal_planner/features/recipes/fake_recipe_repository.dart';
import 'package:meal_planner/features/recipes/http_recipe_repository.dart';
import 'package:meal_planner/features/recipes/recipe_repository.dart';
import 'package:meal_planner/features/recipes/recipes_notifier.dart';
import 'package:meal_planner/features/today/today_notifier.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _signOut(AuthNotifier auth) async {
  await auth.logout();
  appNavigatorKey.currentState?.popUntil((route) => route.isFirst);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final TokenStorage storage =
      Env.useFakes ? MemoryTokenStorage() : SecureTokenStorage();
  // В web нет папки документов: кэш живёт в памяти. На телефоне это файл.
  final CacheStore cache = kIsWeb ? MemoryCacheStore() : FileCacheStore();
  final PhotoStore photos =
      kIsWeb ? MemoryPhotoStore() : FilePhotoStore(prefs);
  final auth = AuthNotifier(FakeAuthRepository(), storage, prefs);
  unawaited(auth.restore());
  final RecipeRepository recipes = Env.useFakes
      ? FakeRecipeRepository(stale: Env.fakeOffline)
      : HttpRecipeRepository(ApiClient(host: Env.mealDbHost), cache);
  final MealPlanRepository plan = Env.useFakes
      ? FakeMealPlanRepository()
      : HttpMealPlanRepository(
          ApiClient(
            host: Env.mockApiHost,
            tokens: storage,
            onUnauthorized: () => unawaited(_signOut(auth)),
          ),
        );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => SettingsNotifier(prefs)),
        ChangeNotifierProvider(
          create: (_) => ProfilePhotoNotifier(photos)..restore(),
        ),
        ChangeNotifierProvider(create: (_) => RecipesNotifier(recipes)),
        ChangeNotifierProvider(create: (_) => MealPlanNotifier(plan)..load()),
        ChangeNotifierProvider(create: (_) => TodayNotifier(plan, recipes)),
      ],
      child: const MealPlannerApp(),
    ),
  );
}