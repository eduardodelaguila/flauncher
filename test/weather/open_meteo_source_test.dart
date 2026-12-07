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

import 'package:flauncher/weather/open_meteo_source.dart';
import 'package:flauncher/weather/weather_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  OpenMeteoSource source(Object body, {int status = 200, void Function(Uri)? onRequest}) => OpenMeteoSource(
    MockClient((request) async {
      onRequest?.call(request.url);
      return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
    }),
  );

  test("searchPlaces parses the matching places", () async {
    Uri? requested;
    final places = await source({
      "results": [
        {"name": "Bogotá", "latitude": 4.61, "longitude": -74.08, "country": "Colombia", "admin1": "Bogota D.C."},
        {"name": "Bogota", "latitude": 40.87, "longitude": -74.03},
      ],
    }, onRequest: (uri) => requested = uri).searchPlaces("Bogo");

    expect(requested!.host, "geocoding-api.open-meteo.com");
    expect(requested!.queryParameters["name"], "Bogo");
    expect(places, [
      Place(name: "Bogotá", details: "Bogota D.C., Colombia", latitude: 4.61, longitude: -74.08),
      Place(name: "Bogota", latitude: 40.87, longitude: -74.03),
    ]);
  });

  test("searchPlaces returns nothing when nothing matches", () async {
    expect(await source({"generationtime_ms": 1}).searchPlaces("zzzz"), isEmpty);
  });

  test("fetch parses the current weather and today's range", () async {
    final report = await source({
      "current": {
        "temperature_2m": 18.4,
        "relative_humidity_2m": 64,
        "weather_code": 63,
        "wind_speed_10m": 11,
        "is_day": 0,
      },
      "daily": {
        "temperature_2m_max": [21.2],
        "temperature_2m_min": [13],
      },
    }).fetch(Place(name: "Somewhere", latitude: 1, longitude: 2));

    expect(report.temperature, 18.4);
    expect(report.high, 21.2);
    expect(report.low, 13);
    expect(report.humidity, 64);
    expect(report.windSpeed, 11);
    expect(report.condition, WeatherCondition.rain);
    expect(report.isDay, isFalse);
  });

  test("an error status throws", () {
    expect(source({}, status: 500).searchPlaces("a"), throwsA(isA<http.ClientException>()));
  });
}
