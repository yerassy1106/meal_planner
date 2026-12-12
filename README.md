# Meal Planner

A Flutter app that helps a student plan meals: browse recipes, add them to a weekly plan and see what to cook today.

## Features

- **Recipes**: search the TheMealDB catalog, with an offline cache.
- **My plan**: full CRUD on a MockAPI.io collection (`meal_plan`).
- **Today**: the plan for today joined with recipe details.
- **Profile**: sign in, theme (System / Light / Dark), profile photo, About.

## Run

```powershell
flutter pub get
flutter run -d edge
```

Without a network (fake data): `flutter run -d edge --dart-define=USE_FAKES=true`

Production values: `flutter run -d edge --dart-define-from-file=env/prod.json`

Fake login: any email and the password `password123`.

## Checks

```powershell
flutter analyze
flutter test
& "C:\Program Files\Git\bin\bash.exe" tool/check_layers.sh
```

## Structure

```
lib/
  core/       api client, storage, shared UI, env
  features/
    recipes/    catalog (TheMealDB)
    meal_plan/  collection (MockAPI)
    profile/    login, settings, About
    today/      today's plan with recipes
docs/         decisions, packages, trace
```

See `docs/` for decisions and requirement tracing, and `CHANGELOG.md` for versions.