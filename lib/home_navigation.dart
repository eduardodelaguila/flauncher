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

import 'dart:math';

import 'package:flutter/painting.dart';

/// A category of the home screen, as seen by D-pad navigation.
class HomeSection {
  /// Number of focusable cards, at least 1: an empty category has a placeholder card.
  final int itemCount;

  /// Number of columns of a grid category, null for a row.
  final int? columns;

  const HomeSection(this.itemCount, {this.columns});
}

/// A focusable place of the home screen: either the settings button or a card of a section.
class HomePosition {
  /// Null for the settings button.
  final int? section;
  final int index;

  const HomePosition(int this.section, this.index);

  const HomePosition.settings()
      : section = null,
        index = 0;

  bool get isSettings => section == null;

  @override
  bool operator ==(Object other) => other is HomePosition && other.section == section && other.index == index;

  @override
  int get hashCode => Object.hash(section, index);

  @override
  String toString() => isSettings ? "HomePosition.settings()" : "HomePosition($section, $index)";
}

/// Where the focus goes when pressing [direction] on [current].
///
/// Cards wrap around horizontally within their row (or grid line). Vertically the screen is a loop: up from the first
/// section reaches the settings button, then the last section; down from the last section reaches the first one.
/// [rememberedIndex] gives the card to focus when entering a section.
HomePosition nextPosition(
  List<HomeSection> sections,
  HomePosition current,
  AxisDirection direction,
  int Function(int section) rememberedIndex,
) {
  if (sections.isEmpty) {
    return const HomePosition.settings();
  }

  HomePosition enter(int section) =>
      HomePosition(section, rememberedIndex(section).clamp(0, sections[section].itemCount - 1));

  final section = current.section;
  if (section == null) {
    switch (direction) {
      case AxisDirection.up:
        return enter(sections.length - 1);
      case AxisDirection.down:
        return enter(0);
      case AxisDirection.left:
      case AxisDirection.right:
        return current;
    }
  }

  final count = sections[section].itemCount;
  final columns = sections[section].columns;
  final index = current.index;
  final lineLength = columns ?? count;
  final lineStart = index - index % lineLength;

  switch (direction) {
    case AxisDirection.left:
    case AxisDirection.right:
      final length = min(lineLength, count - lineStart);
      final step = direction == AxisDirection.right ? 1 : -1;
      return HomePosition(section, lineStart + (index - lineStart + step) % length);
    case AxisDirection.up:
      if (lineStart > 0) {
        return HomePosition(section, index - lineLength);
      }
      return section == 0 ? const HomePosition.settings() : enter(section - 1);
    case AxisDirection.down:
      if (lineStart + lineLength < count) {
        return HomePosition(section, min(index + lineLength, count - 1));
      }
      return enter(section == sections.length - 1 ? 0 : section + 1);
  }
}
