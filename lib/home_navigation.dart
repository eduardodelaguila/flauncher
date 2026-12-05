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

/// A category shown on the home screen, as seen by D-pad navigation.
class HomeSection {
  /// Number of focusable cards, at least 1: an empty category has a placeholder card.
  final int itemCount;

  /// Number of columns of a grid category, null for a row.
  final int? columns;

  const HomeSection(this.itemCount, {this.columns});
}

/// The top bar, as seen by D-pad navigation: the tabs, followed by the settings button.
class HomeTopBar {
  final int tabCount;

  /// The tab whose categories are shown.
  final int selectedTab;

  const HomeTopBar({required this.tabCount, this.selectedTab = 0});
}

/// A focusable place of the home screen: either an item of the top bar or a card of a section.
class HomePosition {
  /// Null for the top bar.
  final int? section;
  final int index;

  const HomePosition(int this.section, this.index);

  const HomePosition.topBar(this.index) : section = null;

  bool get isTopBar => section == null;

  @override
  bool operator ==(Object other) => other is HomePosition && other.section == section && other.index == index;

  @override
  int get hashCode => Object.hash(section, index);

  @override
  String toString() => isTopBar ? "HomePosition.topBar($index)" : "HomePosition($section, $index)";
}

/// Where the focus goes when pressing [direction] on [current].
///
/// The top bar wraps around horizontally, and so do cards within their row (or grid line). Vertically the screen is a
/// loop: up from the first section reaches the selected tab, then the last section; down from the last section reaches
/// the first one. [rememberedIndex] gives the card to focus when entering a section.
HomePosition nextPosition(
  HomeTopBar topBar,
  List<HomeSection> sections,
  HomePosition current,
  AxisDirection direction,
  int Function(int section) rememberedIndex,
) {
  HomePosition enter(int section) =>
      HomePosition(section, rememberedIndex(section).clamp(0, sections[section].itemCount - 1));

  final section = current.section;
  if (section == null) {
    // The settings button comes after the tabs
    final length = topBar.tabCount + 1;
    switch (direction) {
      case AxisDirection.left:
        return HomePosition.topBar((current.index - 1) % length);
      case AxisDirection.right:
        return HomePosition.topBar((current.index + 1) % length);
      case AxisDirection.up:
        return sections.isEmpty ? current : enter(sections.length - 1);
      case AxisDirection.down:
        return sections.isEmpty ? current : enter(0);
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
      return section == 0 ? HomePosition.topBar(topBar.selectedTab) : enter(section - 1);
    case AxisDirection.down:
      if (lineStart + lineLength < count) {
        return HomePosition(section, min(index + lineLength, count - 1));
      }
      // A section alone loops on itself, back to the same column of its first line
      if (sections.length == 1) {
        return HomePosition(section, index - lineStart);
      }
      return enter(section == sections.length - 1 ? 0 : section + 1);
  }
}
