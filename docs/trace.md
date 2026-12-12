# Trace: requirement to code and test

| Requirement | What | Code | Test |
|-------------|------|------|------|
| F5 | Today screen, data from two resources | `features/today/` | `test/today_screen_test.dart`, `test/today_item_test.dart` |
| R16 | Getters in the model | `TodayItem.title`, `TodayItem.details`, `Recipe.ingredientCount` | `test/today_item_test.dart` |
| R18 | Badge with `select` | `features/meal_plan/plan_badge_button.dart` | - |
| R30, F9 | Offline cache and stale banner | `features/recipes/http_recipe_repository.dart`, `core/ui/stale_banner.dart` | `test/http_recipe_repository_test.dart`, `test/format_age_test.dart` |
| R31, R32 | Profile photo and permissions | `features/profile/profile_avatar.dart`, `core/storage/*photo_store.dart` | - |
| F6, R22 | Layout from 600 px | `recipes_screen.dart`, `recipe_detail_screen.dart` | - |
| R27 | Pull to refresh | `recipes_screen.dart`, `meal_plan_screen.dart` | - |
| F10 | Large font without overflow | `core/ui/empty_view.dart`, `core/ui/error_view.dart` | - |
| F7 | Delete asks first | `meal_plan_screen.dart` | `test/meal_plan_screen_test.dart` |
| R12 | Late answer ignored | `recipes_notifier.dart` (`_requestId`) | `test/notifiers_test.dart` |
| R35-R37 | Tests, lints | `test/`, `analysis_options.yaml` | `flutter test` |
| F12, F13 | Layer check | `tool/check_layers.sh` | run by hand |