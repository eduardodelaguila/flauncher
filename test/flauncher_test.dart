/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'dart:ui';

import 'package:flauncher/database.dart';
import 'package:flauncher/flauncher.dart';
import 'package:flauncher/gradients.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/app_card.dart';
import 'package:flauncher/widgets/application_info_panel.dart';
import 'package:flauncher/widgets/apps_grid.dart';
import 'package:flauncher/widgets/category_row.dart';
import 'package:flauncher/widgets/settings/settings_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flauncher/providers/weather_service.dart';
import 'package:flauncher/weather/weather_source.dart';
import 'package:flauncher/widgets/home_focus.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:transparent_image/transparent_image.dart';

import 'fake_weather_source.dart';
import 'mocks.dart';
import 'mocks.mocks.dart';

MockSettingsService _mockSettingsService() {
  final settingsService = MockSettingsService();
  when(settingsService.wallpaperFit).thenReturn(WallpaperFit.fill);
  return settingsService;
}

void main() {
  setUpAll(() async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized() as TestWidgetsFlutterBinding;
    // The size of a 1080p TV, in logical pixels
    binding.platformDispatcher.views.first.physicalSize = Size(960, 540);
    binding.platformDispatcher.views.first.devicePixelRatio = 1.0;
    // Scale-down the font size because the font 'Ahem' used when running tests is much wider than Roboto
    binding.platformDispatcher.textScaleFactorTestValue = 0.8;
  });

  testWidgets("Home page shows categories with apps", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = _mockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    final favoritesCategory = fakeCategory(name: "Favorites", order: 0, type: CategoryType.row);
    final applicationsCategory = fakeCategory(name: "Applications", order: 1);
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(favoritesCategory, [
        fakeApp(
          packageName: "me.efesser.flauncher.1",
          name: "FLauncher 1",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: null,
        ),
      ]),
      CategoryWithApps(applicationsCategory, [
        fakeApp(
          packageName: "me.efesser.flauncher.2",
          name: "FLauncher 2",
          version: "2.0.0",
          banner: kTransparentImage,
          icon: null,
        ),
      ]),
    ]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

    // A tab and a section title for each category
    expect(find.text("All Apps"), findsOneWidget);
    expect(find.text("Applications"), findsNWidgets(2));
    expect(find.text("Favorites"), findsNWidgets(2));
    expect(find.byType(AppsGrid), findsOneWidget);
    expect(find.byKey(Key("${applicationsCategory.id}-me.efesser.flauncher.2")), findsOneWidget);
    expect(find.byType(CategoryRow), findsOneWidget);
    expect(find.byKey(Key("${favoritesCategory.id}-me.efesser.flauncher.1")), findsOneWidget);
    expect(tester.widget(find.byKey(Key("background"))), isA<Container>());
  });

  testWidgets("Home page shows category empty-state", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = _mockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    final applicationsCategory = fakeCategory(name: "Applications", order: 0, type: CategoryType.grid);
    final favoritesCategory = fakeCategory(name: "Favorites", order: 1, type: CategoryType.row);
    when(appsService.categoriesWithApps)
        .thenReturn([CategoryWithApps(applicationsCategory, []), CategoryWithApps(favoritesCategory, [])]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

    expect(find.text("Applications"), findsNWidgets(2));
    expect(find.text("Favorites"), findsNWidgets(2));
    expect(find.byType(CategoryRow), findsOneWidget);
    expect(find.byType(AppsGrid), findsOneWidget);
    expect(find.text("This category is empty."), findsNWidgets(2));
  });

  testWidgets("Home page displays background image", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = _mockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(appsService.categoriesWithApps).thenReturn([]);
    when(wallpaperService.wallpaperBytes).thenReturn(kTransparentImage);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

    expect(tester.widget(find.byKey(Key("background"))), isA<Image>());
  });

  testWidgets("Home page decodes the background at screen width", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = _mockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(appsService.categoriesWithApps).thenReturn([]);
    when(wallpaperService.wallpaperBytes).thenReturn(kTransparentImage);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

    final image = tester.widget<Image>(find.byKey(Key("background")));
    expect(image.image, isA<ResizeImage>());
    expect((image.image as ResizeImage).width, tester.view.physicalSize.width.round());
    expect(image.gaplessPlayback, isTrue);
  });

  for (final (wallpaperFit, boxFit, alignment, bars) in [
    (WallpaperFit.fill, BoxFit.cover, Alignment.center, findsNothing),
    (WallpaperFit.fit, BoxFit.contain, Alignment.centerLeft, findsOneWidget),
    (WallpaperFit.stretch, BoxFit.fill, Alignment.center, findsNothing),
  ]) {
    testWidgets("Home page lays out the background with ${wallpaperFit.name}", (tester) async {
      final wallpaperService = MockWallpaperService();
      final appsService = MockAppsService();
      final settingsService = _mockSettingsService();
      when(appsService.initialized).thenReturn(true);
      when(appsService.categoriesWithApps).thenReturn([]);
      when(wallpaperService.wallpaperBytes).thenReturn(kTransparentImage);
      when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
      when(settingsService.use24HourTimeFormat).thenReturn(false);
      when(settingsService.wallpaperFit).thenReturn(wallpaperFit);

      await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

      final image = tester.widget<Image>(find.byKey(Key("background")));
      expect(image.fit, boxFit);
      expect(image.alignment, alignment);
      expect(find.byKey(Key("background-bars")), bars);
      expect(tester.getSize(find.byKey(Key("background"))), tester.view.physicalSize);
    });
  }

  testWidgets("Home page displays background gradient", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = _mockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(appsService.categoriesWithApps).thenReturn([]);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

    expect(tester.widget(find.byKey(Key("background"))), isA<Container>());
  });

  testWidgets("Home page shows the weather of the chosen place", (tester) async {
    final home = _Home([CategoryWithApps(fakeCategory(name: "Favorites"), _apps("a", 6))]);

    final weatherService = await _pumpWidgetWithProviders(
      tester,
      home.wallpaperService,
      home.appsService,
      home.settingsService,
      weatherPlace: somewhere,
    );

    expect(find.text("Somewhere"), findsOneWidget);
    expect(find.text("Partly cloudy"), findsOneWidget);
    expect(find.text("20°C"), findsOneWidget);
    expect(find.text("H: 25° L: 10°"), findsOneWidget);
    weatherService.dispose();
  });

  testWidgets("Pressing select on settings icon opens SettingsPanel", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = _mockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "Favorites", order: 0), []),
      CategoryWithApps(fakeCategory(name: "Applications", order: 1), []),
    ]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

    // The settings button is reached by wrapping left from the first tab
    await _press(tester, LogicalKeyboardKey.arrowUp);
    await _press(tester, LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.byType(SettingsPanelPage), findsOneWidget);
  });

  testWidgets("Focusing a tab filters the categories and OK enters them", (tester) async {
    final favorites = fakeCategory(name: "Favorites", type: CategoryType.row);
    final music = fakeCategory(name: "Music", type: CategoryType.row);
    final home = _Home([CategoryWithApps(favorites, _apps("a", 3)), CategoryWithApps(music, _apps("b", 3))]);
    await home.pump(tester);

    await _press(tester, LogicalKeyboardKey.arrowUp);
    expect(_focusedItem(), const TabItem(null));
    expect(find.byType(CategoryRow), findsNWidgets(2));

    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    expect(_focusedItem(), TabItem(music.id));
    expect(find.byType(CategoryRow), findsOneWidget);

    await _press(tester, LogicalKeyboardKey.select);
    expect(_focusedApp(), "b.0");
    verifyNever(home.appsService.launchApp(any));

    // Down stays in the only section, up goes back to its tab
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedApp(), "b.1");
    await _press(tester, LogicalKeyboardKey.arrowUp);
    expect(_focusedItem(), TabItem(music.id));

    // Moving to the settings keeps the filter
    await _press(tester, LogicalKeyboardKey.arrowRight);
    expect(_focusedItem(), const SettingsItem());
    expect(find.byType(CategoryRow), findsOneWidget);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    expect(_focusedItem(), const TabItem(null));
    expect(find.byType(CategoryRow), findsNWidgets(2));
  });

  testWidgets("All categories show again when the selected one is deleted", (tester) async {
    final favorites = fakeCategory(name: "Favorites", type: CategoryType.row);
    final music = fakeCategory(name: "Music", type: CategoryType.row);
    final home = _Home([CategoryWithApps(favorites, _apps("a", 3)), CategoryWithApps(music, _apps("b", 3))]);
    await home.pump(tester);
    await _press(tester, LogicalKeyboardKey.arrowUp);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedApp(), "b.0");

    await home.update(tester, [CategoryWithApps(favorites, _apps("a", 3))]);

    expect(_focusedApp(), "a.0");
  });

  testWidgets("Tabs which don't fit scroll to the focused one", (tester) async {
    final categories = List.generate(
      12,
      (index) => CategoryWithApps(fakeCategory(name: "Category $index", type: CategoryType.row), _apps("c$index", 2)),
    );
    final home = _Home(categories);
    await home.pump(tester);

    await _press(tester, LogicalKeyboardKey.arrowUp);
    for (var i = 0; i < 12; i++) {
      await _press(tester, LogicalKeyboardKey.arrowRight);
    }

    expect(_focusedItem(), TabItem(categories.last.category.id));
    _expectFocusedCardOnScreen(tester);
  });

  testWidgets("Left and right wrap around a row longer than the screen", (tester) async {
    final home = _Home([CategoryWithApps(fakeCategory(name: "Favorites", type: CategoryType.row), _apps("a", 12))]);
    await home.pump(tester);
    expect(_focusedApp(), "a.0");

    await _press(tester, LogicalKeyboardKey.arrowLeft);
    expect(_focusedApp(), "a.11");
    _expectFocusedCardOnScreen(tester);

    await _press(tester, LogicalKeyboardKey.arrowRight);
    expect(_focusedApp(), "a.0");
    _expectFocusedCardOnScreen(tester);
  });

  testWidgets("Up and down loop through rows which remember their card", (tester) async {
    final home = _Home([
      CategoryWithApps(fakeCategory(name: "Favorites", type: CategoryType.row), _apps("a", 10)),
      CategoryWithApps(fakeCategory(name: "Music", type: CategoryType.row), _apps("b", 10)),
      CategoryWithApps(fakeCategory(name: "Games", type: CategoryType.row), _apps("c", 3)),
    ]);
    await home.pump(tester);

    await _press(tester, LogicalKeyboardKey.arrowLeft);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedApp(), "b.0");
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.arrowUp);
    expect(_focusedApp(), "a.9");
    _expectFocusedCardOnScreen(tester);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedApp(), "b.1");

    await _press(tester, LogicalKeyboardKey.arrowDown);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedApp(), "a.9");
    _expectFocusedCardOnScreen(tester);

    // The selected tab, then the last row
    await _press(tester, LogicalKeyboardKey.arrowUp);
    expect(_focusedItem(), const TabItem(null));
    await _press(tester, LogicalKeyboardKey.arrowUp);
    expect(_focusedApp(), "c.0");
    _expectFocusedCardOnScreen(tester);
    // A row shorter than the screen is aligned to the left
    expect(
      tester.getTopLeft(find.byType(AppCard).at(20)).dx - tester.getTopLeft(find.byType(CategoryRow).at(2)).dx,
      lessThan(24),
    );
  });

  testWidgets("Holding OK opens the panel on 'Open' without activating it", (tester) async {
    final apps = _apps("a", 2);
    final home = _Home([CategoryWithApps(fakeCategory(name: "Favorites", type: CategoryType.row), apps)]);
    await home.pump(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    // The long press is measured with the wall clock
    await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: 600)));
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationInfoPanel), findsOneWidget);

    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    verifyNever(home.appsService.launchApp(any));
    expect(find.byType(ApplicationInfoPanel), findsOneWidget);

    // A new press activates the preselected "Open"
    await _press(tester, LogicalKeyboardKey.select);
    verify(home.appsService.launchApp(apps[0]));
  });

  testWidgets("The neighbouring card gets the focus when the focused one disappears", (tester) async {
    final category = fakeCategory(name: "Favorites", type: CategoryType.row);
    final other = fakeCategory(name: "Music", type: CategoryType.row);
    final apps = _apps("a", 3);
    final home = _Home([CategoryWithApps(category, apps), CategoryWithApps(other, _apps("b", 2))]);
    await home.pump(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);

    await home.update(tester, [
      CategoryWithApps(category, [apps[0], apps[2]]),
      CategoryWithApps(other, _apps("b", 2)),
    ]);
    expect(_focusedApp(), "a.2");

    await home.update(tester, [CategoryWithApps(other, _apps("b", 2))]);
    expect(_focusedApp(), "b.0");
  });

  testWidgets("Pressing select on app opens ApplicationInfoPanel", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = _mockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    final app = fakeApp(
      packageName: "me.efesser.flauncher",
      name: "FLauncher",
      version: "1.0.0",
      banner: kTransparentImage,
      icon: kTransparentImage,
    );
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "Favorites", order: 0), []),
      CategoryWithApps(fakeCategory(name: "Applications", order: 1), [app]),
    ]);
    await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();

    verify(appsService.launchApp(app));
  });

  testWidgets("Long pressing on app opens ApplicationInfoPanel", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = _mockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    final applicationsCategory = fakeCategory(name: "Applications", order: 1);
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "Favorites", order: 0), []),
      CategoryWithApps(applicationsCategory, [
        fakeApp(
          packageName: "me.efesser.flauncher",
          name: "FLauncher",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
    ]);
    await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

    await tester.longPress(find.byKey(Key("${applicationsCategory.id}-me.efesser.flauncher")));
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationInfoPanel), findsOneWidget);
  });

  testWidgets("AppCard moves in grid", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = _mockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    final applicationsCategory = fakeCategory(name: "Applications", order: 1, type: CategoryType.grid);
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "Favorites", order: 0), []),
      CategoryWithApps(applicationsCategory, [
        fakeApp(
          packageName: "me.efesser.flauncher",
          name: "FLauncher",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.flauncher.2",
          name: "FLauncher 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
    ]);
    await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

    await tester.longPress(find.byKey(Key("${applicationsCategory.id}-me.efesser.flauncher")));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    verify(appsService.reorderApplication(applicationsCategory, 0, 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    verify(appsService.saveOrderInCategory(applicationsCategory));
  });

  testWidgets("AppCard moves in row", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = _mockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    final applicationsCategory = fakeCategory(name: "Applications", order: 1, type: CategoryType.row);
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "Favorites", order: 0), []),
      CategoryWithApps(applicationsCategory, [
        fakeApp(
          packageName: "me.efesser.flauncher",
          name: "FLauncher",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.flauncher.2",
          name: "FLauncher 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
    ]);
    await _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

    await tester.longPress(find.byKey(Key("${applicationsCategory.id}-me.efesser.flauncher")));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    verify(appsService.reorderApplication(applicationsCategory, 0, 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    verify(appsService.saveOrderInCategory(applicationsCategory));
  });
}

List<App> _apps(String prefix, int count) => List.generate(
  count,
  (index) => fakeApp(packageName: "$prefix.$index", banner: kTransparentImage, icon: kTransparentImage),
);

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

HomeItem? _focusedItem() =>
    FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<HomeFocusTarget>()?.item;

/// Package name of the focused app card, null when the focus isn't on one.
String? _focusedApp() =>
    FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<AppCard>()?.application.packageName;

void _expectFocusedCardOnScreen(WidgetTester tester) {
  final box = FocusManager.instance.primaryFocus!.context!.findRenderObject() as RenderBox;
  final rect = box.localToGlobal(Offset.zero) & box.size;
  final screen = Offset.zero & tester.view.physicalSize;
  expect(screen.contains(rect.topLeft) && screen.contains(rect.bottomRight), isTrue, reason: "$rect is off screen");
}

/// Home page whose categories can change, notifying listeners like the real service.
class _Home {
  final wallpaperService = MockWallpaperService();
  final appsService = MockAppsService();
  final settingsService = _mockSettingsService();
  final _listeners = <VoidCallback>[];

  _Home(List<CategoryWithApps> categories) {
    when(appsService.initialized).thenReturn(true);
    when(appsService.categoriesWithApps).thenReturn(categories);
    when(appsService.addListener(any)).thenAnswer((invocation) => _listeners.add(invocation.positionalArguments[0]));
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
  }

  Future<void> pump(WidgetTester tester) =>
      _pumpWidgetWithProviders(tester, wallpaperService, appsService, settingsService);

  Future<void> update(WidgetTester tester, List<CategoryWithApps> categories) async {
    when(appsService.categoriesWithApps).thenReturn(categories);
    for (final listener in List.of(_listeners)) {
      listener();
    }
    await tester.pumpAndSettle();
  }
}

/// Returns the weather service, which the caller must dispose when it passes a [weatherPlace].
Future<WeatherService> _pumpWidgetWithProviders(
  WidgetTester tester,
  WallpaperService wallpaperService,
  AppsService appsService,
  SettingsService settingsService, {
  Place? weatherPlace,
}) async {
  final weatherService = await fakeWeatherService();
  if (weatherPlace != null) {
    await weatherService.setPlace(weatherPlace);
  }
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<WeatherService>.value(value: weatherService),
        ChangeNotifierProvider<WallpaperService>.value(value: wallpaperService),
        ChangeNotifierProvider<AppsService>.value(value: appsService),
        ChangeNotifierProvider<SettingsService>.value(value: settingsService),
      ],
      builder: (_, __) => MaterialApp(home: FLauncher()),
    ),
  );
  await tester.pumpAndSettle();
  return weatherService;
}
