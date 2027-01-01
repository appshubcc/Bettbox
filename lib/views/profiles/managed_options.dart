import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/toolbox/common.dart' show ToolNote;
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/icon_sets.dart';
import 'package:bett_box/views/profiles/script_options.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

part 'managed_options/regions.dart';
part 'managed_options/route_sheet.dart';
part 'managed_options/rule_sets.dart';

const _rejectTarget = 'REJECT';
const _largeRuleSetCount = 10000;

final _searchKeyPattern = RegExp(r'[^\p{L}\p{N}]', unicode: true);

Future<void> showManagedOptions(
  BuildContext context, {
  List<BundleMember>? members,
}) async {
  await showExtend(
    context,
    builder: (_, type) => ManagedOptionsSheet(type: type, members: members),
  );
}

String _targetLabel(String target) =>
    target == _rejectTarget ? appLocalizations.reject : target;

String _searchKey(String value) =>
    value.toLowerCase().replaceAll(_searchKeyPattern, '');

String _iconName(String icon) {
  final name = icon.substring(icon.lastIndexOf('/') + 1);
  return name.endsWith('.svg') ? name.substring(0, name.length - 4) : name;
}

class _SearchIndex<T> {
  final List<T> items;
  final Iterable<String> Function(T item) _fields;
  late final _keys = [
    for (final item in items)
      [for (final value in _fields(item)) _searchKey(value)],
  ];
  String _query = '';
  late List<T> _result = items;

  _SearchIndex(this.items, this._fields);

  List<T> search(String input) {
    final query = _searchKey(input);
    if (query == _query) return _result;
    _query = query;
    return _result = query.isEmpty ? items : _rank(query);
  }

  List<T> _rank(String query) {
    final ranked = <({int score, int index})>[];
    for (final (index, keys) in _keys.indexed) {
      var score = -1;
      for (final key in keys) {
        final current = key == query
            ? 0
            : key.startsWith(query)
            ? 1
            : key.contains(query)
            ? 2
            : -1;
        if (current >= 0 && (score < 0 || current < score)) score = current;
      }
      if (score >= 0) ranked.add((score: score, index: index));
    }
    ranked.sort(
      (a, b) => a.score != b.score
          ? a.score.compareTo(b.score)
          : a.index.compareTo(b.index),
    );
    return [for (final entry in ranked) items[entry.index]];
  }
}

typedef _Preset = ({String name, String? icon, bool enabled, bool removed});

typedef _RouteChanges = ({
  List<CustomRoute> added,
  Set<String> removed,
  Map<String, bool> presets,
});

String _categoryLabel(RouteCategory category) => switch (category) {
  RouteCategory.ai => appLocalizations.routeCategoryAi,
  RouteCategory.streaming => appLocalizations.routeCategoryStreaming,
  RouteCategory.social => appLocalizations.routeCategorySocial,
  RouteCategory.gaming => appLocalizations.routeCategoryGaming,
  RouteCategory.developer => appLocalizations.routeCategoryDeveloper,
  RouteCategory.finance => appLocalizations.routeCategoryFinance,
  RouteCategory.tech => appLocalizations.routeCategoryTech,
  RouteCategory.other => appLocalizations.other,
};

int _ruleCount(RouteCatalogIndex catalog, List<String> keys) =>
    keys.fold(0, (sum, key) => sum + (catalog.sets[key]?.count ?? 0));

class _RouteIcon extends StatelessWidget {
  final String? url;
  final double size;

  const _RouteIcon({required this.url, this.size = 24});

  @override
  Widget build(BuildContext context) {
    final src = url;
    if (src == null || src.isEmpty) return AppIcon(Icons.alt_route, size: size);
    return CommonTargetIcon(src: src, size: size);
  }
}

class _ServicePill extends StatelessWidget {
  final String? icon;
  final String label;
  final bool selected;
  final bool present;
  final bool removing;
  final bool enabled;
  final String? tag;
  final VoidCallback? onTap;

  const _ServicePill({
    super.key,
    required this.icon,
    required this.label,
    this.selected = false,
    this.present = false,
    this.removing = false,
    this.enabled = true,
    this.tag,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final tag = this.tag;
    final trailing = removing
        ? AppIcon(Icons.remove_circle, size: 16, color: colorScheme.error)
        : !enabled
        ? Text(appLocalizations.disabled, style: textTheme.labelSmall?.toLight)
        : present
        ? AppIcon(Icons.check_circle, size: 16, color: colorScheme.primary)
        : tag == null
        ? null
        : Text(
            tag,
            style: textTheme.labelSmall?.copyWith(color: colorScheme.tertiary),
          );
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: removing
            ? colorScheme.errorContainer.withValues(alpha: 0.5)
            : selected
            ? colorScheme.secondaryContainer
            : present
            ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.7)
            : colorScheme.surfaceContainerLowest,
        shape: StadiumBorder(
          side: BorderSide(
            color: removing
                ? colorScheme.error
                : selected
                ? colorScheme.primary
                : colorScheme.outlineVariant.withValues(alpha: 0.5),
            width: removing || selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(10, 8, trailing == null ? 14 : 12, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 7,
              children: [
                _RouteIcon(url: icon, size: 22),
                Text(label, style: textTheme.labelLarge),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;

  const _SearchField({
    required this.hintText,
    required this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final onSubmitted = this.onSubmitted;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TvTextField(
        builder: (tv) => TextField(
          focusNode: tv.focusNode,
          readOnly: tv.readOnly,
          showCursor: tv.showCursor,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: onSubmitted == null
              ? TextInputAction.search
              : TextInputAction.done,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: const AppIcon(Icons.search),
          ),
        ),
      ),
    );
  }
}

class ManagedOptionsSheet extends ConsumerStatefulWidget
    with WallpaperProfilesTarget {
  final SheetType type;
  final List<BundleMember>? members;

  const ManagedOptionsSheet({super.key, required this.type, this.members});

  @override
  ConsumerState<ManagedOptionsSheet> createState() =>
      _ManagedOptionsSheetState();
}

class _ManagedOptionsSheetState extends ConsumerState<ManagedOptionsSheet> {
  RouteCatalogIndex? _catalog;
  Set<String> _groupNames = {};
  List<String> _others = [];
  Map<String, bool> _options = {};
  Map<String, String> _icons = {};
  Map<String, bool> _defaults = {};
  List<String> _presets = [];
  late Set<String> _removed;
  late List<CustomRoute> _routes;
  late List<CustomRegion> _customRegions;
  late List<String>? _enabledRegions;
  List<String> _regions = [];
  Map<String, String?> _regionIcons = {};
  List<String> _order = [];
  bool _reordered = false;
  bool _sorting = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final props = ref.read(managedSettingProvider);
    _routes = props.routes;
    _customRegions = props.customRegions;
    _removed = props.removed.toSet();
    _enabledRegions = props.regions;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(_load);
    });
  }

  Future<void> _load() async {
    if (!mounted) return;
    final props = ref.read(managedSettingProvider);
    final scriptContext = ManagedScript.scriptContext(
      props,
      ref.read(profilesProvider),
      widget.members,
    );
    final data = await globalState.appController.safeRun(
      silence: false,
      () async {
        final (catalog, script) = await (
          ManagedScript.catalog(),
          ManagedScript.optionsScript(props),
        ).wait;
        final options = await JavaScriptRuntimeManager.extractScriptOptions(
          script,
          scriptContext: scriptContext,
        );
        return (catalog: catalog, script: script, options: options);
      },
    );
    if (!mounted) return;
    if (data == null) {
      Navigator.of(context).pop();
      return;
    }
    final (:options, :icons, :policyGroupOptions) = processScriptOptions(
      data.options,
      data.script,
    );
    final presets = [
      for (final name in policyGroupOptions)
        if (options.containsKey(name)) name,
    ];
    final defaults = data.options['options'];
    setState(() {
      _presets = presets;
      _defaults = {
        for (final name in presets)
          name: defaults is Map && defaults[name] is bool
              ? defaults[name] as bool
              : true,
      };
      _catalog = data.catalog;
      _groupNames = policyGroupOptions;
      _others = [
        for (final key in options.keys)
          if (!policyGroupOptions.contains(key)) key,
      ];
      _options = options;
      _icons = {
        for (final MapEntry(:key, :value) in managedRateGroupIcons.entries)
          key: ?routeIconUrl(value),
        managedOtherRegionGroup: ?routeIconUrl(managedOtherRegionIcon),
        ...icons,
      };
      _regions = managedRegions(
        data.catalog.catalog,
        _enabledRegions,
        _customRegions,
      );
      _regionIcons = {
        for (final region in data.catalog.catalog.regions)
          region.name: routeIconUrl(region.icon),
        for (final cr in _customRegions)
          cr.name: routeIconUrl(
            defaultRouteAliases[cr.name.trim().toLowerCase()] ??
                defaultRouteAliases[cr.name.trim()],
          ),
      };
      _order = _arrange(props.order);
    });
  }

  List<String> get _rateGroups => managedRateGroups(_options);

  List<String> _arrange(List<String> saved) => orderManagedGroups(
    presets: [
      for (final name in _presets)
        if (!_removed.contains(name)) name,
    ],
    customs: [for (final route in _routes) route.name],
    saved: saved,
    regions: [..._regions, ..._rateGroups],
    tail: const [managedOtherRegionGroup],
  );

  void _change(VoidCallback callback) {
    setState(() {
      callback();
      _dirty = true;
    });
  }

  void _handleAdded(CustomRoute route) {
    _change(() {
      _routes = [..._routes, route];
      final order = List.of(_order);
      final anchor = order.indexOf(managedAnchorGroup);
      order.insert(anchor < 0 ? order.length : anchor, route.name);
      _order = order;
    });
  }

  void _handleApplied(_RouteChanges changes) {
    final removed = {
      for (final route in _routes)
        if (changes.removed.contains(route.id)) route.name,
    };
    _change(() {
      _routes = [
        for (final route in _routes)
          if (!changes.removed.contains(route.id)) route,
        ...changes.added,
      ];
      final order = [
        for (final name in _order)
          if (!removed.contains(name)) name,
      ];
      final anchor = order.indexOf(managedAnchorGroup);
      order.insertAll(anchor < 0 ? order.length : anchor, [
        for (final route in changes.added) route.name,
      ]);
      for (final MapEntry(key: name, value: kept) in changes.presets.entries) {
        if (kept) {
          _removed.remove(name);
        } else {
          _removed.add(name);
        }
        _options[name] = kept;
      }
      _order = _arrange(order);
    });
  }

  void _handleReset() {
    _change(() {
      _removed.clear();
      _options.addAll(_defaults);
      _order = _arrange(_order);
    });
  }

  void _handleUpdated(CustomRoute previous, CustomRoute route) {
    _change(() {
      _routes = [
        for (final item in _routes) item.id == route.id ? route : item,
      ];
      _order = [
        for (final name in _order) name == previous.name ? route.name : name,
      ];
    });
  }

  void _handleDeleted(CustomRoute route) {
    _change(() {
      _routes = [
        for (final item in _routes)
          if (item.id != route.id) item,
      ];
      _order = [
        for (final name in _order)
          if (name != route.name) name,
      ];
    });
  }

  void _persist() {
    final saved = ref.read(managedSettingProvider).order;
    final options = Map<String, bool>.from(_options);
    final routes = _routes;
    final removed = [..._removed];
    final order = _reordered || saved.isNotEmpty ? _order : const <String>[];
    globalState.appController.updateManagedSetting(
      (state) => state.copyWith(
        options: {...state.options, ...options},
        routes: routes,
        order: order,
        removed: removed,
        regions: _enabledRegions,
        customRegions: _customRegions,
      ),
    );
    _dirty = false;
  }

  Future<void> _handleSave() async {
    if (!_dirty) return;
    _persist();
    if (mounted) Navigator.of(context).pop();
  }

  Future<bool> _confirmDiscard() async {
    if (_sorting) {
      setState(() => _sorting = false);
      return false;
    }
    if (!_dirty) return true;
    return showSaveChangesDialog(onSave: _handleSave);
  }

  Future<void> _handleOpenOtherOptions() async {
    await showScriptOtherOptions(
      context,
      values: {for (final key in _others) key: _options[key] ?? true},
      icons: _icons,
      onSave: (values) async {
        if (!mounted) return;
        setState(() {
          _options.addAll(values);
          _order = _arrange(_order);
          _persist();
        });
      },
    );
  }

  Future<void> _handleOpenRegions(RouteCatalog catalog) async {
    await showSheet(
      context: context,
      builder: (_, type) => _RegionsSheet(
        type: type,
        regions: catalog.regions,
        customRegions: _customRegions,
        icons: _regionIcons,
        enabled: _regions,
        onSave: (enabled, customRegions) {
          if (!mounted) return;
          setState(() {
            _enabledRegions = enabled;
            _regions = enabled;
            _customRegions = customRegions;
            _regionIcons = {
              for (final region in catalog.regions)
                region.name: routeIconUrl(region.icon),
              for (final cr in _customRegions)
                cr.name: routeIconUrl(
                  defaultRouteAliases[cr.name.trim().toLowerCase()] ??
                      defaultRouteAliases[cr.name.trim()],
                ),
            };
            _order = _arrange(_order);
            _persist();
          });
        },
      ),
    );
  }

  Future<void> _handleEdit(
    RouteCatalogIndex catalog, [
    CustomRoute? route,
  ]) async {
    await showExtend(
      context,
      builder: (_, type) => _RouteSheet(
        type: type,
        catalog: catalog,
        route: route,
        presets: [
          for (final name in _order)
            if (_groupNames.contains(name))
              (
                name: name,
                icon: _icons[name],
                enabled: _options[name] ?? true,
                removed: false,
              ),
          for (final name in _presets)
            if (_removed.contains(name))
              (name: name, icon: _icons[name], enabled: false, removed: true),
        ],
        routes: [
          for (final item in _routes)
            if (item.id != route?.id) item,
        ],
        reserved: {
          ...catalog.catalog.reserved,
          ..._groupNames,
          for (final item in _routes)
            if (item.id != route?.id) item.name,
        },
        targets: [
          for (final target in catalog.catalog.targets)
            if (_regions.contains(target) ||
                !catalog.catalog.regions.any((item) => item.name == target))
              target,
          for (final cr in _customRegions)
            if (_regions.contains(cr.name)) cr.name,
        ],
        onSave: (value) =>
            route == null ? _handleAdded(value) : _handleUpdated(route, value),
        onApply: route == null ? _handleApplied : null,
        onReset: route == null ? _handleReset : null,
        onDelete: route == null ? null : () => _handleDeleted(route),
      ),
    );
  }

  void _handleMove(int from, int to) => _change(() {
    final order = List.of(_order);
    order.insert(to, order.removeAt(from));
    _order = order;
    _reordered = true;
  });

  Widget _buildItem(
    BuildContext context,
    RouteCatalogIndex catalog,
    Map<String, CustomRoute> routes,
    String name,
    int index,
  ) {
    final route = routes[name];
    final tile = ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: _RouteIcon(
        url: route == null
            ? _icons[name] ?? _regionIcons[name]
            : catalog.iconUrlOf(route),
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: route == null || route.sets.isEmpty
          ? null
          : Text(
              {
                for (final key in route.sets)
                  catalog.sets[key]?.label ??
                      CustomRuleSet.parse(key)?.name ??
                      key.split(':').last,
              }.join('、'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall?.toLight,
            ),
      trailing: _sorting && globalState.isAndroidTV
          ? TvReorderButtons(
              index: index,
              count: _order.length,
              onMove: _handleMove,
            )
          : _sorting
          ? ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: AppIcon(
                  Icons.drag_handle,
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          : Switch(
              value: route?.enabled ?? _options[name] ?? true,
              onChanged: (value) => route == null
                  ? _change(() => _options[name] = value)
                  : _handleUpdated(route, route.copyWith(enabled: value)),
            ),
      onTap: _sorting || route == null
          ? null
          : () => _handleEdit(catalog, route),
    );
    return Padding(
      key: ValueKey(name),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: CommonCard(
        type: CommonCardType.filled,
        child: _sorting
            ? ReorderableDelayedDragStartListener(index: index, child: tile)
            : tile,
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final catalog = _catalog;
    if (catalog == null) {
      return const Center(
        child: SyncedLoading(size: 40, child: CircularProgressIndicator()),
      );
    }
    final routes = {for (final route in _routes) route.name: route};
    final hidden = {..._regions, ..._rateGroups, managedOtherRegionGroup};
    final items = _sorting
        ? _order
        : [
            for (final name in _order)
              if (!hidden.contains(name)) name,
          ];
    final regions = catalog.catalog.regions;
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      proxyDecorator: proxyDecorator,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      header: _sorting
          ? Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: Text(
                appLocalizations.groupOrderTip,
                style: context.textTheme.labelSmall?.toLight,
              ),
            )
          : null,
      footer: _sorting || (_others.isEmpty && regions.isEmpty)
          ? null
          : Column(
              children: [
                if (regions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: CommonCard(
                      type: CommonCardType.filled,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        leading: const AppIcon(Icons.public),
                        title: Text(appLocalizations.regionGroups),
                        subtitle: _regions.isEmpty
                            ? null
                            : Text(
                                _regions.join('、'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.bodySmall?.toLight,
                              ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${_regions.length}',
                              style: context.textTheme.labelLarge?.toLight,
                            ),
                            const AppIcon(Icons.chevron_right),
                          ],
                        ),
                        onTap: () => _handleOpenRegions(catalog.catalog),
                      ),
                    ),
                  ),
                if (_others.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: CommonCard(
                      type: CommonCardType.filled,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        leading: const AppIcon(Icons.settings_outlined),
                        title: Text(appLocalizations.scriptOtherOptions),
                        trailing: const AppIcon(Icons.chevron_right),
                        onTap: _handleOpenOtherOptions,
                      ),
                    ),
                  ),
              ],
            ),
      itemCount: items.length,
      onReorderItem: _handleMove,
      itemBuilder: (context, index) =>
          _buildItem(context, catalog, routes, items[index], index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = _catalog;
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AdaptiveSheetScaffold(
        type: widget.type,
        title: appLocalizations.managedMode,
        actions: _sorting
            ? [
                IconButton(
                  onPressed: () => setState(() => _sorting = false),
                  icon: const AppIcon(Icons.check),
                  tooltip: appLocalizations.confirm,
                ),
              ]
            : [
                if (_dirty)
                  IconButton(
                    onPressed: _handleSave,
                    icon: const AppIcon(Icons.save),
                    tooltip: appLocalizations.save,
                  ),
                IconButton(
                  onPressed: catalog == null
                      ? null
                      : () => _handleEdit(catalog),
                  icon: const AppIcon(Icons.add),
                  tooltip: appLocalizations.addRoute,
                ),
                IconButton(
                  onPressed: catalog == null
                      ? null
                      : () => setState(() => _sorting = true),
                  icon: const AppIcon(Icons.swap_vert),
                  tooltip: appLocalizations.ruleSort,
                ),
              ],
        body: FadeBox(alignment: Alignment.center, child: _buildBody(context)),
      ),
    );
  }
}
