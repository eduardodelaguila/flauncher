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

import 'dart:async';
import 'dart:convert';

import 'package:flauncher/weather/weather_source.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _placeKey = "weather_place";
const _reportKey = "weather_report";
const _imperialKey = "weather_imperial_units";

/// Keeps the weather of the chosen place up to date. Nothing is requested until a place has been chosen.
class WeatherService extends ChangeNotifier {
  static const refreshInterval = Duration(minutes: 30);

  /// Short, as the network may not be up yet when the TV starts.
  static const retryInterval = Duration(minutes: 1);

  /// Age from which a report is flagged as old.
  static const staleAge = Duration(hours: 1);

  /// Age from which a cached report isn't worth showing.
  static const maximumAge = Duration(hours: 24);

  final SharedPreferences _sharedPreferences;
  final WeatherSource _source;

  Place? _place;
  WeatherReport? _report;
  bool _failed = false;
  bool _disposed = false;
  Timer? _timer;

  WeatherService(this._sharedPreferences, this._source) {
    _load();
    refresh();
  }

  Place? get place => _place;

  WeatherReport? get report => _report;

  /// Whether the last attempt to get the weather failed.
  bool get failed => _failed;

  bool get isStale => _report != null && DateTime.now().difference(_report!.fetchedAt) > staleAge;

  bool get useImperialUnits => _sharedPreferences.getBool(_imperialKey) ?? false;

  Future<void> setUseImperialUnits(bool value) async {
    await _sharedPreferences.setBool(_imperialKey, value);
    _notify();
  }

  Future<List<Place>> searchPlaces(String query) => _source.searchPlaces(query);

  /// Chooses where the weather is for, null to stop showing it.
  Future<void> setPlace(Place? place) async {
    _place = place;
    _report = null;
    _failed = false;
    if (place == null) {
      await _sharedPreferences.remove(_placeKey);
    } else {
      await _sharedPreferences.setString(_placeKey, jsonEncode(place.toJson()));
    }
    await _sharedPreferences.remove(_reportKey);
    _notify();
    await refresh();
  }

  Future<void> refresh() async {
    _timer?.cancel();
    final place = _place;
    if (place == null) {
      return;
    }
    WeatherReport? report;
    try {
      report = await _source.fetch(place);
    } catch (error) {
      debugPrint("Couldn't get the weather: $error");
    }
    // The place may have changed while waiting for the answer
    if (_disposed || place != _place) {
      return;
    }
    _failed = report == null;
    if (report != null) {
      _report = report;
      await _sharedPreferences.setString(_reportKey, jsonEncode({"source": _source.id, ...report.toJson()}));
    } else if (_report != null && DateTime.now().difference(_report!.fetchedAt) > maximumAge) {
      _report = null;
    }
    _timer?.cancel();
    _timer = Timer(_failed ? retryInterval : refreshInterval, refresh);
    _notify();
  }

  void _load() {
    try {
      final place = _sharedPreferences.getString(_placeKey);
      if (place == null) {
        return;
      }
      _place = Place.fromJson(jsonDecode(place));
      final cached = _sharedPreferences.getString(_reportKey);
      if (cached == null) {
        return;
      }
      final json = jsonDecode(cached) as Map<String, dynamic>;
      final report = WeatherReport.fromJson(json);
      if (json["source"] == _source.id && DateTime.now().difference(report.fetchedAt) <= maximumAge) {
        _report = report;
      }
    } catch (error) {
      debugPrint("Ignoring unreadable weather data: $error");
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
