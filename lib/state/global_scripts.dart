part of '../state.dart';

extension GlobalStateScripts on GlobalState {
  Future<String> _coldStartScriptPath({bool pending = false}) async {
    final relayPath = await appPath.relayPath;
    final suffix = pending ? '.pending' : '';
    return '$relayPath${Platform.pathSeparator}cache-coldstart$suffix.json';
  }

  Future<void> stageColdStartScript(String scriptedConfig) async {
    if (service == null) return;
    try {
      final pending = File(await _coldStartScriptPath(pending: true));
      if (scriptedConfig.isNotEmpty) {
        await File(scriptedConfig).copy(pending.path);
      } else if (await pending.exists()) {
        await pending.delete();
      }
    } catch (e) {
      commonPrint.warn('Stage cold start script failed: $e', module: 'Service');
    }
  }

  Future<void> commitColdStartScript(String profileId) async {
    if (service == null) return;
    String? scriptPath = '';
    try {
      final pending = File(await _coldStartScriptPath(pending: true));
      final target = File(await _coldStartScriptPath());
      if (await pending.exists()) {
        scriptPath = (await pending.rename(target.path)).path;
      } else if (await target.exists()) {
        await target.delete();
      }
    } catch (e) {
      scriptPath = null;
      commonPrint.warn('Keep cold start script failed: $e', module: 'Service');
    }
    await syncColdStart(scriptProfile: profileId, scriptPath: scriptPath);
  }

  Future<void> syncColdStart({
    bool runScript = false,
    String? scriptProfile,
    String? scriptPath,
  }) async {
    final coldStart = service;
    if (coldStart == null) return;
    try {
      final profile = config.currentProfile;
      var recordProfile = scriptProfile;
      var recordPath = scriptPath;
      if (runScript && profile != null) {
        final scripted = await _writeScriptedConfig(profile);
        recordProfile = profile.id;
        recordPath = scripted.isEmpty
            ? ''
            : (await File(scripted).rename(await _coldStartScriptPath())).path;
      }
      final vpnProps = config.vpnProps;
      final data = json.encode({
        'init': InitParams(
          homeDir: await appPath.homeDirPath,
          version: await system.version,
        ),
        'state': getCoreState(),
        'profile-id': profile?.id ?? '',
        'profile-name': profile?.label ?? 'Bettbox',
        'script': profile != null && _scriptActive(profile),
        'auto-run': config.appSetting.autoRun,
        'speed-notification': vpnProps.networkSpeedNotification,
        'high-priority-notification': vpnProps.highPriorityNotification,
        'smart-auto-stop': vpnProps.smartAutoStop,
        'smart-auto-stop-networks': vpnProps.smartAutoStopNetworks,
        'start-tip': appLocalizations.startVpn,
        'stop-tip': appLocalizations.stopVpn,
        if (profile != null)
          'setup': await buildSetupParams(
            patchConfig: config.patchClashConfig.copyWith.tun(enable: false),
            profile: profile,
            runScript: false,
          ),
      });
      if (recordPath == null && data == _coldStartData) return;
      _coldStartData = data;
      await coldStart.syncColdStart(
        data,
        scriptProfile: recordPath == null ? null : recordProfile ?? '',
        scriptPath: recordPath,
      );
    } catch (e) {
      commonPrint.warn('Sync cold start failed: $e', module: 'Service');
    }
  }

  bool nodesScripted(Profile profile) =>
      profile.bundle == null && config.scriptProps.scriptOf(profile) != null;

  List<Map<String, dynamic>> _scriptNodes(Profile profile) =>
      nodesScripted(profile)
      ? config.nodes.scriptProxiesOf(profile.id)
      : const [];

  Future<String> _writeScriptedConfig(
    Profile profile, {
    bool silent = false,
  }) async {
    if (!_scriptActive(profile)) return '';
    final managed = profile.runsManagedScript;
    try {
      final script = managed
          ? await ManagedScript.script(
              config.managedProps,
              nodeNames: config.nodes.regionNodeNames,
            )
          : config.scriptProps.scriptOf(profile);
      if (script == null) return '';
      final refresh =
          !silent && managed && providerRefreshProfileId == profile.id;
      if (refresh) providerRefreshProfileId = null;
      return await writeScriptedConfig(
        profile,
        script,
        managed: managed,
        refresh: refresh,
        nodes: _scriptNodes(profile),
      );
    } catch (e) {
      commonPrint.error('Execution failed: $e', module: 'Script');
      if (!silent) {
        showNotifier('${appLocalizations.profileParseErrorDesc}: $e');
      }
      if (!managed) return '';
      if (ManagedScript.syncedVersion(config.managedProps) != null) {
        final bundled = await writeBundledManagedConfig(profile);
        if (bundled.isNotEmpty) return bundled;
      }
      final last = await _lastManagedConfig(profile);
      if (last.isEmpty) rethrow;
      return last;
    }
  }

  Future<String> _lastManagedConfig(Profile profile) async {
    final relayPath = await appPath.relayPath;
    final separator = Platform.pathSeparator;
    final cacheFile = File(
      '$relayPath${separator}cache-${profile.id}-managed.json',
    );
    if (!await cacheFile.exists()) return '';
    final file = File('$relayPath${separator}scripted-$_nextRelayStamp.json');
    await cacheFile.copy(file.path);
    return file.path;
  }

  Future<String> writeBundledManagedConfig(Profile profile) async {
    try {
      final fallback = await ManagedScript.script(
        config.managedProps,
        bundled: true,
        nodeNames: config.nodes.regionNodeNames,
      );
      return await writeScriptedConfig(profile, fallback, managed: true);
    } catch (e) {
      commonPrint.error('Bundled managed script failed: $e', module: 'Script');
      return '';
    }
  }

  Future<void> validateScript(Script script, {required bool managed}) async {
    Profile? profile = config.currentProfile;
    if (profile == null ||
        (profile.bundle != null && (managed || profile.isManaged)) ||
        !await profile.check()) {
      profile = null;
      for (final item in config.profiles) {
        if (item.bundle == null && await item.check()) {
          profile = item;
          break;
        }
      }
    }
    if (profile == null) {
      final stamp = _nextRelayStamp;
      final relayPath = await appPath.relayPath;
      final separator = Platform.pathSeparator;
      final input = File('$relayPath${separator}validate-in-$stamp.json');
      final output = File('$relayPath${separator}validate-out-$stamp.json');
      try {
        await input.parent.create(recursive: true);
        await input.writeAsString(
          '{"proxies":[],"proxy-groups":[],"rules":[]}',
          flush: true,
        );
        await JavaScriptRuntimeManager.evaluateScriptFile(
          scriptContent: await script.readContent(),
          inputPath: input.path,
          outputPath: output.path,
          profileName: '',
          scriptContext: JavaScriptRuntimeManager.emptyContext,
          customOptions: script.customOptions,
        );
      } finally {
        for (final file in [input, output]) {
          if (await file.exists()) {
            try {
              await file.delete();
            } catch (_) {}
          }
        }
      }
      return;
    }
    final scriptedPath = await writeScriptedConfig(
      profile,
      script,
      managed: managed,
      cache: false,
      nodes: managed ? const [] : _scriptNodes(profile),
    );
    try {
      final patchConfig = config.patchClashConfig;
      final realPatchConfig = patchConfig.copyWith.tun(
        enable: patchConfig.tun.enable && appState.realTunEnable,
      );
      final setupParams = SetupParams(
        selectedMap: profile.selectedMap,
        testUrl: config.appSetting.testUrl,
        profilePath: await appPath.getProfilePath(profile.id),
        ageSecretKey: profile.ageSecretKey ?? '',
        scriptedConfig: scriptedPath,
        patch: await buildPatchParams(
          patchConfig: realPatchConfig,
          profile: profile,
        ),
      );
      final message = await clashCore.validateConfig('', setup: setupParams);
      if (message.isNotEmpty) {
        throw message;
      }
    } finally {
      final file = File(scriptedPath);
      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
    }
  }

  Future<String> writeScriptedConfig(
    Profile profile,
    Script script, {
    bool managed = false,
    bool expandProviders = false,
    bool refresh = false,
    bool cache = true,
    List<Map<String, dynamic>> nodes = const [],
    String? name,
    List<BundleMember>? members,
  }) async {
    final profileName = name != null && name.isNotEmpty
        ? name
        : profile.label ?? profile.id;
    final scriptContext = config.profiles.scriptContext(
      members ?? profile.bundle?.members ?? const [],
    );
    final expand = managed || expandProviders;
    final stamp = _nextRelayStamp;
    final relayPath = await appPath.relayPath;
    final separator = Platform.pathSeparator;
    final file = File('$relayPath${separator}scripted-$stamp.json');
    final suffix = managed
        ? '-managed'
        : expand
        ? '-expanded'
        : '';
    final stem = '$relayPath${separator}cache-${profile.id}$suffix';
    return _scriptEvaluateLock.synchronized(() async {
      unawaited(_sweepRelay(relayPath));
      final cacheFile = File('$stem.json');
      final cacheKey = File('$stem.key');
      String? content;
      var digest = script.digest;
      var volatile = script.volatile;
      if (digest == null || volatile == null) {
        content = await script.readContent();
        digest = content.toMd5();
        volatile = volatileScriptPattern.hasMatch(content);
      }
      final key = !cache || volatile
          ? null
          : await _scriptedCacheKey(
              profile,
              script,
              digest,
              name: profileName,
              scriptContext: scriptContext,
              managed: expand,
              nodes: nodes,
            );
      final exported = File('$relayPath${separator}profile-$stamp.json');
      try {
        if (!refresh &&
            key != null &&
            await cacheFile.exists() &&
            await cacheKey.exists() &&
            await cacheKey.readAsString() == key) {
          await cacheFile.copy(file.path);
          return file.path;
        }
        await _exportProfileConfig(
          profile,
          exported.path,
          expand: expand,
          nodeDns: managed,
          refresh: refresh,
          nodes: nodes,
        );
        await JavaScriptRuntimeManager.evaluateScriptFile(
          scriptContent: content ?? await script.readContent(),
          inputPath: exported.path,
          outputPath: file.path,
          profileName: profileName,
          scriptContext: scriptContext,
          customOptions: script.customOptions,
        );
        if (key != null || (managed && cache)) {
          if (await cacheKey.exists()) {
            await cacheKey.delete();
          }
          await file.copy(cacheFile.path);
          if (key != null) {
            await cacheKey.writeAsString(key, flush: true);
          }
        }
        return file.path;
      } finally {
        if (await exported.exists()) {
          try {
            await exported.delete();
          } catch (_) {}
        }
      }
    });
  }

  Future<String> writeExpandedConfig(
    Profile profile, {
    bool refresh = false,
  }) async {
    final relayPath = await appPath.relayPath;
    final file = File(
      '$relayPath${Platform.pathSeparator}profile-$_nextRelayStamp.json',
    );
    await _scriptEvaluateLock.synchronized(
      () => _exportProfileConfig(
        profile,
        file.path,
        expand: true,
        nodeDns: false,
        refresh: refresh,
      ),
    );
    return file.path;
  }

  int get _nextRelayStamp {
    final now = DateTime.now().microsecondsSinceEpoch;
    _relayStamp = now > _relayStamp ? now : _relayStamp + 1;
    return _relayStamp;
  }

  Future<void> _sweepRelay(String relayPath) async {
    final expire = DateTime.now().subtract(const Duration(minutes: 10));
    try {
      await for (final entity in Directory(relayPath).list()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        if (name.startsWith('cache-')) continue;
        final stamp = _relayStampPattern.firstMatch(name)?.group(1);
        final created = stamp == null
            ? (await entity.stat()).modified
            : DateTime.fromMicrosecondsSinceEpoch(int.parse(stamp));
        if (created.isAfter(expire)) continue;
        await entity.delete();
      }
    } catch (_) {}
  }

  Future<String?> _scriptedCacheKey(
    Profile profile,
    Script script,
    String digest, {
    required String name,
    required String scriptContext,
    required bool managed,
    required List<Map<String, dynamic>> nodes,
  }) async {
    final profileFile = File(await appPath.getProfilePath(profile.id));
    if (!await profileFile.exists()) {
      return null;
    }
    if (managed) {
      final providers = Directory(
        '${await appPath.getProvidersDirPath(profile.id)}${Platform.pathSeparator}proxies',
      );
      if (await providers.exists() && !await providers.list().isEmpty) {
        return null;
      }
    }
    final stat = await profileFile.stat();
    return [
      scriptCacheVersion,
      stat.modified.microsecondsSinceEpoch,
      stat.size,
      profile.ageSecretKey ?? '',
      digest,
      name,
      scriptContext,
      json.encode(script.customOptions ?? const <String, bool>{}),
      json.encode(nodes),
    ].join('\n').toMd5();
  }

  Future<void> _exportProfileConfig(
    Profile profile,
    String output, {
    required bool expand,
    required bool nodeDns,
    required bool refresh,
    List<Map<String, dynamic>> nodes = const [],
  }) {
    return clashCore.exportConfig(
      profile.id,
      output,
      ageSecretKey: profile.ageSecretKey,
      expandProviders: expand,
      refresh: refresh,
      nodeDns: nodeDns,
      nodes: nodes,
    );
  }

  Future<Map<String, dynamic>?> _readScriptedSnippet(
    Profile profile, {
    bool silent = false,
  }) async {
    final String path;
    try {
      path = await _writeScriptedConfig(profile, silent: silent);
    } catch (_) {
      if (silent) rethrow;
      return null;
    }
    if (path.isEmpty) return null;
    final file = File(path);
    try {
      return await Isolate.run(() {
        final decoded = json.decode(file.readAsStringSync()) as Map;
        return <String, dynamic>{
          for (final key in _profileSnippetKeys)
            if (decoded.containsKey(key)) key: decoded[key],
          if (decoded['proxies'] case final List<Object?> proxies)
            'proxies': [
              for (final proxy in proxies)
                if (proxy case {'name': final String name}) name,
            ],
        };
      });
    } finally {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<int> getProfileProxyCount(String profileId) async {
    final stat = await File(await appPath.getProfilePath(profileId)).stat();
    final modified = stat.modified.microsecondsSinceEpoch;
    final providers = Directory(
      '${await appPath.getProvidersDirPath(profileId)}${Platform.pathSeparator}proxies',
    );
    var providersModified = 0;
    var providersSize = 0;
    if (await providers.exists()) {
      await for (final entity in providers.list()) {
        if (entity is! File) continue;
        final providerStat = await entity.stat();
        providersSize += providerStat.size;
        final providerModified = providerStat.modified.microsecondsSinceEpoch;
        if (providerModified > providersModified) {
          providersModified = providerModified;
        }
      }
    }
    final cache = File(
      '${await appPath.relayPath}${Platform.pathSeparator}cache-$profileId-count.json',
    );
    try {
      if (json.decode(await cache.readAsString())
          case {
            'modified': final int cachedModified,
            'size': final int cachedSize,
            'providers-modified': final int cachedProvidersModified,
            'providers-size': final int cachedProvidersSize,
            'count': final int count,
          }
          when cachedModified == modified &&
              cachedSize == stat.size &&
              cachedProvidersModified == providersModified &&
              cachedProvidersSize == providersSize) {
        return count;
      }
    } catch (_) {}
    final count = await clashCore.getProxyCount(
      profileId,
      ageSecretKey: config.profiles.getProfile(profileId)?.ageSecretKey,
    );
    try {
      await cache.writeAsString(
        json.encode({
          'modified': modified,
          'size': stat.size,
          'providers-modified': providersModified,
          'providers-size': providersSize,
          'count': count,
        }),
        flush: true,
      );
    } catch (_) {}
    return count;
  }

  Future<Map<String, dynamic>> getProfileSnippet(
    String profileId, {
    bool effective = false,
    bool silent = false,
  }) async {
    final profile = config.profiles.getProfile(profileId);
    if (effective && profile != null) {
      final scripted = await _readScriptedSnippet(profile, silent: silent);
      if (scripted != null) return scripted;
    }
    final ageSecretKey = profile?.ageSecretKey;
    final disabledGroups =
        effective && profile != null && !_groupSwitchesIgnored(profile)
        ? [
            for (final entry in profile.groupSwitches.entries)
              if (!entry.value) entry.key,
          ]
        : const <String>[];
    return await clashCore.getConfig(
      profileId,
      ageSecretKey: ageSecretKey,
      disabledGroups: disabledGroups,
      snippet: true,
    );
  }
}
