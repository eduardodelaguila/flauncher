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
import 'package:flauncher/widgets/settings/city_search_dialog.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class WeatherPanelPage extends StatefulWidget {
  static const String routeName = "weather_panel";

  WeatherPanelPage() : super(key: Key("WeatherPanelPage"));

  @override
  State<WeatherPanelPage> createState() => _WeatherPanelPageState();
}

class _WeatherPanelPageState extends State<WeatherPanelPage> {
  /// Answer to the last search, null before one is made.
  Future<List<Place>>? _search;

  @override
  Widget build(BuildContext context) => Consumer<WeatherService>(
    builder: (context, weather, _) {
      final textTheme = Theme.of(context).textTheme;
      final place = weather.place;
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Weather", style: textTheme.titleLarge, textAlign: TextAlign.center),
            Divider(),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                place == null ? "No city chosen" : [place.name, place.details].join("\n"),
                style: textTheme.bodyMedium,
              ),
            ),
            _button(Icons.search, "Search a city", _chooseQuery, autofocus: true),
            if (place != null)
              _button(Icons.location_off_outlined, "Remove city", () {
                setState(() => _search = null);
                weather.setPlace(null);
              }),
            if (_search != null) _results(weather),
            Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 8),
              value: weather.useImperialUnits,
              onChanged: weather.setUseImperialUnits,
              title: Text("Use °F and mph"),
              dense: true,
            ),
            Divider(),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                "Weather data by Open-Meteo.com. The name you search and the coordinates of your city are sent "
                "to it.",
                style: textTheme.bodySmall,
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _button(IconData icon, String label, VoidCallback onPressed, {bool autofocus = false}) => TextButton(
    autofocus: autofocus,
    onPressed: onPressed,
    child: Row(
      children: [
        Icon(icon),
        SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );

  Widget _results(WeatherService weather) => FutureBuilder<List<Place>>(
    future: _search,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return Padding(
          padding: EdgeInsets.all(8),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final places = snapshot.data;
      if (places == null || places.isEmpty) {
        return Padding(
          padding: EdgeInsets.all(8),
          child: Text(places == null ? "The search failed. Check the connection." : "No city found."),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(),
          for (final place in places)
            TextButton(
              onPressed: () {
                setState(() => _search = null);
                weather.setPlace(place);
              },
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, style: Theme.of(context).textTheme.bodyMedium),
                    Text(place.details, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );

  Future<void> _chooseQuery() async {
    final query = await showDialog<String>(context: context, builder: (_) => CitySearchDialog());
    if (query != null && mounted) {
      // A failure may come before the results are being listened to
      final search = context.read<WeatherService>().searchPlaces(query.trim())..ignore();
      setState(() {
        _search = search;
      });
    }
  }
}
