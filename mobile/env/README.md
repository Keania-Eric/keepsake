# Build environments

Each file sets the app's build-time config (`lib/core/config/app_config.dart`):

| File | Backend |
|---|---|
| `local.json` | `laravel dev` on this machine (web, iOS simulator, desktop) |
| `android_emulator.json` | the same server, reached from the Android emulator (`10.0.2.2`) |

```
flutter run --dart-define-from-file=env/local.json
```

With no file (plain `flutter run`, tests, goldens), `API_BASE_URL` is empty and the app uses its mock repositories.
Only URLs belong here, never secrets: these values are compiled into the app.
