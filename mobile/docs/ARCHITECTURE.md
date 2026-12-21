# Architecture

> Provisional until Phase 2 (Figma inspection) confirms the app's real requirements. Revisit the **State** section if the design shows heavy cross-screen shared state, offline sync, or complex async flows.

## Goals
1. Pixel-faithful UI built from a single token-driven design system.
2. Frontend-only today. Swapping mock data for real APIs later should touch only `data/`.
3. Keep it small. Every package and layer must earn its place.

## Layers
| Layer | Location | Responsibility |
|---|---|---|
| Design system | `lib/core/theme`, `lib/core/widgets` | Tokens, ThemeData and reusable components. The only place visual constants live. |
| Features | `lib/features/<feature>` | Screen (layout), view model (state and commands) and feature-local widgets. |
| Data | `lib/data` | Immutable models and abstract repositories. `Mock*Repository` (in-memory, with optional delay) for tests, goldens and offline work; `HttpAuthRepository`, `HttpBookRepository` and `HttpPhotoRepository` call the backend through `data/api/` (`ApiClient`, `SessionStore`, `book_json.dart`) when `API_BASE_URL` is set; books and photos use the signed-in token. `data/photos/` holds the photo sources: `DevicePhotoSource` (`photo_manager`, iOS/Android) and `BundledPhotoSource` (demo photos for web and tests). Every photo is drawn through `photoImage()` in `core/utils/photo_image.dart`. |
| Config | `lib/core/config` | Build-time settings from `--dart-define-from-file=env/<name>.json` (see `env/README.md`). With no `API_BASE_URL` the app runs on mocks. |
| App shell | `lib/app.dart`, `lib/core/router` | `MaterialApp.router`, theme and routes. `SignInGuard` (go_router `onEnter`) keeps signed-out users out of every route after 03 Pick. |

Dependencies only point downward: features → core / data. Features never import other features. Shared widgets go to `core/widgets`.

## State management: MVVM with ChangeNotifier (Flutter's official guide)
- A frontend-only app with mock data mostly has **screen-local UI state** (tabs, form input, loading, empty and error states). `ChangeNotifier` + `ListenableBuilder` cover that with zero dependencies.
- `provider` is used only to inject repositories and view models down the tree. It is tiny and maintained by the Flutter team.
- **Why not Riverpod or Bloc?** Both are good, but they add concepts and (often) codegen that this scope doesn't need yet. The repository interface is the seam that matters for future integration, and MVVM keeps it clean. Re-evaluate if real-time data, caching or complex async dependencies arrive with the backend.
- View model pattern: expose `final` getters plus a sealed `ViewState` (`loading | empty | error | data`) where a screen has async content. Screens switch on it, so every screen states its loading, empty and error UI explicitly.

## Navigation
- `go_router` brings declarative routes, deep-link readiness, `StatefulShellRoute` for bottom tabs (each tab keeps its own stack) and per-route custom transitions. The raw Navigator 2.0 API would need far more code for the same result.
- Route paths and names are constants in `core/router/routes.dart`. Page transitions come from Figma prototype settings, implemented once in `transitions.dart`.

## Design tokens → Flutter
| Figma | Flutter |
|---|---|
| Colour variables and styles | `AppColors` (const) plus a `ThemeExtension<AppColorScheme>` if light/dark modes exist |
| Text styles | `AppTypography` → `TextTheme` + extension for non-Material styles |
| Spacing / Auto-layout gaps | `AppSpacing` (`xs…xxl`, from the Figma scale) |
| Corner radii | `AppRadii` |
| Effects (shadows, blurs) | `AppShadows` (`List<BoxShadow>`) |
| Prototype animations | `AppMotion` (durations, curves) |

Access them through `BuildContext` extensions (`context.colors`, `context.text`) so screens stay terse.

## Assets
`assets/{fonts,icons,images,illustrations}`, declared by folder in `pubspec.yaml`. SVG goes through `flutter_svg`. Raster images use 1x/2x/3x variants and are compressed before committing. Generated constants for asset paths live in `core/utils/assets.dart`. This is a hand-written class, so no codegen is needed.

## Testing
- **Unit:** view models and formatters.
- **Widget:** each shared component (states, taps, semantics) and each screen's state switching.
- **Golden:** one per screen state, rendered at the Figma frame size with real fonts. These are the visual-regression baseline and the input to Figma comparison. Use plain `matchesGoldenFile` with no golden package (`golden_toolkit` is discontinued, and `alchemist` is unnecessary at this scale).
