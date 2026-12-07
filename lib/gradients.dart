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

import 'package:catppuccin_flutter/catppuccin_flutter.dart';
import 'package:flutter/widgets.dart';

class FLauncherGradient {
  final String uuid;
  final String name;
  final Gradient gradient;

  FLauncherGradient(this.uuid, this.name, this.gradient);
}

Color _tint(Color base, Color accent) => Color.lerp(base, accent, 0.35)!;

mixin FLauncherGradients {
  static final mochaNight = FLauncherGradient(
    "a1f0c6d2-3b7e-4f59-9c1a-6d2e8b4f7a10",
    "Mocha Night",
    LinearGradient(
      colors: [catppuccin.mocha.crust, catppuccin.mocha.base, catppuccin.mocha.surface0],
      transform: GradientRotation(5.6),
    ),
  );
  static final mochaMauve = FLauncherGradient(
    "b2e1d7c3-4c8f-4a6a-8d2b-7e3f9c5a8b21",
    "Mocha Mauve",
    LinearGradient(
      colors: [catppuccin.mocha.base, _tint(catppuccin.mocha.base, catppuccin.mocha.mauve)],
      transform: GradientRotation(5.6),
    ),
  );
  static final mochaSapphire = FLauncherGradient(
    "c3d2e8b4-5d90-4b7b-9e3c-8f40ad6b9c32",
    "Mocha Sapphire",
    LinearGradient(
      colors: [catppuccin.mocha.crust, _tint(catppuccin.mocha.base, catppuccin.mocha.sapphire)],
      transform: GradientRotation(pi / 2),
    ),
  );
  static final mochaSunset = FLauncherGradient(
    "d4c3f9a5-6ea1-4c8c-8f4d-9051be7cad43",
    "Mocha Sunset",
    LinearGradient(
      colors: [
        catppuccin.mocha.base,
        _tint(catppuccin.mocha.base, catppuccin.mocha.pink),
        _tint(catppuccin.mocha.base, catppuccin.mocha.peach),
      ],
      transform: GradientRotation(pi / 2),
    ),
  );
  static final macchiatoDusk = FLauncherGradient(
    "e5b40ab6-7fb2-4d9d-9a5e-a162cf8dbe54",
    "Macchiato Dusk",
    LinearGradient(
      colors: [catppuccin.macchiato.crust, catppuccin.macchiato.base, catppuccin.macchiato.surface0],
      transform: GradientRotation(1.6),
    ),
  );
  static final frappeHaze = FLauncherGradient(
    "f6a51bc7-80c3-4eae-8b6f-b273d09ecf65",
    "Frappé Haze",
    RadialGradient(colors: [catppuccin.frappe.surface1, catppuccin.frappe.crust], radius: 1.2),
  );
  static final mochaCrust = FLauncherGradient(
    "3f6a2d91-0b8e-4c57-a1d4-5e9c7b2f0a68",
    "Mocha Crust",
    LinearGradient(colors: [catppuccin.mocha.crust, catppuccin.mocha.crust]),
  );

  /// Used until a gradient has been picked.
  static FLauncherGradient get fallback => mochaNight;

  static final greatWhale = FLauncherGradient(
    "8bbdc190-ff6c-496e-8033-3c217e78da36",
    "Great Whale",
    LinearGradient(colors: [Color(0xFF6991C7), Color(0xFFA3BDED)], transform: GradientRotation(5.6)),
  );
  static final viciousStance = FLauncherGradient(
    "e89f29f3-a0a3-4ee6-a363-5e9df2a124fd",
    "Vicious Stance",
    LinearGradient(colors: [Color(0xFF29323C), Color(0xFF485563)], transform: GradientRotation(1.6)),
  );
  static final teenNotebook = FLauncherGradient(
    "027e7848-104c-42eb-94ce-d25762d426c1",
    "Teen Notebook",
    LinearGradient(colors: [Color(0xFF9795F0), Color(0xFFFBC8D4)], transform: GradientRotation(pi / 2)),
  );
  static final oldHat = FLauncherGradient(
    "8458ae14-7a5a-461d-bb14-154a04a9f6d2",
    "Old Hat",
    RadialGradient(colors: [Color(0xFFFCB69F), Color(0xFFFFECD2)]),
  );
  static final burningSprings = FLauncherGradient(
    "57801094-a300-4626-8512-ec366d7d9c59",
    "Burning Spring",
    RadialGradient(colors: [Color(0xFF71DDA6), Color(0xFF70B2BC)]),
  );
  static final desertHump = FLauncherGradient(
    "34acee0a-788f-41ea-8d3c-3b7c02ea7b52",
    "Desert Hump",
    LinearGradient(colors: [Color(0xFFC79081), Color(0xFFDFA579)], transform: GradientRotation(pi / 2)),
  );
  static final farawayRiver = FLauncherGradient(
    "7d34faa2-104a-49b7-bea5-ad48f4ccbd9c",
    "Faraway River",
    LinearGradient(colors: [Color(0xFF6E45E2), Color(0xFF88D3CE)], transform: GradientRotation(7.5)),
  );
  static final saintPetersburg = FLauncherGradient(
    "1312c885-af8a-4904-a2cb-f3afa05cdd20",
    "Saint Petersburg",
    LinearGradient(colors: [Color(0xFFF5F7FA), Color(0xFFC3CFE2)], transform: GradientRotation(7)),
  );
  static final africanField = FLauncherGradient(
    "7e1c12aa-3769-4474-957a-e08ef98a93c2",
    "African Field",
    LinearGradient(colors: [Color(0xFFFF6B95), Color(0xFFFFC796)], transform: GradientRotation(2.3)),
  );
  static final grassShampoo = FLauncherGradient(
    "b9041b0b-22e3-43a1-a323-3d851f20464d",
    "Grass Shampoo",
    LinearGradient(
      colors: [Color(0xFF39F3BB), Color(0xFF90F9C4), Color(0xFFDFFFCD)],
      stops: [0, 0.47, 1],
      transform: GradientRotation(5.5),
    ),
  );

  static List<FLauncherGradient> get all => [
        mochaNight,
        mochaMauve,
        mochaSapphire,
        mochaSunset,
        macchiatoDusk,
        frappeHaze,
        mochaCrust,
        greatWhale,
        viciousStance,
        teenNotebook,
        oldHat,
        burningSprings,
        desertHump,
        farawayRiver,
        saintPetersburg,
        africanField,
        grassShampoo,
      ];
}
