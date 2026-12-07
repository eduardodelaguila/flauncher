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

import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/settings/gradient_panel_page.dart';
import 'package:flauncher/widgets/settings/wallpaper_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:transparent_image/transparent_image.dart';

import '../../mocks.mocks.dart';

MockWallpaperService _mockWallpaperService() {
  final wallpaperService = MockWallpaperService();
  when(wallpaperService.wallpaperBytes).thenReturn(null);
  return wallpaperService;
}

void main() {
  setUpAll(() async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = Size(1280, 720);
    binding.platformDispatcher.views.first.devicePixelRatio = 1.0;
    // Scale-down the font size because the font 'Ahem' used when running tests is much wider than Roboto
    binding.platformDispatcher.textScaleFactorTestValue = 0.8;
  });

  testWidgets("'Gradient' navigates to GradientPanelPage", (tester) async {
    final wallpaperService = _mockWallpaperService();

    await _pumpWidgetWithProviders(tester, wallpaperService);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byKey(Key("GradientPanelPage")), findsOneWidget);
  });

  group("'Image fit'", () {
    testWidgets("is hidden without a custom image", (tester) async {
      await _pumpWidgetWithProviders(tester, _mockWallpaperService());

      expect(find.text("Image fit"), findsNothing);
    });

    testWidgets("is changed with the remote", (tester) async {
      final wallpaperService = _mockWallpaperService();
      final settingsService = MockSettingsService();
      when(wallpaperService.wallpaperBytes).thenReturn(kTransparentImage);
      when(settingsService.wallpaperFit).thenReturn(WallpaperFit.fill);

      await _pumpWidgetWithProviders(tester, wallpaperService, settingsService);

      // Down past 'Custom', open the menu, then pick the entry below the current one
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      verify(settingsService.setWallpaperFit(WallpaperFit.fit));
    });
  });

  group("'Custom'", () {
    testWidgets("opens file explorer if available", (tester) async {
      final wallpaperService = _mockWallpaperService();

      await _pumpWidgetWithProviders(tester, wallpaperService);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      verify(wallpaperService.pickWallpaper());
    });

    testWidgets("shows snack bar if not file explorer available", (tester) async {
      final wallpaperService = _mockWallpaperService();
      when(wallpaperService.pickWallpaper()).thenAnswer((_) async => throw NoFileExplorerException());

      await _pumpWidgetWithProviders(tester, wallpaperService);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text("Please install a file explorer in order to pick an image."), findsOneWidget);
    });
  });
}

Future<void> _pumpWidgetWithProviders(
  WidgetTester tester,
  WallpaperService wallpaperService, [
  SettingsService? settingsService,
]) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<WallpaperService>.value(value: wallpaperService),
        ChangeNotifierProvider<SettingsService>.value(value: settingsService ?? MockSettingsService()),
      ],
      builder: (_, __) => MaterialApp(
        routes: {
          GradientPanelPage.routeName: (_) => Container(key: Key("GradientPanelPage")),
        },
        home: Scaffold(body: WallpaperPanelPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
