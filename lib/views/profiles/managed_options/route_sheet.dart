part of '../managed_options.dart';

class _RouteSheet extends StatefulWidget with WallpaperProfilesTarget {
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
      confirmText: appLocalizations.delete,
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
      ListHeader(title: title, padding: const EdgeInsets.fromLTRB(8, 20, 8, 8));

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
        padding: const EdgeInsets.fromLTRB(24, 16, 16, 8),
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
            CustomRuleSet.parse(key)?.name ??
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
                      avatar: switch (CustomRuleSet.parse(key)) {
                        final custom? => AppIcon(
                          custom.ip ? Icons.lan_outlined : Icons.link,
                          size: 18,
                        ),
                        null => _RouteIcon(
                          url: routeIconUrl(catalog.sets[key]?.icon),
                          size: 18,
                        ),
                      },
                      label: Text(labels[key] ?? key),
                      deleteIcon: const AppIcon(Icons.clear, size: 18),
                      onDeleted: () =>
                          _change(() => _sets = List.of(_sets)..remove(key)),
                    ),
                  ActionChip(
                    avatar: const AppIcon(Icons.add),
                    label: Text(appLocalizations.addRuleSet),
                    onPressed: _handlePickSets,
                  ),
                  ActionChip(
                    avatar: const AppIcon(Icons.link),
                    label: Text(appLocalizations.customRuleSetUrl),
                    onPressed: _handleAddUrl,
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
