import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'dns_query.dart';
import 'ip_lookup.dart';
import 'mrs_lookup.dart';
import 'route_trace.dart';

enum LookupTab { rule, dns, mrs, ip }

String lookupTabLabel(LookupTab tab) => switch (tab) {
  LookupTab.rule => appLocalizations.infoRules,
  LookupTab.dns => 'DNS',
  LookupTab.mrs => 'MRS',
  LookupTab.ip => 'IP',
};

class NetworkLookupPage extends ConsumerStatefulWidget
    with WallpaperToolsTarget {
  final LookupTab? initialTab;
  final String? initialTarget;
  final String? initialNetwork;
  final int? initialPort;

  const NetworkLookupPage({
    super.key,
    this.initialTab,
    this.initialTarget,
    this.initialNetwork,
    this.initialPort,
  });

  @override
  ConsumerState<NetworkLookupPage> createState() => _NetworkLookupPageState();
}

class _NetworkLookupPageState extends ConsumerState<NetworkLookupPage>
    with ToolHistoryMixin<NetworkLookupPage> {
  static LookupTab _lastTab = LookupTab.rule;

  @override
  ToolHistoryKey get historyKey => ToolHistoryKey.route;

  final _controller = TextEditingController();
  final _panels = {
    for (final tab in LookupTab.values) tab: GlobalKey<ToolLookupState>(),
  };
  final _handled = <LookupTab, int>{};
  final _busy = <LookupTab>{};
  late LookupTab _tab = widget.initialTab ?? _lastTab;
  late final _opened = {_tab};
  String _target = '';
  int _serial = 0;

  @override
  void initState() {
    super.initState();
    _lastTab = _tab;
    loadHistory();
    final initial = widget.initialTarget?.trim() ?? '';
    if (initial.isNotEmpty) {
      _controller.text = initial;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _submit(initial);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final tab = _tab;
    final target = _target;
    final serial = _serial;
    final panel = _panels[tab]?.currentState;
    if (panel == null || _handled[tab] == serial) return;
    if (target.isEmpty && tab != LookupTab.ip) return;
    _handled[tab] = serial;
    setState(() => _busy.add(tab));
    final found = await panel.lookup(target);
    if (!mounted || _handled[tab] != serial) return;
    setState(() => _busy.remove(tab));
    if (found) addHistory(target);
  }

  void _open(LookupTab tab) {
    _lastTab = tab;
    setState(() {
      _tab = tab;
      _opened.add(tab);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _run();
    });
  }

  void _submit(String target) {
    if (target.isEmpty && _tab != LookupTab.ip) return;
    FocusScope.of(context).unfocus();
    _target = target;
    _serial++;
    if (_tab == LookupTab.dns && toolIsAddress(target)) {
      _open(LookupTab.ip);
    } else {
      unawaited(_run());
    }
  }

  void _select(LookupTab tab) {
    if (tab == _tab) return;
    if (!globalState.isAndroidTV) FocusScope.of(context).unfocus();
    final target = _controller.text.trim();
    if (target != _target) {
      _target = target;
      _serial++;
    }
    _open(tab);
  }

  void _reset() {
    _controller.clear();
    _submit('');
  }

  Widget _buildPanel(LookupTab tab) {
    final key = _panels[tab];
    return switch (tab) {
      LookupTab.rule => RouteTracePanel(
        key: key,
        initialNetwork: widget.initialNetwork,
        initialPort: widget.initialPort,
      ),
      LookupTab.dns => DnsQueryPanel(key: key),
      LookupTab.mrs => MrsLookupPanel(key: key),
      LookupTab.ip => IpLookupPanel(key: key, onReset: _reset),
    };
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.networkLookup,
      actions: [
        if (_tab == LookupTab.dns) const DnsCacheButton(),
        if (_tab == LookupTab.mrs) const MrsSettingsButton(),
      ],
      body: ToolPageBody(
        children: [
          ToolSearchField(
            controller: _controller,
            hintText: appLocalizations.ipLookupHint,
            busy: _busy.contains(_tab),
            onSubmitted: _submit,
          ),
          ToolHistoryBar(
            items: history,
            onSelected: (value) {
              _controller.text = value;
              _submit(value);
            },
            onClear: clearHistory,
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (_, value, _) {
              final isAddress = toolIsAddress(value.text);
              return SegmentButtonGroup<LookupTab>(
                options: [
                  for (final tab in LookupTab.values)
                    SegmentOption(
                      value: tab,
                      label: lookupTabLabel(tab),
                      enabled: tab != LookupTab.dns || !isAddress,
                    ),
                ],
                dense: true,
                selected: _tab,
                onSelected: _select,
              );
            },
          ),
          const SizedBox(height: 12),
          for (final tab in LookupTab.values)
            if (_opened.contains(tab))
              Visibility(
                key: ValueKey(tab),
                visible: tab == _tab,
                maintainState: true,
                child: _buildPanel(tab),
              ),
        ],
      ),
    );
  }
}
