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
import 'package:flauncher/design_tokens.dart';
import 'package:flutter/material.dart';

/// Catppuccin flavor used across the launcher. The theme assumes a dark flavor.
final catppuccinFlavor = catppuccin.mocha;

ThemeData fLauncherTheme() {
  final flavor = catppuccinFlavor;
  final accent = flavor.mauve;
  final baseText = Typography.material2021().white.apply(
    fontFamily: Fonts.body,
    bodyColor: flavor.text,
    displayColor: flavor.text,
  );
  final textTheme = baseText.copyWith(
    titleLarge: baseText.titleLarge!.merge(AppText.headlineMd),
    titleMedium: baseText.titleMedium!.merge(AppText.titleMd),
    bodyMedium: baseText.bodyMedium!.merge(AppText.bodyMd),
    bodySmall: baseText.bodySmall!.merge(AppText.labelSm).copyWith(color: flavor.subtext0),
    labelLarge: baseText.labelLarge!.merge(AppText.labelLg),
  );
  // Buttons need a strong focused state, as the focus is the only cursor of a TV remote
  final focusedBackground = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.focused) ? accent.withAlpha(0x40) : null,
  );
  final focusedSide = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.focused) ? BorderSide(color: accent, width: 2) : null,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: accent,
      onPrimary: flavor.crust,
      primaryContainer: const Color(0xff3f1e66),
      onPrimaryContainer: const Color(0xffeedbff),
      secondary: flavor.blue,
      onSecondary: flavor.crust,
      tertiary: flavor.green,
      onTertiary: flavor.crust,
      surface: Surfaces.canvas,
      onSurface: flavor.text,
      onSurfaceVariant: flavor.subtext0,
      surfaceContainerLowest: Surfaces.canvas,
      surfaceContainerLow: Surfaces.low,
      surfaceContainer: Surfaces.base,
      surfaceContainerHigh: Surfaces.high,
      surfaceContainerHighest: Surfaces.highest,
      surfaceTint: Colors.transparent,
      outline: flavor.surface2,
      outlineVariant: flavor.surface1,
      error: flavor.red,
      onError: flavor.crust,
    ),
    primaryColor: flavor.crust,
    cardColor: Surfaces.high,
    canvasColor: Surfaces.high,
    scaffoldBackgroundColor: Surfaces.canvas,
    focusColor: accent.withAlpha(0x59),
    dividerColor: flavor.surface1,
    dividerTheme: DividerThemeData(color: flavor.surface1),
    iconTheme: IconThemeData(color: flavor.text),
    dialogTheme: DialogThemeData(
      backgroundColor: Surfaces.base,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.panel)),
    ),
    typography: Typography.material2021(),
    textTheme: textTheme,
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: flavor.text)
          .copyWith(backgroundColor: focusedBackground, side: focusedSide),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: ButtonStyle(side: focusedSide)),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(backgroundColor: focusedBackground, side: focusedSide),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? flavor.crust : null,
      ),
      trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? accent : null),
    ),
    snackBarTheme: SnackBarThemeData(backgroundColor: Surfaces.high, contentTextStyle: textTheme.bodyMedium),
    inputDecorationTheme: InputDecorationTheme(
      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: accent, width: 2)),
      labelStyle: textTheme.bodyMedium,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionColor: accent.withAlpha(0x66),
      selectionHandleColor: accent,
    ),
  );
}
