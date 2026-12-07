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

import 'dart:convert';

import 'package:flauncher/providers/weather_service.dart';
import 'package:flauncher/weather/weather_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fake_weather_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("nothing is requested without a place", () async {
    final source = FakeWeatherSource();
    final service = await fakeWeatherService(source);
    await service.refresh();

    expect(service.report, isNull);
    expect(source.fetches, 0);
    service.dispose();
  });

  test("choosing a place gets its weather and remembers both", () async {
    final service = await fakeWeatherService();

    await service.setPlace(somewhere);

    expect(service.report!.temperature, 20);
    final preferences = await SharedPreferences.getInstance();
    final restored = WeatherService(preferences, FakeWeatherSource()..broken = true);
    expect(restored.place, somewhere);
    expect(restored.report!.temperature, 20);
    service.dispose();
    restored.dispose();
  });

  test("a failure keeps the last report", () async {
    final source = FakeWeatherSource();
    final service = await fakeWeatherService(source);
    await service.setPlace(somewhere);

    source.broken = true;
    await service.refresh();

    expect(service.failed, isTrue);
    expect(service.report, isNotNull);
    service.dispose();
  });

  test("a cached report which is too old is dropped", () async {
    final old = WeatherReport(
      temperature: 1,
      high: 2,
      low: 0,
      humidity: 3,
      windSpeed: 4,
      condition: WeatherCondition.fog,
      isDay: true,
      fetchedAt: DateTime.now().subtract(Duration(days: 2)),
    );
    final service = await fakeWeatherService(FakeWeatherSource()..broken = true, {
      "weather_place": jsonEncode(somewhere.toJson()),
      "weather_report": jsonEncode({"source": "fake", ...old.toJson()}),
    });

    expect(service.place, somewhere);
    expect(service.report, isNull);
    service.dispose();
  });

  test("removing the place forgets the weather", () async {
    final service = await fakeWeatherService();
    await service.setPlace(somewhere);

    await service.setPlace(null);

    expect(service.report, isNull);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    service.dispose();
  });
}
