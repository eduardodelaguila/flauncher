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

import 'package:flauncher/database.dart';
import 'package:flauncher/design_tokens.dart';
import 'package:flauncher/widgets/ensure_visible.dart';
import 'package:flauncher/widgets/focus_decoration.dart';
import 'package:flauncher/widgets/home/panel.dart';
import 'package:flauncher/widgets/home_focus.dart';
import 'package:flauncher/widgets/settings/settings_panel.dart';
import 'package:flutter/material.dart';

/// Logo, category tabs and settings button.
class TopBar extends StatelessWidget {
  static const double height = 56;

  final List<CategoryWithApps> categories;

  TopBar({Key? key, required this.categories}) : super(key: key);

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Panel(
      color: Surfaces.low,
      padding: EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Row(
        children: [
          _logo(),
          SizedBox(width: Spacing.sm),
          Expanded(child: _tabs()),
          SizedBox(width: Spacing.sm),
          _SettingsButton(),
        ],
      ),
    ),
  );

  Widget _logo() => Container(
    width: 36,
    height: 36,
    padding: EdgeInsets.all(5),
    decoration: BoxDecoration(color: Surfaces.high, shape: BoxShape.circle),
    child: Image.asset("assets/logo.png"),
  );

  Widget _tabs() => Builder(
    builder: (context) => ValueListenableBuilder<int?>(
      valueListenable: HomeFocus.selectedCategoryOf(context),
      builder: (context, selectedCategoryId, _) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            // Centers the tabs when they fit
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _CategoryTab(categoryId: null, label: "All Apps", selected: selectedCategoryId == null),
                for (final item in categories)
                  _CategoryTab(
                    key: ValueKey(item.category.id),
                    categoryId: item.category.id,
                    label: item.category.name,
                    selected: selectedCategoryId == item.category.id,
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _CategoryTab extends StatelessWidget {
  final int? categoryId;
  final String label;
  final bool selected;

  _CategoryTab({Key? key, required this.categoryId, required this.label, required this.selected}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return EnsureVisible(
      alignment: 0.5,
      child: _TopBarItem(
        item: TabItem(categoryId),
        color: selected ? colors.primary : Colors.transparent,
        onTap: (context) => HomeFocus.enterContent(context),
        child: AnimatedDefaultTextStyle(
          duration: Motion.tab,
          curve: Motion.curve,
          style: AppText.labelLg.copyWith(color: selected ? colors.onPrimary : colors.onSurfaceVariant),
          child: Padding(padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: Text(label)),
        ),
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _TopBarItem(
    item: const SettingsItem(),
    color: Surfaces.high,
    onTap: (context) => showDialog(context: context, builder: (_) => SettingsPanel()),
    child: Padding(padding: EdgeInsets.all(7), child: Icon(Icons.settings_outlined, size: 20)),
  );
}

/// A pill of the top bar. The focus ring is drawn around it, apart from it, so that it shows on a filled pill too.
class _TopBarItem extends StatelessWidget {
  final HomeItem item;
  final Color color;
  final void Function(BuildContext context) onTap;
  final Widget child;

  _TopBarItem({required this.item, required this.color, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) => HomeFocusTarget(
    item: item,
    builder: (context, focusNode) => Focus(
      canRequestFocus: false,
      child: Builder(
        builder: (context) => Padding(
          padding: EdgeInsets.symmetric(horizontal: 1, vertical: 4),
          child: FocusDecoration(
            focused: Focus.of(context).hasFocus,
            radius: Radii.full,
            child: Padding(
              padding: EdgeInsets.all(FocusDecoration.ringWidth + 2),
              child: AnimatedContainer(
                duration: Motion.tab,
                curve: Motion.curve,
                decoration: ShapeDecoration(color: color, shape: StadiumBorder()),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    focusNode: focusNode,
                    focusColor: Colors.transparent,
                    customBorder: StadiumBorder(),
                    onTap: () => onTap(context),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
