import 'package:archive/archive_io.dart';
import 'package:bett_box/models/models.dart';

String? _subscriptionSource(Profile profile) {
  final uri = Uri.tryParse(profile.url.trim());
  if (uri == null ||
      !(uri.isScheme('https') || uri.isScheme('http')) ||
      uri.host.isEmpty ||
      profile.bundle != null) {
    return null;
  }
  return uri.removeFragment().toString();
}

List<Rule> mergeCompatibleRules(List<Rule> incoming, List<Rule> local) {
  if (local.isEmpty) return incoming;
  if (incoming.isEmpty) return local;
  final seenIds = {for (final rule in incoming) rule.id};
  final seenValues = {for (final rule in incoming) rule.value};
  return [
    ...incoming,
    for (final rule in local)
      if (seenIds.add(rule.id) && seenValues.add(rule.value)) rule,
  ];
}

ManagedProps mergeCompatibleManagedProps(
  ManagedProps incoming,
  ManagedProps local,
) {
  final incomingRouteIds = {for (final route in incoming.routes) route.id};
  final incomingRegionNames = {
    for (final region in incoming.customRegions) region.name,
  };
  final localOnlyRegions = [
    for (final region in local.customRegions)
      if (!incomingRegionNames.contains(region.name)) region,
  ];
  final incomingRegions = incoming.regions;
  final mergedRegions = incomingRegions == null
      ? null
      : [
          ...incomingRegions,
          for (final region in localOnlyRegions)
            if (!incomingRegions.contains(region.name) &&
                (local.regions?.contains(region.name) ?? true))
              region.name,
        ];
  return incoming.copyWith(
    options: {...local.options, ...incoming.options},
    routes: [
      ...incoming.routes,
      for (final route in local.routes)
        if (!incomingRouteIds.contains(route.id)) route,
    ],
    regions: mergedRegions,
    customRegions: [...incoming.customRegions, ...localOnlyRegions],
    rules: mergeCompatibleRules(incoming.rules, local.rules),
    globalRules: mergeCompatibleRules(incoming.globalRules, local.globalRules),
  );
}

Profile _mergeCompatibleProfile(Profile incoming, Profile existing) {
  final incomingRules = incoming.overrideData.rule.addedRules;
  final mergedRules = mergeCompatibleRules(
    incomingRules,
    existing.overrideData.rule.addedRules,
  );
  final incomingBundle = incoming.bundle;
  return incoming.copyWith(
    managedStyleApplied:
        existing.managedStyleApplied || incoming.managedStyleApplied,
    overrideData: incoming.overrideData.copyWith(
      enable:
          incoming.overrideData.enable ||
          (existing.overrideData.enable &&
              mergedRules.length > incomingRules.length),
      rule: incoming.overrideData.rule.copyWith(addedRules: mergedRules),
    ),
    bundle: incomingBundle?.copyWith(
      collapsed: existing.bundle?.collapsed ?? incomingBundle.collapsed,
    ),
  );
}

class ProfileRecovery {
  final List<Profile> profiles;
  final Map<String, String> _targetIds;
  final Map<String, List<String>> _sourceIds;

  ProfileRecovery._(this.profiles, this._targetIds, this._sourceIds);

  factory ProfileRecovery.compatible(
    List<Profile> incoming,
    List<Profile> local,
  ) {
    final localById = {for (final profile in local) profile.id: profile};
    final localBySource = <String, List<Profile>>{};
    final reservedIds = incoming.map((profile) => profile.id).toSet();
    for (final profile in local) {
      final source = _subscriptionSource(profile);
      if (source != null && !reservedIds.contains(profile.id)) {
        localBySource.putIfAbsent(source, () => []).add(profile);
      }
    }

    final targetIds = <String, String>{};
    final sourceIds = <String, List<String>>{};
    final restored = <String, Profile>{};
    for (final profile in incoming) {
      final exactLocal = localById[profile.id];
      final candidates = exactLocal != null
          ? null
          : localBySource[_subscriptionSource(profile)];
      final match = candidates == null || candidates.isEmpty
          ? null
          : candidates.removeAt(0);
      final targetId = match?.id ?? profile.id;
      final existing = match ?? exactLocal;
      targetIds[profile.id] = targetId;
      sourceIds[targetId] = [profile.id];
      final base = match == null
          ? profile
          : profile.copyWith(id: targetId, label: match.label);
      restored[targetId] = existing == null
          ? base
          : _mergeCompatibleProfile(base, existing);
    }

    final profiles = restored.values.map((profile) {
      final bundle = profile.bundle;
      if (bundle == null) return profile;
      final seen = <String>{};
      return profile.copyWith.bundle!(
        members: [
          for (final member in bundle.members)
            if (seen.add(targetIds[member.id] ?? member.id))
              member.copyWith(id: targetIds[member.id] ?? member.id),
        ],
        failures: {
          for (final entry in bundle.failures.entries)
            targetIds[entry.key] ?? entry.key: entry.value,
        },
      );
    }).toList();
    return ProfileRecovery._(profiles, targetIds, sourceIds);
  }

  String? targetId(String? sourceId) => _targetIds[sourceId] ?? sourceId;

  Iterable<String> sourceIds(String targetId) =>
      _sourceIds[targetId] ?? [targetId];

  ArchiveFile? providerFile(ArchiveFile file, String normalizedName) {
    final parts = normalizedName.split('/');
    if (parts.length < 4 || parts[0] != 'profiles' || parts[1] != 'providers') {
      return file;
    }
    final sourceId = parts[2];
    final target = targetId(sourceId);
    if (target == null || sourceIds(target).first != sourceId) return null;
    if (target == sourceId) return file;
    parts[2] = target;
    return ArchiveFile.bytes(parts.join('/'), file.content);
  }
}
