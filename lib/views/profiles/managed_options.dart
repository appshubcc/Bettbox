import 'dart:async';
import 'dart:io';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/icon_sets.dart';
import 'package:bett_box/views/profiles/scripts.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

const _rejectTarget = 'REJECT';
const _largeRuleSetCount = 10000;

final _searchKeyPattern = RegExp(r'[^\p{L}\p{N}]', unicode: true);

Future<void> showManagedOptions(BuildContext context) async {
  await showExtend(
    context,
    builder: (_, type) => ManagedOptionsSheet(type: type),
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

class ManagedOptionsSheet extends ConsumerStatefulWidget {
  final SheetType type;

  const ManagedOptionsSheet({super.key, required this.type});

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
    final data = await globalState.appController.safeRun(
      silence: false,
      () async {
        final (catalog, script) = await (
          ManagedScript.catalog(),
          ManagedScript.optionsScript(props),
        ).wait;
        final options = await JavaScriptRuntimeManager.extractScriptOptions(
          script,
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
        options: options,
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
        if (values.containsKey('禁用内核QUIC流量') ||
            values.containsKey('屏蔽内核QUIC流量')) {
          final quic = values['禁用内核QUIC流量'] ?? values['屏蔽内核QUIC流量'] ?? true;
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(disableQuic: quic));
        }
        setState(() {
          _options.addAll(values);
          if (_options.containsKey('屏蔽内核QUIC流量')) {
            _options['禁用内核QUIC流量'] ??= _options['屏蔽内核QUIC流量']!;
            _options.remove('屏蔽内核QUIC流量');
          }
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
                      (CustomRuleSet.parse(key) ??
                              CustomRuleSet.parseImported(key))
                          ?.name ??
                      key.split(':').last,
              }.join('、'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall?.toLight,
            ),
      trailing: _sorting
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
      onReorderItem: (oldIndex, newIndex) => _change(() {
        final order = List.of(_order);
        order.insert(newIndex, order.removeAt(oldIndex));
        _order = order;
        _reordered = true;
      }),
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
        title: appLocalizations.builtInManagedMode,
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

class _CustomRegionDialog extends StatefulWidget {
  final CustomRegion? region;
  final Set<String> existingNames;

  const _CustomRegionDialog({this.region, required this.existingNames});

  @override
  State<_CustomRegionDialog> createState() => _CustomRegionDialogState();
}

class _CustomRegionDialogState extends State<_CustomRegionDialog> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.region?.name ?? '',
  );
  late final TextEditingController _regexController = TextEditingController(
    text: widget.region?.regex ?? '',
  );
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _regexController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    final regex = _regexController.text.trim();
    Navigator.of(context).pop(CustomRegion(name: name, regex: regex));
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: widget.region == null
          ? appLocalizations.addRegion
          : appLocalizations.edit,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.cancel),
        ),
        TextButton(onPressed: _submit, child: Text(appLocalizations.confirm)),
      ],
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Wrap(
          runSpacing: 16,
          children: [
            TvTextField(
              builder: (tv) => TextFormField(
                focusNode: tv.focusNode,
                readOnly: tv.readOnly,
                showCursor: tv.showCursor,
                controller: _nameController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: appLocalizations.regionName,
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return appLocalizations.emptyTip(
                      appLocalizations.regionName,
                    );
                  }
                  if (trimmed.contains(',') || trimmed.contains('\n')) {
                    return appLocalizations.routeNameInvalid;
                  }
                  if (widget.region?.name != trimmed &&
                      widget.existingNames.contains(trimmed)) {
                    return appLocalizations.existsTip(
                      appLocalizations.regionName,
                    );
                  }
                  return null;
                },
              ),
            ),
            TvTextField(
              builder: (tv) => TextFormField(
                focusNode: tv.focusNode,
                readOnly: tv.readOnly,
                showCursor: tv.showCursor,
                controller: _regexController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: appLocalizations.regionRegex,
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return appLocalizations.emptyTip(
                      appLocalizations.regionRegex,
                    );
                  }
                  try {
                    RegExp(trimmed);
                  } catch (_) {
                    return appLocalizations.regexInvalid;
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegionsSheet extends StatefulWidget {
  final SheetType type;
  final List<RouteRegion> regions;
  final List<CustomRegion> customRegions;
  final Map<String, String?> icons;
  final List<String> enabled;
  final void Function(List<String> enabled, List<CustomRegion> customRegions)
  onSave;

  const _RegionsSheet({
    required this.type,
    required this.regions,
    this.customRegions = const [],
    required this.icons,
    required this.enabled,
    required this.onSave,
  });

  @override
  State<_RegionsSheet> createState() => _RegionsSheetState();
}

class _RegionsSheetState extends State<_RegionsSheet> {
  late final Set<String> _enabled = widget.enabled.toSet();
  late final List<CustomRegion> _customRegions = List.of(widget.customRegions);
  bool _dirty = false;

  Future<void> _handleSave() async {
    final allNames = [
      for (final region in widget.regions) region.name,
      for (final region in _customRegions) region.name,
    ];
    widget.onSave([
      for (final name in allNames)
        if (_enabled.contains(name)) name,
    ], _customRegions);
    _dirty = false;
    if (mounted) Navigator.of(context).pop();
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    return showSaveChangesDialog(onSave: _handleSave);
  }

  Future<void> _handleAddOrEditCustomRegion([
    CustomRegion? region,
    int? index,
  ]) async {
    final existingNames = {
      for (final r in widget.regions) r.name,
      for (final cr in _customRegions)
        if (cr != region) cr.name,
    };
    final res = await globalState.showCommonDialog<CustomRegion>(
      child: _CustomRegionDialog(region: region, existingNames: existingNames),
    );
    if (res == null) return;
    setState(() {
      if (index != null && region != null) {
        _customRegions[index] = res;
        if (region.name != res.name) {
          if (_enabled.remove(region.name)) {
            _enabled.add(res.name);
          }
        }
      } else {
        _customRegions.add(res);
        _enabled.add(res.name);
      }
      _dirty = true;
    });
  }

  void _handleDeleteCustomRegion(int index) {
    setState(() {
      final removed = _customRegions.removeAt(index);
      _enabled.remove(removed.name);
      _dirty = true;
    });
  }

  String? _customIconUrl(String name) {
    final alias =
        defaultRouteAliases[name.trim().toLowerCase()] ??
        defaultRouteAliases[name.trim()];
    if (alias != null) {
      return routeIconUrl(alias);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final regions = widget.regions;
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AdaptiveSheetScaffold(
        type: widget.type,
        title: appLocalizations.regionGroups,
        actions: [
          IconButton(
            onPressed: () => _handleAddOrEditCustomRegion(),
            icon: const AppIcon(Icons.add),
            tooltip: appLocalizations.add,
          ),
          if (_dirty)
            IconButton(
              onPressed: _handleSave,
              icon: const AppIcon(Icons.save),
              tooltip: appLocalizations.save,
            ),
        ],
        body: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: regions.length + _customRegions.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                child: Text(
                  appLocalizations.regionGroupsTip,
                  style: context.textTheme.labelSmall?.toLight,
                ),
              );
            }
            if (index <= regions.length) {
              final region = regions[index - 1];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: CommonCard(
                  type: CommonCardType.filled,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: _RouteIcon(url: widget.icons[region.name]),
                    title: Text(region.name),
                    trailing: Switch(
                      value: _enabled.contains(region.name),
                      onChanged: (value) => setState(() {
                        if (value) {
                          _enabled.add(region.name);
                        } else {
                          _enabled.remove(region.name);
                        }
                        _dirty = true;
                      }),
                    ),
                  ),
                ),
              );
            }
            final customIndex = index - 1 - regions.length;
            final customRegion = _customRegions[customIndex];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: CommonCard(
                type: CommonCardType.filled,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: _RouteIcon(url: _customIconUrl(customRegion.name)),
                  title: Text(customRegion.name),
                  subtitle: Text(
                    customRegion.regex,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.toLight,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const AppIcon(Icons.delete_outline),
                        onPressed: () => _handleDeleteCustomRegion(customIndex),
                      ),
                      Switch(
                        value: _enabled.contains(customRegion.name),
                        onChanged: (value) => setState(() {
                          if (value) {
                            _enabled.add(customRegion.name);
                          } else {
                            _enabled.remove(customRegion.name);
                          }
                          _dirty = true;
                        }),
                      ),
                    ],
                  ),
                  onTap: () =>
                      _handleAddOrEditCustomRegion(customRegion, customIndex),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RouteSheet extends StatefulWidget {
  final SheetType type;
  final RouteCatalogIndex catalog;
  final CustomRoute? route;
  final List<_Preset> presets;
  final List<CustomRoute> routes;
  final Set<String> reserved;
  final List<String> targets;
  final ValueChanged<CustomRoute> onSave;
  final ValueChanged<_RouteChanges>? onApply;
  final VoidCallback? onReset;
  final VoidCallback? onDelete;

  const _RouteSheet({
    required this.type,
    required this.catalog,
    required this.route,
    required this.presets,
    required this.routes,
    required this.reserved,
    required this.targets,
    required this.onSave,
    this.onApply,
    this.onReset,
    this.onDelete,
  });

  @override
  State<_RouteSheet> createState() => _RouteSheetState();
}

class _RouteSheetState extends State<_RouteSheet> {
  late final _nameController = TextEditingController(
    text: widget.route?.name ?? '',
  );
  late bool _auto = widget.route == null;
  String _query = '';
  final List<RouteService> _added = [];
  final Set<String> _removed = {};
  final Map<String, bool> _toggles = {};
  late String? _icon = widget.route?.icon;
  late List<String> _sets = [...?widget.route?.sets];
  late String? _target = widget.route?.target;
  String? _error;
  bool _dirty = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  CustomRoute get _draft => CustomRoute(
    id: widget.route?.id ?? utils.uuidV4,
    name: _nameController.text.trim(),
    icon: _icon,
    sets: _sets,
    target: _target,
    enabled: widget.route?.enabled ?? true,
  );

  late final _routeOf = {for (final route in widget.routes) route.name: route};

  late final _serviceNames = {
    for (final service in widget.catalog.catalog.services) service.name,
  };

  bool _keptOf(_Preset preset) => _toggles[preset.name] ?? !preset.removed;

  List<String> get _enabledGroups => [
    for (final preset in widget.presets)
      if (_keptOf(preset) && (preset.removed || preset.enabled)) preset.name,
  ];

  bool get _hasChanges =>
      _added.isNotEmpty || _removed.isNotEmpty || _toggles.isNotEmpty;

  late final _serviceIndex = _SearchIndex<RouteService>(
    widget.catalog.catalog.services,
    (service) => [
      service.name,
      ...service.keywords,
      for (final key in service.sets) key.split(':').last,
    ],
  );

  List<RouteService> get _services {
    final searched = _serviceIndex.search(_query);
    if (_query.trim().isNotEmpty) return searched;
    return [
      for (final service in searched)
        if (_routeOf.containsKey(service.name) ||
            _added.contains(service) ||
            (!sensitiveRoutePattern.hasMatch(service.name) &&
                !service.sets.any(sensitiveRoutePattern.hasMatch)))
          service,
    ];
  }

  bool _available(RouteService service) =>
      !widget.reserved.contains(service.name);

  List<RouteService> _pendingOf(List<RouteService> services) {
    if (_added.isNotEmpty) return _added;
    if (_hasChanges || _query.trim().isEmpty) return const [];
    final first = services.firstOrNull;
    return first != null && _available(first) ? [first] : const [];
  }

  void _togglePreset(_Preset preset) {
    setState(() {
      final next = !_keptOf(preset);
      if (next == !preset.removed) {
        _toggles.remove(preset.name);
      } else {
        _toggles[preset.name] = next;
      }
    });
  }

  void _toggleRemoved(CustomRoute route) {
    setState(() {
      if (!_removed.remove(route.id)) _removed.add(route.id);
    });
  }

  void _toggleAdded(RouteService service) {
    setState(() {
      if (!_added.remove(service)) _added.add(service);
    });
  }

  void _change(VoidCallback callback) {
    setState(() {
      callback();
      _dirty = true;
    });
  }

  void _switchMode(bool auto) {
    setState(() {
      _auto = auto;
      final service = _pendingOf(_services).firstOrNull;
      if (auto ||
          service == null ||
          _sets.isNotEmpty ||
          _nameController.text.trim().isNotEmpty) {
        return;
      }
      _nameController.text = service.name;
      _icon = service.icon;
      _sets = [...service.sets];
    });
  }

  String? _validate(String name) {
    if (name.isEmpty) return appLocalizations.emptyTip(appLocalizations.name);
    if (name.contains(RegExp(r'[,\r\n]'))) {
      return appLocalizations.routeNameInvalid;
    }
    if (widget.reserved.contains(name)) {
      return appLocalizations.existsTip(appLocalizations.name);
    }
    return null;
  }

  void _handleSaveAuto() {
    final pending = _pendingOf(_services);
    if (pending.isNotEmpty || _removed.isNotEmpty || _toggles.isNotEmpty) {
      widget.onApply?.call((
        added: [
          for (final service in pending)
            CustomRoute(
              id: utils.uuidV4,
              name: service.name,
              icon: service.icon,
              sets: service.sets,
              target: _target,
            ),
        ],
        removed: {..._removed},
        presets: {..._toggles},
      ));
    }
    _added.clear();
    _removed.clear();
    _toggles.clear();
    Navigator.of(context).pop();
  }

  Future<void> _handleSave() async {
    if (_auto) {
      _handleSaveAuto();
      return;
    }
    final draft = _draft;
    final error = _validate(draft.name);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    if (draft.sets.isEmpty) {
      unawaited(
        context.showNotifier(
          appLocalizations.emptyTip(appLocalizations.ruleSets),
        ),
      );
      return;
    }
    widget.onSave(draft);
    _dirty = false;
    Navigator.of(context).pop();
  }

  Future<void> _handleDelete() async {
    final res = await globalState.showMessage(
      title: appLocalizations.delete,
      message: TextSpan(
        text: appLocalizations.deleteTip(widget.route?.name ?? ''),
      ),
    );
    if (res != true || !mounted) return;
    widget.onDelete?.call();
    _dirty = false;
    Navigator.of(context).pop();
  }

  Future<void> _handleReset() async {
    final res = await globalState.showMessage(
      title: appLocalizations.reset,
      message: TextSpan(text: appLocalizations.resetTip),
    );
    if (res != true || !mounted) return;
    widget.onReset?.call();
    _added.clear();
    _removed.clear();
    _toggles.clear();
    _dirty = false;
    Navigator.of(context).pop();
  }

  Future<bool> _confirmDiscard() async {
    if (!(_auto ? _hasChanges : _dirty)) return true;
    return showSaveChangesDialog(onSave: _handleSave);
  }

  Future<void> _handlePickSets() async {
    await showExtend(
      context,
      builder: (_, type) => _RuleSetPickerSheet(
        type: type,
        catalog: widget.catalog,
        selected: _sets,
        onSave: (sets) => _change(() {
          _sets = sets;
          final first = sets.firstOrNull;
          if (_nameController.text.trim().isEmpty && first != null) {
            _nameController.text = widget.catalog.sets[first]?.label ?? '';
            _error = null;
          }
        }),
      ),
    );
  }

  Future<void> _handleAddUrl() async {
    final key = await globalState.showCommonDialog<String>(
      child: _MrsUrlDialog(existing: _sets.toSet()),
    );
    if (key == null || !mounted) return;
    _change(() {
      _sets = [..._sets, key];
      if (_nameController.text.trim().isEmpty) {
        _nameController.text = CustomRuleSet.parse(key)?.name ?? '';
        _error = null;
      }
    });
  }

  Future<void> _handleImportRuleFile() async {
    final file = await picker.pickerFile(
      allowedExtensions: ['yaml', 'yml', 'txt', 'list', 'mrs'],
    );
    if (file?.path == null || !mounted) return;
    final source = File(file!.path!);
    final sourceExists = await source.exists();
    if (!mounted) return;
    if (!sourceExists) {
      unawaited(context.showNotifier(appLocalizations.fileNotFound));
      return;
    }
    final ext = p.extension(file.name).toLowerCase();
    final format = switch (ext) {
      '.mrs' => 'mrs',
      '.txt' || '.list' => 'text',
      _ => 'yaml',
    };
    final behavior = await globalState.showCommonDialog<String>(
      child: _RuleSetBehaviorDialog(
        title: appLocalizations.importFile,
        initial: CustomRuleSet.domain,
      ),
    );
    if (behavior == null || !mounted) return;
    final filename = '${utils.uuidV4}$ext';
    final relativePath = './ruleset/custom/$filename';
    final destination = File(
      p.join(await appPath.homeDirPath, 'ruleset', 'custom', filename),
    );
    await destination.parent.create(recursive: true);
    await source.copy(destination.path);
    if (!mounted) return;
    _addCustomSet(
      CustomRuleSet.importedKey(
        type: 'file',
        behavior: behavior,
        format: format,
        value: relativePath,
        name: file.name,
      ),
      file.name,
    );
  }

  Future<void> _handleCustomRuleSet() async {
    final option = await showExtend<int>(
      context,
      builder: (_, type) => _CustomRuleSetOptionsSheet(type: type),
    );
    if (!mounted) return;
    switch (option) {
      case 0:
        await _handleImportRuleFile();
      case 1:
        await _handleAddUrl();
      case 2:
        await _handleInputRuleSet();
    }
  }

  Future<void> _handleInputRuleSet() async {
    final key = await globalState.showCommonDialog<String>(
      child: _InlineRuleSetDialog(existing: _sets.toSet()),
    );
    if (key == null || !mounted) return;
    _addCustomSet(key, CustomRuleSet.parseImported(key)?.name ?? key);
  }

  void _addCustomSet(String key, String name) {
    if (_sets.contains(key)) {
      unawaited(
        context.showNotifier(
          appLocalizations.existsTip(appLocalizations.ruleSets),
        ),
      );
      return;
    }
    _change(() {
      _sets = [..._sets, key];
      if (_nameController.text.trim().isEmpty) {
        _nameController.text = name;
        _error = null;
      }
    });
  }

  Future<void> _handlePickIcon() async {
    final draft = _draft;
    final icon = _icon;
    final autoIcon = widget.catalog.autoIcon(draft.name, draft.sets);
    await showIconPicker(
      context,
      selected: icon == null || icon.isHttpUrl ? icon : routeIconUrl(icon),
      suggest: [draft.name, ?autoIcon].join('|'),
      options: [
        IconPickerOption(
          icon: autoIcon == null || autoIcon.isEmpty
              ? const AppIcon(Icons.auto_awesome_outlined, size: 18)
              : _RouteIcon(url: routeIconUrl(autoIcon), size: 18),
          label: appLocalizations.auto,
          selected: icon == null,
          value: null,
        ),
        IconPickerOption(
          icon: const AppIcon(Icons.hide_image_outlined, size: 18),
          label: appLocalizations.noIcon,
          selected: icon == '',
          value: '',
        ),
      ],
      onSelect: (value) => _change(
        () => _icon = value == null || value.isEmpty
            ? value
            : routeIconValue(value),
      ),
    );
  }

  Widget _header(String title) =>
      ListHeader(title: title, padding: const EdgeInsets.fromLTRB(4, 20, 4, 8));

  Widget _largeTip(BuildContext context, List<String> sets) {
    final large = sets.any(
      (key) => (widget.catalog.sets[key]?.count ?? 0) > _largeRuleSetCount,
    );
    if (!large) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Text(
        appLocalizations.largeRuleSetTip,
        style: context.textTheme.labelSmall?.copyWith(
          color: context.colorScheme.error,
        ),
      ),
    );
  }

  Widget _targetChip(int index, String item, String? target) => ChoiceChip(
    label: Text(_targetLabel(item)),
    selected: item == target,
    onSelected: (_) => setState(() {
      _target = index == 0 ? null : item;
      if (!_auto) _dirty = true;
    }),
  );

  Widget _buildMode() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: SegmentButtonGroup<bool>(
        maxWidth: 480,
        options: [
          SegmentOption(
            value: true,
            label: appLocalizations.auto,
            icon: const AppIcon(Icons.auto_awesome),
          ),
          SegmentOption(
            value: false,
            label: appLocalizations.custom,
            icon: const AppIcon(Icons.tune),
          ),
        ],
        selected: _auto,
        onSelected: _switchMode,
      ),
    );
  }

  String? _includedIn(RouteService service) =>
      _enabledGroups.where(service.groups.contains).firstOrNull;

  Map<RouteCategory, List<Widget>> _sections(
    List<RouteService> services,
    List<RouteService> pending,
  ) {
    final categories = widget.catalog.catalog.groupCategories;
    final query = _searchKey(_query);
    final sections = <RouteCategory, List<Widget>>{};
    for (final preset in widget.presets) {
      final category = categories[preset.name];
      if (category == null) continue;
      if (!_searchKey(preset.name).contains(query)) continue;
      final kept = _keptOf(preset);
      (sections[category] ??= []).add(
        _ServicePill(
          key: ValueKey(preset.name),
          icon: preset.icon,
          label: preset.name,
          selected: preset.removed && kept,
          present: !preset.removed,
          removing: !preset.removed && !kept,
          enabled: preset.removed || preset.enabled,
          onTap: () => _togglePreset(preset),
        ),
      );
    }
    for (final service in services) {
      final available = _available(service);
      final route = _routeOf[service.name];
      final group = _includedIn(service);
      (sections[service.category] ??= []).add(
        _ServicePill(
          key: ValueKey(service.name),
          icon: routeIconUrl(service.icon),
          label: service.name,
          selected: pending.contains(service),
          present: !available,
          removing: route != null && _removed.contains(route.id),
          tag: categories[group] == service.category ? null : group,
          onTap: route != null
              ? () => _toggleRemoved(route)
              : available
              ? () => _toggleAdded(service)
              : null,
        ),
      );
    }
    return sections;
  }

  List<Widget> _customPills() {
    final query = _searchKey(_query);
    return [
      for (final route in widget.routes)
        if (!_serviceNames.contains(route.name) &&
            _searchKey(route.name).contains(query))
          _ServicePill(
            key: ValueKey(route.id),
            icon: widget.catalog.iconUrlOf(route),
            label: route.name,
            present: true,
            removing: _removed.contains(route.id),
            onTap: () => _toggleRemoved(route),
          ),
    ];
  }

  Widget _buildSummary(BuildContext context, int added, int removed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        [
          if (added > 0) appLocalizations.routeAddCount(added),
          if (removed > 0) appLocalizations.routeRemoveCount(removed),
        ].join(' · '),
        style: context.textTheme.titleSmall,
      ),
    );
  }

  Widget _pillSection(String title, List<Widget> pills) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ListHeader(
        title: title,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Wrap(spacing: 8, runSpacing: 8, children: pills),
      ),
    ],
  );

  Widget _buildSelected(BuildContext context, RouteService service) {
    final count = _ruleCount(widget.catalog, service.sets);
    final group = _includedIn(service);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        spacing: 12,
        children: [
          _RouteIcon(url: routeIconUrl(service.icon)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall,
                ),
                Text(
                  group == null
                      ? appLocalizations.ruleCount(count)
                      : appLocalizations.ruleCountIncluded(count, group),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.toLight,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuto(BuildContext context) {
    final targets = widget.targets;
    final target = _target ?? targets.firstOrNull;
    final services = _services;
    final pending = _pendingOf(services);
    final sections = _sections(services, pending);
    final customs = _customPills();
    final selected = pending.length == 1 ? pending.first : null;
    final restored = _toggles.values.where((kept) => kept).length;
    final added = pending.length + restored;
    final removed = _removed.length + _toggles.length - restored;
    return Column(
      children: [
        _buildMode(),
        _SearchField(
          hintText: appLocalizations.searchServices,
          onChanged: (value) => setState(() => _query = value),
          onSubmitted: (_) => _handleSaveAuto(),
        ),
        Expanded(
          child: sections.isEmpty && customs.isEmpty
              ? NullStatus(label: appLocalizations.noData)
              : ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final category in RouteCategory.values)
                      if (sections[category] case final pills?)
                        _pillSection(_categoryLabel(category), pills),
                    if (customs.isNotEmpty)
                      _pillSection(appLocalizations.custom, customs),
                  ],
                ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (added > 1 || removed > 0)
                _buildSummary(context, added, removed),
              if (selected != null) _buildSelected(context, selected),
              Text(
                appLocalizations.routeTarget,
                style: context.textTheme.labelMedium?.toLight,
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 8,
                  children: [
                    for (final (index, item) in targets.indexed)
                      _targetChip(index, item, target),
                  ],
                ),
              ),
              _largeTip(context, [
                for (final service in pending) ...service.sets,
              ]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustom(BuildContext context) {
    final catalog = widget.catalog;
    final draft = _draft;
    final targets = widget.targets;
    final target = _target ?? targets.firstOrNull;
    final icon = _icon;
    final names = {
      for (final key in _sets)
        key:
            catalog.sets[key]?.label ??
            (CustomRuleSet.parse(key) ?? CustomRuleSet.parseImported(key))
                ?.name ??
            key.split(':').last,
    };
    final labels = {
      for (final MapEntry(:key, :value) in names.entries)
        key:
            names.values
                    .where((name) => name.toLowerCase() == value.toLowerCase())
                    .length >
                1
            ? '$value · ${key.split(':').first}'
            : value,
    };
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (widget.route == null) _buildMode(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TvTextField(
                builder: (tv) => TextField(
                  focusNode: tv.focusNode,
                  readOnly: tv.readOnly,
                  showCursor: tv.showCursor,
                  controller: _nameController,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => _change(() => _error = null),
                  decoration: InputDecoration(
                    labelText: appLocalizations.name,
                    errorText: _error,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CommonCard(
                type: CommonCardType.filled,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: _RouteIcon(url: catalog.iconUrlOf(draft)),
                  title: Text(appLocalizations.selectIcon),
                  subtitle: Text(
                    icon == null
                        ? appLocalizations.auto
                        : icon.isEmpty
                        ? appLocalizations.noIcon
                        : _iconName(icon),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const AppIcon(Icons.chevron_right),
                  onTap: _handlePickIcon,
                ),
              ),
              _header(appLocalizations.ruleSets),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final key in _sets)
                    InputChip(
                      avatar: switch (CustomRuleSet.parse(key) ??
                          CustomRuleSet.parseImported(key)) {
                        final custom? => AppIcon(switch (custom.sourceType) {
                          'file' => Icons.upload_file,
                          'inline' => Icons.edit_note,
                          _ => Icons.link,
                        }, size: 18),
                        null => _RouteIcon(
                          url: routeIconUrl(catalog.sets[key]?.icon),
                          size: 18,
                        ),
                      },
                      label: Text(labels[key] ?? key),
                      onDeleted: () =>
                          _change(() => _sets = List.of(_sets)..remove(key)),
                    ),
                  ActionChip(
                    avatar: const AppIcon(Icons.add),
                    label: Text(appLocalizations.addRuleSet),
                    onPressed: _handlePickSets,
                  ),
                  ActionChip(
                    avatar: const AppIcon(Icons.playlist_add),
                    label: Text(appLocalizations.customRuleSet),
                    onPressed: _handleCustomRuleSet,
                  ),
                ],
              ),
              _largeTip(context, draft.sets),
              _header(appLocalizations.routeTarget),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (index, item) in targets.indexed)
                    _targetChip(index, item, target),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AdaptiveSheetScaffold(
        type: widget.type,
        title: widget.route == null
            ? appLocalizations.addRoute
            : appLocalizations.editRoute,
        actions: [
          if (widget.onDelete != null)
            IconButton(
              onPressed: _handleDelete,
              icon: const AppIcon(Icons.delete_outline),
              tooltip: appLocalizations.delete,
            ),
          if (widget.onReset != null)
            IconButton(
              onPressed: _handleReset,
              icon: const AppIcon(Icons.restart_alt),
              tooltip: appLocalizations.reset,
            ),
          IconButton(
            onPressed: _handleSave,
            icon: const AppIcon(Icons.check),
            tooltip: appLocalizations.confirm,
          ),
        ],
        body: _auto ? _buildAuto(context) : _buildCustom(context),
      ),
    );
  }
}

class _CustomRuleSetOptionsSheet extends StatelessWidget {
  final SheetType type;

  const _CustomRuleSetOptionsSheet({required this.type});

  @override
  Widget build(BuildContext context) => AdaptiveSheetScaffold(
    type: type,
    title: appLocalizations.customRuleSet,
    body: ListView(
      padding: const EdgeInsets.all(12),
      children: [
        CommonCard(
          type: CommonCardType.filled,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...[
                for (final (index, item) in [
                  (Icons.upload_file, appLocalizations.importFile),
                  (Icons.link, appLocalizations.importUrl),
                  (Icons.edit_note, appLocalizations.inputRules),
                ].indexed) ...[
                  ListItem(
                    leading: AppIcon(item.$1),
                    title: Text(item.$2),
                    onTap: () => Navigator.of(context).pop(index),
                  ),
                  if (index < 2)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: context.colorScheme.outlineVariant.withValues(
                        alpha:
                            context.colorScheme.brightness == Brightness.light
                            ? 0.6
                            : 0.45,
                      ),
                      indent: 16,
                      endIndent: 16,
                    ),
                ],
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _RuleSetBehaviorDialog extends StatefulWidget {
  final String title;
  final String initial;

  const _RuleSetBehaviorDialog({required this.title, required this.initial});

  @override
  State<_RuleSetBehaviorDialog> createState() => _RuleSetBehaviorDialogState();
}

class _RuleSetBehaviorDialogState extends State<_RuleSetBehaviorDialog> {
  late String _behavior = widget.initial;

  @override
  Widget build(BuildContext context) => CommonDialog(
    title: widget.title,
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(_behavior),
        child: Text(appLocalizations.confirm),
      ),
    ],
    child: Wrap(
      spacing: 8,
      children: [
        for (final behavior in CustomRuleSet.behaviors)
          ChoiceChip(
            label: Text(
              behavior == CustomRuleSet.ipcidr
                  ? appLocalizations.ipcidr
                  : appLocalizations.domain,
            ),
            selected: behavior == _behavior,
            onSelected: (_) => setState(() => _behavior = behavior),
          ),
      ],
    ),
  );
}

class _InlineRuleSetDialog extends StatefulWidget {
  final Set<String> existing;

  const _InlineRuleSetDialog({required this.existing});

  @override
  State<_InlineRuleSetDialog> createState() => _InlineRuleSetDialogState();
}

class _InlineRuleSetDialogState extends State<_InlineRuleSetDialog>
    with IdleAutofocusMixin {
  final _nameController = TextEditingController();
  final _controller = TextEditingController();
  late final String _defaultName = 'inline_${utils.uuidV4.split('-').first}';
  String _behavior = CustomRuleSet.domain;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final lines = _controller.text
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      setState(
        () => _error = appLocalizations.emptyTip(appLocalizations.ruleSets),
      );
      return;
    }
    final key = CustomRuleSet.importedKey(
      type: 'inline',
      behavior: _behavior,
      format: 'yaml',
      value: lines.join('\n'),
      name: _nameController.text.trim().isEmpty
          ? _defaultName
          : _nameController.text.trim(),
    );
    if (widget.existing.contains(key)) {
      setState(
        () => _error = appLocalizations.existsTip(appLocalizations.ruleSets),
      );
      return;
    }
    Navigator.of(context).pop(key);
  }

  @override
  Widget build(BuildContext context) => CommonDialog(
    title: appLocalizations.inputRules,
    actions: [
      TextButton(onPressed: _submit, child: Text(appLocalizations.confirm)),
    ],
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TvTextField(
          builder: (tv) => TextField(
            focusNode: tv.focusNode,
            readOnly: tv.readOnly,
            showCursor: tv.showCursor,
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: appLocalizations.name,
              hintText: _defaultName,
            ),
          ),
        ),
        const SizedBox(height: 12),
        TvTextField(
          focusNode: autofocusNode,
          builder: (tv) => TextField(
            focusNode: tv.focusNode,
            readOnly: tv.readOnly,
            showCursor: tv.showCursor,
            controller: _controller,
            keyboardType: TextInputType.multiline,
            minLines: 5,
            maxLines: 10,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: appLocalizations.ruleSets,
              hintText: appLocalizations.inlineRuleSetHint,
              errorText: _error,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final behavior in CustomRuleSet.behaviors)
              ChoiceChip(
                label: Text(
                  behavior == CustomRuleSet.ipcidr
                      ? appLocalizations.ipcidr
                      : appLocalizations.domain,
                ),
                selected: behavior == _behavior,
                onSelected: (_) => setState(() => _behavior = behavior),
              ),
          ],
        ),
      ],
    ),
  );
}

class _MrsUrlDialog extends StatefulWidget {
  final Set<String> existing;

  const _MrsUrlDialog({required this.existing});

  @override
  State<_MrsUrlDialog> createState() => _MrsUrlDialogState();
}

class _MrsUrlDialogState extends State<_MrsUrlDialog> with IdleAutofocusMixin {
  final _controller = TextEditingController();
  String? _behavior;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _selected =>
      _behavior ?? CustomRuleSet.guessBehavior(_controller.text);

  void _handleSubmit() {
    final url = _controller.text.trim();
    if (!CustomRuleSet.isValidUrl(url)) {
      setState(() => _error = appLocalizations.checkUrlTip);
      return;
    }
    final key = CustomRuleSet(behavior: _selected, url: url).key;
    if (widget.existing.contains(key)) {
      setState(() => _error = appLocalizations.existsTip(appLocalizations.url));
      return;
    }
    Navigator.of(context).pop(key);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return CommonDialog(
      title: appLocalizations.customRuleSetUrl,
      actions: [
        TextButton(
          onPressed: _handleSubmit,
          child: Text(appLocalizations.confirm),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TvTextField(
            focusNode: autofocusNode,
            builder: (tv) => TextField(
              focusNode: tv.focusNode,
              readOnly: tv.readOnly,
              showCursor: tv.showCursor,
              controller: _controller,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _handleSubmit(),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: appLocalizations.url,
                errorText: _error,
                errorMaxLines: 2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final behavior in CustomRuleSet.behaviors)
                ChoiceChip(
                  label: Text(
                    behavior == CustomRuleSet.ipcidr
                        ? appLocalizations.ipcidr
                        : appLocalizations.domain,
                  ),
                  selected: behavior == selected,
                  onSelected: (_) => setState(() => _behavior = behavior),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RuleSetPickerSheet extends StatefulWidget {
  final SheetType type;
  final RouteCatalogIndex catalog;
  final List<String> selected;
  final ValueChanged<List<String>> onSave;

  const _RuleSetPickerSheet({
    required this.type,
    required this.catalog,
    required this.selected,
    required this.onSave,
  });

  @override
  State<_RuleSetPickerSheet> createState() => _RuleSetPickerSheetState();
}

class _RuleSetPickerSheetState extends State<_RuleSetPickerSheet> {
  late final List<String> _selected = List.of(widget.selected);
  late final _index = _SearchIndex<RouteRuleSet>(
    widget.catalog.catalog.sets,
    (set) => [?set.name, set.tag],
  );
  String _query = '';
  bool _dirty = false;

  void _toggle(String key) {
    setState(() {
      if (!_selected.remove(key)) _selected.add(key);
      _dirty = true;
    });
  }

  Future<void> _handleSave() async {
    widget.onSave(List.of(_selected));
    _dirty = false;
    Navigator.of(context).pop();
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    return showSaveChangesDialog(onSave: _handleSave);
  }

  @override
  Widget build(BuildContext context) {
    final searched = _index.search(_query);
    final sets = _query.trim().isEmpty
        ? [
            for (final set in searched)
              if (_selected.contains(set.key) ||
                  !sensitiveRoutePattern.hasMatch(set.tag))
                set,
          ]
        : searched;
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AdaptiveSheetScaffold(
        type: widget.type,
        title: appLocalizations.addRuleSet,
        actions: [
          IconButton(
            onPressed: _handleSave,
            icon: const AppIcon(Icons.check),
            tooltip: appLocalizations.confirm,
          ),
        ],
        body: Column(
          children: [
            _SearchField(
              hintText: appLocalizations.searchRuleSets,
              onChanged: (value) => setState(() => _query = value),
            ),
            Expanded(
              child: sets.isEmpty
                  ? NullStatus(label: appLocalizations.noData)
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: sets.length,
                      itemBuilder: (_, index) {
                        final set = sets[index];
                        final key = set.key;
                        final count = set.count;
                        return ListTile(
                          key: ValueKey(key),
                          contentPadding: const EdgeInsets.only(
                            left: 20,
                            right: 12,
                          ),
                          leading: _RouteIcon(url: routeIconUrl(set.icon)),
                          title: Text(
                            set.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            [
                              set.type,
                              if (set.label != set.tag) set.tag,
                              if (count != null)
                                appLocalizations.ruleCount(count),
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Checkbox(
                            value: _selected.contains(key),
                            onChanged: (_) => _toggle(key),
                          ),
                          onTap: () => _toggle(key),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
