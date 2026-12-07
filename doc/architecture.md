# Architecture

FLauncher is a Flutter app with a Kotlin host. The Flutter side draws the whole home screen and manages state.
The Kotlin side reads installed apps and launches them. Data is stored in a drift (SQLite) database and in
SharedPreferences.

## Layers

| Layer | Files | Role |
|---|---|---|
| Startup | `lib/main.dart`, `lib/flauncher_app.dart` | Boots the app and builds the provider tree. `WallpaperService` is wired to `SettingsService` in a `ChangeNotifierProxyProvider`. |
| Home UI | `lib/flauncher.dart`, `lib/widgets/` | Wallpaper or gradient, then category rows or grids, the clock column, the top bar and weather. |
| Settings UI | `lib/widgets/settings/`, `lib/widgets/right_panel_dialog.dart` | Side panels for settings, gradients, weather and the app list. |
| State | `lib/providers/*_service.dart` | `ChangeNotifier`s: `AppsService`, `SettingsService`, `WallpaperService`, `WeatherService`. |
| Persistence | `lib/database.dart` | drift tables `Apps` (with `banner` and `icon` blobs), `Categories`, `AppsCategories`. Schema version 6. |
| Preferences | `SharedPreferences` | Settings, gradient choice, cached weather place and report. |
| Native bridge | `lib/flauncher_channel.dart` | One wrapper over a MethodChannel (`getApplications`, `launchApp`, ...) and an EventChannel (package added, changed or removed). |
| Native host | `android/app/src/main/kotlin/me/efesser/flauncher/MainActivity.kt` | Reads installed apps, builds their banner and icon PNGs, launches apps and reports package events. |
| Weather | `lib/weather/`, `lib/providers/weather_service.dart` | `WeatherSource` interface with a neutral model. `OpenMeteoSource` is the only implementation. |

## Data flow

### Installed apps
1. `AppsService._init` calls `_refreshState`.
2. `_refreshState` calls `FLauncherChannel.getApplications()`. Kotlin returns one map per launchable activity,
   including banner and icon PNG bytes (null when Android can't load the drawable).
3. Dart compares them with the stored rows (`listApplications`). Only new or changed apps are written with
   `persistApps`, and uninstalled ones deleted; the apps are read again only if something was written. A package
   with several activities keeps its last one. Native code caps images at 320 px (banners) and 192 px (icons).
4. Categories are read with `listCategoriesWithVisiblePackageNames`, which selects no image columns.
   `AppsService` fills them with the `App`s it already holds, so each app's images are in memory once. Category
   changes reload only the categories; reload the apps first when app rows change.
5. Package events from the EventChannel upsert or delete the affected apps, then reload both.

### Categories and grouping
- `groupByAppCategory` in `apps_service.dart` groups apps by Android's category through `classifyApp`
  (`lib/app_classifier.dart`).
- Categories are created only when the database is created for the first time.
- Order and sorting are set in the database query.

### Settings and wallpaper
- `SettingsService` holds preferences. The gradient UUID selects a gradient from `FLauncherGradients`.
- A picked wallpaper image is downscaled to at most 1920 px on each side, stored in the documents directory
  and replaces the gradient. The home screen decodes it at screen width. Choosing a gradient deletes the image.
- `SettingsService.wallpaperFit` (`WallpaperFit.fill`, `fit` or `stretch`, default `fill`) lays out the image and
  applies at once, without decoding it again. `fit` aligns the image left, where the panels cover less, and fills
  the bars with the last chosen gradient. The Wallpaper panel offers the setting only while an image is set.
- Without an image, the home screen draws the gradient and holds no image bytes.

### Weather
- `WeatherService` loads the cached place and report, refreshes on construction and then runs a `Timer`:
  every 30 minutes after success, every minute after failure.
- Network access goes through `WeatherSource`, so another provider can replace Open-Meteo without UI changes.

### Focus and navigation
- Every focusable home item is wrapped in `HomeFocusTarget`, which registers it with the focus controller
  (`lib/widgets/home_focus.dart`).
- Navigation rules are pure functions in `lib/home_navigation.dart`, so they are tested without widgets.
- OK and long-press handling lives in `FocusKeyboardListener`.

## Native bridge

`FLauncherChannel` is the only Dart code that talks to the platform. It exposes these calls:
- MethodChannel: applications, launching, app info, uninstall, wallpaper and get-content checks.
- EventChannel: package added, changed or removed. `MainActivity` registers `LauncherApps` callbacks and
  unregisters them in `onDestroy`.

Image bytes cross this boundary as `Uint8List`s in a single message. See [performance.md](performance.md).

## Database

- Schema version 6 (drift). `lib/database.g.dart` is generated; run `dart run build_runner build` after
  changing tables.
- A schema change needs a version bump, a migration, a new file in `moor_schemas/` and a migration test.
- Version 6 changed only data: it moved existing categories to 4-column grids.

## Theme and design tokens

- `lib/design_tokens.dart` holds surfaces, spacing, radii and motion timings.
- `lib/theme.dart` is a Material 3 theme with the Catppuccin Mocha palette and the bundled fonts in `fonts/`.
- Focus is shown with `FocusDecoration`: a 3 px mauve ring, a soft glow and a 1.05 scale.

## Testing

`test/` mirrors `lib/`. Mocks and fixtures (`fakeApp`, `fakeCategory`) are in `test/mocks.dart`. Mocks are
generated from `@GenerateMocks` into `test/mocks.mocks.dart`.
