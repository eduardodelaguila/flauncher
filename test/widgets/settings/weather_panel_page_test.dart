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
import 'package:flauncher/widgets/settings/weather_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../fake_weather_source.dart';

void main() {
  testWidgets("a searched city can be chosen, then removed", (tester) async {
    final service = await fakeWeatherService();
    await tester.pumpWidget(
      ChangeNotifierProvider<WeatherService>.value(
        value: service,
        child: MaterialApp(home: Scaffold(body: WeatherPanelPage())),
      ),
    );
    expect(find.text("No city chosen"), findsOneWidget);

    await tester.tap(find.text("Search a city"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), "Some");
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.text("Somewhere"));
    await tester.pumpAndSettle();
    expect(service.place, somewhere);
    expect(find.text("Somewhere\nSome country"), findsOneWidget);

    await tester.tap(find.text("Remove city"));
    await tester.pumpAndSettle();
    expect(service.place, isNull);
    service.dispose();
  });

  testWidgets("a failing search says so", (tester) async {
    final service = await fakeWeatherService(FakeWeatherSource()..broken = true);
    await tester.pumpWidget(
      ChangeNotifierProvider<WeatherService>.value(
        value: service,
        child: MaterialApp(home: Scaffold(body: WeatherPanelPage())),
      ),
    );

    await tester.tap(find.text("Search a city"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), "Some");
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text("The search failed. Check the connection."), findsOneWidget);
    service.dispose();
  });
}
