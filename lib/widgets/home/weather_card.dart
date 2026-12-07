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

import 'package:flauncher/design_tokens.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/weather_service.dart';
import 'package:flauncher/theme.dart';
import 'package:flauncher/weather/weather_source.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Weather of the chosen place. Not focusable: it is set up in the settings.
class WeatherCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Consumer<WeatherService>(
    builder: (context, weather, _) => Container(
      padding: EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(color: Surfaces.high, borderRadius: BorderRadius.circular(Radii.lg)),
      child: _content(context, weather),
    ),
  );

  Widget _content(BuildContext context, WeatherService weather) {
    final place = weather.place;
    if (place == null) {
      return _message(context, Icons.location_city_outlined, "Set your city in Settings → Weather");
    }
    final report = weather.report;
    if (report == null) {
      return weather.failed
          ? _message(context, Icons.cloud_off_outlined, "Weather unavailable for ${place.name}")
          : _message(context, Icons.hourglass_empty, "Loading the weather of ${place.name}...");
    }
    return _report(context, weather, place, report);
  }

  Widget _message(BuildContext context, IconData icon, String message) => Row(
    children: [
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      SizedBox(width: Spacing.sm),
      Expanded(child: Text(message, style: _muted(context, AppText.bodyMd))),
    ],
  );

  Widget _report(BuildContext context, WeatherService weather, Place place, WeatherReport report) {
    final flavor = catppuccinFlavor;
    final imperial = weather.useImperialUnits;
    String degrees(double celsius) => "${(imperial ? celsius * 9 / 5 + 32 : celsius).round()}°";
    final wind = imperial ? "${(report.windSpeed * 0.621371).round()} mph" : "${report.windSpeed.round()} km/h";
    final (icon, color, label) = _describe(report);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.sm,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(label, style: _muted(context, AppText.bodyMd)),
                ],
              ),
            ),
            Icon(icon, size: 28, color: color),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                "${degrees(report.temperature)}${imperial ? "F" : "C"}",
                style: AppText.headlineLg.copyWith(color: flavor.text),
              ),
              SizedBox(width: Spacing.md),
              Text("H: ${degrees(report.high)} L: ${degrees(report.low)}", style: _muted(context, AppText.monoSm)),
            ],
          ),
        ),
        Divider(height: 1),
        Row(
          children: [
            Icon(Icons.water_drop_outlined, size: 14, color: flavor.blue),
            SizedBox(width: Spacing.xs),
            Text("${report.humidity}%", style: _muted(context, AppText.labelSm)),
            Spacer(),
            Icon(Icons.air, size: 14, color: flavor.teal),
            SizedBox(width: Spacing.xs),
            Text(wind, style: _muted(context, AppText.labelSm)),
          ],
        ),
        if (weather.isStale) _updatedAt(context, report),
      ],
    );
  }

  Widget _updatedAt(BuildContext context, WeatherReport report) {
    final use24HourTimeFormat = context.read<SettingsService>().use24HourTimeFormat;
    final format = use24HourTimeFormat ? DateFormat.Hm() : DateFormat.jm();
    return Text(
      "Updated at ${format.format(report.fetchedAt)}",
      style: AppText.labelSm.copyWith(color: catppuccinFlavor.yellow),
    );
  }

  TextStyle _muted(BuildContext context, TextStyle style) =>
      style.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

  (IconData, Color, String) _describe(WeatherReport report) {
    final flavor = catppuccinFlavor;
    final sky = report.isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined;
    final skyColor = report.isDay ? flavor.yellow : flavor.lavender;
    return switch (report.condition) {
      WeatherCondition.clear => (sky, skyColor, "Clear sky"),
      WeatherCondition.partlyCloudy => (Icons.wb_cloudy_outlined, skyColor, "Partly cloudy"),
      WeatherCondition.cloudy => (Icons.cloud_outlined, flavor.subtext0, "Cloudy"),
      WeatherCondition.fog => (Icons.foggy, flavor.subtext0, "Fog"),
      WeatherCondition.drizzle => (Icons.grain, flavor.sapphire, "Drizzle"),
      WeatherCondition.rain => (Icons.water_drop_outlined, flavor.blue, "Rain"),
      WeatherCondition.snow => (Icons.ac_unit, flavor.sky, "Snow"),
      WeatherCondition.thunderstorm => (Icons.thunderstorm_outlined, flavor.peach, "Thunderstorm"),
      WeatherCondition.unknown => (Icons.help_outline, flavor.subtext0, "Unknown"),
    };
  }
}
