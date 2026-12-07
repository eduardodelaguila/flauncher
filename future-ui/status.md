# UI overhaul: status and plan

Paused on 2026-12-05, during the TV check of phase 5.

## Status
| Phase | Scope | State |
|---|---|---|
| 0 | Fork remotes, `feat/modernization` branch | Done, pushed |
| 1 | Design tokens, fonts, Material 3 theme | Done, pushed, checked on TV |
| 2 | Two-column shell, clock, top bar | Done, pushed, checked on TV (one commit with phase 3) |
| 3 | Category tabs and navigation | Done, pushed, checked on TV |
| 4 | Section headers, tiles, 4-column grid, database v6 | Done, pushed, checked on TV |
| 5 | Weather | Done, pushed; **TV check pending** (final phase) |
| 6 | Polish and docs | Done, pushed (Mocha Crust option, CLAUDE.md map) |

TV testing is postponed to a final pass, because the TV is not nearby. Code checks run on the host only:
142 tests pass and the release APK builds.

### Phase 5 as left
- Code is in the working tree: `lib/weather/`, `lib/providers/weather_service.dart`,
  `lib/widgets/home/weather_card.dart`, `lib/widgets/settings/{weather_panel_page,city_search_dialog}.dart`,
  wiring in `flauncher.dart`, `flauncher_app.dart` and the settings pages, `http` dependency, `INTERNET`
  permission, Open-Meteo credit, and tests.
- All 142 tests passed. `flutter analyze` on the new files reported only info-level findings.
- The release build is installed on the TV. Checked there: the card without a city.
- **Not checked on the TV:** Settings → Weather, the city search and its on-screen keyboard, real data from
  Open-Meteo, the filled card, units, removing the city. No city has been set.

### To look at when resuming
- While sending keys to reach Settings → Weather (Up, Left, OK, Down x4), Apple TV was launched instead. The
  timing points to the OK of that sequence, which means Up and Left may not have moved the focus from the first
  card. The cause is unknown: repeat it one key at a time, with a screenshot after each, and rule out a
  navigation bug before committing phase 5.

### Remaining
1. Finish the TV check of phase 5, then commit and `git push origin feat/modernization`.
2. Phase 6.

### Notes from the implementation
- `dart format` rewrites touched files in the current Dart style, so their diffs are larger than the change.
- `moor_schemas/moor_schema_v6.json` is a copy of v5 on purpose (v6 only changes data). The output of
  `drift_dev schema dump` uses another format and broke the migration tests.
- The IDE shell times out after about 25 s: start long builds as in `CLAUDE.md` and poll.

## Plan

### Decisions
- Design source: `catppuccin_tv_design_system.md` and `catppuccin_tv_launcher/code.html`.
- The new UI replaces the old one. The mockup's "Add-on Widgets" area is not part of this release.
- Tiles keep each app's 16:9 banner (icon + name when there is none).
- Tabs filter as soon as they get the focus. "All Apps" stacks every category section.
- Weather: Open-Meteo with a chosen city; the code must accept other sources later.
- Wallpaper or gradient stays, behind slightly translucent panels.
- Focus: mauve, 3 px ring, soft glow, 1.05 zoom.
- Rows and grids stay configurable; 4-column grids by default; existing categories switched once.
- Sizes are scaled for a 960x540 dp screen. Left column panel only as tall as its cards.
- Weather in °C and km/h with a switch to °F and mph, refreshed every 30 minutes, last result cached.
- Git: work on `feat/modernization`, never push to `master`.

### Navigation rules
- Top bar: Left/Right wrap across `All Apps, categories…, settings`. Settings doesn't change the filter.
- Tab: Down or OK enters the apps (remembered card). Up goes to the last visible section.
- Apps: Left/Right wrap per row or grid line. Up from the first section goes to the selected tab. Down from the
  last section goes to the first. With a single section, that wrap keeps the column.
- Each section remembers its card. If the focused element disappears, focus moves to its neighbour, falling back
  to "All Apps".

### Phase 6: polish
- Restyle `right_panel_dialog.dart`, app dialogs and settings pages where the theme isn't enough.
- Add a solid "Mocha Crust" choice to `lib/gradients.dart`, without changing the current choice.
- Update the map in `CLAUDE.md` (`lib/widgets/home/`, `lib/weather/`, design tokens, database schema 6).

### Verification for each phase
- Format touched files and run `flutter analyze` on them.
- Tests and release build only in the capped service described in `CLAUDE.md`.
- Sign, install on the TV, drive it with key events and screenshots, and restore any change to the user's layout.
- Commit and push `feat/modernization`.
