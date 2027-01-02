part of '../controller.dart';

extension AppControllerProfiles on AppController {
  Future<void> addProfile(Profile profile) async {
    _ref.read(profilesProvider.notifier).setProfile(profile);
    if (_ref.read(currentProfileIdProvider) != null) return;
    _ref.read(currentProfileIdProvider.notifier).value = profile.id;
  }

  Future<void> deleteProfile(String id) async {
    _ref.read(profilesProvider.notifier).deleteProfileById(id);
    if (id == localProfileId) _detachLocalNodes();
    await clearEffect(id);
    _detachBundleMember(id);
    if (globalState.config.currentProfileId == id) {
      final profiles = globalState.config.profiles;
      final currentProfileId = _ref.read(currentProfileIdProvider.notifier);
      if (profiles.isNotEmpty) {
        final updateId = profiles.first.id;
        currentProfileId.value = updateId;
      } else {
        currentProfileId.value = null;
        unawaited(updateStatus(false));
      }
    }
  }

  Future<void> updateProviders() async {
    final providers = await _loadProviders();
    _syncProviderSubscriptions(providers);
    _scheduleExpandedUpdate(providers);
    if (listEquals(_ref.read(providersProvider), providers)) return;
    _ref.read(providersProvider.notifier).value = providers;
  }

  void _setProviders(List<ExternalProvider> providers) {
    _ref.read(providersProvider.notifier).value = providers;
    _syncProviderSubscriptions(providers);
    _scheduleExpandedUpdate(providers);
  }

  Profile? get _loadedProfile => _ref
      .read(profilesProvider)
      .getProfile(_loadedProfileId ?? _ref.read(currentProfileIdProvider));

  Future<List<ExternalProvider>> _loadProviders() async {
    final providers = await clashCore.getExternalProviders();
    final profile = _loadedProfile;
    if (profile == null || !profile.runsManagedScript) return providers;
    final file = File(
      join(await appPath.getProvidersDirPath(profile.id), 'expanded.json'),
    );
    if (!await file.exists()) return providers;
    try {
      final loaded = {
        for (final provider in providers)
          if (provider.type == 'Proxy') provider.name,
      };
      final expanded = (json.decode(await file.readAsString()) as List)
          .map(
            (item) => ExternalProvider.fromJson(item as Map<String, Object?>),
          )
          .where((provider) => !loaded.contains(provider.name));
      return [...providers, ...expanded]
        ..sort((a, b) => a.name.compareTo(b.name));
    } catch (e) {
      commonPrint.warn('Read expanded providers failed: $e', module: 'Profile');
      return providers;
    }
  }

  Future<String> updateExpandedProviders(
    List<String> names, {
    String? content,
  }) async {
    final profile = _loadedProfile;
    if (profile == null || names.isEmpty) return '';
    final messages = <String>[];
    var changed = false;
    for (final name in names) {
      final provider = _ref
          .read(providersProvider)
          .firstWhereOrNull((item) => item.name == name);
      if (provider != null) setProvider(provider.copyWith(isUpdating: true));
      try {
        if (await clashCore.updateExpandedProvider(
          profile,
          name,
          content: content,
        )) {
          changed = true;
        }
      } catch (e) {
        messages.add('$name: $e');
      }
    }
    await updateProviders();
    if (changed) applyProfileDebounce(silence: true);
    return messages.join('\n');
  }

  void _scheduleExpandedUpdate(List<ExternalProvider> providers) {
    _expandedUpdateTimer?.cancel();
    _expandedUpdateTimer = null;
    final due = providers
        .map(_expandedDueAt)
        .nonNulls
        .sorted((a, b) => a.compareTo(b))
        .firstOrNull;
    if (due == null) return;
    final delay = due.difference(DateTime.now());
    _expandedUpdateTimer = Timer(
      delay < const Duration(seconds: 30) ? const Duration(seconds: 30) : delay,
      _autoUpdateExpandedProviders,
    );
  }

  DateTime? _expandedDueAt(ExternalProvider provider) {
    if (!provider.expanded ||
        provider.vehicleType != 'HTTP' ||
        provider.interval <= 0) {
      return null;
    }
    return provider.updateAt.add(Duration(seconds: provider.interval));
  }

  Future<void> _autoUpdateExpandedProviders() async {
    _expandedUpdateTimer = null;
    if (!system.isDesktop && globalState.backgroundMode.value) return;
    final deadline = DateTime.now().add(const Duration(seconds: 30));
    final providers = _ref.read(providersProvider);
    final names = [
      for (final provider in providers)
        if (_expandedDueAt(provider)?.isBefore(deadline) ?? false)
          provider.name,
    ];
    if (names.isEmpty) {
      _scheduleExpandedUpdate(providers);
      return;
    }
    final message = await updateExpandedProviders(names);
    if (message.isEmpty) return;
    commonPrint.warn(
      'Update expanded providers failed: $message',
      module: 'Profile',
    );
    _expandedUpdateTimer?.cancel();
    _expandedUpdateTimer = Timer(
      const Duration(minutes: 10),
      _autoUpdateExpandedProviders,
    );
  }

  void _syncProviderSubscriptions(List<ExternalProvider> providers) {
    final profile = _loadedProfile;
    if (profile == null || profile.bundle != null) return;
    final subscriptions = {
      for (final provider in providers)
        if (provider.type == 'Proxy') provider.name: ?provider.subscriptionInfo,
    };
    if (mapEquals(profile.providerSubscriptions, subscriptions)) return;
    setProfile(profile.copyWith(providerSubscriptions: subscriptions));
  }

  Future<void> updateLocalNetwork({bool silent = false}) async {
    final id = ++_localNetworkId;
    if (!silent) {
      _ref.read(localNetworkProvider.notifier).value = null;
      await Future.delayed(commonDuration);
      if (id != _localNetworkId) return;
    }
    final info = await utils.getNetworkInfo();
    if (id != _localNetworkId) return;
    _ref.read(localNetworkProvider.notifier).value = info;
  }

  Future<void> updateProfile(
    Profile profile, {
    bool validate = true,
    bool applyUnchanged = true,
  }) async {
    if (_updatingProfileIds.contains(profile.id)) {
      _ref
          .read(profilesProvider.notifier)
          .setProfile(profile.copyWith(isUpdating: false));
      return;
    }
    _updatingProfileIds.add(profile.id);
    try {
      final modified = applyUnchanged
          ? null
          : await profile.profileLastModified;
      final name = profile.label ?? profile.id;
      final Profile newProfile;
      try {
        newProfile = await profile.update(validate: validate);
      } catch (e) {
        commonPrint.error(
          'Update $name failed: ${e.formatErrorLog}',
          module: 'Profile',
        );
        rethrow;
      }
      commonPrint.log('Updated $name', module: 'Profile');
      _ref
          .read(profilesProvider.notifier)
          .setProfile(newProfile.copyWith(isUpdating: false));
      if (profile.id != _ref.read(currentProfileIdProvider)) return;
      if (modified != null && modified == await profile.profileLastModified) {
        return;
      }
      if (newProfile.runsManagedScript) {
        globalState.providerRefreshProfileId = profile.id;
      }
      applyProfileDebounce(silence: true);
    } finally {
      _updatingProfileIds.remove(profile.id);
    }
  }

  void setProfile(Profile profile) {
    _ref.read(profilesProvider.notifier).setProfile(profile);
  }

  void setProfileAndAutoApply(Profile profile) {
    _ref.read(profilesProvider.notifier).setProfile(profile);
    if (profile.id == _ref.read(currentProfileIdProvider)) {
      applyProfileDebounce(silence: true);
    }
  }

  void setProfiles(List<Profile> profiles) {
    _ref.read(profilesProvider.notifier).value = profiles;
  }

  bool _isProfileUpdateNeeded(Profile profile) {
    if (!profile.autoUpdate) return false;
    if (profile.type != ProfileType.url) return false;
    if (profile.isUpdating) return false;
    final lastUpdate = profile.lastUpdateDate;
    if (lastUpdate == null) return true;
    final expectedNextUpdate = lastUpdate.add(profile.autoUpdateDuration);
    return DateTime.now().difference(expectedNextUpdate) >
        const Duration(minutes: 1);
  }

  Future<void> autoUpdateProfiles() async {
    for (final profile in _ref.read(profilesProvider)) {
      if (!_isProfileUpdateNeeded(profile)) continue;
      try {
        await updateProfile(profile, validate: false, applyUnchanged: false);
      } catch (_) {}
    }
  }

  Future<void> checkAndUpdateMissedProfiles() async {
    final profilesToUpdate = <Profile>[];
    for (final profile in _ref.read(profilesProvider)) {
      if (!_isProfileUpdateNeeded(profile)) continue;
      profilesToUpdate.add(profile);
    }
    if (profilesToUpdate.isNotEmpty) {
      for (final profile in profilesToUpdate) {
        try {
          await updateProfile(profile, validate: false, applyUnchanged: false);
        } catch (_) {}
        if (profilesToUpdate.length > 1) {
          await Future.delayed(const Duration(seconds: 2));
        }
      }
    }

    await _syncExternalProviders();
  }

  Future<void> _syncExternalProviders() async {
    try {
      final providers = await _loadProviders();
      if (providers.isEmpty) return;
      _setProviders(providers);
    } catch (e) {
      commonPrint.warn('Sync providers failed: $e', module: 'Profile');
    }
  }

  Future<void> addProfileFormURL(String url, {String? ageSecretKey}) async {
    _ref.read(loadingProvider.notifier).value = true;
    try {
      final profile = await Profile.normal(
        url: url,
        ageSecretKey: ageSecretKey,
      ).update();
      if (globalState.navigatorKey.currentState?.canPop() ?? false) {
        globalState.navigatorKey.currentState?.popUntil(
          (route) => route.isFirst,
        );
      }
      toProfiles();
      await addProfile(profile);
    } on Object catch (e) {
      await globalState.showMessage(
        title: appLocalizations.add,
        message: TextSpan(text: e.formatError),
        cancelable: false,
      );
    } finally {
      _ref.read(loadingProvider.notifier).value = false;
    }
  }

  Future<void> addProfileFormFile() async {
    final platformFiles = await safeRun(
      () => picker.pickerFiles(allowMultiple: true),
    );
    if (platformFiles == null || platformFiles.isEmpty) {
      return;
    }
    if (!this.context.mounted) return;

    _ref.read(loadingProvider.notifier).value = true;
    int successCount = 0;
    try {
      for (final platformFile in platformFiles) {
        try {
          final bytes = await platformFile.readAsBytes();
          if (bytes.isEmpty) continue;
          final profile = await Profile.normal(label: platformFile.name)
              .saveFile(bytes);
          await addProfile(profile);
          successCount++;
        } on Object catch (e) {
          if (!this.context.mounted) break;
          await globalState.showMessage(
            title: '${platformFile.name} (${appLocalizations.add})',
            message: TextSpan(text: e.formatError),
            cancelable: false,
          );
        }
      }

      if (successCount > 0) {
        globalState.navigatorKey.currentState?.popUntil(
          (route) => route.isFirst,
        );
        toProfiles();
      }
    } finally {
      _ref.read(loadingProvider.notifier).value = false;
    }
  }

  Future<void> addProfileFormQrCode() async {
    final text = await safeRun(picker.pickerConfigQRCode);
    if (text == null) return;
    unawaited(text.isProfileUrl ? addProfileFormURL(text) : importNodes(text));
  }

  void setProvider(ExternalProvider? provider) {
    _ref.read(providersProvider.notifier).setProvider(provider);
    if (provider == null || provider.isUpdating) return;
    _syncProviderSubscriptions(_ref.read(providersProvider));
  }

  Future<void> clearEffect(String profileId) async {
    final profilePath = await appPath.getProfilePath(profileId);
    await clashCore.clearDelayScope(profilePath).catchError((_) {});
    final providersDirPath = await appPath.getProvidersDirPath(profileId);
    final relayPath = await appPath.relayPath;
    await Isolate.run(() async {
      final profileFile = File(profilePath);
      final isExists = await profileFile.exists();
      if (isExists) {
        await profileFile.delete(recursive: true);
      }
      for (final stem in [
        'cache-$profileId',
        'cache-$profileId-managed',
        'cache-$profileId-expanded',
        'cache-$profileId-count',
      ]) {
        for (final extension in const ['json', 'key']) {
          final cacheFile = File(join(relayPath, '$stem.$extension'));
          if (await cacheFile.exists()) {
            await cacheFile.delete();
          }
        }
      }
      final providersFileDir = Directory(providersDirPath);
      final providersFileIsExists = await providersFileDir.exists();
      if (providersFileIsExists) {
        await providersFileDir.delete(recursive: true);
      }
    });
  }
}
