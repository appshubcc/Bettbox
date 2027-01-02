part of '../speed_test.dart';

class _OutboundCard extends StatelessWidget {
  final bool isStart;
  final String proxy;
  final SpeedTestState? state;
  final SpeedTestProvider provider;
  final bool probing;
  final bool enabled;
  final bool isError;
  final VoidCallback onTap;
  final VoidCallback? onShowExitInfo;

  const _OutboundCard({
    required this.isStart,
    required this.proxy,
    required this.state,
    required this.provider,
    required this.probing,
    required this.enabled,
    this.isError = false,
    required this.onTap,
    this.onShowExitInfo,
  });

  String _node(List<String> chains) {
    if (!isStart) return appLocalizations.direct;
    if (chains.isEmpty) return '—';
    final node = chains.last;
    return node == 'DIRECT' ? appLocalizations.direct : node;
  }

  String _route(SpeedTestOutbound? outbound, List<String> chains) {
    if (!isStart) return appLocalizations.speedTestCoreStopped;
    if (proxy.isNotEmpty) {
      final target = proxy == 'DIRECT' ? appLocalizations.direct : proxy;
      final isNode = chains.length == 1 && proxy != 'DIRECT';
      return isNode
          ? appLocalizations.speedTestManual
          : '${appLocalizations.speedTestManual} › $target';
    }
    if (chains.isEmpty) return appLocalizations.speedTestFollowRules;
    final rule = outbound?.rule ?? '';
    final payload = outbound?.rulePayload ?? '';
    final head = rule.isEmpty
        ? appLocalizations.speedTestFollowRules
        : payload.isEmpty
        ? rule
        : '$rule($payload)';
    return chains.length > 1 ? '$head › ${chains.first}' : head;
  }

  String _server(SpeedTestServer? server) {
    if (isError) return appLocalizations.speedTestErrorUnavailable;
    if (server == null) return '—';
    final text = _serverText(server, state?.provider ?? provider);
    return text.isEmpty ? '—' : text;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final outbound = state?.outbound;
    final chains = outbound?.chains ?? const <String>[];
    final loading =
        !isError && probing && outbound == null && state?.server == null;
    final rows = [
      (
        Icons.arrow_outward_rounded,
        appLocalizations.speedTestExitNode,
        _node(chains),
        true,
        false,
      ),
      (
        Icons.alt_route_rounded,
        appLocalizations.speedTestRoute,
        _route(outbound, chains),
        false,
        false,
      ),
      (
        Icons.dns_rounded,
        appLocalizations.speedTestServer,
        _server(state?.server),
        false,
        isError,
      ),
    ];
    final labelStyle = context.textTheme.labelMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final valueStyle = context.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurface,
    );
    return ToolSurface(
      onTap: enabled ? onTap : null,
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
      child: Row(
        children: [
          Expanded(
            child: Table(
              columnWidths: const {
                0: IntrinsicColumnWidth(),
                1: FlexColumnWidth(),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                for (final (index, (icon, label, value, primary, error))
                    in rows.indexed)
                  TableRow(
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: 14,
                          top: index == 0 ? 0 : 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              context.resolveIcon(icon),
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(label, style: labelStyle),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: index == 0 ? 0 : 6),
                        child: ToolOutboundValue(
                          text: value,
                          loading: loading,
                          onTap: primary ? onShowExitInfo : null,
                          style: error
                              ? valueStyle?.copyWith(color: colorScheme.error)
                              : primary
                              ? valueStyle?.copyWith(
                                  fontWeight: FontWeight.w600,
                                )
                              : !isStart && index == 1
                              ? valueStyle?.copyWith(
                                  color: colorScheme.tertiary,
                                )
                              : valueStyle,
                          skeletonWidth: 80.0 + 30 * index,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (isStart)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: Icon(
                context.resolveIcon(Icons.unfold_more_rounded),
                size: 20,
                color: enabled
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.outlineVariant,
              ),
            ),
        ],
      ),
    );
  }
}

const _hiddenProxyTypes = {'Reject', 'RejectDrop', 'Pass', 'Compatible'};

@visibleForTesting
Widget buildSpeedTestOutboundPickerForTesting({
  required String selected,
  required List<Group> groups,
  bool batch = false,
}) => _OutboundPicker(selected: selected, groups: groups, batch: batch);

class _OutboundPicker extends StatefulWidget {
  final String selected;
  final List<Group> groups;
  final bool batch;
  final String? title;
  final bool pickGroup;
  final Set<String> excluded;

  const _OutboundPicker({
    required this.selected,
    required this.groups,
    this.batch = false,
    this.title,
    this.pickGroup = false,
    this.excluded = const {},
  });

  @override
  State<_OutboundPicker> createState() => _OutboundPickerState();
}

class _OutboundPickerState extends State<_OutboundPicker> {
  late final Set<String> _expandedGroups = {?_initialGroup()};

  String? _initialGroup() {
    final selected = widget.selected;
    final groups = widget.groups;
    if (selected.isEmpty) return null;
    if (groups.any((group) => group.name == selected)) return selected;
    final owners = groups.where(
      (group) => group.all.any((proxy) => proxy.name == selected),
    );
    return (owners.where((group) => group.now == selected).firstOrNull ??
            owners.firstOrNull)
        ?.name;
  }

  void _select(String value) => Navigator.of(
    context,
  ).pop(widget.batch ? (scope: OutboundBatchScope.node, name: value) : value);

  void _pickGroup(String name) => Navigator.of(context)
      .pop(widget.batch ? (scope: OutboundBatchScope.group, name: name) : name);

  void _toggleGroup(String name) {
    setState(() {
      if (_expandedGroups.contains(name)) {
        _expandedGroups.remove(name);
      } else {
        _expandedGroups.add(name);
      }
    });
  }

  List<Proxy> _filteredProxies(Group group, bool nodesOnly) {
    return [
      for (final proxy in group.all)
        if (!_hiddenProxyTypes.contains(proxy.type) &&
            !widget.excluded.contains(proxy.name) &&
            !(nodesOnly && outboundBatchExcludedTypes.contains(proxy.type)))
          proxy,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final batch = widget.batch;
    final pickGroup = widget.pickGroup;
    final nodesOnly = batch || pickGroup;
    final entries = <(Group, List<Proxy>?)>[
      for (final group in widget.groups)
        (
          group,
          _expandedGroups.contains(group.name)
              ? _filteredProxies(group, nodesOnly)
              : null,
        ),
    ];
    var totalHeight = pickGroup ? 0.0 : 76.0;
    for (final (_, proxies) in entries) {
      totalHeight += 66.0;
      if (proxies != null && proxies.isNotEmpty) {
        final rows = (proxies.length + 1) ~/ 2;
        totalHeight += 8.0 + rows * 56.0 + (rows - 1) * 8.0;
      }
    }
    return CommonDialog(
      title:
          widget.title ??
          (batch
              ? appLocalizations.mediaBatchScope
              : appLocalizations.speedTestPickNode),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      overrideScroll: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxHeight = constraints.maxHeight;
          final height = maxHeight.isFinite
              ? min(totalHeight, maxHeight)
              : totalHeight;
          return SizedBox(
            height: height,
            child: CustomScrollView(
              slivers: [
                if (batch)
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: 12),
                    sliver: SliverToBoxAdapter(
                      child: _QuickOutboundCard(
                        title: appLocalizations.mediaBatchAll,
                        subtitle: appLocalizations.mediaBatchAllDesc,
                        icon: Icons.done_all_rounded,
                        isSelected: false,
                        onTap: () =>
                            Navigator.of(context)
                                .pop((scope: OutboundBatchScope.all, name: '')),
                      ),
                    ),
                  )
                else if (!pickGroup)
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: 12),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: _QuickOutboundCard(
                              title: appLocalizations.speedTestFollowRules,
                              subtitle: appLocalizations.speedTestRoute,
                              icon: Icons.alt_route_rounded,
                              isSelected: widget.selected.isEmpty,
                              onTap: () => _select(''),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _QuickOutboundCard(
                              title: appLocalizations.direct,
                              subtitle: 'DIRECT',
                              icon: Icons.arrow_outward_rounded,
                              isSelected: widget.selected == 'DIRECT',
                              onTap: () => _select('DIRECT'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                for (final (group, proxies) in entries) ...[
                  SliverPadding(
                    padding: EdgeInsets.only(
                      bottom: proxies != null && proxies.isNotEmpty ? 8 : 10,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _OutboundGroupCard(
                        group: group,
                        isExpanded: proxies != null,
                        isSelected: !batch && widget.selected == group.name,
                        onToggle: () => _toggleGroup(group.name),
                        onPick: nodesOnly ? () => _pickGroup(group.name) : null,
                        pickLabel: batch
                            ? appLocalizations.mediaBatchGroup
                            : appLocalizations.pick,
                      ),
                    ),
                  ),
                  if (proxies != null && proxies.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.only(bottom: 10),
                      sliver: _OutboundProxyGrid(
                        group: group,
                        proxies: proxies,
                        testUrl: group.testUrl,
                        selected: widget.selected,
                        highlightActive: !batch,
                        onSelect: _select,
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickOutboundCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _QuickOutboundCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return FocusStateBuilder(
      builder: (context, hasFocus) {
        final focused = hasFocus && globalState.isAndroidTV;
        return Stack(
          children: [
            Container(
              height: 64,
              decoration: ShapeDecoration(
                color: isSelected
                    ? colorScheme.secondaryContainer
                    : colorScheme.surface,
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected || focused
                        ? colorScheme.primary
                        : colorScheme.outlineVariant.withValues(alpha: 0.55),
                    width: focused ? 2.5 : (isSelected ? 1.5 : 1),
                  ),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onTap,
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colorScheme.primary.withValues(alpha: 0.15)
                                : colorScheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            context.resolveIcon(icon),
                            size: 19,
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                  right: isSelected ? 12 : 0,
                                ),
                                child: EmojiText(
                                  title,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? colorScheme.primary
                                        : colorScheme.onSurface,
                                    fontSize: 13.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 2),
                              EmojiText(
                                subtitle,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant.opacity80,
                                  fontSize: 10.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (isSelected)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    context.resolveIcon(Icons.check_rounded),
                    size: 11,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OutboundGroupCard extends ConsumerWidget {
  final Group group;
  final bool isExpanded;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback? onPick;
  final String pickLabel;

  const _OutboundGroupCard({
    required this.group,
    required this.isExpanded,
    required this.isSelected,
    required this.onToggle,
    required this.pickLabel,
    this.onPick,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final icon = ref.watch(proxyIconProvider(group.name));

    final activeProxyName =
        ref.watch(getSelectedProxyNameProvider(group.name)) ?? group.now ?? '';

    return FocusStateBuilder(
      builder: (context, hasFocus) {
        final focused = hasFocus && globalState.isAndroidTV;
        return Stack(
          children: [
            Container(
              height: 56,
              decoration: ShapeDecoration(
                color: isSelected
                    ? colorScheme.secondaryContainer.withValues(alpha: 0.7)
                    : colorScheme.surface,
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected || focused
                        ? colorScheme.primary
                        : colorScheme.outlineVariant.withValues(alpha: 0.55),
                    width: focused ? 2.5 : (isSelected ? 1.5 : 1),
                  ),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onToggle,
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        if (icon.isNotEmpty) ...[
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: CommonTargetIcon(src: icon, size: 18),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EmojiText(
                                group.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurface,
                                  fontSize: 14,
                                ),
                              ),
                              if (activeProxyName.isNotEmpty) ...[
                                const SizedBox(height: 1),
                                EmojiText(
                                  activeProxyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelSmall?.copyWith(
                                    color:
                                        colorScheme.onSurfaceVariant.opacity80,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (onPick case final onPick?)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 4),
                            child: FilledButton.tonal(
                              onPressed: onPick,
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                minimumSize: const Size(0, 30),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                textStyle: textTheme.labelMedium,
                              ),
                              child: Text(pickLabel),
                            ),
                          ),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            context.resolveIcon(
                              Icons.keyboard_arrow_down_rounded,
                            ),
                            size: 20,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (isSelected)
              Positioned(
                top: 5,
                right: 5,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    context.resolveIcon(Icons.check_rounded),
                    size: 11,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OutboundProxyGrid extends ConsumerWidget {
  final Group group;
  final List<Proxy> proxies;
  final String? testUrl;
  final String selected;
  final bool highlightActive;
  final ValueChanged<String> onSelect;

  const _OutboundProxyGrid({
    required this.group,
    required this.proxies,
    this.testUrl,
    required this.selected,
    this.highlightActive = true,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeProxyName =
        ref.watch(getSelectedProxyNameProvider(group.name)) ?? group.now ?? '';
    final hasManualSelection = proxies.any((p) => p.name == selected);

    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        mainAxisExtent: 56,
      ),
      itemCount: proxies.length,
      addAutomaticKeepAlives: false,
      itemBuilder: (_, index) {
        final proxy = proxies[index];
        final isSelected = hasManualSelection
            ? selected == proxy.name
            : highlightActive &&
                  (activeProxyName == proxy.name || selected == proxy.name);
        return _OutboundProxyCard(
          proxy: proxy,
          testUrl: testUrl,
          isSelected: isSelected,
          onTap: () => onSelect(proxy.name),
        );
      },
    );
  }
}

class _OutboundProxyCard extends StatelessWidget {
  final Proxy proxy;
  final String? testUrl;
  final bool isSelected;
  final VoidCallback onTap;

  const _OutboundProxyCard({
    required this.proxy,
    this.testUrl,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return FocusStateBuilder(
      builder: (context, hasFocus) {
        final focused = hasFocus && globalState.isAndroidTV;
        return Stack(
          children: [
            Container(
              height: 56,
              decoration: ShapeDecoration(
                color: isSelected
                    ? colorScheme.secondaryContainer
                    : colorScheme.surface,
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected || focused
                        ? colorScheme.primary
                        : colorScheme.outlineVariant.withValues(alpha: 0.5),
                    width: focused ? 2.5 : (isSelected ? 1.5 : 1),
                  ),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onTap,
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.zero,
                          child: EmojiText(
                            proxy.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: EmojiText(
                                proxy.type,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant.opacity80,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                            ProxyDelayText(
                              proxy: proxy,
                              testUrl: testUrl,
                              enableTest: false,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

Future<String?> showOutboundPicker({
  required String selected,
  required List<Group> groups,
}) => globalState.showAdaptiveSheet<String>(
  child: _OutboundPicker(selected: selected, groups: groups),
);

Future<String?> showFrontPicker({
  required String selected,
  required List<Group> groups,
  required Set<String> excluded,
}) => globalState.showAdaptiveSheet<String>(
  child: _OutboundPicker(
    selected: selected,
    groups: groups,
    title: appLocalizations.frontProxy,
    pickGroup: true,
    excluded: excluded,
  ),
);

enum OutboundBatchScope { all, group, node }

typedef OutboundBatchTarget = ({OutboundBatchScope scope, String name});

const outboundBatchExcludedTypes = {
  'Direct',
  'Reject',
  'RejectDrop',
  'Pass',
  'Compatible',
  'Dns',
};

Future<OutboundBatchTarget?> showBatchOutboundPicker({
  required List<Group> groups,
}) async {
  final value = await globalState.showAdaptiveSheet<Object>(
    child: _OutboundPicker(selected: '', groups: groups, batch: true),
  );
  return value is OutboundBatchTarget ? value : null;
}

List<String> collectBatchNodes(List<Group> groups, OutboundBatchTarget target) {
  final byName = {for (final group in groups) group.name: group};
  final names = <String>{};
  void visit(Group group, Set<String> seen) {
    if (!seen.add(group.name)) return;
    for (final proxy in group.all) {
      if (byName[proxy.name] case final child?) {
        visit(child, seen);
      } else if (!outboundBatchExcludedTypes.contains(proxy.type)) {
        names.add(proxy.name);
      }
    }
  }

  switch (target.scope) {
    case OutboundBatchScope.all:
      for (final group in groups) {
        for (final proxy in group.all) {
          if (!byName.containsKey(proxy.name) &&
              !outboundBatchExcludedTypes.contains(proxy.type)) {
            names.add(proxy.name);
          }
        }
      }
    case OutboundBatchScope.group:
      if (byName[target.name] case final group?) visit(group, {});
    case OutboundBatchScope.node:
      names.add(target.name);
  }
  return names.toList();
}
