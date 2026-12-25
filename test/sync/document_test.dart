import 'dart:io';

import 'package:bett_box/models/models.dart';
import 'package:bett_box/sync/document.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
