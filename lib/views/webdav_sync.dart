import 'package:bett_box/common/app_localizations.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/models/clash_config.dart' show ParsedRule;
import 'package:bett_box/sync/device_info.dart';
import 'package:bett_box/sync/device_sync.dart';
import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/sync/remote.dart';
import 'package:bett_box/sync/scope.dart';
import 'package:bett_box/sync/service.dart';
import 'package:bett_box/sync/undo.dart';
import 'package:bett_box/views/backup_and_recovery.dart';
import 'package:bett_box/widgets/input.dart';
import 'package:bett_box/widgets/list.dart';
import 'package:material_ui/material_ui.dart';

part 'sync_controls.dart';

typedef _HistoryAction = ({String id, String? path});
typedef _Changes = ({SyncDoc updates, SyncDoc uploads});

class WebDavSyncPage extends StatefulWidget {
  const WebDavSyncPage({super.key, required this.sync});

  final DeviceSync sync;

  @override
  State<WebDavSyncPage> createState() => _WebDavSyncPageState();
}

class _WebDavSyncPageState extends State<WebDavSyncPage> {
  DeviceSync get _sync => widget.sync;
  SyncPlan? _plan;
  _Changes? _changes;
  Map<String, bool> _choices = {};
  List<SyncConflict> _conflicts = const [];
  int _remaining = 0;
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
    _conflicts = const [];
    _remaining = 0;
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

  Future<void> _preview({
    bool now = false,
    String? rollbackId,
    String? undoId,
    String? undoPath,
  }) => _run(() async {
    _clearPlan();
    final plan = await _sync.preview(
      rollbackId: rollbackId,
      undoId: undoId,
      undoPath: undoPath,
    );
    _previewHeld = true;
    if (!mounted) {
      _releasePreview();
      return;
    }
    try {
      final changes = _previewChanges(plan, _choices, false);
      final conflicts = plan.resolve(_choices).conflicts;
      if (now &&
          changes != null &&
          !plan.needsConfirmation &&
          conflicts.isEmpty &&
          !_hasScripts(changes) &&
          !_hasDeletions(changes)) {
        await _sync.accept(plan);
        _releasePreview();
        return;
      }
      setState(() {
        _plan = plan;
        _changes = changes;
        _conflicts = conflicts;
        _remaining = conflicts.length;
        _labels = _ChangeLabels();
      });
    } catch (_) {
      _releasePreview();
      rethrow;
    }
  }, rollback: rollbackId != null || undoId != null);

  Future<void> _toggle(bool value) => value && _sync.lastSuccess == null
      ? _preview()
      : _run(() => _sync.setEnabled(value));

  bool get _resolved => _changes != null && (_useRemote || _remaining == 0);

  bool get _scripts =>
      (_changes != null && _hasScripts(_changes!)) ||
      (!_useRemote && _conflicts.any((c) => _scriptPath(c.path)));

  void _choose(SyncConflict conflict, bool local) {
    final next = {..._choices};
    if (next.containsKey(conflict.path)) {
      if (next[conflict.path] == local) return;
      // Later answers may refer to an item/order that no longer exists.
      for (final path in _choices.keys.toList().reversed) {
        if (path == conflict.path) break;
        next.remove(path);
      }
    }
    next[conflict.path] = local;
    _updateChoices(next, false);
  }

  _Changes? _previewChanges(
    SyncPlan plan,
    Map<String, bool> choices,
    bool cloud,
  ) {
    try {
      return cloud
          ? (updates: plan.remoteUpdates, uploads: <String, dynamic>{})
          : plan.changesFor(choices);
    } on SyncFailure catch (error) {
      if (error.reason != SyncIssue.disabled) rethrow;
      // Do not present an incomplete preview as 'no changes'. Keep choices
      // editable so a different answer can preserve the paused category.
      return null;
    }
  }

  void _updateChoices(Map<String, bool> choices, bool cloud) {
    final plan = _plan!;
    final pending = plan.resolve(choices).conflicts;
    final changes = _previewChanges(plan, choices, cloud);
    final remaining = {for (final c in pending) c.path: c};
    // Retain editable answers and use only the resolver's current unanswered
    // set. A deletion can remove an order decision or expose a new one.
    final rows = [
      for (final c in _conflicts)
        if (choices.containsKey(c.path)) c else ?remaining.remove(c.path),
      ...remaining.values,
    ];
    setState(() {
      _choices = choices;
      _conflicts = rows;
      _remaining = pending.length;
      _changes = changes;
      _useRemote = cloud;
    });
  }

  Future<void> _accept() async {
    final plan = _plan;
    if (plan == null || !_resolved || _busy || _sync.busy) return;
    final l = appLocalizations;
    final rollback = plan.rollbackId != null;
    final undo = plan.undoId != null;
    final warnings = [
      if (_useRemote) l.syncUseCloudWarning,
      if (rollback) l.syncRollbackWarning,
      if (undo) l.syncUndoWarning,
      if (plan.scopeReview) l.syncScopeReview,
      if (plan.review || _scripts) l.syncReviewWarning,
      if (!_useRemote && !rollback && !plan.hasRemote) l.syncBootstrapWarning,
      if (plan.first) l.syncJoinHint,
      if (!_useRemote && !rollback && _hasDeletions(_changes!))
        l.syncDeleteWarning,
    ];
    if (warnings.isNotEmpty) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            undo
                ? l.syncUndoConfirm
                : rollback
                ? l.syncRollbackConfirm
                : l.syncApply,
          ),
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
    }, rollback: rollback || undo);
  }

  Future<T?> _readSnapshot<T>(T Function(SyncPlan) read) async {
    T? snapshot;
    await _run(() async {
      final plan = await _sync.preview();
      try {
        snapshot = read(plan);
      } finally {
        _sync.dismissPreview();
      }
    });
    return snapshot;
  }

  Future<void> _openHistory() async {
    final history = await _readSnapshot(
      (plan) => (
        events: plan.history.where((e) => e['registration'] != true).toList(),
        devices: plan.devices,
      ),
    );
    if (!mounted || history == null) return;
    final events = history.events;
    final devices = _DeviceLabels(events, registered: history.devices);
    final l = appLocalizations;
    final newest = events.reversed.toList(growable: false);
    final action = await showDialog<_HistoryAction>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.syncHistory),
        content: events.isEmpty
            ? Text(l.syncNoHistory)
            : _dialogList(dialogContext, newest.length, (context, index) {
                final event = newest[index];
                final at = _eventTime(context, event);
                final delta = _delta(event['delta']);
                final info = [devices.label(event), ?at].join(' · ');
                return ListTile(
                  leading: Icon(
                    event['undo'] != null
                        ? Icons.undo
                        : event['rollback'] == null
                        ? Icons.history
                        : Icons.restore,
                  ),
                  title: Text(info),
                  subtitle: Text(
                    [
                      if (event['bootstrap'] == true) l.syncFirstSync,
                      if (event['rollback'] != null) l.syncRollbackConfirm,
                      if (event['undo'] != null) l.undo,
                      l.syncEntryCount(delta.length),
                    ].join(' · '),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final result = await _showEvent(event, devices.label);
                    if (result != null && dialogContext.mounted) {
                      Navigator.pop(dialogContext, result);
                    }
                  },
                );
              }),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l.close),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action.path == null) {
      await _preview(rollbackId: action.id);
    } else {
      await _preview(undoId: action.id, undoPath: action.path);
    }
  }

  Future<_HistoryAction?> _showEvent(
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
    return showDialog<_HistoryAction>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.syncHistoryDetail),
        content: _dialogList(
          context,
          2 + edits.length + (alternative.isNotEmpty ? 1 : 0),
          (context, index) {
            if (index == 0) {
              return ListTile(
                title: Text(device(event)),
                subtitle: Text(
                  [
                    ?_eventTime(context, event),
                    if (bootstrap) l.syncBootstrapWarning,
                    if (event['rollback'] != null) l.syncRollbackWarning,
                    if (event['undo'] != null) l.undo,
                  ].join('\n'),
                ),
              );
            }
            if (index == 1) {
              return _deltaLink(
                l.syncHistoryDetail,
                delta,
                labels,
                event: id is String && id.isNotEmpty && !bootstrap
                    ? event
                    : null,
                onUndo: (path) {
                  if (context.mounted && id is String) {
                    Navigator.pop<_HistoryAction>(context, (
                      id: id,
                      path: path,
                    ));
                  }
                },
              );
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
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.close),
          ),
          if (id is String && id.isNotEmpty && !bootstrap)
            FilledButton.tonal(
              onPressed: () =>
                  Navigator.pop<_HistoryAction>(context, (id: id, path: null)),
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
      ...generateSection(
        title: l.status,
        items: [
          ListItem(
            leading: Icon(
              _sync.enabled
                  ? Icons.cloud_done_outlined
                  : Icons.cloud_off_outlined,
            ),
            title: Text(
              !configured
                  ? l.syncNotConfigured
                  : _sync.needsAttention
                  ? l.syncNeedsAttention
                  : _sync.enabled
                  ? l.syncReady
                  : l.syncDisabled,
            ),
            subtitle: Text(
              last == null
                  ? l.deviceSyncDesc
                  : l.syncLastSuccess(_dateTime(context, last)),
            ),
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
          if (!configured)
            ListItem.open(
              key: const ValueKey('sync-setup'),
              leading: const Icon(Icons.settings_outlined),
              title: Text(l.syncSetup),
              delegate: OpenDelegate(
                title: l.backupAndRecovery,
                widget: const BackupAndRecovery(),
              ),
            ),
        ],
      ),
      if (configured) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: FilledButton.icon(
            key: const ValueKey('sync-now'),
            onPressed: busy ? null : () => _preview(now: !_sync.needsAttention),
            icon: busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            label: Text(_sync.needsAttention ? l.syncResolve : l.syncNow),
          ),
        ),
        ...generateSection(
          title: l.sync,
          items: [
            ListItem(
              key: const ValueKey('sync-preview'),
              title: Text(l.syncPreview),
              leading: const Icon(Icons.compare_arrows_outlined),
              onTap: busy ? null : () => _preview(),
              trailing: const Icon(Icons.chevron_right),
            ),
            ListItem(
              key: const ValueKey('sync-history'),
              leading: const Icon(Icons.history),
              title: Text(l.syncHistory),
              onTap: busy ? null : _openHistory,
              trailing: const Icon(Icons.chevron_right),
            ),
            ListItem(
              key: const ValueKey('sync-contents'),
              leading: const Icon(Icons.tune),
              title: Text(l.syncContents),
              subtitle: Text(
                '${_sync.categories.length} / ${SyncCategory.values.length}',
              ),
              onTap: busy ? null : _editScope,
              trailing: const Icon(Icons.chevron_right),
            ),
            ListItem(
              key: const ValueKey('sync-devices'),
              leading: const Icon(Icons.devices_outlined),
              title: Text(l.syncDevices),
              subtitle: Text(
                _sync.alias.isEmpty ? l.syncThisDevice : _sync.alias,
              ),
              onTap: busy ? null : _openDevices,
              trailing: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    ]);
  }

  Widget _buildPreview(BuildContext context, SyncPlan plan) {
    final l = appLocalizations;
    final changes = _changes;
    final busy = _busy || _sync.busy;
    final rollback = plan.rollbackId != null;
    final undo = plan.undoId != null;
    final conflicts = _useRemote ? const <SyncConflict>[] : _conflicts;
    final colors = Theme.of(context).colorScheme;
    final controls = <Widget>[
      if (plan.first || rollback || undo)
        ListTile(
          leading: Icon(
            undo
                ? Icons.undo
                : rollback
                ? Icons.restore
                : Icons.devices_outlined,
          ),
          title: Text(
            undo
                ? l.syncUndo
                : rollback
                ? l.syncRollback
                : l.syncFirstSync,
          ),
          subtitle: Text(
            undo
                ? l.syncUndoWarning
                : rollback
                ? l.syncRollbackWarning
                : !plan.hasRemote
                ? l.syncBootstrapWarning
                : l.syncJoinHint,
          ),
        ),
      if (plan.scopeReview)
        ListTile(
          leading: const Icon(Icons.tune),
          title: Text(l.syncContents),
          subtitle: Text(l.syncScopeReview),
        ),
      if ((plan.first || plan.scopeReview) && plan.hasRemote)
        SwitchListTile(
          key: const ValueKey('sync-cloud'),
          title: Text(l.syncUseCloud),
          subtitle: Text(l.syncUseCloudWarning),
          value: _useRemote,
          onChanged: busy ? null : (cloud) => _updateChoices(_choices, cloud),
        ),
      if (changes == null)
        ListTile(
          leading: const Icon(Icons.error_outline),
          title: Text(l.syncPausedUndo),
          subtitle: Text(l.syncContents),
          trailing: const Icon(Icons.tune),
          onTap: busy
              ? null
              : () async {
                  setState(_clearPlan);
                  await _editScope();
                },
        ),
      if (plan.review || _scripts)
        ListTile(
          tileColor: colors.errorContainer,
          textColor: colors.onErrorContainer,
          iconColor: colors.onErrorContainer,
          leading: const Icon(Icons.warning_amber_rounded),
          title: Text(_scripts ? l.syncScripts : l.syncReviewWarning),
          subtitle: _scripts ? Text(l.syncReviewWarning) : null,
        ),
      if (changes != null) ...[
        _deltaLink(l.syncDownloadChanges, changes.updates, _labels),
        _deltaLink(l.syncUploadChanges, changes.uploads, _labels),
      ],
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: OverflowBar(
          spacing: 8,
          children: [
            TextButton(
              key: const ValueKey('sync-cancel'),
              onPressed: busy ? null : () => setState(_clearPlan),
              child: Text(l.cancel),
            ),
            FilledButton(
              key: const ValueKey('sync-apply'),
              onPressed: !busy && _resolved ? _accept : null,
              child: Text(
                undo
                    ? l.syncUndoConfirm
                    : rollback
                    ? l.syncRollbackConfirm
                    : (plan.first || plan.scopeReview) && !_useRemote
                    ? l.syncMerge
                    : l.syncApply,
              ),
            ),
          ],
        ),
      ),
      if (conflicts.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.compare_arrows_outlined),
          title: Text('${l.syncConflicts} · $_remaining'),
          subtitle: _resolved ? null : Text(l.syncConflictError),
        ),
    ];
    return ListView.builder(
      key: const ValueKey('sync-preview-list'),
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: controls.length + conflicts.length,
      itemBuilder: (context, index) => index < controls.length
          ? controls[index]
          : _conflict(
              conflicts[index - controls.length],
              index - controls.length,
              busy,
            ),
    );
  }

  Widget _conflict(SyncConflict conflict, int index, bool busy) {
    final l = appLocalizations;
    final undo = _plan!.undoId != null;
    final localLabel = undo ? l.syncKeepCurrent : l.syncLocal;
    final remoteLabel = undo ? l.syncUndoTarget : l.syncRemote;
    final path = conflict.path;
    final choice = _choices[path];
    String variant(Object? value) {
      if (conflict.dependency) {
        return identical(value, syncMissing)
            ? l.syncRemoveLinks
            : l.syncKeepLinked;
      }
      if (identical(value, syncMissing)) return l.syncRemoved;
      final status = identical(conflict.base, syncMissing)
          ? l.syncAdded
          : l.syncChanged;
      final detail = _safeValue(path, value, l);
      return detail == null ? status : '$status · $detail';
    }

    final variants = [
      (l.syncBefore, conflict.base),
      (localLabel, conflict.local),
      (remoteLabel, conflict.remote),
    ];
    final details = _ruleDetails(path, variants);
    final base = identical(conflict.base, syncMissing)
        ? l.none
        : _safeValue(path, conflict.base, l) ?? l.syncSensitive;
    return ListTile(
      key: ObjectKey(conflict),
      title: Text('${index + 1}. ${_labels.path(path, l)}'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (conflict.dependency) Text(l.syncDependency),
          if (path.endsWith('/#order'))
            for (final (label, order) in variants)
              Text('$label · ${_labels.order(path, order, l)}')
          else
            Text('${l.syncBefore} · $base'),
          if (details.isNotEmpty) _RuleDetails(details),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (local, action, value) in [
                (true, localLabel, conflict.local),
                (false, remoteLabel, conflict.remote),
              ])
                ChoiceChip(
                  key: ValueKey('sync-choice-$index-$local'),
                  label: Text('$action · ${variant(value)}'),
                  selected: choice == local,
                  onSelected: busy ? null : (_) => _choose(conflict, local),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _deltaLink(
    String title,
    SyncDoc delta,
    _ChangeLabels labels, {
    SyncDoc? event,
    ValueChanged<String>? onUndo,
  }) {
    final l = appLocalizations;
    return ListTile(
      key: event == null ? null : const ValueKey('sync-event-changes'),
      title: Text(title),
      subtitle: Text(
        delta.isEmpty ? l.syncNoChanges : l.syncEntryCount(delta.length),
      ),
      trailing: delta.isEmpty ? null : const Icon(Icons.chevron_right),
      onTap: delta.isEmpty
          ? null
          : () async {
              final path = await _showChanges(
                title,
                delta,
                labels,
                event == null ? const {} : undoPaths(event).toSet(),
              );
              if (path != null) onUndo?.call(path);
            },
    );
  }

  Future<String?> _showChanges(
    String title,
    SyncDoc delta,
    _ChangeLabels labels,
    Set<String> undoable,
  ) {
    final l = appLocalizations;
    final rows = delta.entries.toList(growable: false);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: _dialogList(context, rows.length, (context, index) {
          final row = rows[index];
          final path = row.key;
          final change = _delta(row.value);
          final order = path.endsWith('/#order');
          final operation = order
              ? l.syncOrderChanged
              : _removed(change)
              ? l.syncRemoved
              : !change.containsKey('before')
              ? l.syncAdded
              : l.syncChanged;
          final before = _safeValue(path, change['before'], l);
          final after = _safeValue(path, change['after'], l);
          final description = before != null && after != null && before != after
              ? '$before → $after'
              : after ?? before;
          final variants = [
            if (change.containsKey('before')) (l.syncBefore, change['before']),
            if (change.containsKey('after')) (l.syncOutcome, change['after']),
          ];
          final details = _ruleDetails(path, variants);
          return ListTile(
            leading: _scriptPath(path) ? const Icon(Icons.warning_amber) : null,
            title: Text(labels.path(path, l)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text([operation, ?description].join(' · ')),
                if (order)
                  for (final (name, value) in variants)
                    Text('$name · ${labels.order(path, value, l)}'),
                if (details.isNotEmpty) _RuleDetails(details),
                if (undoable.contains(path))
                  TextButton.icon(
                    key: ValueKey('sync-undo-$index'),
                    icon: const Icon(Icons.undo),
                    onPressed: () => Navigator.pop(context, path),
                    label: Text(l.syncUndo),
                  ),
              ],
            ),
          );
        }),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.close),
          ),
        ],
      ),
    );
  }

  String _errorText(Object failure) {
    final l = appLocalizations;
    return switch (failure) {
      SyncRace() || SyncFailure(reason: SyncIssue.stale) => l.syncStaleError,
      SyncFailure(reason: SyncIssue.pending) =>
        _rollbackFailed ? l.syncPendingError : l.syncConflictError,
      SyncCorruptData(missingHead: true) ||
      SyncFailure(reason: SyncIssue.absent) => l.syncMissingRemote,
      SyncFailure(reason: SyncIssue.disabled) => l.syncPausedUndo,
      SyncFailure(reason: SyncIssue.busy) => l.syncBusy,
      SyncPasswordError() => l.syncPasswordError,
      SyncUnsupportedVersion() => l.syncVersionError,
      SyncUnsafeServer() => l.syncServerError,
      SyncCorruptData() ||
      FormatException() ||
      SyncFailure(reason: SyncIssue.invalid) => l.syncDataError,
      SyncPayloadTooLarge() => l.syncSizeError,
      SyncTransportError(statusCode: 401 || 403) => l.syncAuthError,
      _ => l.syncError,
    };
  }
}

Widget _dialogList(
  BuildContext context,
  int count,
  IndexedWidgetBuilder item,
) => SizedBox(
  width: 520,
  height: MediaQuery.sizeOf(context).height * 0.5,
  child: ListView.builder(itemCount: count, itemBuilder: item),
);

SyncDoc _delta(Object? value) => value is SyncDoc ? value : const {};
List<SyncDoc> _events(Object? value) =>
    value is List<Object?> ? value.whereType<SyncDoc>().toList() : const [];
bool _removed(Object? value) =>
    value is SyncDoc &&
    value.containsKey('before') &&
    !value.containsKey('after');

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

bool _hasDeletions(_Changes changes) =>
    changes.updates.values.any(_removed) ||
    changes.uploads.values.any(_removed);

bool _hasScripts(_Changes changes) =>
    changes.updates.keys.any(_scriptPath) ||
    changes.uploads.keys.any(_scriptPath);

bool _scriptPath(String path) => path
    .split('/')
    .any(
      const {
        'scriptProps',
        'scripts',
        'managedScript',
        'scriptId',
        'script',
        'scriptEnable',
      }.contains,
    );

String? _safeValue(String path, Object? value, AppLocalizations l) {
  final parts = path.split('/');
  final root = parts.length > 1 ? parts[1] : '';
  final field = parts.last;
  if (value is bool &&
      (const {
            'overrideDns',
            'overrideNtp',
            'overrideSniffer',
            'nodeDns',
          }.contains(root) ||
          (root == 'patchClashConfig' &&
              const {
                'ipv6',
                'enable',
                'unified-delay',
                'tcp-concurrent',
              }.contains(field)) ||
          (root == 'profiles' &&
              const {
                'autoUpdate',
                'skipCertVerify',
                'managed',
              }.contains(field)))) {
    return value ? l.enabled : l.disabled;
  }
  final rule = _ruleValue(path, value);
  return rule?.substring(0, rule.indexOf(','));
}

/// Only translated schema labels and per-preview anonymous numbers are shown.
/// Unknown keys remain syncable; they just have no value or raw path in the UI.
class _ChangeLabels {
  final _items = <String, int>{};

  String order(String path, Object? value, AppLocalizations l) {
    if (value is! List<Object?> || value.isEmpty) return l.none;
    final root = path.substring(0, path.lastIndexOf('/'));
    // Use the same anonymous item labels in the order and field changes.
    return [
      for (final id in value.take(20).whereType<String>())
        _number(
          '$root/@${id.replaceAll('~', '~0').replaceAll('/', '~1').replaceAll('@', '~2').replaceAll('#', '~3')}',
        ),
      if (value.length > 20) '…',
    ].join(' → ');
  }

  String _number(String path) =>
      '#${_items.putIfAbsent(path, () => _items.length + 1)}';

  String path(String path, AppLocalizations l) {
    final parts = path.split('/');
    final labels = <String>[];
    for (var i = 1; i < parts.length && i <= 9; i++) {
      final segment = parts[i];
      final label = segment.startsWith('@')
          ? _number(parts.take(i + 1).join('/'))
          : _field(segment, l);
      if (labels.isEmpty || labels.last != label) labels.add(label);
    }
    return labels.isEmpty ? l.syncOther : labels.join(' › ');
  }

  String _field(String field, AppLocalizations l) => switch (field) {
    '#order' || 'order' => l.sort,
    'profiles' => l.syncProfiles,
    'scriptProps' ||
    'scripts' ||
    'managedScript' ||
    'scriptId' ||
    'script' ||
    'content' => l.syncScripts,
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
