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

/// Groups apps are sorted into, declared in their display order.
enum AppGroup {
  streaming("Streaming"),
  music("Music"),
  games("Games"),
  utilities("Utilities"),
  other("Other");

  final String categoryName;

  const AppGroup(this.categoryName);
}

/// Values of Android's `ApplicationInfo.category`.
abstract final class AndroidAppCategory {
  static const undefined = -1;
  static const game = 0;
  static const audio = 1;
  static const video = 2;
  static const image = 3;
  static const social = 4;
  static const news = 5;
  static const maps = 6;
  static const productivity = 7;
  static const accessibility = 8;
}

/// Popular apps, listed because many don't declare a category, or declare a misleading one.
const _knownApps = <String, AppGroup>{
  "com.amazon.amazonvideo.livingroom": AppGroup.streaming,
  "com.mercadolibre.android.mplay_tv": AppGroup.streaming,
  "com.tcl.tv": AppGroup.streaming,
  "com.tcl.ui_mediaCenter": AppGroup.streaming,
  "com.google.android.play.games": AppGroup.games,
  "com.spocky.projengmenu": AppGroup.utilities,
  "com.tcl.guard": AppGroup.utilities,
  "com.tcl.suspension": AppGroup.utilities,
  "dev.cavatz.keybindertv": AppGroup.utilities,
  "com.amazon.avod.thirdpartyclient": AppGroup.streaming,
  "com.apple.atve.androidtv.appletv": AppGroup.streaming,
  "com.cbs.ott": AppGroup.streaming,
  "com.crunchyroll.crunchyroid": AppGroup.streaming,
  "com.disney.disneyplus": AppGroup.streaming,
  "com.google.android.youtube": AppGroup.streaming,
  "com.google.android.youtube.tv": AppGroup.streaming,
  "com.hulu.livingroomplus": AppGroup.streaming,
  "com.netflix.mediaclient": AppGroup.streaming,
  "com.netflix.ninja": AppGroup.streaming,
  "com.peacocktv.peacockandroid": AppGroup.streaming,
  "com.plexapp.android": AppGroup.streaming,
  "com.tubitv": AppGroup.streaming,
  "com.wbd.stream": AppGroup.streaming,
  "org.jellyfin.androidtv": AppGroup.streaming,
  "org.videolan.vlc": AppGroup.streaming,
  "org.xbmc.kodi": AppGroup.streaming,
  "tv.emby.embyatv": AppGroup.streaming,
  "tv.pluto.android": AppGroup.streaming,
  "tv.twitch.android.app": AppGroup.streaming,
  "com.amazon.music.tv": AppGroup.music,
  "com.apple.android.music": AppGroup.music,
  "com.aspiro.tidal": AppGroup.music,
  "com.google.android.apps.youtube.music": AppGroup.music,
  "com.google.android.youtube.tvmusic": AppGroup.music,
  "com.pandora.android.atv": AppGroup.music,
  "com.soundcloud.android": AppGroup.music,
  "com.spotify.music": AppGroup.music,
  "com.spotify.tv.android": AppGroup.music,
  "com.limelight": AppGroup.games,
  "com.nvidia.geforcenow": AppGroup.games,
  "com.retroarch": AppGroup.games,
  "com.valvesoftware.steamlink": AppGroup.games,
  "com.alphainventor.filemanager": AppGroup.utilities,
  "com.android.settings": AppGroup.utilities,
  "com.android.tv.settings": AppGroup.utilities,
  "com.android.vending": AppGroup.utilities,
  "com.cxinventor.file.explorer": AppGroup.utilities,
  "com.esaba.downloader": AppGroup.utilities,
  "com.lonelycatgames.Xplore": AppGroup.utilities,
  "com.phlox.tvwebbrowser": AppGroup.utilities,
  "pl.solidexplorer2": AppGroup.utilities,
};

AppGroup classifyApp(String packageName, int? androidCategory) =>
    _knownApps[packageName] ??
    switch (androidCategory) {
      AndroidAppCategory.video => AppGroup.streaming,
      AndroidAppCategory.audio => AppGroup.music,
      AndroidAppCategory.game => AppGroup.games,
      AndroidAppCategory.productivity ||
      AndroidAppCategory.accessibility ||
      AndroidAppCategory.maps =>
        AppGroup.utilities,
      _ => AppGroup.other,
    };
