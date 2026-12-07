# Reusable components

Shared parts to reuse before writing new code. Paths are relative to `lib/`. Update this page when a shared
symbol is added, moved, renamed or changes its contract.

## Home focus and navigation

| Symbol | File | Use it for |
|---|---|---|
| `HomeFocusTarget` | `widgets/home_focus.dart` | Wrap every focusable home item. Required for D-pad navigation. |
| Focus controller | `widgets/home_focus.dart` | Tracks focus and remembers the last card per section. |
| `HomeSection`, `HomePosition` | `home_navigation.dart` | Pure navigation rules (wrapping, moving between sections). Test without widgets. |
| `FocusKeyboardListener` | `widgets/focus_keyboard_listener.dart` | Handles OK press and long press. Wrap a focusable with it. |
| `IgnoreValidationKeyRepeats` | `widgets/focus_keyboard_listener.dart` | Wrap dialogs that open on a long press, so key repeats don't trigger them. |

## Focus visuals and layout

| Symbol | File | Use it for |
|---|---|---|
| `FocusDecoration` | `widgets/focus_decoration.dart` | Focus ring, glow and scale for a focusable. |
| `EnsureVisible` | `widgets/ensure_visible.dart` | Scrolls a focused child into view. |
| `Panel` | `widgets/home/panel.dart` | Rounded, slightly translucent surface for home panels. |
| `SectionHeader` | `widgets/home/section_header.dart` | Section title with icon and app count. |
| `AppIcon` | `widgets/app_icon.dart` | An app's icon from its stored PNG bytes, with a generic fallback when the bytes are null. Takes `width` and/or `height` like `Image.memory`, and decodes at that size. Pass at least one. |

## Theme and tokens

| Symbol | File | Use it for |
|---|---|---|
| `Surfaces`, `Spacing`, `Radii`, `Motion` | `design_tokens.dart` | Colours of surface tiers, spacing, corner radii and animation timings. Don't hard-code these values. |
| Theme | `theme.dart` | Material 3 theme with the Catppuccin Mocha palette and bundled fonts. |
| `FLauncherGradients`, `FLauncherGradient` | `gradients.dart` | Built-in gradient wallpapers, including the solid Mocha Crust. |
| `categoryStyle` | `category_style.dart` | Icon and colour for a category by name. |

## App data and grouping

| Symbol | File | Use it for |
|---|---|---|
| `classifyApp`, `AppGroup`, `AndroidAppCategory` | `app_classifier.dart` | Default grouping of apps from Android's category. |
| `AppsService` | `providers/apps_service.dart` | The app list, categories and all changes to them. Use it instead of writing to the database from widgets. |
| `CategoryWithApps` | `database.dart` | A category with its visible apps, in order. The `App`s are shared with `AppsService.applications`. |
| `CategoryWithPackageNames` | `database.dart` | The same without app data, as read from the database. |
| `FLauncherChannel` | `flauncher_channel.dart` | The only wrapper over the native MethodChannel and EventChannel. |

## Weather

| Symbol | File | Use it for |
|---|---|---|
| `WeatherSource` | `weather/weather_source.dart` | Interface for a weather provider. Returns neutral `Place` and `WeatherReport` models. |
| `OpenMeteoSource` | `weather/open_meteo_source.dart` | The Open-Meteo implementation. |
| `WeatherService` | `providers/weather_service.dart` | Refresh timer, cache and the current place and report. |

## Dialogs and panels

| Symbol | File | Use it for |
|---|---|---|
| `RightPanelDialog` | `widgets/right_panel_dialog.dart` | Side panel used by settings and app info. Its surface is a `Material`, so focus highlights show. |
| `ApplicationInfoPanel` | `widgets/application_info_panel.dart` | App actions: open, hide, move, remove, uninstall. |
| `AddToCategoryDialog` | `widgets/add_to_category_dialog.dart` | Picks a category for an app. |
