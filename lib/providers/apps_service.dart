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
import 'dart:collection';

import 'package:drift/drift.dart';
import 'package:flauncher/app_classifier.dart';
import 'package:flauncher/database.dart';
import 'package:flauncher/flauncher_channel.dart';
import 'package:flutter/foundation.dart' hide Category;

class AppsService extends ChangeNotifier {
  final FLauncherChannel _fLauncherChannel;
  final FLauncherDatabase _database;
  bool _initialized = false;

  List<App> _applications = [];
  List<CategoryWithApps> _categoriesWithApps = [];

  /// Android's category of each installed app, read again from the system on every start.
  final Map<String, int?> _androidCategories = {};

  bool get initialized => _initialized;

  List<App> get applications => UnmodifiableListView(_applications);

  List<CategoryWithApps> get categoriesWithApps => _categoriesWithApps
      .map((item) => CategoryWithApps(item.category, UnmodifiableListView(item.applications)))
      .toList(growable: false);

  AppsService(this._fLauncherChannel, this._database) {
    _init();
  }

  Future<void> _init() async {
    await _refreshState(shouldNotifyListeners: false);
    if (_database.wasCreated) {
      await groupByAppCategory(shouldNotifyListeners: false);
    }
    _fLauncherChannel.addAppsChangedListener((event) async {
      switch (event["action"]) {
        case "PACKAGE_ADDED":
        case "PACKAGE_CHANGED":
          final activitiesInfo = event["activitiesInfo"] as List<dynamic>;
          _storeAndroidCategories(activitiesInfo);
          await _database.persistApps(activitiesInfo.map(_buildAppCompanion).toList());
          break;
        case "PACKAGE_REMOVED":
          await _database.deleteApps([event["packageName"]]);
          break;
      }
      await _reloadAll();
      notifyListeners();
    });
    _initialized = true;
    notifyListeners();
  }

  AppsCompanion _buildAppCompanion(dynamic data) => AppsCompanion(
    packageName: Value(data["packageName"]),
    name: Value(data["name"]),
    version: Value(data["version"]),
    banner: Value(data["banner"]),
    icon: Value(data["icon"]),
    hidden: Value.absent(),
    sideloaded: Value(data["sideloaded"]),
  );

  void _storeAndroidCategories(List<dynamic> activitiesInfo) {
    for (final data in activitiesInfo) {
      _androidCategories[data["packageName"]] = data["category"];
    }
  }

  /// Adds every visible app to the category matching its [AppGroup], creating the categories which don't exist yet.
  /// Existing categories are never removed.
  Future<void> groupByAppCategory({bool shouldNotifyListeners = true}) async {
    await _database.transaction(() async {
      final groups = <AppGroup, List<App>>{};
      for (final app in _applications.where((app) => !app.hidden)) {
        final group = classifyApp(app.packageName, _androidCategories[app.packageName]);
        groups.putIfAbsent(group, () => []).add(app);
      }
      // New categories are inserted at the top, hence the reverse order
      for (final group in AppGroup.values.reversed) {
        final applications = groups[group];
        if (applications == null) {
          continue;
        }
        if (_findCategory(group.categoryName) == null) {
          await addCategory(group.categoryName, shouldNotifyListeners: false);
        }
        final category = _findCategory(group.categoryName)!;
        for (final app in applications) {
          await addToCategory(app, category, shouldNotifyListeners: false);
        }
      }
    });
    if (shouldNotifyListeners) {
      notifyListeners();
    }
  }

  Category? _findCategory(String name) =>
      _categoriesWithApps.map((e) => e.category).where((category) => category.name == name).firstOrNull;

  Future<void> _refreshState({bool shouldNotifyListeners = true}) async {
    await _database.transaction(() async {
      final activitiesInfo = await _fLauncherChannel.getApplications();
      _storeAndroidCategories(activitiesInfo);
      // One entry per package: when an app has several activities, the last one wins
      final appsFromSystem = {for (final app in activitiesInfo.map(_buildAppCompanion)) app.packageName.value: app};

      final storedApps = await _database.listApplications();
      final storedByPackageName = {for (final app in storedApps) app.packageName: app};
      final changedApps = appsFromSystem.values
          .where((app) => _hasChanged(storedByPackageName[app.packageName.value], app))
          .toList();
      final uninstalledApps = storedByPackageName.keys
          .where((packageName) => !appsFromSystem.containsKey(packageName))
          .toList();

      if (changedApps.isEmpty && uninstalledApps.isEmpty) {
        // The usual start: nothing to write, and no need to read the images again
        _applications = storedApps;
        await _reloadCategories();
      } else {
        await _database.persistApps(changedApps);
        await _database.deleteApps(uninstalledApps);
        await _reloadAll();
      }
    });
    if (shouldNotifyListeners) {
      notifyListeners();
    }
  }

  /// Whether what the system reports differs from the [stored] app. [App.hidden] is the user's choice, not compared.
  bool _hasChanged(App? stored, AppsCompanion system) =>
      stored == null ||
      stored.name != system.name.value ||
      stored.version != system.version.value ||
      stored.sideloaded != system.sideloaded.value ||
      !listEquals(stored.banner, system.banner.value) ||
      !listEquals(stored.icon, system.icon.value);

  Future<void> _reloadAll() async {
    _applications = await _database.listApplications();
    await _reloadCategories();
  }

  /// Fills the categories with the instances of [_applications], so that each app's images are held only once.
  Future<void> _reloadCategories() async {
    final categories = await _database.listCategoriesWithVisiblePackageNames();
    final applications = {for (final app in _applications) app.packageName: app};
    _categoriesWithApps = categories
        .map(
          (item) => CategoryWithApps(
            item.category,
            item.packageNames.map((packageName) => applications[packageName]).whereType<App>().toList(),
          ),
        )
        .toList();
  }

  Future<void> launchApp(App app) => _fLauncherChannel.launchApp(app.packageName);

  Future<void> openAppInfo(App app) => _fLauncherChannel.openAppInfo(app.packageName);

  Future<void> uninstallApp(App app) => _fLauncherChannel.uninstallApp(app.packageName);

  Future<void> openSettings() => _fLauncherChannel.openSettings();

  Future<bool> isDefaultLauncher() => _fLauncherChannel.isDefaultLauncher();

  Future<void> addToCategory(App app, Category category, {bool shouldNotifyListeners = true}) async {
    int index = await _database.nextAppCategoryOrder(category.id);
    await _database.insertAppsCategories([
      AppsCategoriesCompanion.insert(categoryId: category.id, appPackageName: app.packageName, order: index),
    ]);
    await _reloadCategories();
    if (shouldNotifyListeners) {
      notifyListeners();
    }
  }

  Future<void> removeFromCategory(App app, Category category) async {
    await _database.deleteAppCategory(category.id, app.packageName);
    await _reloadCategories();
    notifyListeners();
  }

  Future<void> moveToCategory(App app, Category from, Category to) async {
    await _database.transaction(() async {
      await addToCategory(app, to, shouldNotifyListeners: false);
      await _database.deleteAppCategory(from.id, app.packageName);
    });
    await _reloadCategories();
    notifyListeners();
  }

  Future<void> saveOrderInCategory(Category category) async {
    final applications = _categoriesWithApps.firstWhere((element) => element.category.id == category.id).applications;
    final orderedAppCategories = <AppsCategoriesCompanion>[];
    for (int i = 0; i < applications.length; ++i) {
      orderedAppCategories.add(
        AppsCategoriesCompanion(
          categoryId: Value(category.id),
          appPackageName: Value(applications[i].packageName),
          order: Value(i),
        ),
      );
    }
    await _database.replaceAppsCategories(orderedAppCategories);
    await _reloadCategories();
    notifyListeners();
  }

  void reorderApplication(Category category, int oldIndex, int newIndex) {
    final applications = _categoriesWithApps.firstWhere((element) => element.category.id == category.id).applications;
    final application = applications.removeAt(oldIndex);
    applications.insert(newIndex, application);
    notifyListeners();
  }

  Future<void> addCategory(String categoryName, {bool shouldNotifyListeners = true}) async {
    final orderedCategories = <CategoriesCompanion>[];
    for (int i = 0; i < _categoriesWithApps.length; ++i) {
      final category = _categoriesWithApps[i].category;
      orderedCategories.add(CategoriesCompanion(id: Value(category.id), order: Value(i + 1)));
    }
    await _database.insertCategory(
      CategoriesCompanion.insert(name: categoryName, type: Value(CategoryType.grid), columnsCount: Value(4), order: 0),
    );
    await _database.updateCategories(orderedCategories);
    await _reloadCategories();
    if (shouldNotifyListeners) {
      notifyListeners();
    }
  }

  Future<void> renameCategory(Category category, String categoryName) async {
    await _database.updateCategory(category.id, CategoriesCompanion(name: Value(categoryName)));
    await _reloadCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(Category category) async {
    await _database.deleteCategory(category.id);
    await _reloadCategories();
    notifyListeners();
  }

  Future<void> moveCategory(int oldIndex, int newIndex) async {
    final categoryWithApps = _categoriesWithApps.removeAt(oldIndex);
    _categoriesWithApps.insert(newIndex, categoryWithApps);
    final orderedCategories = <CategoriesCompanion>[];
    for (int i = 0; i < _categoriesWithApps.length; ++i) {
      final category = _categoriesWithApps[i].category;
      orderedCategories.add(CategoriesCompanion(id: Value(category.id), order: Value(i)));
    }
    await _database.updateCategories(orderedCategories);
    await _reloadCategories();
    notifyListeners();
  }

  Future<void> hideApplication(App application) async {
    await _database.updateApp(application.packageName, AppsCompanion(hidden: Value(true)));
    await _reloadAll();
    notifyListeners();
  }

  Future<void> unHideApplication(App application) async {
    await _database.updateApp(application.packageName, AppsCompanion(hidden: Value(false)));
    await _reloadAll();
    notifyListeners();
  }

  Future<void> setCategoryType(Category category, CategoryType type, {bool shouldNotifyListeners = true}) async {
    await _database.updateCategory(category.id, CategoriesCompanion(type: Value(type)));
    await _reloadCategories();
    if (shouldNotifyListeners) {
      notifyListeners();
    }
  }

  Future<void> setCategorySort(Category category, CategorySort sort) async {
    await _database.updateCategory(category.id, CategoriesCompanion(sort: Value(sort)));
    await _reloadCategories();
    notifyListeners();
  }

  Future<void> setCategoryColumnsCount(Category category, int columnsCount) async {
    await _database.updateCategory(category.id, CategoriesCompanion(columnsCount: Value(columnsCount)));
    await _reloadCategories();
    notifyListeners();
  }

  Future<void> setCategoryRowHeight(Category category, int rowHeight) async {
    await _database.updateCategory(category.id, CategoriesCompanion(rowHeight: Value(rowHeight)));
    await _reloadCategories();
    notifyListeners();
  }
}
