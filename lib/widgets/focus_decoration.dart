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

import 'package:flauncher/design_tokens.dart';
import 'package:flauncher/theme.dart';
import 'package:flutter/material.dart';

/// Ring and glow drawn around the focused element.
class FocusDecoration extends StatelessWidget {
  static const double ringWidth = 3;

  final bool focused;
  final double radius;
  final Widget child;

  FocusDecoration({Key? key, required this.focused, this.radius = Radii.md, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final color = catppuccinFlavor.mauve;
    final borderRadius = BorderRadius.circular(radius);
    return AnimatedContainer(
      duration: Motion.focus,
      curve: Motion.curve,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(focused ? 0x99 : 0),
            blurRadius: focused ? 12 : 0,
            spreadRadius: focused ? 1 : 0,
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(color: color.withAlpha(focused ? 0xFF : 0), width: ringWidth),
      ),
      child: child,
    );
  }
}
