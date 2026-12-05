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

import 'package:flauncher/database.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/widgets/focus_keyboard_listener.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddToCategoryDialog extends StatelessWidget {
  final App application;

  /// When set, the application is moved out of this category instead of only being added to the chosen one.
  final Category? moveFrom;

  AddToCategoryDialog(this.application, {this.moveFrom});

  /// Categories which don't contain [application] yet.
  static List<Category> availableCategories(AppsService appsService, App application) => appsService.categoriesWithApps
      .where((element) => !element.applications.any((app) => app.packageName == application.packageName))
      .map((categoryWithApps) => categoryWithApps.category)
      .toList();

  @override
  Widget build(BuildContext context) => Selector<AppsService, List<Category>>(
        selector: (_, appsService) => availableCategories(appsService, application),
        builder: (context, categories, _) => IgnoreValidationKeyRepeats(
          child: SimpleDialog(
            title: Text(moveFrom == null ? "Add to..." : "Move to..."),
            contentPadding: EdgeInsets.all(16),
            children: categories
                .map(
                  (category) => Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      autofocus: category == categories.first,
                      onTap: () async {
                        final appsService = context.read<AppsService>();
                        if (moveFrom == null) {
                          await appsService.addToCategory(application, category);
                        } else {
                          await appsService.moveToCategory(application, moveFrom!, category);
                        }
                        Navigator.of(context).pop(true);
                      },
                      title: Text(category.name),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      );
}
