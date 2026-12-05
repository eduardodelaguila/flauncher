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

/// Tokens of the "Catppuccin TV" design (see future-ui/), scaled down by about 0.75 for a 960x540 dp screen.
library;

import 'dart:ui';

import 'package:catppuccin_flutter/catppuccin_flutter.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// Tonal surfaces, from the back to the front.
abstract final class Surfaces {
  static final canvas = catppuccin.mocha.crust;
  static final low = catppuccin.mocha.mantle;
  static final base = catppuccin.mocha.base;
  static final high = catppuccin.mocha.surface0;
  static final highest = catppuccin.mocha.surface1;

  /// Opacity of the home panels, which lets the wallpaper show through.
  static const panelAlpha = 0xe6;
}

abstract final class Spacing {
  static const xs = 4.0;
  static const sm = 6.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const page = 18.0;
}

abstract final class Radii {
  static const sm = 6.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const panel = 20.0;
  static const full = 999.0;
}

abstract final class Motion {
  static const focus = Duration(milliseconds: 150);
  static const tab = Duration(milliseconds: 200);
  static const curve = Cubic(0.2, 0, 0, 1);
}

abstract final class Fonts {
  static const display = "Jost";
  static const body = "Ubuntu";
  static const mono = "SourceCodePro";
}

/// Text styles without colors, which come from the theme.
abstract final class AppText {
  static const displayLg = TextStyle(
    fontFamily: Fonts.display,
    fontSize: 42,
    height: 1.15,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation("wght", 600)],
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const headlineLg = TextStyle(
    fontFamily: Fonts.display,
    fontSize: 24,
    height: 1.2,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation("wght", 600)],
  );
  static const headlineMd = TextStyle(
    fontFamily: Fonts.display,
    fontSize: 18,
    height: 1.3,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation("wght", 600)],
  );
  static const titleMd = TextStyle(
    fontFamily: Fonts.body,
    fontSize: 15,
    height: 1.35,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
  );
  static const bodyMd = TextStyle(
    fontFamily: Fonts.body,
    fontSize: 13,
    height: 1.4,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w400,
  );
  static const labelLg = TextStyle(
    fontFamily: Fonts.display,
    fontSize: 13,
    height: 1.4,
    letterSpacing: 0.15,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation("wght", 500)],
  );
  static const labelSm = TextStyle(
    fontFamily: Fonts.body,
    fontSize: 11,
    height: 1.35,
    letterSpacing: 0.25,
    fontWeight: FontWeight.w500,
  );
  static const monoSm = TextStyle(
    fontFamily: Fonts.mono,
    fontSize: 11,
    height: 1.4,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation("wght", 500)],
  );
}
