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

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/settings/applications_panel_page.dart';
import 'package:flauncher/widgets/settings/categories_panel_page.dart';
import 'package:flauncher/widgets/settings/flauncher_about_dialog.dart';
import 'package:flauncher/widgets/settings/settings_panel_page.dart';
import 'package:flauncher/widgets/settings/wallpaper_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../mocks.mocks.dart';

void main() {
  setUpAll(() async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = Size(1280, 720);
    binding.platformDispatcher.views.first.devicePixelRatio = 1.0;
    // Scale-down the font size because the font 'Ahem' used when running tests is much wider than Roboto
    binding.platformDispatcher.textScaleFactorTestValue = 0.8;
  });

  testWidgets("'Applications' opens ApplicationsPanelPage", (tester) async {
    final settingsService = MockSettingsService();
    final appsService = MockAppsService();
    when(appsService.categoriesWithApps).thenReturn([]);
    when(appsService.applications).thenReturn([]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(tester, settingsService, appsService);

    await _pressDownThenEnter(tester, 1);
    expect(find.byKey(Key("ApplicationsPanelPage")), findsOneWidget);
  });

  testWidgets("'Categories' opens CategoriesPanelPage", (tester) async {
    final settingsService = MockSettingsService();
    final appsService = MockAppsService();
    when(appsService.categoriesWithApps).thenReturn([]);
    when(appsService.applications).thenReturn([]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(tester, settingsService, appsService);

    await _pressDownThenEnter(tester, 2);
    expect(find.byKey(Key("CategoriesPanelPage")), findsOneWidget);
  });

  testWidgets("'Wallpaper' navigates to WallpaperPanelPage", (tester) async {
    final settingsService = MockSettingsService();
    final appsService = MockAppsService();
    when(appsService.categoriesWithApps).thenReturn([]);
    when(appsService.applications).thenReturn([]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(tester, settingsService, appsService);

    await _pressDownThenEnter(tester, 3);
    expect(find.byKey(Key("WallpaperPanelPage")), findsOneWidget);
  });

  testWidgets("'Android settings' calls AppsService", (tester) async {
    final settingsService = MockSettingsService();
    final appsService = MockAppsService();
    when(appsService.categoriesWithApps).thenReturn([]);
    when(appsService.applications).thenReturn([]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(tester, settingsService, appsService);

    await _pressDownThenEnter(tester, 4);
    verify(appsService.openSettings());
  });

  testWidgets("'Use 24-hour time format' toggle calls SettingsService", (tester) async {
    final settingsService = MockSettingsService();
    final appsService = MockAppsService();
    when(appsService.categoriesWithApps).thenReturn([]);
    when(appsService.applications).thenReturn([]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(tester, settingsService, appsService);

    await _pressDownThenEnter(tester, 5);
    verify(settingsService.setUse24HourTimeFormat(true));
  });

  testWidgets("'About FLauncher' opens about dialog", (tester) async {
    final settingsService = MockSettingsService();
    final appsService = MockAppsService();
    when(appsService.categoriesWithApps).thenReturn([]);
    when(appsService.applications).thenReturn([]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    PackageInfo.setMockInitialValues(
      appName: "FLauncher",
      packageName: "me.efesser.flauncher",
      version: "1.0.0",
      buildNumber: "1",
      buildSignature: "",
    );

    await _pumpWidgetWithProviders(tester, settingsService, appsService);

    await _pressDownThenEnter(tester, 6);
    expect(find.byType(FLauncherAboutDialog), findsOneWidget);
  });
}

Future<void> _pressDownThenEnter(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
  }
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}

Future<void> _pumpWidgetWithProviders(
  WidgetTester tester,
  SettingsService settingsService,
  AppsService appsService,
) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsService>.value(value: settingsService),
        ChangeNotifierProvider<AppsService>.value(value: appsService),
      ],
      builder: (_, __) => MaterialApp(
        routes: {
          CategoriesPanelPage.routeName: (_) => Container(key: Key("CategoriesPanelPage")),
          WallpaperPanelPage.routeName: (_) => Container(key: Key("WallpaperPanelPage")),
          ApplicationsPanelPage.routeName: (_) => Container(key: Key("ApplicationsPanelPage")),
        },
        home: Material(child: SettingsPanelPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
