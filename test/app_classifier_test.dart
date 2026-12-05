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

import 'package:flauncher/app_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test("known apps take precedence over the declared category", () {
    expect(classifyApp("com.spotify.tv.android", AndroidAppCategory.video), AppGroup.music);
    expect(classifyApp("com.netflix.ninja", null), AppGroup.streaming);
  });

  test("unknown apps are classified from the declared category", () {
    final expectedGroups = {
      AndroidAppCategory.video: AppGroup.streaming,
      AndroidAppCategory.audio: AppGroup.music,
      AndroidAppCategory.game: AppGroup.games,
      AndroidAppCategory.productivity: AppGroup.utilities,
      AndroidAppCategory.accessibility: AppGroup.utilities,
      AndroidAppCategory.maps: AppGroup.utilities,
      AndroidAppCategory.image: AppGroup.other,
      AndroidAppCategory.social: AppGroup.other,
      AndroidAppCategory.news: AppGroup.other,
      AndroidAppCategory.undefined: AppGroup.other,
    };

    expectedGroups.forEach((category, group) => expect(classifyApp("unknown.app", category), group));
  });

  test("unknown apps without category are classified as other", () {
    expect(classifyApp("unknown.app", null), AppGroup.other);
  });
}
