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

import 'package:flauncher/app_classifier.dart';
import 'package:flauncher/database.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:drift/drift.dart';

import '../mocks.dart';
import '../mocks.mocks.dart';

void main() {
  group("AppsService initialised correctly", () {
    test("with empty database", () async {
      final channel = MockFLauncherChannel();
      final database = MockFLauncherDatabase();
      when(channel.getApplications()).thenAnswer(
        (_) => Future.value([
          {
            'packageName': 'me.efesser.flauncher',
            'name': 'FLauncher',
            'version': '1.0.0',
            'banner': null,
            'icon': null,
            'sideloaded': false,
            'category': AndroidAppCategory.video,
          },
          {
            'packageName': 'me.efesser.flauncher.2',
            'name': 'FLauncher 2',
            'version': '2.0.0',
            'banner': null,
            'icon': null,
            'sideloaded': true,
            'category': AndroidAppCategory.audio,
          },
        ]),
      );
      // Empty at first, then holding the persisted apps
      final listings = [
        <App>[],
        [
          fakeApp(packageName: "me.efesser.flauncher", name: "FLauncher", version: "1.0.0", sideloaded: false),
          fakeApp(packageName: "me.efesser.flauncher.2", name: "FLauncher 2", version: "2.0.0", sideloaded: true),
        ],
      ];
      when(database.listApplications()).thenAnswer((_) => Future.value(listings.removeAt(0)));
      final categories = _stubCategories(database, []);
      when(database.nextAppCategoryOrder(any)).thenAnswer((_) => Future.value(0));
      when(database.transaction(any)).thenAnswer((realInvocation) => realInvocation.positionalArguments[0]());
      when(database.wasCreated).thenReturn(true);
      AppsService(channel, database);
      await untilCalled(channel.addAppsChangedListener(any));

      verifyInOrder([
        database.listApplications(),
        database.persistApps([
          AppsCompanion.insert(
            packageName: "me.efesser.flauncher",
            name: "FLauncher",
            version: "1.0.0",
            banner: Value(null),
            icon: Value(null),
            sideloaded: Value(false),
          ),
          AppsCompanion.insert(
            packageName: "me.efesser.flauncher.2",
            name: "FLauncher 2",
            version: "2.0.0",
            banner: Value(null),
            icon: Value(null),
            sideloaded: Value(true),
          ),
        ]),
        database.deleteApps([]),
        database.listApplications(),
        database.listCategoriesWithVisiblePackageNames(),
        database.insertCategory(
          CategoriesCompanion.insert(name: "Music", type: Value(CategoryType.grid), columnsCount: Value(4), order: 0),
        ),
        database.insertAppsCategories([
          AppsCategoriesCompanion.insert(
            categoryId: categories.last.category.id,
            appPackageName: "me.efesser.flauncher.2",
            order: 0,
          ),
        ]),
        database.insertCategory(
          CategoriesCompanion.insert(
            name: "Streaming",
            type: Value(CategoryType.grid),
            columnsCount: Value(4),
            order: 0,
          ),
        ),
        database.insertAppsCategories([
          AppsCategoriesCompanion.insert(
            categoryId: categories.first.category.id,
            appPackageName: "me.efesser.flauncher",
            order: 0,
          ),
        ]),
      ]);
    });

    test("with newly installed, uninstalled and existing apps", () async {
      final channel = MockFLauncherChannel();
      final database = MockFLauncherDatabase();
      when(channel.getApplications()).thenAnswer(
        (_) => Future.value([
          {
            'packageName': 'me.efesser.flauncher',
            'name': 'FLauncher',
            'version': '2.0.0',
            'banner': null,
            'icon': null,
            'sideloaded': false,
          },
          {
            'packageName': 'me.efesser.flauncher.2',
            'name': 'FLauncher 2',
            'version': '1.0.0',
            'banner': null,
            'icon': null,
            'sideloaded': false,
          },
        ]),
      );
      when(database.listApplications()).thenAnswer(
        (_) => Future.value([
          fakeApp(packageName: "me.efesser.flauncher", name: "FLauncher", version: "1.0.0"),
          fakeApp(packageName: "uninstalled.app", name: "Uninstalled Application", version: "1.0.0"),
        ]),
      );
      when(database.listCategoriesWithVisiblePackageNames()).thenAnswer((_) => Future.value([]));
      when(database.transaction(any)).thenAnswer((realInvocation) => realInvocation.positionalArguments[0]());
      when(database.wasCreated).thenReturn(false);
      AppsService(channel, database);
      await untilCalled(channel.addAppsChangedListener(any));

      verifyInOrder([
        database.listApplications(),
        database.persistApps([
          AppsCompanion.insert(
            packageName: "me.efesser.flauncher",
            name: "FLauncher",
            version: "2.0.0",
            banner: Value(null),
            icon: Value(null),
            sideloaded: Value(false),
          ),
          AppsCompanion.insert(
            packageName: "me.efesser.flauncher.2",
            name: "FLauncher 2",
            version: "1.0.0",
            banner: Value(null),
            icon: Value(null),
            sideloaded: Value(false),
          ),
        ]),
        database.deleteApps(["uninstalled.app"]),
        database.listApplications(),
        database.listCategoriesWithVisiblePackageNames(),
      ]);
    });
  });

  group("on start", () {
    Map<String, dynamic> systemApp(String packageName, {String name = "App", List<int> icon = const [1, 2]}) => {
      'packageName': packageName,
      'name': name,
      'version': '1.0.0',
      'banner': null,
      'icon': Uint8List.fromList(icon),
      'sideloaded': false,
    };
    App storedApp(String packageName) =>
        fakeApp(packageName: packageName, name: "App", version: "1.0.0", icon: Uint8List.fromList([1, 2]));

    Future<MockFLauncherDatabase> start(List<Map<String, dynamic>> system, List<App> stored) async {
      final channel = MockFLauncherChannel();
      final database = MockFLauncherDatabase();
      when(channel.getApplications()).thenAnswer((_) => Future.value(system));
      when(database.listApplications()).thenAnswer((_) => Future.value(stored));
      when(database.listCategoriesWithVisiblePackageNames()).thenAnswer((_) => Future.value([]));
      when(database.transaction(any)).thenAnswer((realInvocation) => realInvocation.positionalArguments[0]());
      when(database.wasCreated).thenReturn(false);
      AppsService(channel, database);
      await untilCalled(channel.addAppsChangedListener(any));
      return database;
    }

    test("nothing is written when no app has changed", () async {
      final database = await start([systemApp("app.1")], [storedApp("app.1")]);

      verifyNever(database.persistApps(any));
      verifyNever(database.deleteApps(any));
      verify(database.listApplications()).called(1);
    });

    test("only apps whose images changed are written", () async {
      final database = await start(
        [
          systemApp("app.1"),
          systemApp("app.2", icon: [3]),
        ],
        [storedApp("app.1"), storedApp("app.2")],
      );

      final persisted = verify(database.persistApps(captureAny)).captured.single as List<AppsCompanion>;
      expect(persisted.map((app) => app.packageName.value), ["app.2"]);
    });

    test("an app with several activities is compared once, with its last activity", () async {
      final database = await start(
        [systemApp("app.1", name: "Other activity"), systemApp("app.1")],
        [storedApp("app.1")],
      );

      verifyNever(database.persistApps(any));
    });
  });

  test("an app in several categories is a single shared instance", () async {
    final app = fakeApp(packageName: "app.1");
    final appsService = await _buildInitialisedAppsService(MockFLauncherChannel(), MockFLauncherDatabase(), [
      CategoryWithApps(fakeCategory(name: "First"), [app]),
      CategoryWithApps(fakeCategory(name: "Second"), [fakeApp(packageName: "app.1")]),
    ]);

    final first = appsService.categoriesWithApps[0].applications.single;
    expect(appsService.categoriesWithApps[1].applications.single, same(first));
    expect(appsService.applications.single, same(first));
  });

  test("launchApp calls channel", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final appsService = await _buildInitialisedAppsService(channel, database, []);
    final app = fakeApp();

    await appsService.launchApp(app);
  });

  test("openAppInfo calls channel", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final appsService = await _buildInitialisedAppsService(channel, database, []);
    final app = fakeApp();

    await appsService.openAppInfo(app);

    verify(channel.openAppInfo(app.packageName));
  });

  test("uninstallApp calls channel", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final appsService = await _buildInitialisedAppsService(channel, database, []);
    final app = fakeApp();

    await appsService.uninstallApp(app);

    verify(channel.uninstallApp(app.packageName));
  });

  test("openSettings calls channel", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final appsService = await _buildInitialisedAppsService(channel, database, []);

    await appsService.openSettings();

    verify(channel.openSettings());
  });

  test("isDefaultLauncher calls channel", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    when(channel.isDefaultLauncher()).thenAnswer((_) => Future.value(true));
    final appsService = await _buildInitialisedAppsService(channel, database, []);

    final isDefaultLauncher = await appsService.isDefaultLauncher();

    verify(channel.isDefaultLauncher());
    expect(isDefaultLauncher, isTrue);
  });

  test("groupByAppCategory reuses categories and ignores hidden apps and empty groups", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final gamesCategory = fakeCategory(name: "Games");
    final appsService = await _buildInitialisedAppsService(channel, database, []);
    when(channel.getApplications()).thenAnswer((_) => Future.value([]));
    when(database.listApplications()).thenAnswer(
      (_) => Future.value([
        fakeApp(packageName: "com.retroarch"),
        fakeApp(packageName: "com.netflix.ninja", hidden: true),
      ]),
    );
    when(database.nextAppCategoryOrder(any)).thenAnswer((_) => Future.value(3));
    final categories = _stubCategories(database, [CategoryWithApps(gamesCategory, [])]);
    await appsService.unHideApplication(fakeApp()); // reloads apps and categories

    await appsService.groupByAppCategory();

    verifyNever(database.insertCategory(any));
    verify(
      database.insertAppsCategories([
        AppsCategoriesCompanion.insert(categoryId: gamesCategory.id, appPackageName: "com.retroarch", order: 3),
      ]),
    );
    expect(categories, hasLength(1));
  });

  test("addToCategory adds app to category", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final appsService = await _buildInitialisedAppsService(channel, database, []);
    final category = fakeCategory(name: "Category");
    when(database.nextAppCategoryOrder(category.id)).thenAnswer((_) => Future.value(1));

    await appsService.addToCategory(fakeApp(packageName: "app.to.be.added"), category);

    verify(
      database.insertAppsCategories([
        AppsCategoriesCompanion.insert(categoryId: category.id, appPackageName: "app.to.be.added", order: 1),
      ]),
    );
    verify(database.listCategoriesWithVisiblePackageNames());
  });

  test("removeFromCategory removes app from category", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final appsService = await _buildInitialisedAppsService(channel, database, []);
    final app = fakeApp(packageName: "app.to.be.added");
    final category = fakeCategory(name: "Category");

    await appsService.removeFromCategory(app, category);

    verify(database.deleteAppCategory(category.id, app.packageName));
    verify(database.listCategoriesWithVisiblePackageNames());
  });

  test("moveToCategory adds app to the new category and removes it from the old one", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final appsService = await _buildInitialisedAppsService(channel, database, []);
    final app = fakeApp(packageName: "app.to.be.moved");
    final from = fakeCategory(name: "From");
    final to = fakeCategory(name: "To");
    when(database.nextAppCategoryOrder(to.id)).thenAnswer((_) => Future.value(2));

    await appsService.moveToCategory(app, from, to);

    verifyInOrder([
      database.insertAppsCategories([
        AppsCategoriesCompanion.insert(categoryId: to.id, appPackageName: app.packageName, order: 2),
      ]),
      database.deleteAppCategory(from.id, app.packageName),
      database.listCategoriesWithVisiblePackageNames(),
    ]);
  });

  test("saveOrderInCategory persists apps order from memory to database", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final category = fakeCategory(name: "Category");
    final appsService = await _buildInitialisedAppsService(channel, database, [
      CategoryWithApps(category, [fakeApp(packageName: "app.1"), fakeApp(packageName: "app.2")]),
    ]);

    await appsService.saveOrderInCategory(category);

    verify(
      database.replaceAppsCategories([
        AppsCategoriesCompanion.insert(categoryId: category.id, appPackageName: "app.1", order: 0),
        AppsCategoriesCompanion.insert(categoryId: category.id, appPackageName: "app.2", order: 1),
      ]),
    );
    verify(database.listCategoriesWithVisiblePackageNames());
  });

  test("reorderApplication changes application order in-memory", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final category = fakeCategory(name: "Category");
    final appsService = await _buildInitialisedAppsService(channel, database, [
      CategoryWithApps(category, [fakeApp(packageName: "app.1"), fakeApp(packageName: "app.2")]),
    ]);

    appsService.reorderApplication(category, 1, 0);

    expect(appsService.categoriesWithApps[0].applications[0].packageName, "app.2");
    expect(appsService.categoriesWithApps[0].applications[1].packageName, "app.1");
  });

  test("addCategory adds category at index 0 and moves others", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final existingCategory = fakeCategory(name: "Existing Category", order: 0);
    final appsService = await _buildInitialisedAppsService(channel, database, [CategoryWithApps(existingCategory, [])]);

    await appsService.addCategory("New Category");

    verify(
      database.insertCategory(
        CategoriesCompanion.insert(
          name: "New Category",
          type: Value(CategoryType.grid),
          columnsCount: Value(4),
          order: 0,
        ),
      ),
    );
    verify(database.updateCategories([CategoriesCompanion(id: Value(existingCategory.id), order: Value(1))]));
    verify(database.listCategoriesWithVisiblePackageNames());
  });

  test("renameCategory renames category", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final category = fakeCategory(name: "Old name", order: 0);
    final appsService = await _buildInitialisedAppsService(channel, database, [CategoryWithApps(category, [])]);

    await appsService.renameCategory(category, "New name");

    verify(database.updateCategory(category.id, CategoriesCompanion(name: Value("New name"))));
    verify(database.listCategoriesWithVisiblePackageNames());
  });

  test("deleteCategory deletes category", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final defaultCategory = fakeCategory(name: "Applications", order: 0);
    final categoryToDelete = fakeCategory(name: "Delete Me", order: 1);
    final appInDefaultCategory = fakeApp();
    final appInCategoryToDelete = fakeApp(packageName: "app.to.be.moved.1");
    final hiddenAppInCategoryToDelete = fakeApp(packageName: "app.to.be.moved.2", hidden: true);
    final appsService = await _buildInitialisedAppsService(channel, database, [
      CategoryWithApps(defaultCategory, [appInDefaultCategory]),
      CategoryWithApps(categoryToDelete, [appInCategoryToDelete, hiddenAppInCategoryToDelete]),
    ]);

    await appsService.deleteCategory(categoryToDelete);

    verify(database.deleteCategory(categoryToDelete.id));
    verify(database.listCategoriesWithVisiblePackageNames());
  });

  test("moveCategory changes categories order", () async {
    final channel = MockFLauncherChannel();
    final database = MockFLauncherDatabase();
    final applicationsCategory = fakeCategory(name: "Applications", order: 0);
    final favoritesCategory = fakeCategory(name: "Favorites", order: 1);
    final appsService = await _buildInitialisedAppsService(channel, database, [
      CategoryWithApps(applicationsCategory, []),
      CategoryWithApps(favoritesCategory, []),
    ]);
    when(database.nextAppCategoryOrder(applicationsCategory.id)).thenAnswer((_) => Future.value(1));

    await appsService.moveCategory(1, 0);

    verify(
      database.updateCategories([
        CategoriesCompanion(id: Value(favoritesCategory.id), order: Value(0)),
        CategoriesCompanion(id: Value(applicationsCategory.id), order: Value(1)),
      ]),
    );
    verify(database.listCategoriesWithVisiblePackageNames());
  });

  test("hideApplication hides application", () async {
    final database = MockFLauncherDatabase();
    final application = fakeApp();
    final appsService = await _buildInitialisedAppsService(MockFLauncherChannel(), database, []);
    when(database.listApplications()).thenAnswer((_) => Future.value([application]));

    await appsService.hideApplication(application);

    verify(database.updateApp(application.packageName, AppsCompanion(hidden: Value(true))));
    verify(database.listCategoriesWithVisiblePackageNames());
    verify(database.listApplications());
    expect(appsService.applications, [application]);
  });

  test("unHideApplication hides application", () async {
    final database = MockFLauncherDatabase();
    final application = fakeApp();
    final appsService = await _buildInitialisedAppsService(MockFLauncherChannel(), database, []);

    await appsService.unHideApplication(application);

    verify(database.updateApp(application.packageName, AppsCompanion(hidden: Value(false))));
    verify(database.listCategoriesWithVisiblePackageNames());
    verify(database.listApplications());
  });

  test("setCategoryType persists change in database", () async {
    final database = MockFLauncherDatabase();
    final category = fakeCategory(type: CategoryType.row);
    final appsService = await _buildInitialisedAppsService(MockFLauncherChannel(), database, []);

    await appsService.setCategoryType(category, CategoryType.grid);

    verify(database.updateCategory(category.id, CategoriesCompanion(type: Value(CategoryType.grid))));
    verify(database.listCategoriesWithVisiblePackageNames());
  });

  test("setCategorySort persists change in database", () async {
    final database = MockFLauncherDatabase();
    final category = fakeCategory(sort: CategorySort.manual);
    final appsService = await _buildInitialisedAppsService(MockFLauncherChannel(), database, []);

    await appsService.setCategorySort(category, CategorySort.alphabetical);

    verify(database.updateCategory(category.id, CategoriesCompanion(sort: Value(CategorySort.alphabetical))));
    verify(database.listCategoriesWithVisiblePackageNames());
  });

  test("setCategoryColumnsCount persists change in database", () async {
    final database = MockFLauncherDatabase();
    final category = fakeCategory(columnsCount: 6);
    final appsService = await _buildInitialisedAppsService(MockFLauncherChannel(), database, []);

    await appsService.setCategoryColumnsCount(category, 8);

    verify(database.updateCategory(category.id, CategoriesCompanion(columnsCount: Value(8))));
    verify(database.listCategoriesWithVisiblePackageNames());
  });

  test("setCategoryRowHeight persists change in database", () async {
    final database = MockFLauncherDatabase();
    final category = fakeCategory(rowHeight: 110);
    final appsService = await _buildInitialisedAppsService(MockFLauncherChannel(), database, []);

    await appsService.setCategoryRowHeight(category, 120);

    verify(database.updateCategory(category.id, CategoriesCompanion(rowHeight: Value(120))));
    verify(database.listCategoriesWithVisiblePackageNames());
  });
}

/// Makes inserted categories show up in subsequent listings.
List<CategoryWithApps> _stubCategories(MockFLauncherDatabase database, List<CategoryWithApps> categories) {
  when(database.insertCategory(any)).thenAnswer((invocation) async {
    final companion = invocation.positionalArguments[0] as CategoriesCompanion;
    categories.insert(0, CategoryWithApps(fakeCategory(name: companion.name.value), []));
  });
  when(database.listCategoriesWithVisiblePackageNames())
      .thenAnswer((_) => Future.value(categories.map(_toPackageNames).toList()));
  return categories;
}

CategoryWithPackageNames _toPackageNames(CategoryWithApps item) =>
    CategoryWithPackageNames(item.category, item.applications.map((app) => app.packageName).toList());

Future<AppsService> _buildInitialisedAppsService(
  MockFLauncherChannel channel,
  MockFLauncherDatabase database,
  List<CategoryWithApps> categoriesWithApps,
) async {
  when(channel.getApplications()).thenAnswer((_) => Future.value([]));
  final applications = <String, App>{};
  for (final app in categoriesWithApps.expand((item) => item.applications)) {
    applications.putIfAbsent(app.packageName, () => app);
  }
  when(database.listApplications()).thenAnswer((_) => Future.value(applications.values.toList()));
  when(database.listCategoriesWithVisiblePackageNames())
      .thenAnswer((_) => Future.value(categoriesWithApps.map(_toPackageNames).toList()));
  when(database.transaction(any)).thenAnswer((realInvocation) => realInvocation.positionalArguments[0]());
  when(database.wasCreated).thenReturn(false);
  final appsService = AppsService(channel, database);
  await untilCalled(channel.addAppsChangedListener(any));
  clearInteractions(channel);
  clearInteractions(database);
  return appsService;
}
