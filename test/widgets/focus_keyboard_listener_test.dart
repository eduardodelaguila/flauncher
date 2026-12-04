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

import 'package:flauncher/widgets/focus_keyboard_listener.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<LogicalKeyboardKey> presses;
  late List<LogicalKeyboardKey> longPresses;

  Future<void> pumpListener(WidgetTester tester) async {
    presses = [];
    longPresses = [];
    await tester.pumpWidget(
      MaterialApp(
        home: FocusKeyboardListener(
          onPressed: (key) {
            presses.add(key);
            return KeyEventResult.handled;
          },
          onLongPress: (key) {
            longPresses.add(key);
            return KeyEventResult.handled;
          },
          builder: (_) => Focus(autofocus: true, child: SizedBox()),
        ),
      ),
    );
    await tester.pump();
  }

  // The listener measures wall-clock time, so the test has to really wait.
  Future<void> holdKey(WidgetTester tester) =>
      tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: 600)));

  testWidgets("short press triggers onPressed on key release", (tester) async {
    await pumpListener(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    expect(presses, isEmpty);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);

    expect(presses, [LogicalKeyboardKey.select]);
    expect(longPresses, isEmpty);
  });

  testWidgets("holding the key triggers onLongPress once and no onPressed", (tester) async {
    await pumpListener(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    await holdKey(tester);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);

    expect(longPresses, [LogicalKeyboardKey.select]);
    expect(presses, isEmpty);
  });

  testWidgets("repeat before the threshold still counts as a short press", (tester) async {
    await pumpListener(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);

    expect(presses, [LogicalKeyboardKey.enter]);
    expect(longPresses, isEmpty);
  });

  testWidgets("arrow keys trigger onPressed on key down and on every repeat", (tester) async {
    await pumpListener(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);

    expect(presses, [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowRight]);
    expect(longPresses, isEmpty);
  });
}
