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

import 'dart:math';

import 'package:flauncher/database.dart';
import 'package:flauncher/home_navigation.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Identifies a focusable element of the home screen. [packageName] is null for the placeholder of an empty category.
typedef HomeItem = ({int? categoryId, String? packageName});

const HomeItem settingsItem = (categoryId: null, packageName: null);

/// Owns D-pad navigation on the home screen and guarantees that one of its elements always has the focus.
class HomeFocus extends StatefulWidget {
  final Widget child;

  HomeFocus({Key? key, required this.child}) : super(key: key);

  /// Controller of the vertical scroll view holding the categories.
  static ScrollController? scrollControllerOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_HomeFocusScope>()?.state._scrollController;

  @override
  State<HomeFocus> createState() => _HomeFocusState();
}

class _HomeFocusState extends State<HomeFocus> {
  final _nodes = <HomeItem, FocusNode>{};
  final _scrollController = ScrollController();

  /// Last focused card of each category.
  final _rememberedPackages = <int, String?>{};

  HomeItem? _lastItem;
  HomePosition? _lastPosition;
  AppsService? _appsService;
  ModalRoute<dynamic>? _route;
  bool _checkScheduled = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_scheduleCheck);
    _scheduleCheck();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    final appsService = context.read<AppsService>();
    if (appsService != _appsService) {
      _appsService?.removeListener(_scheduleCheck);
      _appsService = appsService..addListener(_scheduleCheck);
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_scheduleCheck);
    _appsService?.removeListener(_scheduleCheck);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _HomeFocusScope(
        state: this,
        child: Actions(
          actions: {DirectionalFocusIntent: _HomeDirectionalFocusAction(this)},
          child: widget.child,
        ),
      );

  void _register(HomeItem item, FocusNode node) {
    _nodes[item] = node;
    _scheduleCheck();
  }

  void _unregister(HomeItem item, FocusNode node) {
    // A replacement widget may have registered the same item before this one got disposed
    if (_nodes[item] == node) {
      _nodes.remove(item);
      _scheduleCheck();
    }
  }

  /// Checks the focus once the widgets reflect the latest changes.
  void _scheduleCheck() {
    if (_checkScheduled) {
      return;
    }
    _checkScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _checkScheduled = false;
        _check();
      })
      ..ensureVisualUpdate();
  }

  void _check() {
    // While a dialog is open, the focus belongs to it
    if (!mounted || _route?.isCurrent == false || !_appsService!.initialized) {
      return;
    }
    final focused = _focusedItem();
    if (focused != null) {
      _record(focused);
    } else {
      _restore();
    }
  }

  HomeItem? _focusedItem() {
    final primaryFocus = FocusManager.instance.primaryFocus;
    for (final entry in _nodes.entries) {
      if (entry.value == primaryFocus) {
        return entry.key;
      }
    }
    return null;
  }

  void _record(HomeItem item) {
    final position = _positionOf(item);
    if (position == null) {
      return;
    }
    final itemChanged = item != _lastItem;
    final positionChanged = position != _lastPosition;
    _lastItem = item;
    _lastPosition = position;
    if (item.categoryId != null) {
      _rememberedPackages[item.categoryId!] = item.packageName;
    }

    if (itemChanged && _isOnFirstLine(position) && _scrollController.hasClients) {
      // Scroll fully to the top, so that the title of the first category shows
      _scrollController.animateTo(0, duration: Duration(milliseconds: 100), curve: Curves.easeInOut);
    } else if (!itemChanged && positionChanged) {
      // The focused card has been moved by a change of the layout
      final nodeContext = _nodes[item]?.context;
      if (nodeContext != null) {
        Scrollable.ensureVisible(nodeContext,
            alignment: 0.1, duration: Duration(milliseconds: 100), curve: Curves.easeInOut);
      }
    }
  }

  bool _isOnFirstLine(HomePosition position) {
    if (position.section != 0) {
      return false;
    }
    final category = _categories.first.category;
    return category.type == CategoryType.row || position.index < category.columnsCount;
  }

  void _restore() => _nodes[_itemAt(_restorePosition())]?.requestFocus();

  /// Where the focus should be when it has been lost.
  HomePosition _restorePosition() {
    final categories = _categories;
    final lastItem = _lastItem;
    final lastPosition = _lastPosition;
    if (categories.isEmpty || lastItem == settingsItem) {
      return const HomePosition.settings();
    }
    if (lastItem == null || lastPosition == null) {
      final firstWithApps = categories.indexWhere((category) => category.applications.isNotEmpty);
      return HomePosition(max(firstWithApps, 0), 0);
    }

    final section = categories.indexWhere((category) => category.category.id == lastItem.categoryId);
    if (section == -1) {
      final nearest = min(lastPosition.section ?? 0, categories.length - 1);
      return HomePosition(nearest, _rememberedIndex(nearest));
    }
    final applications = categories[section].applications;
    final index = applications.indexWhere((app) => app.packageName == lastItem.packageName);
    // When the card is gone, stay at the same place in its category
    return HomePosition(section, index != -1 ? index : max(0, min(lastPosition.index, applications.length - 1)));
  }

  void _move(AxisDirection direction) {
    final item = _focusedItem();
    if (item == null) {
      _restore();
      return;
    }
    _record(item);
    final position = _positionOf(item);
    if (position == null) {
      return;
    }
    final target = nextPosition(_sections, position, direction, _rememberedIndex);
    _nodes[_itemAt(target)]?.requestFocus();
  }

  List<CategoryWithApps> get _categories => _appsService!.categoriesWithApps;

  List<HomeSection> get _sections => _categories
      .map((category) => HomeSection(
            max(1, category.applications.length),
            columns: category.category.type == CategoryType.grid ? category.category.columnsCount : null,
          ))
      .toList();

  int _rememberedIndex(int section) {
    final category = _categories[section];
    final packageName = _rememberedPackages[category.category.id];
    return max(0, category.applications.indexWhere((app) => app.packageName == packageName));
  }

  HomeItem _itemAt(HomePosition position) {
    final section = position.section;
    if (section == null) {
      return settingsItem;
    }
    final category = _categories[section];
    return (
      categoryId: category.category.id,
      packageName: category.applications.isEmpty ? null : category.applications[position.index].packageName,
    );
  }

  HomePosition? _positionOf(HomeItem item) {
    if (item == settingsItem) {
      return const HomePosition.settings();
    }
    final section = _categories.indexWhere((category) => category.category.id == item.categoryId);
    if (section == -1) {
      return null;
    }
    final applications = _categories[section].applications;
    if (item.packageName == null) {
      return applications.isEmpty ? HomePosition(section, 0) : null;
    }
    final index = applications.indexWhere((app) => app.packageName == item.packageName);
    return index == -1 ? null : HomePosition(section, index);
  }
}

class _HomeDirectionalFocusAction extends Action<DirectionalFocusIntent> {
  final _HomeFocusState state;

  _HomeDirectionalFocusAction(this.state);

  @override
  void invoke(DirectionalFocusIntent intent) {
    state._move(switch (intent.direction) {
      TraversalDirection.up => AxisDirection.up,
      TraversalDirection.right => AxisDirection.right,
      TraversalDirection.down => AxisDirection.down,
      TraversalDirection.left => AxisDirection.left,
    });
    SystemSound.play(SystemSoundType.click);
  }
}

class _HomeFocusScope extends InheritedWidget {
  final _HomeFocusState state;

  _HomeFocusScope({required this.state, required Widget child}) : super(child: child);

  @override
  bool updateShouldNotify(_HomeFocusScope oldWidget) => state != oldWidget.state;
}

/// Provides the focus node of an element of the home screen and makes it known to [HomeFocus].
class HomeFocusTarget extends StatefulWidget {
  final HomeItem item;
  final Widget Function(BuildContext context, FocusNode focusNode) builder;

  HomeFocusTarget({Key? key, required this.item, required this.builder}) : super(key: key);

  @override
  State<HomeFocusTarget> createState() => _HomeFocusTargetState();
}

class _HomeFocusTargetState extends State<HomeFocusTarget> {
  final _focusNode = FocusNode();
  _HomeFocusState? _homeFocus;

  @override
  void initState() {
    super.initState();
    _homeFocus = context.getInheritedWidgetOfExactType<_HomeFocusScope>()?.state;
    _homeFocus?._register(widget.item, _focusNode);
  }

  @override
  void didUpdateWidget(HomeFocusTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item != widget.item) {
      _homeFocus?._unregister(oldWidget.item, _focusNode);
      _homeFocus?._register(widget.item, _focusNode);
    }
  }

  @override
  void dispose() {
    _homeFocus?._unregister(widget.item, _focusNode);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _focusNode);
}
