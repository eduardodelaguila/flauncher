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

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

class Apps extends Table {
  TextColumn get packageName => text()();

  TextColumn get name => text()();

  TextColumn get version => text()();

  BlobColumn get banner => blob().nullable()();

  BlobColumn get icon => blob().nullable()();

  BoolColumn get hidden => boolean().withDefault(Constant(false))();

  BoolColumn get sideloaded => boolean().withDefault(Constant(false))();

  @override
  Set<Column> get primaryKey => {packageName};
}

@DataClassName("Category")
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  IntColumn get sort => intEnum<CategorySort>().withDefault(Constant(0))();

  IntColumn get type => intEnum<CategoryType>().withDefault(Constant(0))();

  IntColumn get rowHeight => integer().withDefault(Constant(110))();

  IntColumn get columnsCount => integer().withDefault(Constant(6))();

  IntColumn get order => integer()();
}

@DataClassName("AppCategory")
class AppsCategories extends Table {
  IntColumn get categoryId => integer().customConstraint("NOT NULL REFERENCES categories(id) ON DELETE CASCADE")();

  TextColumn get appPackageName =>
      text().customConstraint("NOT NULL REFERENCES apps(package_name) ON DELETE CASCADE")();

  IntColumn get order => integer()();

  @override
  Set<Column> get primaryKey => {categoryId, appPackageName};
}

class CategoryWithApps {
  final Category category;
  final List<App> applications;

  CategoryWithApps(this.category, this.applications);
}

/// A category and the package names of its visible apps, in display order.
class CategoryWithPackageNames {
  final Category category;
  final List<String> packageNames;

  CategoryWithPackageNames(this.category, this.packageNames);
}

enum CategorySort { manual, alphabetical }

enum CategoryType { row, grid }

@DriftDatabase(tables: [Apps, Categories, AppsCategories])
class FLauncherDatabase extends _$FLauncherDatabase {
  late final bool wasCreated;

  FLauncherDatabase.connect(DatabaseConnection super.databaseConnection);

  FLauncherDatabase.inMemory() : super(LazyDatabase(() => NativeDatabase.memory()));

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (migrator, from, to) async {
      if (from <= 1) {
        await migrator.alterTable(TableMigration(apps, newColumns: [apps.hidden, apps.sideloaded]));
      }
      if (from <= 2 && from != 1) {
        await migrator.addColumn(apps, apps.hidden);
      }
      if (from <= 3) {
        await migrator.addColumn(categories, categories.sort);
        await migrator.addColumn(categories, categories.type);
        await migrator.addColumn(categories, categories.rowHeight);
        await migrator.addColumn(categories, categories.columnsCount);
        await (update(
          categories,
        )..where((tbl) => tbl.name.equals("Applications"))).write(CategoriesCompanion(type: Value(CategoryType.grid)));
      }
      if (from <= 4 && from != 1) {
        await migrator.addColumn(apps, apps.sideloaded);
      }
      if (from <= 5) {
        // The home screen is now designed around 4 column grids. Only data changes, the schema doesn't.
        await update(categories).write(CategoriesCompanion(type: Value(CategoryType.grid), columnsCount: Value(4)));
      }
    },
    beforeOpen: (openingDetails) async {
      await customStatement('PRAGMA foreign_keys = ON;');
      wasCreated = openingDetails.wasCreated;
    },
  );

  Future<List<App>> listApplications() =>
      (select(apps)..orderBy([(expr) => OrderingTerm.asc(expr.name.lower())])).get();

  /// Package names of the stored apps, without loading their images.
  Future<List<String>> listPackageNames() =>
      (selectOnly(apps)..addColumns([apps.packageName])).map((row) => row.read(apps.packageName)!).get();

  Future<void> persistApps(List<AppsCompanion> applications) =>
      batch((batch) => batch.insertAllOnConflictUpdate(apps, applications));

  Future<void> updateApp(String packageName, AppsCompanion value) =>
      (update(apps)..where((tbl) => tbl.packageName.equals(packageName))).write(value);

  Future<void> deleteApps(List<String> packageNames) =>
      (delete(apps)..where((tbl) => tbl.packageName.isIn(packageNames))).go();

  Future<void> insertCategory(CategoriesCompanion category) => into(categories).insert(category);

  Future<void> deleteCategory(int id) => (delete(categories)..where((tbl) => tbl.id.equals(id))).go();

  Future<void> updateCategories(List<CategoriesCompanion> values) => batch((batch) {
    for (final value in values) {
      batch.update<$CategoriesTable, Category>(categories, value, where: (table) => (table.id.equals(value.id.value)));
    }
  });

  Future<void> updateCategory(int id, CategoriesCompanion value) =>
      (update(categories)..where((tbl) => tbl.id.equals(id))).write(value);

  Future<void> deleteAppCategory(int categoryId, String packageName) => (delete(
    appsCategories,
  )..where((tbl) => tbl.categoryId.equals(categoryId) & tbl.appPackageName.equals(packageName))).go();

  Future<void> insertAppsCategories(List<AppsCategoriesCompanion> value) =>
      batch((batch) => batch.insertAll(appsCategories, value, mode: InsertMode.insertOrIgnore));

  Future<void> replaceAppsCategories(List<AppsCategoriesCompanion> value) =>
      batch((batch) => batch.replaceAll(appsCategories, value));

  /// Only reads package names: callers share the [App]s of [listApplications], so images are held in memory once.
  Future<List<CategoryWithPackageNames>> listCategoriesWithVisiblePackageNames() async {
    final query = select(categories).join([
      leftOuterJoin(appsCategories, appsCategories.categoryId.equalsExp(categories.id), useColumns: false),
      leftOuterJoin(
        apps,
        apps.packageName.equalsExp(appsCategories.appPackageName) & apps.hidden.equals(false),
        useColumns: false,
      ),
    ]);
    query.addColumns([apps.packageName]);
    query.orderBy([
      OrderingTerm.asc(categories.order),
      OrderingTerm.asc(
        categories.sort.caseMatch<Object>(when: {Constant(0): appsCategories.order, Constant(1): apps.name.lower()}),
      ),
    ]);

    final result = await query.get();
    final categoriesToPackageNames = <Category, List<String>>{};
    for (final row in result) {
      final category = row.readTable(categories);
      final packageName = row.read(apps.packageName);
      final packageNames = categoriesToPackageNames.putIfAbsent(category, () => []);
      if (packageName != null) {
        packageNames.add(packageName);
      }
    }
    return categoriesToPackageNames.entries.map((entry) => CategoryWithPackageNames(entry.key, entry.value)).toList();
  }

  Future<int> nextAppCategoryOrder(int categoryId) async {
    final query = selectOnly(appsCategories);
    final maxExpression = coalesce([appsCategories.order.max(), Constant(-1)]) + Constant(1);
    query.addColumns([maxExpression]);
    query.where(appsCategories.categoryId.equals(categoryId));
    final result = await query.getSingle();
    return result.read(maxExpression)!;
  }
}

DatabaseConnection connect() => DatabaseConnection.delayed(() async {
  final dbFolder = await getApplicationDocumentsDirectory();
  final file = File(path.join(dbFolder.path, 'db.sqlite'));
  return DatabaseConnection(NativeDatabase(file, logStatements: kDebugMode));
}());
