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

import 'package:catppuccin_flutter/catppuccin_flutter.dart';
import 'package:flutter/material.dart';

/// Catppuccin flavor used across the launcher. The theme assumes a dark flavor.
final catppuccinFlavor = catppuccin.mocha;

ThemeData fLauncherTheme() {
  final flavor = catppuccinFlavor;
  final accent = flavor.mauve;
  final typography = Typography.material2018();
  final textTheme = typography.white.apply(bodyColor: flavor.text, displayColor: flavor.text);

  return ThemeData(
    useMaterial3: false,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: accent,
      onPrimary: flavor.crust,
      secondary: accent,
      onSecondary: flavor.crust,
      surface: flavor.base,
      onSurface: flavor.text,
      error: flavor.red,
      onError: flavor.crust,
    ),
    primaryColor: flavor.crust,
    cardColor: flavor.surface0,
    canvasColor: flavor.surface0,
    scaffoldBackgroundColor: flavor.base,
    focusColor: flavor.lavender.withAlpha(0x66),
    dividerColor: flavor.surface1,
    iconTheme: IconThemeData(color: flavor.text),
    dialogTheme: DialogThemeData(backgroundColor: flavor.base),
    appBarTheme: AppBarTheme(elevation: 0, backgroundColor: Colors.transparent, foregroundColor: flavor.text),
    typography: typography,
    textTheme: textTheme.copyWith(bodySmall: textTheme.bodySmall!.copyWith(color: flavor.subtext0)),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: flavor.text).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused) ? flavor.lavender.withAlpha(0x40) : null,
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused) ? BorderSide(color: flavor.lavender, width: 2) : null,
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? accent : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? accent.withAlpha(0x80) : null,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: flavor.surface0,
      contentTextStyle: textTheme.bodyMedium,
    ),
    inputDecorationTheme: InputDecorationTheme(
      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: flavor.lavender)),
      labelStyle: textTheme.bodyMedium,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: flavor.lavender,
      selectionColor: accent.withAlpha(0x66),
      selectionHandleColor: accent,
    ),
  );
}
