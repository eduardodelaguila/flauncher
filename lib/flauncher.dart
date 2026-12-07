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

import 'dart:typed_data';

import 'package:flauncher/database.dart';
import 'package:flauncher/design_tokens.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/apps_grid.dart';
import 'package:flauncher/widgets/category_row.dart';
import 'package:flauncher/widgets/home/clock_card.dart';
import 'package:flauncher/widgets/home/panel.dart';
import 'package:flauncher/widgets/home/side_column.dart';
import 'package:flauncher/widgets/home/top_bar.dart';
import 'package:flauncher/widgets/home/weather_card.dart';
import 'package:flauncher/widgets/home_focus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FLauncher extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Consumer<WallpaperService>(
        builder: (_, wallpaper, __) => _wallpaper(context, wallpaper.wallpaperBytes, wallpaper.gradient.gradient),
      ),
      HomeFocus(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Padding(
            padding: EdgeInsets.all(Spacing.page),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SideColumn(children: [ClockCard(), WeatherCard()]),
                SizedBox(width: Spacing.lg),
                Expanded(
                  child: Consumer<AppsService>(
                    builder: (context, appsService, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TopBar(categories: appsService.categoriesWithApps),
                        SizedBox(height: Spacing.md),
                        Expanded(
                          child: Panel(
                            color: Surfaces.base,
                            child: appsService.initialized
                                ? _content(context, appsService.categoriesWithApps)
                                : _emptyState(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _content(BuildContext context, List<CategoryWithApps> categories) => ValueListenableBuilder<int?>(
    valueListenable: HomeFocus.selectedCategoryOf(context),
    builder: (context, selectedCategoryId, _) => SingleChildScrollView(
      controller: HomeFocus.scrollControllerOf(context),
      padding: EdgeInsets.symmetric(horizontal: Spacing.xs, vertical: Spacing.sm),
      child: _categories(visibleCategories(categories, selectedCategoryId)),
    ),
  );

  Widget _categories(List<CategoryWithApps> categoriesWithApps) => Column(
    children: categoriesWithApps.map((categoryWithApps) {
      final key = Key(categoryWithApps.category.id.toString());
      return Padding(
        // The key lets a category keep its state when others are filtered out
        key: ValueKey("section-${categoryWithApps.category.id}"),
        padding: EdgeInsets.symmetric(vertical: Spacing.sm),
        child: switch (categoryWithApps.category.type) {
          CategoryType.row => CategoryRow(
            key: key,
            category: categoryWithApps.category,
            applications: categoryWithApps.applications,
          ),
          CategoryType.grid => AppsGrid(
            key: key,
            category: categoryWithApps.category,
            applications: categoryWithApps.applications,
          ),
        },
      );
    }).toList(),
  );

  Widget _wallpaper(BuildContext context, Uint8List? wallpaperImage, Gradient gradient) => wallpaperImage != null
      ? Image.memory(
          wallpaperImage,
          key: Key("background"),
          fit: BoxFit.cover,
          // Decode at screen width, not at the photo's full size. Rebuilds reuse the decoded image.
          cacheWidth: View.of(context).physicalSize.width.round(),
          gaplessPlayback: true,
          height: View.of(context).physicalSize.height,
          width: View.of(context).physicalSize.width,
        )
      : Container(
          key: Key("background"),
          decoration: BoxDecoration(gradient: gradient),
        );

  Widget _emptyState(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 16),
        Text("Loading...", style: Theme.of(context).textTheme.titleLarge),
      ],
    ),
  );
}
