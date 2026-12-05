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
import 'package:flauncher/widgets/home/panel.dart';
import 'package:flutter/material.dart';

/// Left column of the home screen, stacking information cards. Its panel is only as tall as they are.
class SideColumn extends StatelessWidget {
  static const double width = 208;

  final List<Widget> children;

  SideColumn({Key? key, required this.children}) : super(key: key);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Align(
      alignment: Alignment.topCenter,
      child: Panel(
        color: Surfaces.low,
        padding: EdgeInsets.all(Spacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.md,
          children: children,
        ),
      ),
    ),
  );
}
