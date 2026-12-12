# Packages

| Package | Why | Where it is used |
|---------|-----|------------------|
| `provider` | Sharing `ChangeNotifier` state with widgets. | `main.dart`, all screens |
| `http` | HTTP requests; `MockClient` in tests. | `core/api/api_client.dart`, tests |
| `flutter_secure_storage` | Safe storage for the auth token. | `core/storage/secure_token_storage.dart` |
| `shared_preferences` | Small settings: theme, email, photo path. | `settings_notifier.dart`, `auth_notifier.dart`, `file_photo_store.dart` |
| `path_provider` | Documents directory for the cache and the photo. | `file_cache_store.dart`, `file_photo_store.dart` |
| `url_launcher` | Opening the YouTube link in an external app. | `recipe_detail_screen.dart` |
| `image_picker` | Taking the profile photo with the camera. | `profile_avatar.dart`, photo stores |
| `permission_handler` | Camera permission and opening app settings. | `profile_avatar.dart` |
| `package_info_plus` | Real version and build number in About. | `about_screen.dart` |
| `cupertino_icons` | Default Flutter icon font (from the template). | not used directly |
| `flutter_lints` (dev) | Lint rules for `flutter analyze`. | `analysis_options.yaml` |