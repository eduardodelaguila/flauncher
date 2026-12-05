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

import 'package:flauncher/gradients.dart';
import 'package:flauncher/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test("theme uses the official Catppuccin Mocha colors", () {
    final theme = fLauncherTheme();

    expect(theme.useMaterial3, isTrue);
    expect(theme.scaffoldBackgroundColor, Color(0xff11111b));
    expect(theme.dialogTheme.backgroundColor, Color(0xff1e1e2e));
    expect(theme.cardColor, Color(0xff313244));
    expect(theme.colorScheme.primary, Color(0xffcba6f7));
    expect(theme.colorScheme.secondary, Color(0xff89b4fa));
    expect(theme.colorScheme.surfaceContainerHighest, Color(0xff45475a));
    expect(theme.colorScheme.error, Color(0xfff38ba8));
    expect(theme.textTheme.bodyMedium!.color, Color(0xffcdd6f4));
    expect(theme.textTheme.bodySmall!.color, Color(0xffa6adc8));
    expect(theme.textTheme.bodyMedium!.fontFamily, "Ubuntu");
    expect(theme.textTheme.titleLarge!.fontFamily, "Jost");
    expect(catppuccinFlavor.crust, Color(0xff11111b));
    expect(catppuccinFlavor.lavender, Color(0xffb4befe));
  });

  test("gradients have unique identifiers", () {
    final uuids = FLauncherGradients.all.map((gradient) => gradient.uuid);

    expect(uuids.toSet().length, uuids.length);
  });
}
