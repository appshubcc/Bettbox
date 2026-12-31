part of 'webdav_sync.dart';

String _scopeTitle(SyncCategory category, AppLocalizations l) =>
    switch (category) {
      SyncCategory.profiles => l.syncProfilesScope,
      SyncCategory.nodes => l.syncNodesScope,
      SyncCategory.rules => l.syncRulesScope,
      SyncCategory.scripts => l.syncScriptsScope,
      SyncCategory.dns => l.syncDnsScope,
      SyncCategory.settings => l.syncSettingsScope,
      SyncCategory.appearance => l.syncAppearanceScope,
      SyncCategory.selection => l.syncSelectionScope,
    };

extension _SyncControls on _WebDavSyncPageState {
  Future<void> _editScope() async {
    final l = appLocalizations;
    final previous = _sync.categories;
    var selected = previous;
    final result = await showDialog<Set<SyncCategory>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          return AlertDialog(
            title: Text(l.syncContents),
            scrollable: true,
            content: SizedBox(
              width: 480,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.syncScopeHint),
                  if (!selected.contains(SyncCategory.profiles))
                    Text(
                      l.syncScopeDependency,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  if (_sync.lastSuccess != null &&
                      selected.difference(previous).isNotEmpty)
                    Text(l.syncScopeReview),
                  for (final category in SyncCategory.values)
                    CheckboxListTile(
                      key: ValueKey('sync-category-${category.name}'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(_scopeTitle(category, l)),
                      value: selected.contains(category),
                      onChanged:
                          !normalizeCategories({...selected, category})
                              .contains(category)
                          ? null
                          : (checked) => update(() {
                              final next = {...selected};
                              if (checked == true) {
                                next.add(category);
                              } else {
                                next.remove(category);
                              }
                              selected = normalizeCategories(next);
                            }),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, selected),
                child: Text(l.save),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted || result == null) return;
    await _run(() => _sync.setCategories(result));
  }

  Future<void> _editAlias() async {
    final l = appLocalizations;
    final alias = await showDialog<String>(
      context: context,
      builder: (_) => InputDialog(
        title: l.syncAlias,
        value: _sync.alias,
        hintText: l.syncAliasHint,
        resetValue: '',
        validator: (value) =>
            validSyncAlias(value?.trim() ?? '') ? null : l.syncAliasHint,
      ),
    );
    if (!mounted || alias == null) return;
    await _run(() => _sync.setAlias(alias.trim()));
  }

  Future<void> _openDevices() async {
    final l = appLocalizations;
    Future<_DeviceLabels?> load() => _readSnapshot(
      (plan) => _DeviceLabels(plan.history, registered: plan.devices),
    );
    var request = load();
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          return FutureBuilder<_DeviceLabels?>(
            future: request,
            builder: (context, snapshot) {
              final devices = snapshot.data;
              final rows =
                  devices?.rows.values
                      .where((row) => row['device'] != _sync.deviceId)
                      .toList() ??
                  const <SyncDoc>[];
              final loading = snapshot.connectionState != ConnectionState.done;
              return AlertDialog(
                title: Text(l.syncDevices),
                content: _dialogList(context, 2 + rows.length, (
                  context,
                  index,
                ) {
                  if (index == 0) {
                    return ListTile(
                      key: const ValueKey('sync-alias'),
                      leading: const Icon(Icons.devices),
                      title: Text(l.syncThisDevice),
                      subtitle: Text(
                        '${l.syncAlias} · ${_sync.alias.isEmpty ? l.unnamed : _sync.alias}',
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: loading
                          ? null
                          : () async {
                              await _editAlias();
                              if (context.mounted) update(() {});
                            },
                    );
                  }
                  if (index == 1) {
                    return ListTile(
                      title: Text(l.syncRecentDevices),
                      subtitle: loading
                          ? const LinearProgressIndicator()
                          : _failure != null
                          ? Text(_errorText(_failure!))
                          : rows.isEmpty
                          ? Text(l.noData)
                          : null,
                    );
                  }
                  final row = rows[index - 2];
                  final at = _eventTime(context, row);
                  return ListTile(
                    title: Text(devices!.label(row)),
                    subtitle: at == null ? null : Text(at),
                  );
                }),
                actions: [
                  TextButton.icon(
                    icon: const Icon(Icons.refresh),
                    onPressed: loading
                        ? null
                        : () {
                            final next = load();
                            update(() {
                              request = next;
                            });
                          },
                    label: Text(l.syncRefresh),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l.close),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Legacy events identify a device only with an anonymous ordinal. Raw OS
/// names, IDs and unknown platform values are never displayed.
class _DeviceLabels {
  _DeviceLabels(List<SyncDoc> events, {List<SyncDoc> registered = const []}) {
    void remember(SyncDoc row) {
      final id = row['device'];
      if (id is! String || id.isEmpty) return;
      _numbers.putIfAbsent(id, () => _numbers.length + 1);
      rows[id] = row;
    }

    for (final event in events) {
      if (event['registration'] == true) continue;
      remember(event);
      for (final edit in _events(event['edits'])) {
        remember(edit);
      }
    }
    // A registration can explicitly clear the alias on an older event.
    for (final row in registered) {
      remember(row);
    }
  }

  final _numbers = <String, int>{};
  final rows = <String, SyncDoc>{};

  String label(SyncDoc row) {
    final l = appLocalizations;
    final number = _numbers[row['device']];
    final alias = (rows[row['device']] ?? row)['alias'];
    final name =
        alias is String && validSyncAlias(alias) && alias.trim().isNotEmpty
        ? alias.trim()
        : number == null
        ? l.syncDevice
        : '${l.syncDevice} #$number';
    final platform = switch (row['platform']) {
      'android' => 'Android',
      'ios' => 'iOS',
      'macos' => 'macOS',
      'linux' => 'Linux',
      'windows' => 'Windows',
      _ => null,
    };
    return platform == null ? name : '$name · $platform';
  }
}

// Only rule item/value paths are inspectable. A future field under a rule,
// a subscription, or a script must not become inspectable by containing a
// familiar word such as 'rules' somewhere in its path.
final _rulePath = RegExp(
  r'^/(?:managedProps/rules|profiles/@[^/]+/overrideData/rule/addedRules)/@[^/]+(?:/value)?$',
);

String? _ruleValue(String path, Object? value) {
  if (!_rulePath.hasMatch(path)) return null;
  final rule = path.endsWith('/value') ? value : _delta(value)['value'];
  if (rule is! String || rule.length > 65536) return null;
  final comma = rule.indexOf(',');
  if (comma <= 0 || comma > 24) return null;
  return switch (rule.substring(0, comma)) {
    'DOMAIN' ||
    'DOMAIN-SUFFIX' ||
    'DOMAIN-KEYWORD' ||
    'IP-CIDR' ||
    'IP-CIDR6' ||
    'GEOIP' ||
    'GEOSITE' ||
    'RULE-SET' ||
    'PROCESS-NAME' ||
    'PROCESS-PATH' ||
    'MATCH' => rule,
    _ => null,
  };
}

final _ruleToken = RegExp(r'^[a-zA-Z0-9_.一-鿿-]{1,253}$');
final _ruleCidr = RegExp(r'^[a-fA-F0-9:.]{1,45}/[0-9]{1,3}$');

// Never dump the original JSON or an arbitrary rule. Rebuild only simple
// matches and target names. URLs, credentials, paths and executable syntax
// are outside this allowlist, even when the user has opted into details.
String? _visibleRule(String path, Object? value) {
  final raw = _ruleValue(path, value);
  if (raw == null || raw.length > 512) return null;
  final rule = ParsedRule.parseString(raw);
  final kind = rule.ruleAction.value;
  final match = rule.content ?? rule.ruleProvider;
  final target = rule.ruleTarget;
  if (kind == 'PROCESS-PATH') return null;
  if (match != null &&
      !_ruleToken.hasMatch(match) &&
      !((kind == 'IP-CIDR' || kind == 'IP-CIDR6') &&
          _ruleCidr.hasMatch(match))) {
    return null;
  }
  if (target != null && !_ruleToken.hasMatch(target)) return null;
  return [
    kind,
    ?match,
    ?target,
    if (rule.src) 'src',
    if (rule.noResolve) 'no-resolve',
  ].join(',');
}

List<String> _ruleDetails(String path, List<(String, Object?)> variants) => [
  for (final (label, value) in variants)
    if (_visibleRule(path, value) case final rule?) '$label · $rule',
];

class _RuleDetails extends StatefulWidget {
  const _RuleDetails(this.lines);

  final List<String> lines;

  @override
  State<_RuleDetails> createState() => _RuleDetailsState();
}

class _RuleDetailsState extends State<_RuleDetails> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l = appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          onPressed: () => setState(() => _expanded = !_expanded),
          child: Text(_expanded ? l.syncHideDetails : l.syncDetails),
        ),
        if (_expanded)
          for (final line in widget.lines) Text(line),
      ],
    );
  }
}
