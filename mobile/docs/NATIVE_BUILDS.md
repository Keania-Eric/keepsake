# Native builds

## Android (this Linux machine)
- Java 21 (Temurin) in `~/.local/jdk-21`; Android SDK in `~/Android/Sdk` (platform 36, build tools 36.1, NDK 28.2, emulator). `JAVA_HOME`, `ANDROID_HOME` and PATH are set in `~/.bashrc`; `flutter config` points at both.
- Google's `sdkmanager` now runs the "Android CLI", which collects usage data unless told not to: run it as `android --no-metrics sdk …`.
- Emulator `keepsake_phone` (Pixel 8, Android 16, Google Play image). The emulator won't use this machine's NVIDIA/AMD drivers and falls back to software rendering, which crashed it twice mid-session; start it with `emulator -avd keepsake_phone -no-metrics -gpu swiftshader_indirect` and expect the odd crash. A real phone is the better device test. Then from `mobile/`:
  `flutter run --dart-define-from-file=env/android_emulator.json` (the emulator reaches this machine's server at `10.0.2.2:8000`).
- A real phone: USB debugging on, `adb devices` lists it. It reaches the server on this machine's LAN address: copy `env/android_emulator.json` to a file with `http://<LAN IP>:8000` and run `laravel dev` bound to `0.0.0.0`.
- Debug builds allow plain `http` (local server only, `src/debug/AndroidManifest.xml`); release builds need HTTPS.
- Permissions in the final build: internet, photos (images only, with Android 14's "selected photos"), photo location. Video and the secure-storage plugin's fingerprint permissions are removed in `src/main/AndroidManifest.xml`.
- Release: `flutter build apk --release` (64 MB, all ABIs; an app bundle splits it per device) builds and launches. Code shrinking needed `android/app/proguard-rules.pro` for OkHttp's optional TLS providers (via the Paystack SDK).
- First build ~11 min (downloads Gradle, libraries and CMake); later builds take seconds.
- Before Play Store: a release keystore (`android/key.properties`, git-ignored) and its SHA-1 in the Google **Android** OAuth client; today release builds are signed with the debug key.

## iOS (needs a Mac)
iOS can't be built on Linux. On a Mac with Xcode 26 and the Flutter SDK:
1. `flutter build ios` once from `mobile/` (Swift Package Manager is on; no CocoaPods needed for most plugins).
2. Xcode › Runner › Signing & Capabilities: pick the Apple Developer team, keep bundle ID `com.keepsake.app`, add **Sign in with Apple**.
3. `ios/Runner/Info.plist`: add the Google iOS client's reversed client ID as a `CFBundleURLTypes` scheme (env/README.md).
4. Simulator: the server at `http://localhost:8000` works (local addresses are exempt from App Transport Security). A real iPhone needs the Mac's LAN address, as for Android.
5. Already set: iOS 15 minimum, display name, photo-library wording.

Paid Apple Developer membership is needed for TestFlight and for installs that last longer than 7 days.
