import 'dart:async';

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/views/resources.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'tile.dart';

class ProvidersInfo extends ConsumerStatefulWidget {
  final DashboardTileSize? size;

  const ProvidersInfo({super.key, this.size});

  @override
  ConsumerState<ProvidersInfo> createState() => _ProvidersInfoState();
}

class _ProvidersInfoState extends ConsumerState<ProvidersInfo> {
  static CoreStatus? _lastStatus;
  CoreStatus? _status = _lastStatus;
  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();
    ref.listenManual(groupsProvider, (_, _) => _scheduleUpdate());
    ref.listenManual(providersProvider, (_, _) => _scheduleUpdate());
    _scheduleUpdate();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  void _scheduleUpdate() {
    _updateTimer?.cancel();
    _updateTimer = Timer(const Duration(milliseconds: 500), _updateStatus);
  }

  Future<void> _updateStatus() async {
    try {
      final status = await clashCore.getCoreStatus();
      if (status == null) return;
      _lastStatus = status;
      if (mounted) setState(() => _status = status);
    } catch (e) {
      commonPrint.warn('Update core info failed: $e');
    }
  }

  bool get _isReady => (_status?.proxyGroups ?? 0) > 0;

  void _openResources() {
    showExtend(
      context,
      props: const ExtendProps(forceFull: true),
      builder: (_, _) => const ResourcesView(),
    );
  }

  Widget _buildWide(String nodes, List<(String, String)> items) {
    return DashboardMarkPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildNodes(nodes),
          const SizedBox(width: 10),
          Expanded(
            child: _buildLabel(
              [
                appLocalizations.infoNodes,
                for (final (label, value) in items) '\u2068$value $label\u2069',
              ].join(' · '),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTall(String nodes, List<(String, String)> items) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildNodes(nodes),
              const SizedBox(width: 6),
              Flexible(child: _buildLabel(appLocalizations.infoNodes)),
            ],
          ),
          const Spacer(),
          for (final (index, (label, value)) in items.indexed) ...[
            if (index > 0) const SizedBox(height: 7),
            Row(
              children: [
                Expanded(child: _buildLabel(label)),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: context.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNodes(String nodes) {
    return Text(
      nodes,
      style: context.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        height: 1,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.textTheme.labelSmall?.copyWith(
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _buildTile(DashboardTileSize size, int providers) {
    final status = _status;
    final ready = _isReady;
    String format(int? value) => ready ? '$value' : '—';
    final nodes = format(status?.proxies);
    final items = [
      if (!ready || providers > 0) ('Providers', format(providers)),
      (appLocalizations.infoGroups, format(status?.proxyGroups)),
      (appLocalizations.infoRules, format(status?.rules)),
    ];
    return DashboardTileCard(
      size: size,
      info: const Info(iconData: Icons.poll_outlined, label: 'INFO'),
      mark: DashboardDecor.icon(context, Icons.poll_outlined, 80),
      markAngle: -0.2,
      onPressed: _openResources,
      child: size == DashboardTileSize.tall
          ? _buildTall(nodes, items)
          : _buildWide(nodes, items),
    );
  }

  Widget _buildIconCount(IconData icon, String label, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(
          icon,
          size: 16.ap,
          color: context.colorScheme.onSurfaceVariant,
          semanticLabel: label,
        ),
        const SizedBox(width: 6),
        Text(
          '$count',
          style: context.textTheme.bodyLarge?.toLight.adjustSize(2),
        ),
      ],
    );
  }

  Widget _buildSmall(int providers) {
    final nodes = _status?.proxies ?? 0;
    final textStyle = context.textTheme.bodyMedium?.toLight.adjustSize(0);
    if (!_isReady) {
      return Text(
        'Geo & Providers',
        style: textStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    if (providers == 0) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '$nodes',
            style: context.textTheme.bodyLarge?.toLight.adjustSize(2),
          ),
          const SizedBox(width: 4),
          Text(' Nodes', style: textStyle),
        ],
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          _buildIconCount(Icons.explore, appLocalizations.infoNodes, nodes),
          const SizedBox(width: 18),
          _buildIconCount(Icons.storage, 'Providers', providers),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final providers = ref.watch(
      providersProvider.select((state) => state.length),
    );
    if (widget.size case final size?) return _buildTile(size, providers);
    return SizedBox(
      height: getWidgetHeight(context, 1),
      child: CommonCard(
        info: const Info(iconData: Icons.poll_outlined, label: 'INFO'),
        onPressed: _openResources,
        child: Container(
          padding: baseInfoEdgeInsets.copyWith(top: 0),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: _buildSmall(providers),
          ),
        ),
      ),
    );
  }
}
