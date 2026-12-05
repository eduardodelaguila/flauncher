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
import 'package:flauncher/widgets/ensure_visible.dart';
import 'package:flauncher/widgets/focus_decoration.dart';
import 'package:flauncher/widgets/home_focus.dart';
import 'package:flauncher/widgets/settings/categories_panel_page.dart';
import 'package:flauncher/widgets/settings/settings_panel.dart';
import 'package:flutter/material.dart';

/// Placeholder shown by a category without applications.
class EmptyCategoryCard extends StatelessWidget {
  final Category category;

  EmptyCategoryCard({Key? key, required this.category}) : super(key: key);

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 110,
        child: EnsureVisible(
          alignment: 0.1,
          child: Padding(
            padding: EdgeInsets.all(8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: HomeFocusTarget(
                  item: (categoryId: category.id, packageName: null),
                  builder: (context, focusNode) => Focus(
                    canRequestFocus: false,
                    child: Builder(
                      builder: (context) => FocusDecoration(
                        focused: Focus.of(context).hasFocus,
                        child: Card(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          child: InkWell(
                            focusNode: focusNode,
                            onTap: () => showDialog(
                              context: context,
                              builder: (_) => SettingsPanel(initialRoute: CategoriesPanelPage.routeName),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Center(
                                child: Text(
                                  "This category is empty.",
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
