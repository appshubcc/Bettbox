import 'dart:async';

import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/sync/device_sync.dart';
import 'package:bett_box/sync/document.dart';
import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/sync/remote.dart';
import 'package:bett_box/sync/service.dart';
import 'package:bett_box/views/webdav_sync.dart';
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
      platform: 'linux',
      label: 'private-host',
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
  Future<SyncPlan> preview({String? rollbackId}) async {
    expect(held, isNull);
    return held = await service.plan(rollbackId: rollbackId);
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

void main() {
  testWidgets('missing WebDAV setup shows guidance instead of actions', (
    tester,
  ) async {
    final l = await _show(tester, _Device(configured: false));
    expect(find.text(l.syncNotConfigured), findsOneWidget);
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
      expect(find.text('1 ${l.entries}'), findsNWidgets(2));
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
      expect(find.text('2 ${l.entries}'), findsOneWidget);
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
