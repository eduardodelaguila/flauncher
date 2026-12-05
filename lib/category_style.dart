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

import 'package:flauncher/app_classifier.dart';
import 'package:flauncher/database.dart';
import 'package:flauncher/theme.dart';
import 'package:flutter/material.dart';

typedef CategoryStyle = ({IconData icon, Color color});

/// Icon and color of a category, derived from its name: those of the default groups are fixed.
CategoryStyle categoryStyle(Category category) {
  final flavor = catppuccinFlavor;
  final group = AppGroup.values.where((group) => group.categoryName == category.name).firstOrNull;
  if (group != null) {
    return switch (group) {
      AppGroup.streaming => (icon: Icons.movie_outlined, color: flavor.mauve),
      AppGroup.music => (icon: Icons.music_note, color: flavor.green),
      AppGroup.games => (icon: Icons.sports_esports_outlined, color: flavor.blue),
      AppGroup.utilities => (icon: Icons.tune, color: flavor.peach),
      AppGroup.other => (icon: Icons.apps, color: flavor.teal),
    };
  }
  final colors = [flavor.pink, flavor.yellow, flavor.lavender, flavor.sapphire, flavor.maroon];
  return (icon: Icons.folder_outlined, color: colors[category.id % colors.length]);
}
