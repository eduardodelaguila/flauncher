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

import 'package:flauncher/providers/weather_service.dart';
import 'package:flauncher/weather/weather_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

const somewhere = Place(name: "Somewhere", details: "Some country", latitude: 1, longitude: 2);

class FakeWeatherSource implements WeatherSource {
  bool broken = false;
  int fetches = 0;
  List<Place> places = [somewhere];

  @override
  String get id => "fake";

  @override
  Future<List<Place>> searchPlaces(String query) async => broken ? throw Exception("broken") : places;

  @override
  Future<WeatherReport> fetch(Place place) async {
    fetches++;
    if (broken) {
      throw Exception("broken");
    }
    return WeatherReport(
      temperature: 20,
      high: 25,
      low: 10,
      humidity: 50,
      windSpeed: 10,
      condition: WeatherCondition.partlyCloudy,
      isDay: true,
      fetchedAt: DateTime.now(),
    );
  }
}

/// A service backed by empty preferences, unless some are given.
Future<WeatherService> fakeWeatherService([
  FakeWeatherSource? source,
  Map<String, Object> preferences = const {},
]) async {
  SharedPreferences.setMockInitialValues(preferences);
  return WeatherService(await SharedPreferences.getInstance(), source ?? FakeWeatherSource());
}
