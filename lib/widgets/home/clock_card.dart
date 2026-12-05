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

import 'dart:async';

import 'package:flauncher/design_tokens.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Time and date.
class ClockCard extends StatefulWidget {
  @override
  State<ClockCard> createState() => _ClockCardState();
}

class _ClockCardState extends State<ClockCard> {
  late DateTime _now;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(Duration(seconds: 1), (_) => setState(() => _now = DateTime.now()));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Selector<SettingsService, bool>(
    selector: (_, settingsService) => settingsService.use24HourTimeFormat,
    builder: (context, use24HourTimeFormat, _) {
      final colors = Theme.of(context).colorScheme;
      final muted = TextStyle(color: colors.onSurfaceVariant);
      return Container(
        padding: EdgeInsets.all(Spacing.md),
        decoration: BoxDecoration(color: Surfaces.base, borderRadius: BorderRadius.circular(Radii.lg)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("LOCAL TIME", style: AppText.labelSm.copyWith(color: colors.primary, letterSpacing: 0.8)),
                Text(use24HourTimeFormat ? "24H" : "12H", style: AppText.monoSm.merge(muted)),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                TextSpan(
                  text: DateFormat(use24HourTimeFormat ? "HH:mm" : "h:mm").format(_now),
                  children: [
                    if (!use24HourTimeFormat)
                      TextSpan(text: " ${DateFormat("a").format(_now)}", style: AppText.headlineMd.merge(muted)),
                  ],
                ),
                style: AppText.displayLg.copyWith(color: colors.onSurface),
              ),
            ),
            Text(DateFormat("EEEE, MMMM d").format(_now), style: AppText.bodyMd.merge(muted)),
          ],
        ),
      );
    },
  );
}
