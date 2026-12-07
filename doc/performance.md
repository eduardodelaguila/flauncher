# Performance and memory

Memory-heavy operations on a low-RAM Android TV, what has been fixed and what is still open. Measure with
`adb shell dumpsys meminfo me.efesser.flauncher` before and after a change.

## Current state

- **Background:** gradient by default. The gradient holds no image bytes. A picked wallpaper is downscaled
  to at most 1920 px on each side when picked, and decoded at screen width.
- **Icons and banners:** decoded close to their size on screen (`AppIcon`, `AppCard`). Images are never
  upscaled, so a stock 320x180 banner, about the size of a tile on a 1080p TV, saves little. Icons and
  oversized banners benefit.
- **App data:** each `App`, with its image bytes, is held once and shared by the app list and the categories.
- **Image cache:** capped at 40 MB and 200 images in `main.dart`.

## Measurements

2026-12-07, test TV (1080p), release builds installed with `--no-incremental`, the user's layout, mean of three
cold starts followed by D-pad moves through the rows (`dumpsys meminfo`, in MB):

| Row | Before (`7b7a72e`) | After (`f518858`) | Change |
|---|---|---|---|
| Total PSS | 160.6 | 145.7 | -14.9 |
| Graphics | 89.7 | 79.2 | -10.5 |
| Native heap | 16.6 | 16.0 | -0.6 (within noise) |

The three changes were measured together, so the saving isn't split between them. Only compare builds installed
the same way: an incremental install gave different totals.

Capping the native image size and skipping unchanged apps (same day, same method) changed no memory row
beyond noise: total PSS 145.0 to 145.9, graphics 80.2 to 79.1. What they did change, on a TV with 23 apps:
- Stored images went from 774 KB to 550 KB (8 apps had oversized ones).
- A normal start writes no app to the database (checked on two consecutive starts).

### Picked wallpaper

2026-12-07, same TV, a 6960x4640 JPEG (1.4 MB), mean of three cold starts without D-pad moves (in MB). Don't
compare these with the table above, which used another method.

| Build | Total PSS | Graphics |
|---|---|---|
| Gradient, no wallpaper | 193.8 | 68.6 |
| Photo, before (full-size file, full-size decode) | 488.4 | 443.3 |
| Photo, decode at screen width only (same full-size file) | 212.8 | 97.9 |
| Photo, also downscaled when picked | 227.3 | 97.8 |

The decode width is what saves the memory. Downscaling at pick time shrinks the stored file and the bytes held
in memory (1.4 MB to 263 KB, 1920x1280); it doesn't change graphics memory, and the total PSS difference
between the last two rows is within the spread of single runs (167 to 238).

### Wallpaper fit

2026-12-07, same TV, mean of three cold starts, each followed by 24 D-pad moves (about 250 frames). Memory is
read before the moves, in MB; frame times are in ms. Taken with a temporary `addTimingsCallback` log in a
release build.

| Image and mode | Total PSS | Graphics | Raster median | Raster 90th percentile |
|---|---|---|---|---|
| Portrait, `fill` | 236.9 | 98.2 | 3.6 | 5.8 |
| Portrait, `fit` | 230.1 | 98.3 | 3.6 | 6.3 |
| Portrait, `stretch` | 234.0 | 97.8 | 3.6 | 6.5 |
| Landscape, `fit` | 212.4 | 98.0 | 3.6 | 6.5 |
| Gradient, no image | 193.4 | 67.6 | 10.6 | 17.7 |

Build time was 1.2 ms (median) in every case. The fit mode changes neither graphics memory nor raster time.
The gradient alone rasterized slower than any image, with some frames over the 16.7 ms budget of 60 Hz; the
cause hasn't been investigated.

## Memory-heavy operations

| Operation | Where | Status |
|---|---|---|
| Native code encodes banner and icon PNGs for every app in one message | `MainActivity.kt` `drawableToByteArray` | Reduced. Longest side capped (banners 320 px, icons 192 px), bitmaps recycled. Still one message. |
| Blobs loaded for categories and held several times | `database.dart`, `apps_service.dart` | Fixed. Categories read package names only and reuse the `App`s of `listApplications`. |
| Every app is re-persisted, with its blobs, on every start | `apps_service.dart` `_refreshState` | Fixed. Only new or changed apps are written; images are compared byte by byte. |
| Banners and icons decoded at full size | `widgets/app_card.dart`, `widgets/app_icon.dart` | Fixed. Decoded with `ResizeImage` at the size on screen. |
| Settings app list is not lazy | `widgets/settings/applications_panel_page.dart` (`ListView(children:)`) | Open. Low impact: the panel is open only briefly. |
| Category rows build all cards at once | `widgets/category_row.dart` | Kept on purpose, for focus traversal. |
| Image cache at defaults (about 100 MB) | `main.dart` | Fixed: 40 MB and 200 images. Raise it if scrolling re-decodes visibly. |
| Picked wallpaper decoded at full size | `flauncher.dart` `_wallpaper`, `providers/wallpaper_service.dart` `pickWallpaper` | Fixed. Downscaled when picked and decoded with `cacheWidth`. A wallpaper picked earlier keeps its full-size file but is decoded at screen width. |

## Fixed

- **Null icon crash.** Three call sites force-unwrapped `icon`, which can be null. They now use `AppIcon`
  (`widgets/app_icon.dart`) or a guarded fallback in `app_card.dart`. Tests: `test/widgets/app_icon_test.dart`
  and the no-icon case in `test/widgets/application_info_panel_test.dart`.

## Guidance for new code

- Don't pass full-size images to `Image.memory`. Decode at the display size.
- Don't select blob columns in queries that only need ids or names.
- Don't keep a second copy of blob data in memory. Share the `App` objects from `AppsService`.
- Put image widgets that are shown in lists behind a lazy builder (`ListView.builder`, `GridView`).
