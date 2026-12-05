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

import 'package:flauncher/home_navigation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

// Four tabs (indices 0 to 3), then the settings button (index 4)
const _bar = HomeTopBar(tabCount: 4, selectedTab: 2);
const _selectedTab = HomePosition.topBar(2);

void main() {
  HomePosition move(List<HomeSection> sections, HomePosition from, AxisDirection direction, [List<int>? remembered]) =>
      nextPosition(_bar, sections, from, direction, (section) => remembered?[section] ?? 0);

  group("rows", () {
    final sections = [HomeSection(3), HomeSection(5), HomeSection(1)];

    test("left and right wrap around", () {
      expect(move(sections, HomePosition(0, 0), AxisDirection.left), HomePosition(0, 2));
      expect(move(sections, HomePosition(0, 2), AxisDirection.right), HomePosition(0, 0));
      expect(move(sections, HomePosition(1, 1), AxisDirection.right), HomePosition(1, 2));
    });

    test("a single card stays focused", () {
      expect(move(sections, HomePosition(2, 0), AxisDirection.left), HomePosition(2, 0));
      expect(move(sections, HomePosition(2, 0), AxisDirection.right), HomePosition(2, 0));
    });

    test("up and down enter the remembered card of the next row", () {
      expect(move(sections, HomePosition(0, 2), AxisDirection.down, [0, 4, 0]), HomePosition(1, 4));
      expect(move(sections, HomePosition(2, 0), AxisDirection.up, [0, 3, 0]), HomePosition(1, 3));
      expect(move(sections, HomePosition(1, 4), AxisDirection.down), HomePosition(2, 0));
    });

    test("a remembered card out of range is clamped", () {
      expect(move(sections, HomePosition(1, 0), AxisDirection.up, [9, 0, 0]), HomePosition(0, 2));
    });
  });

  group("vertical loop", () {
    final sections = [HomeSection(3), HomeSection(2)];

    test("up from the first row reaches the selected tab, then the last row", () {
      expect(move(sections, HomePosition(0, 1), AxisDirection.up), _selectedTab);
      expect(move(sections, _selectedTab, AxisDirection.up), HomePosition(1, 0));
    });

    test("down from the last row reaches the first row", () {
      expect(move(sections, HomePosition(1, 1), AxisDirection.down), HomePosition(0, 0));
    });

    test("down from the top bar reaches the first row", () {
      expect(move(sections, HomePosition.topBar(4), AxisDirection.down, [2, 0]), HomePosition(0, 2));
    });

    test("a row alone stays focused going down", () {
      expect(move([HomeSection(3)], HomePosition(0, 2), AxisDirection.down), HomePosition(0, 2));
    });

    test("without categories the top bar keeps the focus", () {
      expect(move([], _selectedTab, AxisDirection.up), _selectedTab);
      expect(move([], _selectedTab, AxisDirection.down), _selectedTab);
    });
  });

  group("top bar", () {
    final sections = [HomeSection(3)];

    test("left and right wrap around the tabs and the settings", () {
      expect(move(sections, HomePosition.topBar(0), AxisDirection.left), HomePosition.topBar(4));
      expect(move(sections, HomePosition.topBar(4), AxisDirection.right), HomePosition.topBar(0));
      expect(move(sections, HomePosition.topBar(1), AxisDirection.right), HomePosition.topBar(2));
    });
  });

  group("grid", () {
    // 0 1 2
    // 3 4 5
    // 6 7
    final sections = [HomeSection(2), HomeSection(8, columns: 3)];

    test("left and right wrap within the line", () {
      expect(move(sections, HomePosition(1, 3), AxisDirection.left), HomePosition(1, 5));
      expect(move(sections, HomePosition(1, 7), AxisDirection.right), HomePosition(1, 6));
    });

    test("up and down change line, keeping the column", () {
      expect(move(sections, HomePosition(1, 1), AxisDirection.down), HomePosition(1, 4));
      expect(move(sections, HomePosition(1, 5), AxisDirection.down), HomePosition(1, 7));
      expect(move(sections, HomePosition(1, 7), AxisDirection.up), HomePosition(1, 4));
    });

    test("leaving the first or last line leaves the category", () {
      expect(move(sections, HomePosition(1, 2), AxisDirection.up, [1, 0]), HomePosition(0, 1));
      expect(move(sections, HomePosition(1, 6), AxisDirection.down, [1, 0]), HomePosition(0, 1));
    });

    test("a grid alone loops to the same column of its first line", () {
      expect(move([HomeSection(8, columns: 3)], HomePosition(0, 7), AxisDirection.down), HomePosition(0, 1));
    });
  });
}
