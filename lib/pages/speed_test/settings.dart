part of '../speed_test.dart';

class _SettingsDialog extends StatefulWidget {
  final SpeedTestSettings settings;
  final String proxy;

  const _SettingsDialog({required this.settings, required this.proxy});

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  late SpeedTestSettings _settings = widget.settings;

  Future<void> _pickServer() async {
    final result = await globalState.showAdaptiveSheet<SpeedTestNode>(
      child: _SpeedTestServerPicker(
        selected: _settings.server,
        proxy: widget.proxy,
      ),
    );
    if (result == null || !mounted) return;
    setState(
      () => _settings = _settings.copyWith(
        server: result.host.isEmpty ? null : result.copyWith(latency: 0),
      ),
    );
  }

  Widget _item({required String title, String? desc, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: context.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: context.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          child,
          if (desc != null) ...[
            const SizedBox(height: 6),
            Text(
              desc,
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant.opacity80,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.speedTestSettings,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_settings),
          child: Text(appLocalizations.confirm),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_settings.provider == SpeedTestProvider.speedtest)
            _item(
              title: appLocalizations.speedTestServer,
              child: _QuickOutboundCard(
                title: switch (_settings.server) {
                  final server? => _speedTestNodeTitle(server),
                  null => appLocalizations.auto,
                },
                subtitle: switch (_settings.server) {
                  final server? => _speedTestNodeSubtitle(server),
                  null => appLocalizations.speedTestServerAutoDesc,
                },
                icon: Icons.dns_rounded,
                isSelected: false,
                onTap: _pickServer,
              ),
            ),
          _item(
            title: appLocalizations.speedTestDuration,
            child: ToolSegmented<int>(
              values: _durations,
              value: _settings.duration,
              labelOf: (value) => '${value}s',
              onChanged: (value) => setState(
                () => _settings = _settings.copyWith(duration: value),
              ),
            ),
          ),
          _item(
            title: appLocalizations.speedTestConnections,
            desc: appLocalizations.speedTestConnectionsDesc(
              SpeedTestSettingsExt.multiThreadStreams,
            ),
            child: ToolSegmented<bool>(
              values: const [false, true],
              value: _settings.multiThread,
              labelOf: (value) => value
                  ? appLocalizations.speedTestMultiThread
                  : appLocalizations.speedTestSingleThread,
              onChanged: (value) => setState(
                () => _settings = _settings.copyWith(multiThread: value),
              ),
            ),
          ),
          _item(
            title: appLocalizations.speedTestProtocol,
            desc: appLocalizations.speedTestProtocolDesc,
            child: ToolSegmented<SpeedTestProtocol>(
              values: const [SpeedTestProtocol.http2, SpeedTestProtocol.http3],
              value: _settings.protocol,
              labelOf: (value) => value == SpeedTestProtocol.http3
                  ? '${value.label} (QUIC)'
                  : value.label,
              onChanged: (value) => setState(
                () => _settings = _settings.copyWith(protocol: value),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            appLocalizations.speedTestUseSystemDns,
                            style: context.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: context.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (!globalState.isAndroidTV)
                          Tooltip(
                            message: appLocalizations.speedTestUseSystemDnsDesc,
                            triggerMode: TooltipTriggerMode.tap,
                            showDuration: const Duration(seconds: 5),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: AppIcon(
                                Icons.info_outline_rounded,
                                size: 15,
                                color: context.colorScheme.outline,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (globalState.isAndroidTV) ...[
                      const SizedBox(height: 6),
                      Text(
                        appLocalizations.speedTestUseSystemDnsDesc,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant.opacity80,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Switch(
                value: _settings.useSystemDns,
                onChanged: (value) => setState(
                  () => _settings = _settings.copyWith(useSystemDns: value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _speedTestNodeTitle(SpeedTestNode node) => [
  if (node.cc.length == 2) utils.countryCodeToEmoji(node.cc.toUpperCase()),
  node.name,
].join(' ');

String _speedTestNodeSubtitle(SpeedTestNode node, {bool latency = false}) => [
  if (node.sponsor.isNotEmpty) node.sponsor,
  if (latency) node.latency > 0 ? '${_formatMs(node.latency)} ms' : '—',
].join(' · ');

class _SpeedTestServerPicker extends StatefulWidget {
  final SpeedTestNode? selected;
  final String proxy;

  const _SpeedTestServerPicker({required this.selected, required this.proxy});

  @override
  State<_SpeedTestServerPicker> createState() => _SpeedTestServerPickerState();
}

class _SpeedTestServerPickerState extends State<_SpeedTestServerPicker> {
  final _controller = TextEditingController();
  List<SpeedTestNode> _servers = const [];
  bool _loading = true;
  int _serial = 0;

  @override
  void initState() {
    super.initState();
    _load('');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load(String search) async {
    final serial = ++_serial;
    setState(() => _loading = true);
    final servers = await clashCore.getSpeedTestServers(
      proxy: widget.proxy,
      search: search,
    );
    if (!mounted || serial != _serial) return;
    setState(() {
      _loading = false;
      _servers = servers;
    });
  }

  Widget _card(SpeedTestNode node, {bool latency = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _QuickOutboundCard(
        title: _speedTestNodeTitle(node),
        subtitle: _speedTestNodeSubtitle(node, latency: latency),
        icon: Icons.dns_rounded,
        isSelected: widget.selected?.host == node.host,
        onTap: () => Navigator.of(context).pop(node),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final pinned =
        selected != null && !_servers.any((item) => item.host == selected.host)
        ? selected
        : null;
    return CommonDialog(
      title: appLocalizations.speedTestServer,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      overrideScroll: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToolSearchField(
            controller: _controller,
            hintText: appLocalizations.search,
            busy: _loading,
            onSubmitted: _load,
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _QuickOutboundCard(
                    title: appLocalizations.auto,
                    subtitle: appLocalizations.speedTestServerAutoDesc,
                    icon: Icons.auto_awesome_rounded,
                    isSelected: selected == null,
                    onTap: () =>
                        Navigator.of(context).pop(const SpeedTestNode()),
                  ),
                ),
                if (pinned != null) _card(pinned, latency: false),
                ToolLoadingSwitcher(
                  loading: _loading,
                  loadingHeight: 160,
                  child: _servers.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text(appLocalizations.noData)),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [for (final node in _servers) _card(node)],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
