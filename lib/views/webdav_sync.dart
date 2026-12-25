import 'package:bett_box/common/app_localizations.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/sync/device_sync.dart';
import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/sync/remote.dart';
import 'package:bett_box/sync/service.dart';
import 'package:bett_box/widgets/list.dart';
import 'package:material_ui/material_ui.dart';

/// Presented by the backup page's adaptive navigation container.
class WebDavSyncPage extends StatefulWidget {
  const WebDavSyncPage({super.key, required this.sync});

  final DeviceSync sync;

  @override
  State<WebDavSyncPage> createState() => _WebDavSyncPageState();
}

class _WebDavSyncPageState extends State<WebDavSyncPage> {
  DeviceSync get _sync => widget.sync;
  SyncPlan? _plan;
  ({SyncDoc updates, SyncDoc uploads})? _changes;
  final _choices = <String, bool>{};
  _ChangeLabels _labels = _ChangeLabels();
  bool _useRemote = false;
  bool _busy = false;
  bool _previewHeld = false;
  Object? _failure;
  bool _rollbackFailed = false;

  @override
  void dispose() {
    _releasePreview();
    super.dispose();
  }

  void _releasePreview() {
    if (!_previewHeld) return;
    _previewHeld = false;
    _sync.dismissPreview();
  }

  void _clearPlan() {
    _plan = null;
    _changes = null;
    _choices.clear();
    _useRemote = false;
    _releasePreview();
  }

  Future<void> _run(
    Future<void> Function() operation, {
    bool rollback = false,
  }) async {
    if (_busy || _sync.busy || !_sync.configured) return;
    setState(() {
      _busy = true;
      _failure = null;
      _rollbackFailed = false;
    });
    try {
      await operation();
    } catch (error) {
      if (mounted) {
        setState(() {
          _failure = error;
          _rollbackFailed = rollback;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _preview({String? rollbackId}) => _run(() async {
    _clearPlan();
    final plan = await _sync.preview(rollbackId: rollbackId);
    _previewHeld = true;
    if (!mounted) {
      _releasePreview();
      return;
    }
    try {
      final changes = plan.changesFor(const {});
      setState(() {
        _plan = plan;
        _changes = changes;
        _labels = _ChangeLabels();
      });
    } catch (_) {
      _releasePreview();
      rethrow;
    }
  }, rollback: rollbackId != null);

  Future<void> _toggle(bool value) => value && _sync.lastSuccess == null
      ? _preview()
      : _run(() => _sync.setEnabled(value));

  bool get _resolved =>
      _useRemote || (_plan?.conflicts.every((c) => _choices.containsKey(c.path)) ?? false);

  bool get _scripts {
    final plan = _plan!;
    final changes = _changes!;
    return plan.review ||
        changes.updates.keys.any(_scriptPath) ||
        changes.uploads.keys.any(_scriptPath) ||
        (!_useRemote && plan.conflicts.any((c) => _scriptPath(c.path)));
  }

  void _choose(SyncConflict conflict, bool local) {
    final next = {..._choices, conflict.path: local};
    final changes = _plan!.changesFor(next);
    setState(() {
      _choices[conflict.path] = local;
      _changes = changes;
    });
  }

  void _chooseCloud(bool cloud) {
    final plan = _plan!;
    final changes = cloud
        ? (updates: plan.remoteUpdates, uploads: <String, dynamic>{})
        : plan.changesFor(_choices);
    setState(() {
      _useRemote = cloud;
      _changes = changes;
    });
  }

  Future<void> _accept() async {
    final plan = _plan;
    if (plan == null || !_resolved || _busy || _sync.busy) return;
    final l = appLocalizations;
    final rollback = plan.rollbackId != null;
    final changes = _changes!;
    final warnings = [
      if (_useRemote) l.syncUseCloudWarning,
      if (rollback) l.syncRollbackWarning,
      if (_scripts) l.syncReviewWarning,
      if (!_useRemote && !rollback && !plan.hasRemote) l.syncBootstrapWarning,
      if (plan.first) l.syncJoinHint,
      if (!_useRemote && !rollback &&
          [...changes.updates.values, ...changes.uploads.values].any(_removed))
        l.syncDeleteWarning,
    ];
    if (warnings.isNotEmpty) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(rollback ? l.syncRollbackConfirm : l.syncApply),
          content: Text(warnings.join('\n\n')),
          scrollable: true,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.confirm),
            ),
          ],
        ),
      );
      if (yes != true || !mounted || !identical(_plan, plan)) return;
    }
    final choices = _useRemote ? const <String, bool>{} : Map.of(_choices);
    final useRemote = _useRemote;
    await _run(() async {
      try {
        await _sync.accept(plan, choices: choices, useRemote: useRemote);
      } finally {
        // A submitted plan is single-use, including on a stale-write failure.
        if (mounted) {
          setState(_clearPlan);
        } else {
          _releasePreview();
        }
      }
    }, rollback: rollback);
  }

  Future<void> _openHistory() async {
    List<SyncDoc>? history;
    await _run(() async {
      try {
        final plan = await _sync.preview();
        _previewHeld = true;
        history = plan.history;
      } finally {
        _releasePreview();
      }
    });
    final events = history;
    if (!mounted || events == null) return;
    final l = appLocalizations;
    final devices = <String, int>{};
    String device(SyncDoc row) {
      final id = row['device'];
      final label = id is String && id.isNotEmpty
          ? '${l.syncDevice} #${devices.putIfAbsent(id, () => devices.length + 1)}'
          : l.syncDevice;
      final platform = switch (row['platform']) {
        'android' => 'Android',
        'ios' => 'iOS',
        'macos' => 'macOS',
        'linux' => 'Linux',
        'windows' => 'Windows',
        _ => null,
      };
      return platform == null ? label : '$label · $platform';
    }

    // Assign aliases in chronological order, consistently across parent and
    // grouped events. Do not render remote hostnames, IDs or platform strings.
    for (final event in events) {
      device(event);
      for (final edit in _events(event['edits'])) {
        device(edit);
      }
    }
    final newest = events.reversed.toList(growable: false);
    final rollbackId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.syncHistory),
        content: events.isEmpty
            ? Text(l.syncNoHistory)
            : _dialogList(dialogContext, newest.length, (context, index) {
                final event = newest[index];
                final at = _eventTime(context, event);
                final delta = _delta(event['delta']);
                final info = [device(event), ?at].join(' · ');
                return ListTile(
                  leading: Icon(event['rollback'] == null
                      ? Icons.history
                      : Icons.restore),
                  title: Text(info),
                  subtitle: Text([
                    if (event['bootstrap'] == true) l.syncFirstSync,
                    if (event['rollback'] != null) l.syncRollbackConfirm,
                    '${delta.length} ${l.entries}',
                  ].join(' · ')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final id = await _showEvent(event, device);
                    if (id != null && dialogContext.mounted) {
                      Navigator.pop(dialogContext, id);
                    }
                  },
                );
              }),
        actions: [TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l.close),
        )],
      ),
    );
    if (rollbackId != null && mounted) await _preview(rollbackId: rollbackId);
  }

  Future<String?> _showEvent(
    SyncDoc event,
    String Function(SyncDoc) device,
  ) {
    final l = appLocalizations;
    final id = event['id'];
    final bootstrap = event['bootstrap'] == true;
    final delta = _delta(event['delta']);
    final alternative = _delta(event['alternative']);
    final edits = _events(event['edits']);
    final labels = _ChangeLabels();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.syncHistoryDetail),
        content: _dialogList(context, 2 + edits.length +
            (alternative.isNotEmpty ? 1 : 0), (context, index) {
          if (index == 0) {
            return ListTile(
              title: Text(device(event)),
              subtitle: Text([
                ?_eventTime(context, event),
                if (bootstrap) l.syncBootstrapWarning,
                if (event['rollback'] != null) l.syncRollbackWarning,
              ].join('\n')),
            );
          }
          if (index == 1) {
            return _deltaLink(l.syncHistoryDetail, delta, labels);
          }
          if (index - 2 < edits.length) {
            final edit = edits[index - 2];
            return _deltaLink(
              [device(edit), ?_eventTime(context, edit)].join(' · '),
              _delta(edit['delta']),
              labels,
            );
          }
          return _deltaLink(l.syncAlternative, alternative, labels);
        }),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.close),
          ),
          if (id is String && id.isNotEmpty && !bootstrap)
            FilledButton.tonal(
              onPressed: () => Navigator.pop(context, id),
              child: Text(l.syncRollback),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _sync,
    builder: (context, _) {
      final plan = _plan;
      return plan != null && _sync.configured
          ? _buildPreview(context, plan)
          : _buildOverview(context);
    },
  );

  Widget _buildOverview(BuildContext context) {
    final l = appLocalizations;
    final configured = _sync.configured;
    final busy = _busy || _sync.busy;
    final last = _sync.lastSuccess;
    final failure = _failure ?? _sync.error;
    return generateListView([
      ...generateSection(title: l.status, items: [
        ListItem(
          leading: Icon(_sync.enabled
              ? Icons.cloud_done_outlined : Icons.cloud_off_outlined),
          title: Text(!configured ? l.syncNotConfigured
              : _sync.needsAttention ? l.syncNeedsAttention
              : _sync.enabled ? l.syncReady : l.syncDisabled),
          subtitle: Text(last == null ? l.deviceSyncDesc
              : l.syncLastSuccess(_dateTime(context, last))),
        ),
        if (failure != null)
          ListItem(
            leading: const Icon(Icons.error_outline),
            title: Text(_errorText(failure)),
          ),
        if (configured)
          ListItem.switchItem(
            key: const ValueKey('sync-auto'),
            title: Text(l.syncEnable),
            delegate: SwitchDelegate<bool>(
              value: _sync.enabled,
              onChanged: busy ? null : _toggle,
            ),
          ),
      ]),
      if (configured)
        ...generateSection(title: l.sync, items: [
          ListItem(
            key: const ValueKey('sync-preview'),
            title: Text(l.syncPreview),
            leading: const Icon(Icons.sync),
            onTap: busy ? null : () => _preview(),
            trailing: busy
                ? const SizedBox.square(dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.chevron_right),
          ),
          ListItem(
            key: const ValueKey('sync-history'),
            leading: const Icon(Icons.history),
            title: Text(l.syncHistory),
            onTap: busy ? null : _openHistory,
            trailing: const Icon(Icons.chevron_right),
          ),
        ]),
    ]);
  }

  Widget _buildPreview(BuildContext context, SyncPlan plan) {
    final l = appLocalizations;
    final changes = _changes!;
    final busy = _busy || _sync.busy;
    final rollback = plan.rollbackId != null;
    final conflicts = _useRemote ? const <SyncConflict>[] : plan.conflicts;
    final colors = Theme.of(context).colorScheme;
    final controls = <Widget>[
      if (plan.first || rollback)
        ListTile(
          leading: Icon(rollback ? Icons.restore : Icons.devices_outlined),
          title: Text(rollback ? l.syncRollback : l.syncFirstSync),
          subtitle: Text(rollback ? l.syncRollbackWarning
              : !plan.hasRemote ? l.syncBootstrapWarning : l.syncJoinHint),
        ),
      if (plan.first && plan.hasRemote)
        SwitchListTile(
          key: const ValueKey('sync-cloud'),
          title: Text(l.syncUseCloud),
          subtitle: Text(l.syncUseCloudWarning),
          value: _useRemote,
          onChanged: busy ? null : _chooseCloud,
        ),
      if (_scripts)
        ListTile(
          tileColor: colors.errorContainer,
          textColor: colors.onErrorContainer,
          iconColor: colors.onErrorContainer,
          leading: const Icon(Icons.warning_amber_rounded),
          title: Text(l.syncScripts),
          subtitle: Text(l.syncReviewWarning),
        ),
      _deltaLink(l.syncDownloadChanges, changes.updates, _labels),
      _deltaLink(l.syncUploadChanges, changes.uploads, _labels),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: OverflowBar(spacing: 8, children: [
          TextButton(
            key: const ValueKey('sync-cancel'),
            onPressed: busy ? null : () => setState(_clearPlan),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const ValueKey('sync-apply'),
            onPressed: !busy && _resolved ? _accept : null,
            child: Text(rollback ? l.syncRollbackConfirm
                : plan.first && !_useRemote ? l.syncMerge : l.syncApply),
          ),
        ]),
      ),
      if (conflicts.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.compare_arrows_outlined),
          title: Text('${l.syncConflicts} · ${conflicts.length}'),
          subtitle: Text(l.syncConflictError),
        ),
    ];
    return ListView.builder(
      key: const ValueKey('sync-preview-list'),
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: controls.length + conflicts.length,
      itemBuilder: (context, index) => index < controls.length
          ? controls[index] : _conflict(conflicts[index - controls.length],
              index - controls.length, busy),
    );
  }

  Widget _conflict(SyncConflict conflict, int index, bool busy) {
    final l = appLocalizations;
    final choice = _choices[conflict.path];
    String variant(Object? value) {
      if (identical(value, syncMissing)) return l.syncRemoved;
      final status = identical(conflict.base, syncMissing)
          ? l.syncAdded : l.syncChanged;
      final detail = _safeValue(conflict.path, value, l);
      return detail == null ? status : '$status · $detail';
    }
    return ListTile(
      title: Text('${index + 1}. ${_labels.path(conflict.path, l)}'),
      subtitle: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final (local, action, value) in [
            (true, l.syncLocal, conflict.local),
            (false, l.syncRemote, conflict.remote),
          ])
            ChoiceChip(
              key: ValueKey('sync-choice-$index-$local'),
              label: Text('$action · ${variant(value)}'),
              selected: choice == local,
              onSelected: busy ? null : (_) => _choose(conflict, local),
            ),
        ],
      ),
    );
  }

  Widget _deltaLink(String title, SyncDoc delta, _ChangeLabels labels) {
    final l = appLocalizations;
    return ListTile(
      title: Text(title),
      subtitle: Text(delta.isEmpty ? l.syncNoChanges
          : '${delta.length} ${l.entries}'),
      trailing: delta.isEmpty ? null : const Icon(Icons.chevron_right),
      onTap: delta.isEmpty ? null : () => _showChanges(title, delta, labels),
    );
  }

  Future<void> _showChanges(String title, SyncDoc delta, _ChangeLabels labels) {
    final l = appLocalizations;
    final rows = delta.entries.toList(growable: false);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: _dialogList(context, rows.length, (context, index) {
          final row = rows[index];
          final path = row.key;
          final change = _delta(row.value);
          final operation = path.endsWith('/#order') ? l.syncOrderChanged
              : _removed(change) ? l.syncRemoved
              : !change.containsKey('before') ? l.syncAdded : l.syncChanged;
          final before = _safeValue(path, change['before'], l);
          final after = _safeValue(path, change['after'], l);
          final description = before != null && after != null && before != after
              ? '$before → $after' : after ?? before;
          return ListTile(
            leading: _scriptPath(path) ? const Icon(Icons.warning_amber) : null,
            title: Text(labels.path(path, l)),
            subtitle: Text([operation, ?description].join(' · ')),
          );
        }),
        actions: [TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.close),
        )],
      ),
    );
  }

  String _errorText(Object failure) {
    final l = appLocalizations;
    return switch (failure) {
      SyncRace() || SyncFailure(reason: SyncIssue.stale) => l.syncStaleError,
      SyncFailure(reason: SyncIssue.pending) =>
        _rollbackFailed ? l.syncPendingError : l.syncConflictError,
      SyncFailure(reason: SyncIssue.absent) => l.syncMissingRemote,
      SyncFailure(reason: SyncIssue.busy) => l.syncBusy,
      SyncPasswordError() => l.syncPasswordError,
      SyncUnsupportedVersion() => l.syncVersionError,
      SyncUnsafeServer() => l.syncServerError,
      SyncCorruptData() || FormatException() || SyncFailure(reason: SyncIssue.invalid) => l.syncDataError,
      SyncPayloadTooLarge() => l.syncSizeError,
      SyncTransportError(statusCode: 401 || 403) => l.syncAuthError,
      _ => l.syncError,
    };
  }
}

Widget _dialogList(BuildContext context, int count, IndexedWidgetBuilder item) =>
    SizedBox(
      width: 520,
      height: MediaQuery.sizeOf(context).height * 0.5,
      child: ListView.builder(itemCount: count, itemBuilder: item),
    );

SyncDoc _delta(Object? value) => value is SyncDoc ? value : const {};
List<SyncDoc> _events(Object? value) =>
    value is List<Object?> ? value.whereType<SyncDoc>().toList() : const [];
bool _removed(Object? value) => value is SyncDoc &&
    value.containsKey('before') && !value.containsKey('after');

String? _eventTime(BuildContext context, SyncDoc event) {
  final stamp = event['at'];
  final date = stamp is String ? DateTime.tryParse(stamp) : null;
  return date == null ? null : _dateTime(context, date);
}

String _dateTime(BuildContext context, DateTime value) {
  final date = value.toLocal();
  final l = MaterialLocalizations.of(context);
  return '${l.formatCompactDate(date)} · ${l.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
}

bool _scriptPath(String path) => path.split('/').any(const {
  'scriptProps', 'scripts', 'managedScript', 'scriptId', 'script', 'scriptEnable',
}.contains);

String? _safeValue(String path, Object? value, AppLocalizations l) {
  final parts = path.split('/');
  final root = parts.length > 1 ? parts[1] : '';
  final field = parts.last;
  if (value is bool && (const {'overrideDns', 'overrideNtp', 'overrideSniffer', 'nodeDns'}.contains(root) ||
      (root == 'patchClashConfig' && const {'ipv6', 'enable', 'unified-delay', 'tcp-concurrent'}.contains(field)) ||
      (root == 'profiles' && const {'autoUpdate', 'skipCertVerify', 'managed'}.contains(field)))) {
    return value ? l.enabled : l.disabled;
  }
  if ((root == 'managedProps' && parts.contains('rules')) ||
      (root == 'profiles' && parts.contains('addedRules'))) {
    final rule = value is SyncDoc ? value['value'] : value;
    if (rule is String && rule.length <= 65536) {
      final delimiter = rule.indexOf(',');
      if (delimiter < 0 || delimiter > 24) return null;
      final kind = rule.substring(0, delimiter);
      if (const {
        'DOMAIN', 'DOMAIN-SUFFIX', 'DOMAIN-KEYWORD', 'IP-CIDR', 'IP-CIDR6',
        'GEOIP', 'GEOSITE', 'RULE-SET', 'PROCESS-NAME', 'PROCESS-PATH', 'MATCH',
      }.contains(kind)) {
        return kind;
      }
    }
  }
  return null;
}

/// Only translated schema labels and per-preview anonymous numbers are shown.
/// Unknown keys remain syncable; they just have no value or raw path in the UI.
class _ChangeLabels {
  final _items = <String, int>{};

  String path(String path, AppLocalizations l) {
    final parts = path.split('/');
    final labels = <String>[];
    for (var i = 1; i < parts.length && i <= 9; i++) {
      final segment = parts[i];
      final label = segment.startsWith('@')
          ? '#${_items.putIfAbsent(parts.take(i + 1).join('/'), () => _items.length + 1)}'
          : _field(segment, l);
      if (labels.isEmpty || labels.last != label) labels.add(label);
    }
    return labels.isEmpty ? l.syncOther : labels.join(' › ');
  }

  String _field(String field, AppLocalizations l) => switch (field) {
    '#order' || 'order' => l.sort,
    'profiles' => l.syncProfiles,
    'scriptProps' || 'scripts' || 'managedScript' || 'scriptId' || 'script' || 'content' => l.syncScripts,
    'nodes' => l.infoNodes,
    'managedProps' => l.managedMode,
    'rule' || 'rules' || 'addedRules' || 'routes' => l.infoRules,
    'regions' || 'customRegions' => l.country,
    'sets' || 'rule-providers' => l.ruleSets,
    'proxy-groups' || 'group-switches' => l.proxyGroup,
    'appSetting' => l.application,
    'themeProps' => l.theme,
    'proxiesStyle' => l.proxiesSetting,
    'patchClashConfig' => l.basicConfig,
    'nodeDns' => l.nodeDns,
    'overrideDns' => l.overrideDns,
    'overrideNtp' => l.overrideNtp,
    'overrideSniffer' => l.overrideSniffer,
    'nodeExcludeFilter' => l.nodeExclusion,
    'healthCheckTimeout' => l.healthCheckTimeout,
    'testInterval' => l.testInterval,
    'testTolerance' => l.testTolerance,
    'locale' => l.language,
    'themeMode' => l.themeMode,
    'primaryColor' || 'primaryColors' => l.themeColor,
    'actionStyle' => l.actionStyle,
    'autoUpdate' => l.autoUpdate,
    'autoUpdateDuration' => l.autoUpdateInterval,
    'enable' || 'enabled' => l.status,
    'onlyStatisticsProxy' => l.onlyStatisticsProxy,
    'startSwitchStyle' => l.startSwitchStyle,
    'startSwitchOnLabel' => l.startSwitchOnLabel,
    'startSwitchOffLabel' => l.startSwitchOffLabel,
    'dashboardTitle' => l.customDashboardTitle,
    'dashboardWatermark' => l.backgroundWatermark,
    'toolboxTiles' => l.toolbox,
    'mrsTapAction' => l.mrsTapAction,
    'mrsResolveDns' => l.mrsResolveDns,
    'ipRiskAlert' => l.ipRiskAlert,
    'iconStyle' => l.iconStyle,
    'layout' => l.layout,
    'sortType' => l.sort,
    'delayAnimation' => l.delayAnimation,
    'delayStability' => l.delayStability,
    'showHiddenItems' => l.showHiddenItems,
    'hideTimeoutProxies' => l.hideTimeoutProxies,
    'log-level' => l.logLevel,
    'ipv6' => 'IPv6',
    'keep-alive-interval' => l.keepAliveIntervalDesc,
    'unified-delay' => l.unifiedDelay,
    'tcp-concurrent' => l.tcpConcurrent,
    'dns' => l.dnsDesc,
    'nameserver' => l.nameserver,
    'ntp' => l.ntp,
    'sniffer' => l.sniffer,
    'geodata-loader' => l.geodataLoader,
    'skipCertVerify' => l.skipCertVerify,
    'mode' => l.mode,
    'file' => l.file,
    'label' || 'name' => l.name,
    'url' || 'testUrl' || 'proxy' || 'hosts' || 'bindings' => l.syncSensitive,
    _ => l.syncFieldChanged,
  };
}
