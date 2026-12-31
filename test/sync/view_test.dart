import 'dart:async';

import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/providers/app.dart' show viewSizeProvider;
import 'package:bett_box/sync/device_sync.dart';
import 'package:bett_box/sync/document.dart';
import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/sync/remote.dart';
import 'package:bett_box/sync/scope.dart';
import 'package:bett_box/sync/service.dart';
import 'package:bett_box/views/backup_and_recovery.dart';
import 'package:bett_box/views/webdav_sync.dart';
import 'package:bett_box/widgets/list.dart' show ListItem, OpenDelegate;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Keep storage in memory so widget tests can run the real planner and accept
// path without network, platform preferences or file I/O in the test clock.
class _Journal extends Fake implements SyncJournal {
  SyncDoc? state;

  @override
  Future<SyncDoc?> read() async => state;

  @override
  Future<void> write(SyncDoc value) async => state = value;
}

class _Cloud implements SyncRemote {
  _Cloud(this.head);

  RemoteState head;
  Object? failure;
  Completer<void>? pending;

  @override
  Future<RemoteState> pull({RemoteState? cached}) async {
    await pending?.future;
    if (failure case final error?) throw error;
    return head;
  }

  @override
  Future<RemoteState> commit(
    RemoteState previous,
    SyncDoc document,
    List<SyncDoc> events,
  ) async {
    if (previous.version != head.version) throw const SyncRace();
    return head = RemoteState(
      exists: true,
      version: '${head.version}+',
      document: document,
      history: [...head.history, ...events],
    );
  }
}

class _Device extends ChangeNotifier implements DeviceSync {
  _Device({
    this.local = const {'overrideDns': true},
    RemoteState head = const RemoteState(),
    bool joined = false,
    Set<SyncCategory> categories = allSyncCategories,
    bool registerDevice = false,
    this.configured = true,
  }) : cloud = _Cloud(head) {
    final journal = _Journal();
    if (joined) {
      journal.state = {
        'schema': 1,
        'device': 'private-id',
        'cached': head.toJson(),
        'pending': <SyncDoc>[],
      };
      lastSuccess = DateTime(2026);
      enabled = true;
    }
    service = SyncService(
      remote: cloud,
      journal: journal,
      categories: categories,
      registerDevice: registerDevice,
      platform: 'linux',
      capture: (_) async => local,
      validate: (_) async {},
      apply: (next, expected) async {
        expect(local, expected);
        local = next;
      },
      needsReview: syncNeedsReview,
      isCurrent: () => true,
    );
  }

  final _Cloud cloud;
  late final SyncService service;
  SyncDoc local;
  SyncPlan? held;

  @override
  final bool configured;
  @override
  bool enabled = false;
  @override
  DateTime? lastSuccess;
  @override
  bool get busy => false;
  @override
  bool get needsAttention => false;
  @override
  Object? get error => null;

  @override
  Future<void> setEnabled(bool value) async {
    enabled = value;
    notifyListeners();
  }

  @override
  Set<SyncCategory> get categories => service.categories;
  @override
  String get alias => service.alias;
  @override
  String? get deviceId => service.deviceId;

  @override
  Future<void> setCategories(Set<SyncCategory> value) async {
    await service.setCategories(value);
    notifyListeners();
  }

  @override
  Future<void> setAlias(String value) async {
    await service.setAlias(value);
    notifyListeners();
  }

  @override
  Future<SyncPlan> preview({
    String? rollbackId,
    String? undoId,
    String? undoPath,
  }) async {
    expect(held, isNull);
    return held = await service.plan(
      rollbackId: rollbackId,
      undoId: undoId,
      undoPath: undoPath,
    );
  }

  @override
  void dismissPreview() => held = null;

  @override
  Future<void> accept(
    SyncPlan plan, {
    Map<String, bool> choices = const {},
    bool useRemote = false,
  }) async {
    expect(plan, same(held));
    await service.accept(plan, choices: choices, useRemote: useRemote);
    if (plan.first) enabled = true;
    lastSuccess = DateTime(2026, 2);
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<AppLocalizations> _show(WidgetTester tester, _Device device) async {
  addTearDown(device.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [viewSizeProvider.overrideWithValue(const Size(800, 600))],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(body: WebDavSyncPage(sync: device)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.current;
}

final _apply = find.byKey(const ValueKey('sync-apply'));
Finder _choice(int index, bool local) =>
    find.byKey(ValueKey('sync-choice-$index-$local'));

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void _expectRedacted() {
  expect(find.textContaining('private-', findRichText: true), findsNothing);
}

SyncDoc _rules(List<String> ids, {String b = 'DIRECT'}) => {
  'managedProps': {
    'rules': [
      for (final id in ids)
        {
          'id': 'private-$id',
          'value': 'DOMAIN,$id.example,${id == 'b' ? b : 'DIRECT'}',
        },
    ],
  },
};

SyncDoc _event(String id, String alias, SyncDoc before, SyncDoc after) => {
  'id': 'private-$id',
  'alias': alias,
  'device': 'private-$id',
  'delta': syncDiff(before, after),
  'inverse': syncDiff(after, before),
};

Finder _category(SyncCategory category) =>
    find.byKey(ValueKey('sync-category-${category.name}'));

void main() {
  testWidgets('missing WebDAV setup shows guidance instead of actions', (
    tester,
  ) async {
    final l = await _show(tester, _Device(configured: false));
    expect(find.text(l.syncNotConfigured), findsOneWidget);
    expect(find.text(l.syncSetup), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ListItem<Object?> &&
            widget.delegate is OpenDelegate &&
            (widget.delegate as OpenDelegate).widget is BackupAndRecovery,
      ),
      findsOneWidget,
    );
    expect(find.text(l.syncEnable), findsNothing);
    expect(find.text(l.syncPreview), findsNothing);
    expect(find.text(l.syncHistory), findsNothing);
  });

  testWidgets(
    'first enable requires preview and confirmation before publishing',
    (tester) async {
      final device = _Device();
      final l = await _show(tester, device);
      expect(find.text(l.syncDisabled), findsOneWidget);
      await _tap(tester, find.text(l.syncEnable));
      expect(find.text(l.syncFirstSync), findsOneWidget);
      expect(find.text(l.syncBootstrapWarning), findsOneWidget);
      expect(find.text(l.syncUseCloud), findsNothing);
      expect(find.text(l.syncMerge), findsOneWidget);
      await _tap(tester, _apply);
      expect(find.textContaining(l.syncJoinHint), findsOneWidget);
      await _tap(tester, find.widgetWithText(TextButton, l.cancel).last);
      expect(device.enabled, isFalse);
      expect(device.cloud.head.exists, isFalse);
      expect(device.held, isNotNull);
      await _tap(tester, find.byKey(const ValueKey('sync-cancel')));
      expect(device.held, isNull);
      expect(find.text(l.syncDisabled), findsOneWidget);
      expect(device.cloud.head.exists, isFalse);

      await _tap(tester, find.text(l.syncEnable));
      await _tap(tester, _apply);
      await _tap(tester, find.text(l.confirm));
      expect(device.cloud.head.document, device.local);
      expect(device.cloud.head.history.single['bootstrap'], isTrue);
      expect(find.text(l.syncReady), findsOneWidget);
      expect(device.held, isNull);
      await _tap(tester, find.text(l.syncEnable));
      expect(find.text(l.syncDisabled), findsOneWidget);
      await _tap(tester, find.text(l.syncEnable));
      expect(find.text(l.syncReady), findsOneWidget);
      expect(device.cloud.head.history, hasLength(1));
    },
  );

  testWidgets(
    'all conflicts require explicit choices and update both change lists',
    (tester) async {
      const cloud = RemoteState(
        exists: true,
        document: {
          'overrideDns': false,
          'profiles': [
            {'id': 'private-profile', 'url': 'https://private-cloud.invalid'},
          ],
        },
      );
      final device = _Device(
        head: cloud,
        local: const {
          'overrideDns': true,
          'profiles': [
            {'id': 'private-profile', 'url': 'https://private-local.invalid'},
          ],
        },
      );
      final l = await _show(tester, device);
      await _tap(tester, find.text(l.syncPreview));
      expect(find.text('${l.syncConflicts} · 2'), findsOneWidget);
      await tester.scrollUntilVisible(_choice(1, false), 120);
      expect(find.textContaining(l.syncSensitive), findsOneWidget);
      expect(
        find.textContaining('${l.syncLocal} · ${l.syncAdded} · ${l.enabled}'),
        findsOneWidget,
      );
      _expectRedacted();
      expect(tester.widget<FilledButton>(_apply).onPressed, isNull);
      await _tap(tester, _choice(0, true));
      expect(tester.widget<FilledButton>(_apply).onPressed, isNull);
      await _tap(tester, _choice(1, false));
      expect(tester.widget<FilledButton>(_apply).onPressed, isNotNull);
      expect(l.syncEntryCount(1), '1 entry');
      expect(find.text(l.syncEntryCount(1)), findsNWidgets(2));
      await _tap(tester, find.text(l.syncDownloadChanges));
      expect(
        find.text('${l.syncProfiles} › #1 › ${l.syncSensitive}'),
        findsOneWidget,
      );
      _expectRedacted();
      await _tap(tester, find.text(l.close));
      await _tap(tester, find.text(l.syncUploadChanges));
      expect(
        find.text('${l.syncChanged} · ${l.disabled} → ${l.enabled}'),
        findsOneWidget,
      );
      await _tap(tester, find.text(l.close));
      await _tap(tester, _apply);
      await _tap(tester, find.text(l.confirm));
      expect(device.local, {...cloud.document, 'overrideDns': true});
      expect(device.cloud.head.document, device.local);
      expect(device.cloud.head.history.single['choices'], {
        '/overrideDns': true,
        '/profiles/@private-profile/url': false,
      });
    },
  );

  testWidgets(
    'using the cloud copy drops local-only changes only after confirmation',
    (tester) async {
      const cloud = RemoteState(exists: true, document: {'overrideDns': false});
      const local = {'overrideDns': true, 'overrideNtp': true};
      final device = _Device(head: cloud, local: local);
      final l = await _show(tester, device);
      await _tap(tester, find.text(l.syncPreview));
      await _tap(tester, find.text(l.syncUseCloud));
      expect(find.byType(ChoiceChip), findsNothing);
      expect(l.syncEntryCount(2), '2 entries');
      expect(find.text(l.syncEntryCount(2)), findsOneWidget);
      expect(find.text(l.syncNoChanges), findsOneWidget);
      await _tap(tester, _apply);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining(l.syncUseCloudWarning),
        ),
        findsOneWidget,
      );
      expect(device.local, local);
      await _tap(tester, find.text(l.confirm));
      expect(device.local, cloud.document);
      expect(device.cloud.head, same(cloud));
      expect(find.text(l.syncReady), findsOneWidget);
    },
  );

  testWidgets(
    'preview distinguishes null, removal and safe rule types without showing values',
    (tester) async {
      SyncDoc settings(String domain) => {
        'managedProps': {
          'rules': [
            {'id': 'private-rule', 'value': 'DOMAIN-SUFFIX,$domain'},
          ],
        },
        'patchClashConfig': {
          'ipv6': domain == 'private-new.invalid',
          'mode': domain,
        },
      };
      final old = {...settings('private-old.invalid'), 'nodeDns': null};
      final next = {
        ...settings('private-new.invalid'),
        'overrideNtp': null,
        'managedScript': 'private-script',
      };
      final device = _Device(
        local: old,
        joined: true,
        head: RemoteState(exists: true, document: old),
      );
      device.cloud.head = RemoteState(
        exists: true,
        version: 'new',
        document: next,
      );
      final l = await _show(tester, device);
      await _tap(tester, find.text(l.syncPreview));
      expect(find.text(l.syncReviewWarning), findsOneWidget);
      await _tap(tester, find.text(l.syncDownloadChanges));
      expect(find.text('${l.syncChanged} · DOMAIN-SUFFIX'), findsOneWidget);
      _expectRedacted();
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, l.nodeDns),
          matching: find.text(l.syncRemoved),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, l.overrideNtp),
          matching: find.text(l.syncAdded),
        ),
        findsOneWidget,
      );
      final mode = find.text('${l.basicConfig} › ${l.mode}');
      await tester.scrollUntilVisible(
        mode,
        120,
        scrollable: find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Scrollable),
        ),
      );
      expect(mode, findsOneWidget);
      expect(find.text('${l.basicConfig} › IPv6'), findsOneWidget);
      _expectRedacted();
      await _tap(tester, find.text(l.close));
      await _tap(tester, _apply);
      expect(find.textContaining(l.syncDeleteWarning), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining(l.syncReviewWarning),
        ),
        findsOneWidget,
      );
      _expectRedacted();
      expect(device.local, old);
      await _tap(tester, find.text(l.confirm));
      expect(device.local, next);
    },
  );

  testWidgets('history anonymizes devices and rollback creates a new event', (
    tester,
  ) async {
    const before = {'overrideDns': false};
    const after = {'overrideDns': true};
    final delta = syncDiff(before, after);
    final head = RemoteState(
      exists: true,
      document: after,
      history: [
        {
          'id': 'private-first',
          'device': 'private-a',
          'platform': 'android',
          'bootstrap': true,
          'delta': syncDiff({}, before),
        },
        {
          'id': 'private-second',
          'device': 'private-b',
          'name': 'private-host',
          'platform': 'private-os',
          'delta': delta,
          'inverse': syncDiff(after, before),
          'edits': [
            {'device': 'private-a', 'platform': 'android', 'delta': delta},
          ],
          'alternative': {
            '/private-key': {'after': 'private-value'},
          },
        },
      ],
    );
    final device = _Device(local: after, head: head, joined: true);
    final l = await _show(tester, device);
    await _tap(tester, find.text(l.syncHistory));
    expect(device.held, isNull);
    final first = find.text('${l.syncDevice} #1 · Android');
    final second = find.text('${l.syncDevice} #2');
    expect(tester.getTopLeft(second).dy, lessThan(tester.getTopLeft(first).dy));
    _expectRedacted();
    await _tap(tester, first);
    expect(find.text(l.syncBootstrapWarning), findsOneWidget);
    expect(find.text(l.syncRollback), findsNothing);
    await _tap(tester, find.text(l.close).last);
    await _tap(tester, second);
    expect(
      find.descendant(of: find.byType(AlertDialog).last, matching: first),
      findsOneWidget,
    );
    await _tap(tester, find.text(l.syncAlternative));
    expect(find.text(l.syncFieldChanged), findsOneWidget);
    _expectRedacted();
    await _tap(tester, find.text(l.close).last);
    await _tap(tester, find.text(l.syncRollback));
    expect(device.held?.rollbackId, 'private-second');
    expect(find.text(l.syncRollbackWarning), findsOneWidget);
    await _tap(tester, _apply);
    expect(device.cloud.head, same(head));
    expect(device.local, after);
    await _tap(tester, find.text(l.confirm));
    expect(device.local, before);
    expect(device.cloud.head.document, before);
    expect(device.cloud.head.history, hasLength(3));
    expect(device.cloud.head.history.last['rollback'], 'private-second');
  });

  testWidgets(
    'sync now accepts ordinary updates but keeps script review explicit',
    (tester) async {
      const base = {'testInterval': 300};
      const next = {'testInterval': 600};
      final device = _Device(
        local: base,
        joined: true,
        head: const RemoteState(exists: true, document: base),
      );
      final l = await _show(tester, device);
      device.cloud.head = const RemoteState(
        exists: true,
        version: '1',
        document: next,
      );
      await _tap(tester, find.text(l.syncNow));
      expect(device.local, next);
      expect(device.held, isNull);
      expect(_apply, findsNothing);
      const scripted = {...next, 'managedScript': 'private-source'};
      device.cloud.head = const RemoteState(
        exists: true,
        version: '2',
        document: scripted,
      );
      await _tap(tester, find.text(l.syncNow));
      expect(device.local, next);
      expect(find.text(l.syncReviewWarning), findsOneWidget);
      await _tap(tester, _apply);
      expect(device.local, next);
      _expectRedacted();
      await _tap(tester, find.text(l.confirm));
      expect(device.local, scripted);
    },
  );

  testWidgets('sync now requires confirmation before applying DNS settings', (
    tester,
  ) async {
    const base = {'overrideDns': false};
    const next = {'overrideDns': true};
    final device = _Device(
      local: base,
      joined: true,
      head: const RemoteState(exists: true, document: base),
    );
    device.cloud.head = const RemoteState(
      exists: true,
      version: 'dns',
      document: next,
    );
    final l = await _show(tester, device);
    await _tap(tester, find.text(l.syncNow));
    expect(device.local, base);
    expect(find.text(l.syncReviewWarning), findsOneWidget);
    expect(find.text(l.syncScripts), findsNothing);
    await _tap(tester, _apply);
    expect(device.local, base);
    await _tap(tester, find.text(l.confirm));
    expect(device.local, next);
  });

  testWidgets(
    'paused scope preserves both documents and requires review when re-enabled',
    (tester) async {
      const cloud = {'overrideDns': true, 'overrideNtp': false};
      const local = {'overrideDns': false, 'overrideNtp': false};
      final device = _Device(
        local: local,
        joined: true,
        categories: defaultSyncCategories,
        head: const RemoteState(exists: true, document: cloud),
      );
      final l = await _show(tester, device);
      await _tap(tester, find.text(l.syncContents));
      expect(find.text(l.syncScopeHint), findsOneWidget);
      await _tap(tester, _category(SyncCategory.profiles));
      expect(find.text(l.syncScopeDependency), findsOneWidget);
      for (final category in [
        SyncCategory.nodes,
        SyncCategory.rules,
        SyncCategory.selection,
      ]) {
        final item = tester.widget<CheckboxListTile>(_category(category));
        expect(item.value, isFalse);
        expect(item.onChanged, isNull);
      }
      await _tap(tester, find.text(l.cancel));
      expect(device.categories, defaultSyncCategories);
      await _tap(tester, find.text(l.syncContents));
      await _tap(tester, _category(SyncCategory.dns));
      await _tap(tester, find.text(l.save));
      expect(device.categories.contains(SyncCategory.dns), isFalse);
      await _tap(tester, find.text(l.syncNow));
      expect(device.local, local);
      expect(device.cloud.head.document, cloud);
      await _tap(tester, find.text(l.syncContents));
      await _tap(tester, _category(SyncCategory.dns));
      expect(find.text(l.syncScopeReview), findsOneWidget);
      await _tap(tester, find.text(l.save));
      await _tap(tester, find.text(l.syncNow));
      expect(find.text(l.syncScopeReview), findsOneWidget);
      expect(tester.widget<FilledButton>(_apply).onPressed, isNull);
      await _tap(tester, find.text(l.syncUseCloud));
      await _tap(tester, _apply);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining(l.syncScopeReview),
        ),
        findsOneWidget,
      );
      expect(device.local, local);
      await _tap(tester, find.text(l.confirm));
      expect(device.local, cloud);
    },
  );

  testWidgets(
    'device registration supersedes aliases, refreshes, and is not rollback history',
    (tester) async {
      const data = {'overrideDns': true};
      RemoteState cloud(String alias) => RemoteState(
        exists: true,
        document: {
          ...data,
          'syncDevices': [
            {'device': 'private-a', 'alias': alias, 'platform': 'ios'},
            {'device': 'private-b', 'alias': 'Tablet', 'platform': 'android'},
          ],
        },
        history: [
          {
            'id': 'private-first',
            'device': 'private-a',
            'platform': 'ios',
            'name': 'private-host',
            'alias': 'Former alias',
            'delta': syncDiff({}, data),
          },
          {'registration': true, 'device': 'private-b', 'alias': 'Tablet'},
          {
            'id': 'private-legacy',
            'device': 'private-c',
            'platform': 'private-os',
            'alias': 'private-invalid\u202e',
            'name': 'private-host',
          },
        ],
      );
      final device = _Device(
        head: cloud('Phone'),
        joined: true,
        registerDevice: true,
      );
      final l = await _show(tester, device);
      await _tap(tester, find.text(l.syncDevices));
      expect(device.held, isNull);
      expect(find.text('Phone · iOS'), findsOneWidget);
      expect(find.text('Tablet · Android'), findsOneWidget);
      expect(find.textContaining('Former alias'), findsNothing);
      _expectRedacted();
      device.cloud.head = cloud('Work');
      await _tap(tester, find.text(l.syncRefresh));
      expect(find.text('Work · iOS'), findsOneWidget);
      expect(find.text('Phone · iOS'), findsNothing);
      await _tap(tester, find.byKey(const ValueKey('sync-alias')));
      await tester.enterText(find.byType(TextFormField), 'A' * 33);
      await _tap(tester, find.text(l.submit));
      expect(device.alias, isEmpty);
      expect(find.byType(TextFormField), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '  Laptop  ');
      await _tap(tester, find.text(l.submit));
      expect(device.alias, 'Laptop');
      expect(find.text('${l.syncAlias} · Laptop'), findsOneWidget);
      await _tap(tester, find.text(l.close));
      await _tap(tester, find.text(l.syncNow));
      expect(device.cloud.head.history.last['registration'], isTrue);
      expect(device.cloud.head.history.last['alias'], 'Laptop');
      expect(device.cloud.head.history.last.containsKey('name'), isFalse);
      await _tap(tester, find.text(l.syncHistory));
      expect(find.text('Work · iOS'), findsOneWidget);
      expect(find.textContaining('Tablet'), findsNothing);
      expect(find.textContaining('Former alias'), findsNothing);
      _expectRedacted();
      await _tap(tester, find.text(l.close));
      await _tap(tester, find.text(l.syncDevices));
      await _tap(tester, find.byKey(const ValueKey('sync-alias')));
      await _tap(tester, find.text(l.reset));
      expect(device.alias, isEmpty);
      await _tap(tester, find.text(l.close));
    },
  );

  testWidgets('retaining a deleted rule can expose a second order conflict', (
    tester,
  ) async {
    final base = _rules(['a', 'b', 'c']);
    final local = _rules(['c', 'a']);
    final remote = _rules(['a', 'b', 'c'], b: 'REJECT');
    final device = _Device(
      local: local,
      joined: true,
      head: RemoteState(exists: true, document: base),
    );
    device.cloud.head = RemoteState(
      exists: true,
      document: remote,
      version: 'next',
    );
    final l = await _show(tester, device);
    await _tap(tester, find.text(l.syncNow));
    expect(
      device.held?.conflicts.single.path,
      '/managedProps/rules/@private-b',
    );
    expect(_choice(1, false), findsNothing);
    expect(find.textContaining('b.example'), findsNothing);
    await _tap(tester, find.text(l.syncDetails));
    expect(
      find.text('${l.syncBefore} · DOMAIN,b.example,DIRECT'),
      findsOneWidget,
    );
    expect(
      find.text('${l.syncRemote} · DOMAIN,b.example,REJECT'),
      findsOneWidget,
    );
    await _tap(tester, find.text(l.syncHideDetails));
    await _tap(tester, _choice(0, false));
    expect(_choice(1, false), findsOneWidget);
    expect(tester.widget<FilledButton>(_apply).onPressed, isNull);
    expect(find.textContaining(' → #'), findsNWidgets(3));
    _expectRedacted();
    await _tap(tester, _choice(1, true));
    expect(tester.widget<FilledButton>(_apply).onPressed, isNotNull);
    await _tap(tester, _choice(0, true));
    expect(_choice(1, false), findsNothing);
    await _tap(tester, _choice(0, false));
    expect(tester.widget<FilledButton>(_apply).onPressed, isNull);
    await _tap(tester, _choice(1, false));
    await _tap(tester, _apply);
    expect(device.local, remote);
    expect(device.cloud.head.history.last['choices'], {
      '/managedProps/rules/@private-b': false,
      '/managedProps/rules/#order': false,
    });
  });

  testWidgets('reference conflicts offer keep or unlink without showing IDs', (
    tester,
  ) async {
    const base = {
      'profiles': [
        {'id': 'private-p'},
      ],
      'nodes': <SyncDoc>[],
    };
    const local = {'profiles': <SyncDoc>[], 'nodes': <SyncDoc>[]};
    const remote = {
      'profiles': [
        {'id': 'private-p'},
      ],
      'nodes': [
        {
          'id': 'private-n',
          'bindings': {
            'private-p': {'all': true},
          },
        },
      ],
    };
    final device = _Device(
      local: local,
      joined: true,
      head: const RemoteState(exists: true, document: base),
    );
    device.cloud.head = const RemoteState(
      exists: true,
      document: remote,
      version: 'next',
    );
    final l = await _show(tester, device);
    await _tap(tester, find.text(l.syncNow));
    expect(find.text(l.syncDependency), findsOneWidget);
    expect(find.textContaining(l.syncRemoveLinks), findsOneWidget);
    expect(find.textContaining(l.syncKeepLinked), findsOneWidget);
    expect(tester.widget<FilledButton>(_apply).onPressed, isNull);
    _expectRedacted();
    await _tap(tester, _choice(0, false));
    await _tap(tester, _apply);
    expect(device.local, remote);
  });

  testWidgets('choosing the cloud cannot break a paused node binding', (
    tester,
  ) async {
    const local = {
      'profiles': [
        {'id': 'private-p'},
      ],
      'nodes': [
        {
          'id': 'private-n',
          'bindings': {
            'private-p': {'all': true},
          },
        },
      ],
    };
    final device = _Device(
      local: local,
      categories: const {SyncCategory.profiles},
      head: const RemoteState(
        exists: true,
        document: {'profiles': <SyncDoc>[]},
      ),
    );
    final l = await _show(tester, device);
    await _tap(tester, find.text(l.syncPreview));
    await _tap(tester, find.text(l.syncUseCloud));
    expect(find.text(l.syncPausedUndo), findsOneWidget);
    expect(tester.widget<FilledButton>(_apply).onPressed, isNull);
    expect(device.local, local);
    await _tap(tester, find.text(l.syncUseCloud));
    expect(find.text(l.syncPausedUndo), findsNothing);
    expect(tester.widget<FilledButton>(_apply).onPressed, isNotNull);
    await _tap(tester, find.byKey(const ValueKey('sync-cancel')));
    expect(device.held, isNull);
  });

  testWidgets(
    'rule comparison is explicit, three-way and never renders other fields',
    (tester) async {
      SyncDoc doc(String side) => {
        'managedProps': {
          'rules': [
            {
              'id': 'private-id',
              'value': 'DOMAIN-SUFFIX,$side.example,DIRECT',
              'password': 'DOMAIN,private-$side,DIRECT',
            },
            {
              'id': 'private-url',
              'value': 'DOMAIN,https://private-$side.invalid,DIRECT',
            },
          ],
        },
        'managedScript': 'DOMAIN,private-$side,DIRECT',
      };
      final device = _Device(
        local: doc('local'),
        joined: true,
        head: RemoteState(exists: true, document: doc('base')),
      );
      device.cloud.head = RemoteState(
        exists: true,
        document: doc('remote'),
        version: 'next',
      );
      final l = await _show(tester, device);
      await _tap(tester, find.text(l.syncPreview));
      await tester.scrollUntilVisible(find.text(l.syncDetails), 110);
      expect(find.textContaining('.example'), findsNothing);
      await _tap(tester, find.text(l.syncDetails));
      expect(
        find.text('${l.syncBefore} · DOMAIN-SUFFIX,base.example,DIRECT'),
        findsOneWidget,
      );
      expect(
        find.text('${l.syncLocal} · DOMAIN-SUFFIX,local.example,DIRECT'),
        findsOneWidget,
      );
      expect(
        find.text('${l.syncRemote} · DOMAIN-SUFFIX,remote.example,DIRECT'),
        findsOneWidget,
      );
      expect(find.text(l.syncDetails), findsNothing);
      _expectRedacted();
      await _tap(tester, find.text(l.syncHideDetails));
      expect(find.textContaining('.example'), findsNothing);
      await tester.scrollUntilVisible(find.text(l.syncUploadChanges), -120);
      await _tap(tester, find.text(l.syncUploadChanges));
      await _tap(tester, find.text(l.syncDetails).last);
      expect(
        find.textContaining('DOMAIN-SUFFIX,remote.example,DIRECT'),
        findsOneWidget,
      );
      expect(
        find.textContaining('DOMAIN-SUFFIX,local.example,DIRECT'),
        findsOneWidget,
      );
      _expectRedacted();
    },
  );

  testWidgets('undo restores one field, not siblings or later changes', (
    tester,
  ) async {
    const base = {'overrideDns': true, 'overrideNtp': false};
    const edited = {'overrideDns': false, 'overrideNtp': true};
    const next = {...edited, 'nodeDns': true};
    final head = RemoteState(
      exists: true,
      document: next,
      history: [
        _event('first', 'Phone', base, edited),
        _event('later', 'Tablet', edited, next),
      ],
    );
    final device = _Device(local: next, joined: true, head: head);
    final l = await _show(tester, device);
    await _tap(tester, find.text(l.syncHistory));
    await _tap(tester, find.text('Phone'));
    await _tap(tester, find.byKey(const ValueKey('sync-event-changes')));
    expect(find.text(l.syncUndo), findsNWidgets(2));
    await _tap(
      tester,
      find.descendant(
        of: find.widgetWithText(ListTile, l.overrideDns),
        matching: find.text(l.syncUndo),
      ),
    );
    expect(device.held?.undoId, 'private-first');
    expect(device.held?.undoPath, '/overrideDns');
    expect(device.held?.rollbackId, isNull);
    expect(find.text(l.syncUndoWarning), findsOneWidget);
    await _tap(tester, _apply);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining(l.syncUndoWarning),
      ),
      findsOneWidget,
    );
    expect(device.local, next);
    expect(device.cloud.head, same(head));
    await _tap(tester, find.text(l.confirm));
    expect(device.local, {...next, 'overrideDns': true});
    expect(device.cloud.head.document, device.local);
    expect(device.cloud.head.history, hasLength(3));
    expect(device.cloud.head.history.last['undo'], 'private-first');
    expect(device.cloud.head.history.last['undoPath'], '/overrideDns');
  });

  testWidgets(
    'undo of a later-edited rule distinguishes current and prior values',
    (tester) async {
      final base = _rules(['b']);
      final edited = _rules(['b'], b: 'REJECT');
      final current = _rules(['b'], b: 'PROXY');
      final head = RemoteState(
        exists: true,
        document: current,
        history: [
          _event('first', 'Phone', base, edited),
          _event('later', 'Tablet', edited, current),
        ],
      );
      final device = _Device(local: current, joined: true, head: head);
      final l = await _show(tester, device);
      await _tap(tester, find.text(l.syncHistory));
      await _tap(tester, find.text('Phone'));
      await _tap(tester, find.byKey(const ValueKey('sync-event-changes')));
      await _tap(tester, find.text(l.syncUndo));
      expect(tester.widget<FilledButton>(_apply).onPressed, isNull);
      await _tap(tester, find.text(l.syncDetails));
      expect(
        find.text('${l.syncKeepCurrent} · DOMAIN,b.example,PROXY'),
        findsOneWidget,
      );
      expect(
        find.text('${l.syncUndoTarget} · DOMAIN,b.example,DIRECT'),
        findsOneWidget,
      );
      _expectRedacted();
      await _tap(tester, _choice(0, false));
      await _tap(tester, _apply);
      await _tap(tester, find.text(l.confirm));
      expect(device.local, base);
      expect(device.cloud.head.document, base);
    },
  );

  testWidgets('a stale preview is released and must be recomputed', (
    tester,
  ) async {
    final device = _Device();
    final l = await _show(tester, device);
    await _tap(tester, find.text(l.syncPreview));
    device.local = {'overrideDns': false};
    await _tap(tester, _apply);
    await _tap(tester, find.text(l.confirm));
    expect(find.text(l.syncStaleError), findsOneWidget);
    expect(_apply, findsNothing);
    expect(device.held, isNull);
    expect(device.cloud.head.exists, isFalse);
    await _tap(tester, find.text(l.syncPreview));
    await _tap(tester, _apply);
    await _tap(tester, find.text(l.confirm));
    expect(find.text(l.syncStaleError), findsNothing);
    expect(device.cloud.head.document, {'overrideDns': false});
  });

  testWidgets('failed requests offer safe localized guidance and allow retry', (
    tester,
  ) async {
    final device = _Device();
    final l = await _show(tester, device);
    device.cloud.failure = StateError('https://private-endpoint.invalid');
    await _tap(tester, find.text(l.syncPreview));
    expect(find.text(l.syncError), findsOneWidget);
    _expectRedacted();
    device.cloud.failure = const SyncTransportError(statusCode: 401);
    await _tap(tester, find.text(l.syncPreview));
    expect(find.text(l.syncAuthError), findsOneWidget);
    device.cloud.failure = const SyncCorruptData(missingHead: true);
    await _tap(tester, find.text(l.syncPreview));
    expect(find.text(l.syncMissingRemote), findsOneWidget);
    expect(find.text(l.syncDataError), findsNothing);
    device.cloud.failure = const SyncCorruptData();
    await _tap(tester, find.text(l.syncPreview));
    expect(find.text(l.syncMissingRemote), findsNothing);
    expect(find.text(l.syncDataError), findsOneWidget);
    device.cloud.failure = null;
    await _tap(tester, find.text(l.syncHistory));
    expect(find.text(l.syncNoHistory), findsOneWidget);
    expect(find.text(l.syncAuthError), findsNothing);
    expect(device.held, isNull);
  });

  testWidgets(
    'leaving during a pull releases the late preview without publishing',
    (tester) async {
      final device = _Device();
      final l = await _show(tester, device);
      final pending = device.cloud.pending = Completer<void>();
      await tester.tap(find.text(l.syncPreview));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
      await tester.pumpWidget(const SizedBox());
      pending.complete();
      await tester.pumpAndSettle();
      expect(device.held, isNull);
      expect(device.enabled, isFalse);
      expect(device.cloud.head.exists, isFalse);
    },
  );
}
