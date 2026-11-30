import 'dart:async';

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class OverlayStatusView extends StatefulWidget {
  final String id;

  const OverlayStatusView({super.key, required this.id});

  @override
  State<OverlayStatusView> createState() => _OverlayStatusViewState();
}

class _OverlayStatusViewState extends State<OverlayStatusView> {
  OverlayStatus _status = const OverlayStatus();
  Timer? _timer;
  bool _loading = false;
  bool _activating = false;
  bool _addingRules = false;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
    _timer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => unawaited(_refresh()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_loading || _activating || globalState.backgroundMode.value) return;
    _loading = true;
    final seq = _seq;
    final status = await clashCore
        .getOverlayStatus(widget.id)
        .then<OverlayStatus?>((value) => value, onError: (_) => null);
    _loading = false;
    if (status == null || !mounted || seq != _seq) return;
    setState(() => _status = status);
  }

  Future<void> _handleConnect() async {
    if (_activating) return;
    _seq++;
    setState(() => _activating = true);
    final status = await globalState.appController.safeRun(
      () => clashCore.getOverlayStatus(widget.id, activate: true),
    );
    if (!mounted) return;
    setState(() {
      _activating = false;
      if (status != null) _status = status;
    });
  }

  Future<void> _handleAddRules() async {
    if (_addingRules || _status.routes.isEmpty) return;
    setState(() => _addingRules = true);
    try {
      await globalState.appController.addOverlayRules(
        widget.id,
        _status.routes,
      );
    } finally {
      if (mounted) setState(() => _addingRules = false);
    }
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    globalState.showNotifier(appLocalizations.copySuccess);
  }

  String _stateText(OverlayPhase state) => switch (state) {
    OverlayPhase.unloaded => appLocalizations.overlayUnloaded,
    OverlayPhase.idle => appLocalizations.overlayIdle,
    OverlayPhase.starting => appLocalizations.overlayStarting,
    OverlayPhase.connected => appLocalizations.overlayConnected,
    OverlayPhase.needsLogin => appLocalizations.overlayNeedsLogin,
    OverlayPhase.needsApproval => appLocalizations.overlayNeedsApproval,
    OverlayPhase.error => appLocalizations.overlayError,
  };

  Color _stateColor(OverlayPhase state) {
    final scheme = context.colorScheme;
    return switch (state) {
      OverlayPhase.connected => scheme.primary,
      OverlayPhase.error => scheme.error,
      OverlayPhase.needsLogin || OverlayPhase.needsApproval => scheme.tertiary,
      _ => scheme.onSurfaceVariant,
    };
  }

  Widget _buildDivider() {
    final scheme = context.colorScheme;
    return Divider(
      height: 1,
      thickness: 1,
      color: scheme.outlineVariant.withValues(
        alpha: scheme.brightness == Brightness.light ? 0.6 : 0.45,
      ),
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _buildState() {
    final status = _status;
    final connectable =
        status.state == OverlayPhase.idle || status.state == OverlayPhase.error;
    final scheme = context.colorScheme;
    final Widget? trailing =
        _activating || status.state == OverlayPhase.starting
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : connectable
        ? Text(
            appLocalizations.overlayConnect,
            style: context.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
            ),
          )
        : null;
    return ListItem(
      title: Text(
        _stateText(status.state),
        style: TextStyle(color: _stateColor(status.state)),
      ),
      subtitle: status.error.isEmpty
          ? null
          : Text(status.error, style: TextStyle(color: scheme.error)),
      trailing: trailing,
      onTap: connectable && !_activating ? _handleConnect : null,
    );
  }

  Widget _buildInfo(String title, String value) {
    return ListItem(
      title: Text(title),
      subtitle: Text(value),
      onTap: () => _copy(value),
    );
  }

  Widget _buildPeer(OverlayPeer peer) {
    final scheme = context.colorScheme;
    final label = !peer.online
        ? appLocalizations.overlayOffline
        : peer.direct && peer.latency > 0
        ? '${appLocalizations.direct} · ${peer.latency} ms'
        : peer.direct
        ? appLocalizations.direct
        : peer.relay
        ? appLocalizations.overlayRelay
        : appLocalizations.overlayOnline;
    return ListItem(
      title: EmojiText(peer.name),
      subtitle: peer.ip.isEmpty ? null : Text(peer.ip),
      trailing: Text(
        label,
        style: context.textTheme.labelMedium?.copyWith(
          color: peer.online && peer.direct
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
      ),
      onTap: peer.ip.isEmpty ? null : () => _copy(peer.ip),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final divider = _buildDivider();
    final scheme = context.colorScheme;
    final authUri = Uri.tryParse(status.authUrl);
    final rows = [
      _buildState(),
      if (authUri != null &&
          (authUri.isScheme('https') || authUri.isScheme('http')))
        ListItem(
          title: Text(appLocalizations.overlayLogin),
          subtitle: Text(
            status.authUrl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            tooltip: appLocalizations.copy,
            icon: const AppIcon(Icons.content_copy),
            onPressed: () => _copy(status.authUrl),
          ),
          onTap: () => globalState.openUrl(status.authUrl),
        ),
      if (status.network.isNotEmpty)
        _buildInfo(appLocalizations.network, status.network),
      if (status.node.isNotEmpty)
        _buildInfo(appLocalizations.overlayDevice, status.node),
      if (status.ips.isNotEmpty)
        _buildInfo(appLocalizations.ipAddress, status.ips.join(', ')),
      if (status.routes.isNotEmpty) ...[
        _buildInfo(appLocalizations.overlayRoutes, status.routes.join(', ')),
        ListItem(
          title: Text(
            appLocalizations.overlayAddRoutingRules,
            style: TextStyle(color: scheme.primary),
          ),
          trailing: _addingRules
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : AppIcon(Icons.add, color: scheme.primary),
          onTap: _addingRules ? null : _handleAddRules,
        ),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListHeader(
          title: appLocalizations.overlayStatus,
          padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
        ),
        CommonCard(
          type: CommonCardType.filled,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, row) in rows.indexed) ...[
                if (index > 0) divider,
                row,
              ],
            ],
          ),
        ),
        if (status.peers.isNotEmpty) ...[
          ListHeader(
            title: '${appLocalizations.overlayPeers} (${status.peers.length})',
            padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
          ),
          CommonCard(
            type: CommonCardType.filled,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (index, peer) in status.peers.indexed) ...[
                  if (index > 0) divider,
                  _buildPeer(peer),
                ],
              ],
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
          child: Text(
            appLocalizations.overlayRoutingTip,
            style: context.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
