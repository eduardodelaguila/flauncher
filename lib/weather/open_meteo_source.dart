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

import 'package:flauncher/weather/weather_source.dart';
import 'package:http/http.dart' as http;

/// Weather from https://open-meteo.com, which needs no account. Only the searched name and the coordinates of the
/// chosen place are sent.
class OpenMeteoSource implements WeatherSource {
  static const _timeout = Duration(seconds: 10);

  final http.Client _client;

  OpenMeteoSource([http.Client? client]) : _client = client ?? http.Client();

  @override
  String get id => "open-meteo";

  @override
  Future<List<Place>> searchPlaces(String query) async {
    final json = await _get(
      Uri.https("geocoding-api.open-meteo.com", "/v1/search", {"name": query, "count": "8", "language": "en"}),
    );
    // There is no "results" entry when nothing matches
    final results = (json["results"] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    return results
        .map(
          (result) => Place(
            name: result["name"] as String,
            details: [result["admin1"], result["country"]].whereType<String>().join(", "),
            latitude: (result["latitude"] as num).toDouble(),
            longitude: (result["longitude"] as num).toDouble(),
          ),
        )
        .toList();
  }

  @override
  Future<WeatherReport> fetch(Place place) async {
    final json = await _get(
      Uri.https("api.open-meteo.com", "/v1/forecast", {
        "latitude": place.latitude.toString(),
        "longitude": place.longitude.toString(),
        "current": "temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,is_day",
        "daily": "temperature_2m_max,temperature_2m_min",
        "timezone": "auto",
        "forecast_days": "1",
      }),
    );
    final current = json["current"] as Map<String, dynamic>;
    final daily = json["daily"] as Map<String, dynamic>;
    return WeatherReport(
      temperature: (current["temperature_2m"] as num).toDouble(),
      high: ((daily["temperature_2m_max"] as List<dynamic>).first as num).toDouble(),
      low: ((daily["temperature_2m_min"] as List<dynamic>).first as num).toDouble(),
      humidity: (current["relative_humidity_2m"] as num).round(),
      windSpeed: (current["wind_speed_10m"] as num).toDouble(),
      condition: _condition(current["weather_code"] as int),
      isDay: current["is_day"] == 1,
      fetchedAt: DateTime.now(),
    );
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException("Open-Meteo answered ${response.statusCode}", uri);
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  /// From a WMO weather interpretation code.
  WeatherCondition _condition(int code) => switch (code) {
    0 => WeatherCondition.clear,
    1 || 2 => WeatherCondition.partlyCloudy,
    3 => WeatherCondition.cloudy,
    45 || 48 => WeatherCondition.fog,
    >= 51 && <= 57 => WeatherCondition.drizzle,
    >= 61 && <= 67 || >= 80 && <= 82 => WeatherCondition.rain,
    >= 71 && <= 77 || 85 || 86 => WeatherCondition.snow,
    >= 95 && <= 99 => WeatherCondition.thunderstorm,
    _ => WeatherCondition.unknown,
  };
}
