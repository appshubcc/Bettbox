// ignore_for_file: invalid_annotation_target

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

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
    if (scripted) return scriptEnable ? script : null;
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
    return {
      if (isOverlay) 'id': id,
      if (isOverlay && autoConnect) 'auto-connect': true,
      'proxy': this.proxy,
      'dialer': isLanding ? binding.front ?? '' : '',
      'groups': all
          ? [managedDefaultGroup, managedManualGroup]
          : binding.groups,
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

  List<Map<String, dynamic>> get scriptProxies => [
    for (final node in this)
      if (node.isScriptable &&
          node.activeOf('', managed: false, scripted: true))
        node.proxy,
  ];

  List<String> get regionNodeNames => [
    for (final node in this)
      if (node.enable &&
          node.isSupported &&
          node.managedEnable &&
          node.managed.all &&
          !node.isLanding)
        node.name,
  ];
}
