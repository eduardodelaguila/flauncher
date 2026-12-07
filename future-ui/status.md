# UI overhaul: status and plan

All phases are done. Weather was checked on the TV on 2026-12-07.

## Status
| Phase | Scope | State |
|---|---|---|
| 0 | Fork remotes, `feat/modernization` branch | Done, pushed |
| 1 | Design tokens, fonts, Material 3 theme | Done, pushed, checked on TV |
| 2 | Two-column shell, clock, top bar | Done, pushed, checked on TV (one commit with phase 3) |
| 3 | Category tabs and navigation | Done, pushed, checked on TV |
| 4 | Section headers, tiles, 4-column grid, database v6 | Done, pushed, checked on TV |
| 5 | Weather | Done, pushed, checked on TV (2026-12-07) |
| 6 | Polish and docs | Done, pushed (Mocha Crust option, CLAUDE.md map) |

The TV check of weather covered the city search and keyboard, real Open-Meteo data, the units switch,
persistence after a restart and removing the city. It led to two fixes in the settings panels: switches and list
tiles now show the focus, and Settings opens with the first entry focused.

An earlier key sequence launched Apple TV. Repeating it one key at a time did not reproduce it; the cause was
never confirmed.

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
