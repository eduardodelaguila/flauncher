# CLAUDE.md

Personal-use fork of FLauncher, an Android TV launcher. Flutter 3.50, Kotlin host, provider, drift, Catppuccin Mocha.
It is not distributed. The app name stays "FLauncher".

## Save tokens
- Never read or grep into generated files: `lib/database.g.dart`, `test/mocks.mocks.dart`, `test/generated/`,
  `moor_schemas/`, `build/`, `.dart_tool/`, `pubspec.lock`.
- Skip `future-ui/` (design drafts, not part of the app) unless asked.
- Dart files start with a ~17 line GPL header: read from line 18, and keep the header on new files.
- Use the map below, then search for symbols. Read line ranges of large files instead of whole files.
- Send build and test output to a log file; only search or print the failures.
- Don't spawn subagents unless asked.

## Map
| Area | Files |
|---|---|
| Startup, providers | `lib/main.dart`, `lib/flauncher_app.dart` |
| Home screen | `lib/flauncher.dart`, `lib/widgets/{category_row,apps_grid,app_card,empty_category_card,section_header}.dart`, `lib/widgets/home/{side_column,clock_card,weather_card,top_bar,panel}.dart`, `lib/category_style.dart` |
| D-pad focus | `lib/widgets/home_focus.dart` (controller), `lib/home_navigation.dart` (pure rules) |
| Focus visuals, theme | `lib/widgets/{focus_decoration,ensure_visible}.dart`, `lib/theme.dart`, `lib/design_tokens.dart`, `lib/gradients.dart`, `fonts/` |
| Weather | `lib/weather/{weather_source,open_meteo_source}.dart` (source interface and Open-Meteo), `lib/providers/weather_service.dart`, `lib/widgets/settings/{weather_panel_page,city_search_dialog}.dart` |
| Remote OK / long press | `lib/widgets/focus_keyboard_listener.dart`, `lib/actions.dart` |
| App dialogs | `lib/widgets/{application_info_panel,add_to_category_dialog,add_category_dialog}.dart` |
| App icons | `lib/widgets/app_icon.dart` (shared icon with fallback when the bytes are missing) |
| Documentation | `doc/` (architecture, reusable components, performance); index in `doc/README.md` |
| Settings | `lib/widgets/settings/`, `lib/widgets/right_panel_dialog.dart` |
| State | `lib/providers/{apps,settings,wallpaper}_service.dart` |
| Default grouping | `lib/app_classifier.dart` |
| Database (drift, schema 6) | `lib/database.dart` |
| Native bridge | `lib/flauncher_channel.dart`, `android/app/src/main/kotlin/me/efesser/flauncher/` |
| Tests | `test/` mirrors `lib/`; mocks and `fakeApp`/`fakeCategory` in `test/mocks.dart` |

## Conventions
- Line length 120. Format only the files you touched: `dart format -l 120 <files>`.
- Every focusable item on the home screen must be wrapped in `HomeFocusTarget`; don't add `autofocus` there.
- Dialogs opened by holding OK need `IgnoreValidationKeyRepeats`.
- After changing `@GenerateMocks` or tables: `dart run build_runner build`.
- A schema change needs a version bump, a migration, a new file in `moor_schemas/` and a migration test.
- Documentation is part of the change: any code change that affects architecture (layers, data flow, providers,
  native bridge, database) or reusable code (shared widgets, utilities, tokens, base classes) must update the
  matching file in `doc/` in the same commit, and add new reusable parts to `doc/reusable_components.md`.
  Follow Dart conventions: `doc/` at the package root, Markdown files, `README.md` as the index, and dartdoc
  `///` comments on public symbols. Don't document incidental changes.

## Commands
Never run builds or the full test suite directly in the IDE shell: it has OOM-killed Android Studio.
Run them as a capped service, from the project root:

```bash
D=/tmp/flauncher-test; mkdir -p $D
E=""; for v in PATH JAVA_HOME ANDROID_HOME ANDROID_SDK_ROOT; do [ -n "${!v}" ] && E="$E --setenv=$v"; done
systemd-run --user --unit=flauncher-build --collect $E -p WorkingDirectory="$PWD" \
  -p MemoryMax=5G -p MemorySwapMax=1G -p OOMScoreAdjust=800 -p Nice=10 \
  -p StandardOutput=truncate:$D/build.log -p StandardError=inherit \
  -p Environment='"GRADLE_OPTS=-Dorg.gradle.daemon=false -Dorg.gradle.project.kotlin.compiler.execution.strategy=in-process"' \
  /bin/bash -c '<command>; echo "exit=$?"'
```

- Test: `flutter test --concurrency=2 -r failures-only` (123 tests passed on 2026-12-05)
- Build: `flutter build apk --release --target-platform android-arm` (about 40 s)
- Poll with calls under 25 s until `exit=` appears in `$D/build.log`.
- `flutter analyze <touched files>`: the whole project already has many info/warning findings.

Without `android/key.properties` the release APK is unsigned. Sign with the debug keystore, then install:

```bash
$HOME/Android/Sdk/build-tools/36.0.0/apksigner sign --ks $HOME/.android/debug.keystore --ks-pass pass:android \
  --out /tmp/flauncher-test/flauncher-release.apk build/app/outputs/flutter-apk/app-release.apk
adb -s <tv-address> install -r /tmp/flauncher-test/flauncher-release.apk
```

## Testing on the TV
- Drive it with `adb shell input keyevent` (D-pad 19-22, OK 23, Back 4).
- `adb` cannot hold a key; simulate a hold on a card with `input swipe x y x y 1500`.
- The TV holds the user's real layout: restore anything you move, hide or remove.

## Git
- `origin` is the user's fork, `upstream` the original (push disabled).
- Work on `feat/modernization`. Never push to `master`; push with an explicit branch: `git push origin feat/modernization`.

## Notes
- `.gitlab-ci.yml` is inherited from upstream and targets an old Flutter; don't rely on it.
- Impeller is disabled on purpose (native crash on PowerVR TVs).
