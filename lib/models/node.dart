// ignore_for_file: invalid_annotation_target

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'clash_config.dart';
import 'profile.dart';

part 'generated/node.freezed.dart';
part 'generated/node.g.dart';

@freezed
abstract class NodeBinding with _$NodeBinding {
  const factory NodeBinding({
    String? front,
    @Default([]) List<String> groups,
    @Default(false) bool all,
  }) = _NodeBinding;

  factory NodeBinding.fromJson(Map<String, Object?> json) =>
      _$NodeBindingFromJson(json);
}

@freezed
abstract class ProxyNode with _$ProxyNode {
  const factory ProxyNode({
    required String id,
    required Map<String, dynamic> proxy,
    @Default(true) bool enable,
    @JsonKey(unknownEnumValue: NodeRole.landing)
    @Default(NodeRole.landing)
    NodeRole role,
    @Default(true) bool managedEnable,
    @Default(NodeBinding(all: true)) NodeBinding managed,
    @Default(true) bool scriptEnable,
    @Default(NodeBinding()) NodeBinding script,
    @Default({}) Map<String, NodeBinding> bindings,
    @Default(false) bool autoConnect,
    String? warpId,
    String? warpToken,
  }) = _ProxyNode;

  factory ProxyNode.fromJson(Map<String, Object?> json) =>
      _$ProxyNodeFromJson(json);
}

const overlayNodeTypes = {'tailscale', 'zerotier', 'easytier'};

@freezed
abstract class OverlayPeer with _$OverlayPeer {
  const factory OverlayPeer({
    @Default('') String name,
    @Default('') String ip,
    @Default(false) bool online,
    @Default(false) bool direct,
    @Default(false) bool relay,
    @Default(0) int latency,
  }) = _OverlayPeer;

  factory OverlayPeer.fromJson(Map<String, Object?> json) =>
      _$OverlayPeerFromJson(json);
}

@freezed
abstract class OverlayStatus with _$OverlayStatus {
  const factory OverlayStatus({
    @JsonKey(unknownEnumValue: OverlayPhase.error)
    @Default(OverlayPhase.unloaded)
    OverlayPhase state,
    @JsonKey(name: 'auth-url') @Default('') String authUrl,
    @Default('') String network,
    @Default('') String node,
    @Default([]) List<String> ips,
    @Default([]) List<String> routes,
    @Default('') String error,
    @Default([]) List<OverlayPeer> peers,
  }) = _OverlayStatus;

  factory OverlayStatus.fromJson(Map<String, Object?> json) =>
      _$OverlayStatusFromJson(json);
}

extension ProxyNodeExt on ProxyNode {
  String get name => this.proxy['name']?.toString() ?? id;

  String get type => this.proxy['type']?.toString() ?? '';

  String get typeLabel => type.toUpperCase();

  bool get isLanding => role == NodeRole.landing;

  bool get isOverlay => overlayNodeTypes.contains(type.toLowerCase());

  bool get isSupported => AppIdentity.isStandard || !isOverlay;

  bool get isScriptable => !isLanding && !isOverlay;

  NodeBinding? bindingOf(
    String profileId, {
    required bool managed,
    bool scripted = false,
  }) {
    if (managed) return managedEnable ? this.managed : null;
    if (scripted && profileId != localProfileId) {
      return scriptEnable ? script : null;
    }
    return bindings[profileId];
  }

  bool activeOf(
    String profileId, {
    required bool managed,
    bool scripted = false,
  }) =>
      enable &&
      isSupported &&
      bindingOf(profileId, managed: managed, scripted: scripted) != null;

  Map<String, dynamic>? patchOf(
    String profileId, {
    required bool managed,
    bool scripted = false,
  }) {
    final binding = bindingOf(profileId, managed: managed, scripted: scripted);
    if (!enable || !isSupported || binding == null) return null;
    final all = managed && binding.all;
    final follow = !isLanding && profileId == localProfileId;
    return {
      if (isOverlay) 'id': id,
      if (isOverlay && autoConnect) 'auto-connect': true,
      'proxy': this.proxy,
      'dialer': isLanding ? binding.front ?? '' : '',
      'groups': all
          ? [managedDefaultGroup, managedManualGroup]
          : follow
          ? const []
          : binding.groups,
      if (follow) 'follow': true,
      if (all) 'beside': managedDefaultGroup,
      if (all && !isLanding) 'regions': true,
      if (isLanding) 'landing': true,
      if (scripted && isScriptable) 'scripted': true,
    };
  }
}

extension ProxyNodesExt on List<ProxyNode> {
  List<Map<String, dynamic>> patchOf(
    String profileId, {
    required bool managed,
    bool scripted = false,
  }) => [
    for (final node in this)
      ?node.patchOf(profileId, managed: managed, scripted: scripted),
  ];

  List<Map<String, dynamic>> scriptProxiesOf(String profileId) => [
    for (final node in this)
      if (node.isScriptable &&
          node.activeOf(profileId, managed: false, scripted: true))
        node.proxy,
  ];

  Set<String> localOnlyIds(List<Profile> profiles) => {
    for (final node in this)
      if (node.bindings.containsKey(localProfileId) &&
          !node.managedEnable &&
          !node.scriptEnable &&
          !profiles.any(
            (profile) =>
                !profile.isLocalNodes && node.bindings.containsKey(profile.id),
          ))
        node.id,
  };

  List<String> get regionNodeNames => [
    for (final node in this)
      if (node.enable &&
          node.isSupported &&
          node.managedEnable &&
          node.managed.all &&
          !node.isLanding)
        node.name,
  ];

  Map<String, String> ruleTargets(
    String profileId,
    ClashConfigSnippet snippet, {
    required bool managed,
    bool scripted = false,
  }) {
    final used = usedRuleTargets(snippet);
    final targets = <String, String>{};
    for (final node in this) {
      if (!node.activeOf(profileId, managed: managed, scripted: scripted) ||
          node.name.isEmpty) {
        continue;
      }
      targets[node.id] = uniqueRuleTarget(node.name, used);
    }
    return targets;
  }

  ({Set<String> removed, Set<String> kept}) removedRuleTargets(
    String profileId,
    ClashConfigSnippet snippet, {
    required Set<String> removedIds,
    required bool managed,
    bool scripted = false,
  }) {
    final used = usedRuleTargets(snippet);
    final kept = Set<String>.of(used);
    final removed = <String>{};
    final activeIds = <String>{};
    for (final node in this) {
      if (!node.activeOf(profileId, managed: managed, scripted: scripted) ||
          node.name.isEmpty) {
        continue;
      }
      activeIds.add(node.id);
      final target = uniqueRuleTarget(node.name, used);
      if (removedIds.contains(node.id)) {
        removed.add(target);
      } else {
        kept.add(target);
      }
    }
    for (final node in this) {
      if (!removedIds.contains(node.id) ||
          activeIds.contains(node.id) ||
          node.name.isEmpty) {
        continue;
      }
      removed.add(uniqueRuleTarget(node.name, used));
    }
    return (removed: removed, kept: kept);
  }
}

const _reservedRuleTargets = {
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'COMPATIBLE',
  'PASS',
  'PASS-RULE',
  'GLOBAL',
};

Set<String> usedRuleTargets(ClashConfigSnippet snippet) => {
  ...snippet.proxies,
  for (final group in snippet.proxyGroups) group.name,
  ..._reservedRuleTargets,
};

String uniqueRuleTarget(String name, Set<String> used) {
  var candidate = name;
  for (var index = 2; !used.add(candidate); index++) {
    candidate = '$name $index';
  }
  return candidate;
}

bool mayBeRuleTargetOf(String target, Iterable<String> names) {
  for (final name in names) {
    if (name.isEmpty) continue;
    if (target == name) return true;
    if (!target.startsWith(name)) continue;
    if (target.length <= name.length + 1 ||
        target.codeUnitAt(name.length) != 0x20) {
      continue;
    }
    final suffix = target.substring(name.length + 1);
    final index = int.tryParse(suffix);
    if (index != null && index >= 2 && index.toString() == suffix) {
      return true;
    }
  }
  return false;
}

List<({Rule rule, String target})> nodeIpRules(List<Rule> rules) => [
  for (final rule in rules)
    if (ParsedRule.parseString(rule.value)
        case ParsedRule(
          ruleAction: RuleAction.IP_CIDR || RuleAction.IP_CIDR6,
          src: false,
          ruleTarget: final target?,
        )
        when target.isNotEmpty)
      (rule: rule, target: target),
];
