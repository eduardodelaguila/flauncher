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

/// What the launcher needs from a weather provider. Nothing here depends on a particular one.
library;

enum WeatherCondition { clear, partlyCloudy, cloudy, fog, drizzle, rain, snow, thunderstorm, unknown }

/// A location the weather can be asked for.
class Place {
  final String name;

  /// Region and country, to tell apart places of the same name.
  final String details;
  final double latitude;
  final double longitude;

  const Place({required this.name, this.details = "", required this.latitude, required this.longitude});

  factory Place.fromJson(Map<String, dynamic> json) => Place(
    name: json["name"] as String,
    details: json["details"] as String,
    latitude: (json["latitude"] as num).toDouble(),
    longitude: (json["longitude"] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {"name": name, "details": details, "latitude": latitude, "longitude": longitude};

  @override
  bool operator ==(Object other) =>
      other is Place &&
      other.name == name &&
      other.details == details &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(name, details, latitude, longitude);

  @override
  String toString() => "Place($name, $details, $latitude, $longitude)";
}

/// Current weather and today's range, in metric units.
class WeatherReport {
  /// In °C, like [high] and [low].
  final double temperature;
  final double high;
  final double low;

  /// Relative humidity, in percent.
  final int humidity;

  /// In km/h.
  final double windSpeed;
  final WeatherCondition condition;
  final bool isDay;
  final DateTime fetchedAt;

  const WeatherReport({
    required this.temperature,
    required this.high,
    required this.low,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.isDay,
    required this.fetchedAt,
  });

  factory WeatherReport.fromJson(Map<String, dynamic> json) => WeatherReport(
    temperature: (json["temperature"] as num).toDouble(),
    high: (json["high"] as num).toDouble(),
    low: (json["low"] as num).toDouble(),
    humidity: json["humidity"] as int,
    windSpeed: (json["windSpeed"] as num).toDouble(),
    condition: WeatherCondition.values.byName(json["condition"] as String),
    isDay: json["isDay"] as bool,
    fetchedAt: DateTime.parse(json["fetchedAt"] as String),
  );

  Map<String, dynamic> toJson() => {
    "temperature": temperature,
    "high": high,
    "low": low,
    "humidity": humidity,
    "windSpeed": windSpeed,
    "condition": condition.name,
    "isDay": isDay,
    "fetchedAt": fetchedAt.toIso8601String(),
  };
}

/// A weather provider. Implementations throw when they can't answer.
abstract interface class WeatherSource {
  /// Identifies the provider, so that data cached from another one is not reused.
  String get id;

  Future<List<Place>> searchPlaces(String query);

  Future<WeatherReport> fetch(Place place);
}
