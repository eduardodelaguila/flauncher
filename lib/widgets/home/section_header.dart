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

import 'package:flauncher/category_style.dart';
import 'package:flauncher/database.dart';
import 'package:flauncher/design_tokens.dart';
import 'package:flutter/material.dart';

/// Title of a category: its icon, its name and the number of its applications.
class SectionHeader extends StatelessWidget {
  final Category category;
  final int applicationCount;

  SectionHeader({Key? key, required this.category, required this.applicationCount}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final style = categoryStyle(category);
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Spacing.lg),
      child: Row(
        children: [
          Icon(style.icon, size: 18, color: style.color),
          SizedBox(width: Spacing.sm),
          Expanded(
            child: Text(category.name, style: textTheme.titleLarge, overflow: TextOverflow.ellipsis),
          ),
          Text(
            applicationCount == 1 ? "1 app" : "$applicationCount apps",
            style: AppText.monoSm.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
