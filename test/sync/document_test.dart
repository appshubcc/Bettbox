import 'dart:convert';
import 'dart:io';

import 'package:bett_box/common/managed_script.dart'
    show ManagedScript, managedScriptId;
import 'package:bett_box/models/models.dart';
import 'package:bett_box/sync/document.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('configuration projection', () {
    late Config defaults;
    late Config config;

    setUp(() {
      defaults = Config(themeProps: const ThemeProps());
      config = defaults.copyWith(
        currentProfileId: 'local-profile',
        profiles: [
          Profile(
            id: 'local-profile',
            label: 'Local rules',
            autoUpdateDuration: const Duration(hours: 6),
            overrideData: const OverrideData(
              enable: true,
              rule: OverrideRule(
                addedRules: [
                  Rule(id: 'override-1', value: 'DOMAIN,example.org'),
                ],
              ),
            ),
            ageSecretKey: 'private-age-key',
          ),
          Profile(
            id: 'remote-profile',
            label: 'Subscription',
            url: 'https://example.org/sub.yaml',
            autoUpdateDuration: const Duration(hours: 12),
            lastUpdateDate: DateTime.utc(2026, 1, 2),
            subscriptionInfo: const SubscriptionInfo(upload: 12),
          ),
        ],
        nodes: [
          ProxyNode(
            id: 'node-1',
            proxy: {
              'name': 'Node 1',
              'type': 'ss',
              'server': 'edge.example.org',
            },
            bindings: const {'local-profile': NodeBinding(all: true)},
          ),
        ],
        scriptProps: ScriptProps(
          scripts: [
            const Script(
              id: 'script-1',
              label: 'Policy script',
              url: 'https://example.org/script.js',
              content: 'obsolete embedded text',
              customOptions: {'enabled': true},
            ),
          ],
        ),
        managedProps: ManagedProps(
          options: const {'region': true},
          routes: const [
            CustomRoute(id: 'route-1', name: 'Work', sets: ['manual']),
          ],
          customRegions: const [CustomRegion(name: 'north', regex: '^North')],
          rules: const [Rule(id: 'rule-1', value: 'DOMAIN-SUFFIX,example.org')],
        ),
        appSetting: const AppSettingProps(locale: 'ja', toolboxTiles: ['ip']),
      );
    });

    test('projects real Config JSON maps and portable resources', () {
      final serialized = syncJsonMap(config.toJson());
      expect(serialized['profiles'], isA<List<dynamic>>());
      expect(serialized['scriptProps'], isA<Map<String, dynamic>>());
      expect(serialized['managedProps'], isA<Map<String, dynamic>>());
      expect(
        (serialized['scriptProps'] as Map)['scripts'],
        isA<List<dynamic>>(),
      );

      final doc = projectSyncDocumentFromJson(
        serialized,
        defaults.toJson(),
        profileFiles: const {'local-profile': 'proxies: []\nrules: []\n'},
        scriptBodies: const {'script-1': 'return true;'},
        baseline: const {
          'futureRoot': {'revision': 9},
        },
      );

      expect(doc['futureRoot'], {'revision': 9});
      expect(
        (doc['profiles'] as List).cast<Map<String, dynamic>>().map(
          (row) => row['id'],
        ),
        ['local-profile', 'remote-profile'],
      );
      final local = (doc['profiles'] as List).first as Map;
      expect(local['file'], 'proxies: []\nrules: []\n');
      expect(local.containsKey('ageSecretKey'), isFalse);
      expect(doc.containsKey('dav'), isFalse);
      expect(doc.containsKey('windowProps'), isFalse);
      final sub = (doc['profiles'] as List).last as Map;
      expect(sub.containsKey('lastUpdateDate'), isFalse);
      expect(sub.containsKey('subscriptionInfo'), isFalse);
      final script =
          ((doc['scriptProps'] as Map)['scripts'] as List).single as Map;
      expect(script['content'], 'return true;');
      expect(script.containsKey('digest'), isFalse);
      // null means use defaults, whereas an explicit [] disables all regions.
      expect(doc['managedProps'], containsPair('regions', null));
      expect(
        (doc['managedProps'] as Map)['customRegions'],
        contains(containsPair('id', 'north')),
      );
      validateSyncData(doc);
      final restored = Config.fromJson(
        restoreSyncConfig(serialized, doc, syncJsonMap(defaults.toJson())),
      );
      expect(restored.managedProps.regions, isNull);
      expect(
        restored.managedProps.customRegions,
        config.managedProps.customRegions,
      );
      expect(restored.profiles.first.ageSecretKey, 'private-age-key');
      expect(
        restored.profiles.last.subscriptionInfo,
        config.profiles.last.subscriptionInfo,
      );
      expect(restored.currentProfileId, 'local-profile');
      expect(restored.nodes, config.nodes);
      expect(
        projectSyncDocumentFromJson(
          restored.toJson(),
          defaults.toJson(),
          profileFiles: const {'local-profile': 'proxies: []\nrules: []\n'},
          scriptBodies: const {'script-1': 'return true;'},
          baseline: doc,
        ),
        doc,
      );
    });

    test('keeps baseline unknown fields in model-backed records', () {
      final doc = projectSyncDocumentFromJson(
        config.toJson(),
        defaults.toJson(),
        profileFiles: const {'local-profile': 'proxies: []\nrules: []\n'},
        scriptBodies: const {'script-1': 'return true;'},
        baseline: const {
          'profiles': [
            {
              'id': 'local-profile',
              'futureProfileOption': {'enabled': true},
            },
          ],
          'nodes': [
            {'id': 'node-1', 'futureNodeOption': 'kept'},
          ],
        },
      );
      expect(((doc['profiles'] as List).first as Map)['futureProfileOption'], {
        'enabled': true,
      });
      expect(
        ((doc['nodes'] as List).single as Map)['futureNodeOption'],
        'kept',
      );
    });

    test(
      'retains nested future options when known settings return to defaults',
      () {
        const future = {
          'futureClash': true,
          'dns': {
            'futureKey': {'mode': 'new'},
            'fallback-filter': {
              'futureFilter': ['new'],
            },
          },
          'ntp': {'futureClock': 9},
        };
        final baseline = {
          'patchClashConfig': {
            ...future,
            'dns': {
              ...(future['dns']! as Map<String, dynamic>),
              'enable': false,
              'listen': 'local only',
              'use-system-hosts': false,
              'nameserver-policy': {'old.example': 'removed'},
            },
            'hosts': {'old.example': 'removed'},
          },
        };
        final local = syncJsonMap(defaults.toJson());
        final doc = projectSyncDocument(
          local,
          local,
          profileFiles: const {},
          scriptBodies: const {},
          baseline: baseline,
        );
        expect(doc['patchClashConfig'], future);
        validateSyncData(doc);
        final restored = Config.fromJson(restoreSyncConfig(local, doc, local));
        expect(restored.patchClashConfig.dns, defaults.patchClashConfig.dns);
        expect(
          projectSyncDocumentFromJson(
            restored.toJson(),
            local,
            profileFiles: const {},
            scriptBodies: const {},
            baseline: doc,
          ),
          doc,
        );
        final changed = defaults.copyWith.patchClashConfig(ipv6: false);
        final withSibling = projectSyncDocumentFromJson(
          changed.toJson(),
          local,
          profileFiles: const {},
          scriptBodies: const {},
          baseline: doc,
        );
        expect(withSibling['patchClashConfig'], {...future, 'ipv6': false});
      },
    );

    test('maps selections and local-only bindings to the new source ID', () {
      final profile = config.profiles.last.copyWith(
        selectedMap: const {'region/group': 'Tokyo', 'B': 'Boston'},
      );
      final source = config.copyWith(
        currentProfileId: profile.id,
        profiles: [profile],
        nodes: [
          ProxyNode(
            id: 'private-node',
            proxy: {'type': 'tailscale', 'name': 'Overlay'},
            bindings: {profile.id: const NodeBinding(all: true)},
          ),
        ],
      );
      final serialized = syncJsonMap(source.toJson());
      final standard = syncJsonMap(defaults.toJson());
      final doc = projectSyncDocument(
        serialized,
        standard,
        profileFiles: {profile.id: 'never share a subscription body'},
        scriptBodies: const {},
        baseline: const {
          'nodeSelections': {
            'remote-profile': {'stale': 'gone'},
            'obsolete': {'stale': 'gone'},
          },
        },
      );
      validateSyncData(doc);
      final row = (doc['profiles'] as List).single as Map;
      expect(row, isNot(contains('file')));
      expect(row, isNot(contains('selectedMap')));
      expect(doc['nodeSelections'], {profile.id: profile.selectedMap});
      expect(doc['nodes'], isEmpty);
      final aligned = alignSyncIdentities(doc, {
        'profiles': [
          {'id': 'cloud', 'url': '${profile.url}#tag'},
        ],
      });
      validateSyncData(aligned);
      expect(aligned['nodeSelections'], {'cloud': profile.selectedMap});
      final restored = Config.fromJson(
        restoreSyncConfig(serialized, aligned, standard),
      );
      expect(restored.currentProfileId, 'cloud');
      expect(restored.profiles.single.selectedMap, profile.selectedMap);
      expect(
        restored.profiles.single.subscriptionInfo,
        profile.subscriptionInfo,
      );
      expect(restored.nodes.single.bindings, {
        'cloud': const NodeBinding(all: true),
      });
      final cleared = {...aligned}..remove('nodeSelections');
      final updated = Config.fromJson(
        restoreSyncConfig(serialized, cleared, standard),
      );
      expect(updated.profiles.single.selectedMap, isEmpty);
      expect(
        projectSyncDocumentFromJson(
          updated.toJson(),
          standard,
          profileFiles: const {},
          scriptBodies: const {},
          baseline: aligned,
        ),
        isNot(contains('nodeSelections')),
      );
      for (final invalid in [
        {
          'missing': {'group': 'node'},
        },
        {
          'cloud': {'group': 1},
        },
        {'cloud': 'bad'},
        null,
      ]) {
        expect(
          () => validateSyncData({...aligned, 'nodeSelections': invalid}),
          throwsFormatException,
        );
      }
    });

    test('reviews new network inputs but not ordinary rules and bindings', () {
      const subscription = {'id': 'sub', 'url': 'https://example.org/a'};
      const proxy = {'server': 'example.org', 'type': 'ss', 'name': 'A'};
      const node = {'id': 'node', 'proxy': proxy};
      const base = {
        'profiles': [subscription],
        'nodes': [node],
      };
      expect(
        syncNeedsReview(base, {
          'profiles': [
            {...subscription, 'label': 'renamed'},
          ],
          'nodes': [
            {
              ...node,
              'bindings': {
                'sub': {'all': true},
              },
              'scriptEnable': false,
            },
          ],
          'managedProps': {
            'rules': [
              {'id': 'r', 'value': 'DOMAIN,example.org,DIRECT'},
            ],
          },
          'patchClashConfig': {
            'rule': ['MATCH,DIRECT'],
          },
          'nodeSelections': {
            'sub': {'group': 'A'},
          },
        }),
        isFalse,
      );
      expect(syncNeedsReview(base, {...base, 'profiles': []}), isFalse);
      expect(
        syncNeedsReview({
          'profiles': [
            {...subscription, 'autoUpdate': false},
          ],
        }, {}),
        isTrue,
      );
      for (final change in <Map<String, dynamic>>[
        {
          'profiles': [
            subscription,
            {'id': 'new', 'url': 'https://example.org/new'},
          ],
        },
        {
          'profiles': [
            {...subscription, 'url': 'https://example.org/b'},
          ],
        },
        {
          'profiles': [
            {...subscription, 'skipCertVerify': true},
          ],
        },
        {
          'profiles': [
            {...subscription, 'userAgent': 'new'},
          ],
        },
        {
          'profiles': [
            {...subscription, 'scriptId': 'script'},
          ],
        },
        {
          'profiles': [
            subscription,
            {'id': 'f', 'file': 'proxies: []'},
          ],
        },
        {
          'scriptProps': {
            'scripts': [
              {'id': 's', 'content': 'return 0;'},
            ],
          },
        },
        {'managedScript': 'return 1;'},
        {
          'nodes': [
            {
              ...node,
              'proxy': {...proxy, 'server': 'new.example'},
            },
          ],
        },
        {
          'patchClashConfig': {
            'hosts': {'example.org': '127.0.0.1'},
          },
        },
        {
          'patchClashConfig': {
            'dns': {
              'nameserver': ['new.example'],
            },
          },
        },
        {
          'patchClashConfig': {
            'geox-url': {'mmdb': 'https://example.org/geodata'},
          },
        },
        {
          'managedProps': {
            'routes': [
              {
                'sets': ['domain:https://example.org/rules'],
              },
            ],
          },
        },
      ]) {
        expect(
          syncNeedsReview(base, {...base, ...change}),
          isTrue,
          reason: change.keys.single,
        );
      }
    });

    test(
      'rejects unsafe identities, invalid references, and executable paths',
      () {
        expect(
          () => SyncAssetStore.profile('../escape'),
          throwsFormatException,
        );
        expect(
          () => validateSyncProfileFile('external-controller: 0.0.0.0:9090\n'),
          throwsFormatException,
        );
        final broken = projectSyncDocumentFromJson(
          config
              .copyWith(
                profiles: [
                  config.profiles.first.copyWith(scriptId: 'missing-script'),
                ],
                scriptProps: const ScriptProps(),
                nodes: const [],
              )
              .toJson(),
          defaults.toJson(),
          profileFiles: const {'local-profile': 'proxies: []\nrules: []\n'},
          scriptBodies: const {},
        );
        ((broken['profiles'] as List).first as Map)['scriptId'] =
            'missing-script';
        expect(() => validateSyncData(broken), throwsFormatException);
      },
    );

    test('asks before a changed executable script or profile file', () {
      final base = projectSyncDocumentFromJson(
        config.toJson(),
        defaults.toJson(),
        profileFiles: const {'local-profile': 'proxies: []\nrules: []\n'},
        scriptBodies: const {'script-1': 'return true;'},
      );
      final safe = Map<String, dynamic>.from(base);
      safe['managedProps'] = Map<String, dynamic>.from(
        base['managedProps'] as Map,
      )..['options'] = {'region': false};
      expect(syncNeedsReview(base, safe), isFalse);
      final changed = Map<String, dynamic>.from(base);
      changed['scriptProps'] = {
        'scripts': [
          {
            'id': 'script-1',
            'label': 'Policy script',
            'content': 'return false;',
          },
        ],
      };
      expect(syncNeedsReview(base, changed), isTrue);
    });
  });

  group('resource replacement', () {
    test('restores original file after persistence callback fails', () async {
      final root = await Directory.systemTemp.createTemp('bettbox-sync-doc-');
      addTearDown(() => root.delete(recursive: true));
      final file =
          File(
              '${root.path}${Platform.pathSeparator}scripts${Platform.pathSeparator}script-1.js',
            )
            ..parent.createSync(recursive: true)
            ..writeAsStringSync('original');
      var restoreCalled = false;
      await expectLater(
        SyncAssetStore(root.path).replace(
          const {'scripts/script-1.js': 'replacement'},
          commit: () async => throw StateError('persistence failed'),
          restore: () async => restoreCalled = true,
        ),
        throwsStateError,
      );
      expect(restoreCalled, isTrue);
      expect(file.readAsStringSync(), 'original');
    });
  });

  group('on-disk asset transactions', () {
    late Directory root;
    late SyncAssetStore store;
    File file(String path, [Directory? home]) =>
        File(p.join((home ?? root).path, path));
    File write(String path, String content, [Directory? home]) =>
        file(path, home)
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(content, flush: true);
    Future<void> done() async {}
    setUp(() {
      root = Directory.systemTemp.createTempSync('bettbox-assets-');
      addTearDown(() => root.delete(recursive: true));
      store = SyncAssetStore(root.path);
    });

    test(
      'checks the custom managed body without reading an unrelated file',
      () {
        const custom = ManagedProps(syncedVersion: 'custom:example');
        expect(ManagedScript.isCustom(const ManagedProps()), isFalse);
        expect(ManagedScript.isCustom(custom), isTrue);
        final path = SyncAssetStore.script(managedScriptId);
        expect(path, 'scripts/managed.js');
        expect(() => store.readRequired(path), throwsFormatException);
        final managed = write(path, 'return 42;');
        expect(store.readRequired(path), 'return 42;');
        managed.writeAsStringSync('x' * (syncScriptBytes + 1));
        expect(() => store.readRequired(path), throwsFormatException);
        managed.deleteSync();
        if (Platform.isWindows) {
          Directory(managed.path).createSync();
        } else {
          Link(managed.path).createSync(write('other.js', 'other').path);
        }
        expect(() => store.readRequired(path), throwsFormatException);
      },
    );

    const url = 'https://example.org/sub';
    Map<String, dynamic> subscription(String id, [String source = url]) => {
      'profiles': [
        {'id': id, 'url': source, 'autoUpdate': false},
      ],
    };

    test(
      'moves only matching URL bodies locally and refuses a colliding ID',
      () async {
        final bytes = [
          0xef,
          0xbb,
          0xbf,
          ...utf8.encode('proxies: []\r\n# edited locally\r\n'),
        ];
        final old = write('profiles/old.yaml', '')..writeAsBytesSync(bytes);
        final destination = write('profiles/new.yaml', 'other edits');
        Future<void> apply() => store.replace(
          {},
          before: subscription('old'),
          document: subscription('new', '$url#fragment'),
          commit: done,
          restore: done,
        );
        await expectLater(apply(), throwsA(isA<FileSystemException>()));
        expect(old.readAsBytesSync(), bytes);
        expect(destination.readAsStringSync(), 'other edits');
        destination.deleteSync();
        await apply();
        expect(old.existsSync(), isFalse);
        expect(destination.readAsBytesSync(), bytes);
        expect(
          Directory(p.join(root.path, 'sync-recovery')).existsSync(),
          isFalse,
        );
      },
    );

    test('keeps five displaced bodies outside shared resources, never local deletes', () async {
      for (var i = 0; i < 6; i++) {
        write('profiles/sub-$i.yaml', 'local edit $i');
        await store.replace(
          {},
          before: subscription('sub-$i'),
          document: i.isEven
              ? subscription('sub-$i', '$url-2')
              : {'profiles': []},
          commit: done,
          restore: done,
        );
        expect(file('profiles/sub-$i.yaml').existsSync(), isFalse);
      }
      final recovery = Directory(p.join(root.path, 'sync-recovery'));
      final copies = recovery.listSync().whereType<File>().toList();
      expect(copies, hasLength(5));
      expect(
        copies.map((copy) => copy.readAsStringSync()),
        unorderedEquals([for (var i = 1; i <= 5; i++) 'local edit $i']),
      );
      write('profiles/unreferenced.yaml', 'not in config');
      await store.replace(
        {},
        before: {},
        document: {},
        commit: done,
        restore: done,
      );
      expect(
        file('profiles/unreferenced.yaml').readAsStringSync(),
        'not in config',
      );
      expect(
        recovery.listSync().map((file) => file.path),
        unorderedEquals(copies.map((file) => file.path)),
      );
    });

    test('rolls back multiple replacements, creation, deletion and URL rename on failure', () async {
      write('scripts/a.js', 'old script');
      write('scripts/b.js', 'removed script');
      write('profiles/old.yaml', 'hand-edited subscription');
      final before = subscription('old');
      var restored = false;
      await expectLater(
        store.replace(
          {
            'scripts/a.js': 'new',
            'scripts/b.js': null,
            'scripts/c.js': 'created',
          },
          before: before,
          document: subscription('new'),
          commit: () async {
            write('config.json', jsonEncode(subscription('new')));
            expect(
              file('profiles/new.yaml').readAsStringSync(),
              'hand-edited subscription',
            );
            expect(file('scripts/b.js').existsSync(), isFalse);
            expect(file('scripts/c.js').readAsStringSync(), 'created');
            throw StateError('simulated failure');
          },
          restore: () async => restored = true,
        ),
        throwsStateError,
      );
      expect(restored, isTrue);
      expect(file('scripts/a.js').readAsStringSync(), 'old script');
      expect(file('scripts/b.js').readAsStringSync(), 'removed script');
      expect(file('scripts/c.js').existsSync(), isFalse);
      expect(
        file('profiles/old.yaml').readAsStringSync(),
        'hand-edited subscription',
      );
      expect(file('profiles/new.yaml').existsSync(), isFalse);
      expect(jsonDecode(file('config.json').readAsStringSync()), before);
    });

    // Snapshot real, flushed files while the commit callback is running. Each
    // copy models a filesystem left behind at a different crash boundary.
    Future<Directory> snapshot() async {
      final copy = Directory(p.join(root.path, 'restart'));
      write('scripts/a.js', 'old');
      write('scripts/remove.js', 'remove');
      write('profiles/old.yaml', 'edited locally');
      await store.replace(
        {
          'scripts/a.js': 'new',
          'scripts/remove.js': null,
          'scripts/added.js': 'added',
        },
        before: subscription('old'),
        document: subscription('new'),
        commit: () async {
          write('config.json', jsonEncode(subscription('new')));
          final files = root
              .listSync(recursive: true)
              .whereType<File>()
              .toList();
          for (final source in files) {
            if (source.path.endsWith('.lock')) continue;
            final target = file(p.relative(source.path, from: root.path), copy);
            target.parent.createSync(recursive: true);
            source.copySync(target.path);
          }
        },
        restore: done,
      );
      return copy;
    }

    test(
      'recovers a crash between saves even if config is already replaced',
      () async {
        final copy = await snapshot();
        final restart = SyncAssetStore(copy.path);
        restart.recover();
        expect(
          jsonDecode(file('config.json', copy).readAsStringSync()),
          subscription('old'),
        );
        expect(file('scripts/a.js', copy).readAsStringSync(), 'old');
        expect(file('scripts/remove.js', copy).readAsStringSync(), 'remove');
        expect(file('scripts/added.js', copy).existsSync(), isFalse);
        expect(
          file('profiles/old.yaml', copy).readAsStringSync(),
          'edited locally',
        );
        expect(file('profiles/new.yaml', copy).existsSync(), isFalse);
        write('scripts/a.js', 'post-restart edits', copy);
        restart.recover();
        expect(
          file('scripts/a.js', copy).readAsStringSync(),
          'post-restart edits',
        );
      },
    );

    test(
      'resumes after a crash between file renames and during rollback',
      () async {
        final copy = await snapshot();
        // First row is between old -> backup and staged -> target; second
        // is already restored, third was never installed (or already undone).
        file(
          'scripts/a.js',
          copy,
        ).renameSync(file('.sync-assets/0.new', copy).path);
        file(
          '.sync-assets/1.old',
          copy,
        ).renameSync(file('scripts/remove.js', copy).path);
        file(
          'scripts/added.js',
          copy,
        ).renameSync(file('.sync-assets/2.new', copy).path);
        SyncAssetStore(copy.path).recover();
        expect(file('scripts/a.js', copy).readAsStringSync(), 'old');
        expect(file('scripts/remove.js', copy).readAsStringSync(), 'remove');
        expect(file('scripts/added.js', copy).existsSync(), isFalse);
        expect(
          file('profiles/old.yaml', copy).readAsStringSync(),
          'edited locally',
        );
      },
    );

    test(
      'committed transaction can only clean up, never restore older data',
      () async {
        final copy = await snapshot();
        file(
          '.sync-assets/pending.json',
          copy,
        ).renameSync(file('.sync-assets/committed.json', copy).path);
        write('scripts/a.js', 'newer edit', copy);
        SyncAssetStore(copy.path)
          ..recover()
          ..recover();
        expect(
          jsonDecode(file('config.json', copy).readAsStringSync()),
          subscription('new'),
        );
        expect(file('scripts/a.js', copy).readAsStringSync(), 'newer edit');
        expect(file('scripts/remove.js', copy).existsSync(), isFalse);
        expect(file('scripts/added.js', copy).readAsStringSync(), 'added');
        expect(
          file('profiles/new.yaml', copy).readAsStringSync(),
          'edited locally',
        );
        expect(
          Directory(p.join(copy.path, '.sync-assets')).existsSync(),
          isFalse,
        );
      },
    );

    test(
      'preflights the whole journal and never follows recovery links',
      () async {
        final copy = await snapshot();
        final restart = SyncAssetStore(copy.path);
        final journal = file('.sync-assets/pending.json', copy);
        final original = journal.readAsStringSync();
        final parsed = jsonDecode(original) as Map<String, dynamic>;
        ((parsed['files'] as List).first as Map)['asset'] = '../escape.js';
        journal.writeAsStringSync(jsonEncode(parsed));
        expect(restart.recover, throwsFormatException);
        expect(
          file('profiles/new.yaml', copy).readAsStringSync(),
          'edited locally',
        );
        journal.writeAsStringSync(original);
        final backup = file('.sync-assets/0.old', copy)..deleteSync();
        if (Platform.isWindows) {
          Directory(backup.path).createSync();
        } else {
          Link(backup.path).createSync(file('scripts/a.js').path);
        }
        expect(restart.recover, throwsFormatException);
        expect(file('scripts/a.js', copy).readAsStringSync(), 'new');
        expect(
          file('profiles/new.yaml', copy).readAsStringSync(),
          'edited locally',
        );
        expect(journal.existsSync(), isTrue);
      },
    );

    test(
      'a fresh edit after interruption is never erased by startup rollback',
      () async {
        final copy = await snapshot();
        write('scripts/added.js', 'other edit', copy);
        expect(
          SyncAssetStore(copy.path).recover,
          throwsA(isA<FileSystemException>()),
        );
        expect(file('scripts/added.js', copy).readAsStringSync(), 'other edit');
        expect(file('.sync-assets/pending.json', copy).existsSync(), isTrue);
        expect(file('.sync-assets/0.old', copy).readAsStringSync(), 'old');
      },
    );
  });
}
