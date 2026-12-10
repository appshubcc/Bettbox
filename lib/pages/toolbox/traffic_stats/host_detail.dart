part of '../traffic_stats.dart';

class _TonalIcon extends StatelessWidget {
  final IconData icon;

  const _TonalIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(9),
      ),
      child: AppIcon(icon, size: 18, color: primary),
    );
  }
}

class _RankRow extends StatelessWidget {
  final Widget leading;
  final String name;
  final int total;
  final double ratio;
  final VoidCallback? onTap;

  const _RankRow({
    super.key,
    required this.leading,
    required this.name,
    required this.total,
    required this.ratio,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final primary = colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            SizedBox.square(dimension: 38, child: Center(child: leading)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: EmojiText(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _bytes(total),
                        style: context.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: Container(
                      height: 4,
                      alignment: Alignment.centerLeft,
                      color: primary.withValues(alpha: 0.12),
                      child: FractionallySizedBox(
                        widthFactor: ratio.clamp(0.0, 1.0),
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HostDetail extends StatefulWidget {
  final String host;
  final _Range range;
  final bool hourly;
  final bool siteIcon;

  const _HostDetail({
    required this.host,
    required this.range,
    required this.hourly,
    required this.siteIcon,
  });

  @override
  State<_HostDetail> createState() => _HostDetailState();
}

class _HostDetailState extends State<_HostDetail> {
  TrafficStatsResult? _result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(_load);
    });
  }

  Future<void> _load() async {
    if (!mounted) return;
    TrafficStatsResult result;
    try {
      result = await clashCore.getTrafficStats(
        start: _dayKey(widget.range.start),
        end: _dayKey(widget.range.end),
        host: widget.host,
      );
    } catch (_) {
      result = const TrafficStatsResult();
    }
    if (!mounted) return;
    setState(() => _result = result);
  }

  Widget _buildTools(BuildContext context) {
    final host = widget.host;
    final isAddress = _isAddress(host);
    void open(Widget page) => BaseNavigator.push(context, page);
    Widget chip(IconData icon, String label, Widget Function() page) =>
        CommonChip(
          avatar: AppIcon(icon, size: 16, color: context.colorScheme.primary),
          label: label,
          onPressed: () => open(page()),
        );
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        chip(
          Icons.route_rounded,
          appLocalizations.routeTrace,
          () => RouteTracePage(initialTarget: host),
        ),
        if (!isAddress)
          chip(
            Icons.dns_rounded,
            appLocalizations.dnsQuery,
            () => DnsQueryPage(initialDomain: host),
          ),
        chip(
          Icons.manage_search_rounded,
          appLocalizations.mrsLookup,
          () => MrsLookupPage(initialQuery: host),
        ),
        if (isAddress)
          chip(
            Icons.travel_explore_rounded,
            appLocalizations.ipLookup,
            () => IpLookupPage(initialQuery: host),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final colorScheme = context.colorScheme;
    final subs = result?.hosts.firstOrNull?.subs ?? const <TrafficStatsItem>[];
    final maxSub = subs.isEmpty ? 1 : math.max(subs.first.total, 1);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Row(
          children: [
            SiteIcon(domain: widget.host, size: 40, enabled: widget.siteIcon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _bytes(result?.total ?? 0),
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '↑ ${_bytes(result?.up ?? 0)}   ↓ ${_bytes(result?.down ?? 0)}',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ToolSectionHeader(appLocalizations.toolbox),
        _buildTools(context),
        if (!widget.hourly && (result?.series.isNotEmpty ?? false)) ...[
          ToolSectionHeader(appLocalizations.trafficTrend),
          ToolSurface(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: _TrendChart(
              series: result?.series ?? const [],
              hourly: false,
            ),
          ),
        ],
        if (subs.isNotEmpty) ...[
          ToolSectionHeader(appLocalizations.subdomains),
          ToolSurface(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Column(
              children: [
                for (final sub in subs)
                  _RankRow(
                    key: ValueKey(sub.name),
                    leading: SiteIcon(
                      domain: widget.host,
                      size: 24,
                      enabled: widget.siteIcon,
                    ),
                    name: sub.name,
                    total: sub.total,
                    ratio: sub.total / maxSub,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TrafficStatsSettingsDialog extends ConsumerWidget {
  final VoidCallback onCleared;

  const _TrafficStatsSettingsDialog({required this.onCleared});

  Future<void> _clear() async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.trafficStatsClearTip),
    );
    if (res != true) return;
    await globalState.appController.safeRun(() async {
      await clashCore.clearTrafficStats();
      await siteIconCache.clear();
    });
    onCleared();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final props = ref.watch(trafficStatsSettingProvider);
    void update(TrafficStatsProps Function(TrafficStatsProps state) builder) =>
        ref.read(trafficStatsSettingProvider.notifier).updateState(builder);
    return CommonDialog(
      title: appLocalizations.settings,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListItem.switchItem(
            title: Text(appLocalizations.trafficStatsEnable),
            delegate: SwitchDelegate(
              value: props.enable,
              onChanged: (value) =>
                  update((state) => state.copyWith(enable: value)),
            ),
          ),
          ListItem.switchItem(
            title: Text(appLocalizations.trafficStatsDetail),
            subtitle: Text(appLocalizations.trafficStatsDetailDesc),
            delegate: SwitchDelegate(
              value: props.detail,
              onChanged: (value) =>
                  update((state) => state.copyWith(detail: value)),
            ),
          ),
          ListItem.switchItem(
            title: Text(appLocalizations.trafficStatsSiteIcon),
            subtitle: Text(appLocalizations.trafficStatsSiteIconDesc),
            delegate: SwitchDelegate(
              value: props.siteIcon,
              onChanged: (value) =>
                  update((state) => state.copyWith(siteIcon: value)),
            ),
          ),
          ListItem<int>.options(
            title: Text(appLocalizations.trafficStatsRetention),
            subtitle: Text(_retentionLabel(props.retentionDays)),
            delegate: OptionsDelegate<int>(
              title: appLocalizations.trafficStatsRetention,
              options: trafficStatsRetentionOptions,
              value: props.retentionDays,
              textBuilder: _retentionLabel,
              onChanged: (days) {
                if (days == null) return;
                update((state) => state.copyWith(retentionDays: days));
              },
            ),
          ),
          ListItem(
            title: Text(
              appLocalizations.clearData,
              style: TextStyle(color: context.colorScheme.error),
            ),
            onTap: _clear,
          ),
        ],
      ),
    );
  }
}
