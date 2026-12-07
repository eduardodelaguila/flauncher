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

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _use24HourTimeFormatKey = "use_24_hour_time_format";
const _gradientUuidKey = "gradient_uuid";
const _wallpaperFitKey = "wallpaper_fit";

/// How a picked wallpaper is laid out when its aspect ratio differs from the screen's.
///
/// [fill] covers the screen and crops the excess, [fit] shows the whole image, [stretch] distorts it to the screen.
enum WallpaperFit { fill, fit, stretch }

class SettingsService extends ChangeNotifier {
  final SharedPreferences _sharedPreferences;

  bool get use24HourTimeFormat => _sharedPreferences.getBool(_use24HourTimeFormatKey) ?? true;

  String? get gradientUuid => _sharedPreferences.getString(_gradientUuidKey);

  WallpaperFit get wallpaperFit =>
      WallpaperFit.values.asNameMap()[_sharedPreferences.getString(_wallpaperFitKey)] ?? WallpaperFit.fill;

  SettingsService(this._sharedPreferences);

  Future<void> setUse24HourTimeFormat(bool value) async {
    await _sharedPreferences.setBool(_use24HourTimeFormatKey, value);
    notifyListeners();
  }

  Future<void> setWallpaperFit(WallpaperFit value) async {
    await _sharedPreferences.setString(_wallpaperFitKey, value.name);
    notifyListeners();
  }

  Future<void> setGradientUuid(String value) async {
    await _sharedPreferences.setString(_gradientUuidKey, value);
    notifyListeners();
  }
}
