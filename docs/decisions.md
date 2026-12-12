# Decisions

Owner of every decision: Yerassyl (individual project).

| # | Decision | Owner | Rejected alternative |
|---|----------|-------|----------------------|
| 1 | State management with `provider` and `ChangeNotifier`, one notifier per feature. | Yerassyl | Bloc / Riverpod: more code and concepts than a small app needs. |
| 2 | Each resource has an abstract repository with a Fake and an Http implementation, chosen in `main.dart` by `Env.useFakes`. | Yerassyl | Calling `ApiClient` straight from notifiers: hard to test and to demo offline. |
| 3 | Server errors are a `sealed ApiException`, so `messageFor` is an exhaustive `switch`. | Yerassyl | One generic `Exception` with a message string: a new error type would not be caught by the compiler. |
| 4 | The Bearer token is sent only to MockAPI, never to TheMealDB. | Yerassyl | One shared client that adds the token to every request: leaks the token to a third party. |
| 5 | The token lives in `flutter_secure_storage`. | Yerassyl | `shared_preferences`: stores plain text. |
| 6 | The plan list changes only after the server answers. | Yerassyl | Optimistic update: the screen can show data the server rejected. |
| 7 | A 404 on delete counts as success; a 404 on edit removes the entry and shows "This entry is gone". | Yerassyl | Showing a plain error: the user cannot fix it and the stale entry stays in the list. |
| 8 | The catalog cache is a file in `getApplicationDocumentsDirectory()` with a `savedAt` time; the banner shows only when the list came from cache. | Yerassyl | Temp directory: the system may clear it. In-memory cache: lost on restart. |
| 9 | Only the main list (empty query) is cached; offline search filters it by name. | Yerassyl | Caching every query: more storage and no real benefit for a student app. |
| 10 | The profile photo is copied to the documents directory; only its path is kept in prefs. | Yerassyl | Keeping the picker's temp path: the system can delete that file. |
| 11 | The camera permission is requested on tap, with an exhaustive `switch` over all `PermissionStatus` values; `permanentlyDenied` opens a dialog and then `openAppSettings`. | Yerassyl | Asking at app start: the user does not yet know why the app needs the camera. |
| 12 | Wide layout starts at 600 logical px, decided by `LayoutBuilder` and `Breakpoints.wide`. | Yerassyl | `MediaQuery` of the whole screen: ignores the width the parent really gives. |
| 13 | Late answers are ignored with a `_requestId` guard in `RecipesNotifier` and `mounted` checks on screens. | Yerassyl | Cancelling the HTTP request: the `http` package has no cancel. |
| 14 | The Today screen joins plan entries with recipes by `recipeId` inside the model (`TodayItem.join`). | Yerassyl | Joining inside the widget: logic cannot be unit tested. |
| 15 | Environment values come from `--dart-define` and `env/prod.json`. | Yerassyl | Hard-coded hosts: a release build could not be told apart from a dev build. |