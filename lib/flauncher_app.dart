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

import 'package:flauncher/actions.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/providers/weather_service.dart';
import 'package:flauncher/theme.dart';
import 'package:flauncher/weather/open_meteo_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database.dart';
import 'flauncher.dart';
import 'flauncher_channel.dart';

class FLauncherApp extends StatelessWidget {
  final SharedPreferences _sharedPreferences;
  final ImagePicker _imagePicker;
  final FLauncherChannel _fLauncherChannel;
  final FLauncherDatabase _fLauncherDatabase;

  FLauncherApp(this._sharedPreferences, this._imagePicker, this._fLauncherChannel, this._fLauncherDatabase);

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => SettingsService(_sharedPreferences), lazy: false),
      ChangeNotifierProvider(create: (_) => AppsService(_fLauncherChannel, _fLauncherDatabase)),
      // The only place which knows where the weather comes from
      ChangeNotifierProvider(create: (_) => WeatherService(_sharedPreferences, OpenMeteoSource())),
      ChangeNotifierProxyProvider<SettingsService, WallpaperService>(
        create: (_) => WallpaperService(_imagePicker, _fLauncherChannel),
        update: (_, settingsService, wallpaperService) => wallpaperService!..settingsService = settingsService,
      ),
    ],
    child: MaterialApp(
      shortcuts: {
        ...WidgetsApp.defaultShortcuts,
        SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.gameButtonB): PrioritizedIntents(
          orderedIntents: [DismissIntent(), BackIntent()],
        ),
      },
      actions: {...WidgetsApp.defaultActions, DirectionalFocusIntent: SoundFeedbackDirectionalFocusAction()},
      title: 'FLauncher',
      theme: fLauncherTheme(),
      home: Builder(
        builder: (context) => WillPopScope(
          onWillPop: () => shouldPopScope(context),
          child: Actions(actions: {BackIntent: BackAction(context, systemNavigator: true)}, child: FLauncher()),
        ),
      ),
    ),
  );
}
