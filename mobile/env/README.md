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
Only public values belong here (URLs, OAuth client IDs), never secrets: these values are compiled into the app.

| Key | Value |
|---|---|
| `API_BASE_URL` | the mobile API root; empty = mocks |
| `GOOGLE_IOS_CLIENT_ID` | Google Cloud console › Credentials › the **iOS** OAuth client |
| `GOOGLE_SERVER_CLIENT_ID` | the **Web** OAuth client. Android needs it to get an ID token |
| `PAYSTACK_PUBLIC_KEY` | Paystack dashboard › Settings › API Keys: the **public** key (`pk_test_…`) matching the server's secret key. Used by Paystack's sheet on iOS/Android; the web build opens Paystack's checkout page instead |

## Apple and Google sign-in setup
The code is in place (`lib/data/api/social_sign_in.dart`). Each needs account setup before it works:

**Sign in with Apple** (iPhone and Mac only; on Android and web the button explains that)
1. Apple Developer › Identifiers › the app's App ID: tick *Sign in with Apple*.
2. Xcode › Runner target › Signing & Capabilities › *+ Capability* › *Sign in with Apple*. This needs a paid team, so it's not committed yet.
3. Backend `.env`: `APPLE_CLIENT_IDS=<the iOS bundle ID>`.
4. Apple may hand out a private relay email (`…@privaterelay.appleid.com`). Mail to it only arrives from a domain registered in Apple's private email relay settings.

**Google** (iPhone and Android; on web the button explains that)
1. Google Cloud console › Credentials: create OAuth clients for **iOS** (bundle ID), **Android** (package name + the signing SHA-1 of each build type) and **Web**.
2. Put the iOS and Web client IDs in the env file above.
3. `ios/Runner/Info.plist`: add a `CFBundleURLTypes` URL scheme with the iOS client's *reversed* client ID (`com.googleusercontent.apps.…`); see the google_sign_in_ios README.
4. Backend `.env`: `GOOGLE_CLIENT_IDS=<iOS client ID>,<Web client ID>`. iOS tokens name the iOS client and Android tokens the Web client.
