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

import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Shows an app's icon from its stored PNG bytes, or a generic icon when the
/// bytes are missing (Android couldn't load the app's icon).
///
/// Use [width] and/or [height] exactly as with [Image.memory]. When both are
/// null, the fallback icon uses a default size of 48.
class AppIcon extends StatelessWidget {
  const AppIcon({super.key, required this.bytes, this.width, this.height});

  /// PNG bytes of the icon, or null when none is stored.
  final Uint8List? bytes;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final bytes = this.bytes;
    final width = this.width;
    final height = this.height;
    if (bytes == null) {
      return SizedBox(
        width: width,
        height: height,
        child: Center(child: Icon(Icons.apps, size: width ?? height ?? 48)),
      );
    }
    // Decode at the size on screen. Only one side is set, to keep the aspect ratio
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return Image.memory(
      bytes,
      width: width,
      height: height,
      cacheWidth: width == null ? null : (width * pixelRatio).ceil(),
      cacheHeight: width != null || height == null ? null : (height * pixelRatio).ceil(),
    );
  }
}
