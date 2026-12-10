// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../node.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NodeBinding _$NodeBindingFromJson(Map<String, dynamic> json) => _NodeBinding(
  front: json['front'] as String?,
  groups:
      (json['groups'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  all: json['all'] as bool? ?? false,
);

Map<String, dynamic> _$NodeBindingToJson(_NodeBinding instance) =>
    <String, dynamic>{
      'front': instance.front,
      'groups': instance.groups,
      'all': instance.all,
    };

_ProxyNode _$ProxyNodeFromJson(Map<String, dynamic> json) => _ProxyNode(
  id: json['id'] as String,
  proxy: json['proxy'] as Map<String, dynamic>,
  enable: json['enable'] as bool? ?? true,
  role:
      $enumDecodeNullable(
        _$NodeRoleEnumMap,
        json['role'],
        unknownValue: NodeRole.landing,
      ) ??
      NodeRole.landing,
  managedEnable: json['managedEnable'] as bool? ?? true,
  managed: json['managed'] == null
      ? const NodeBinding(all: true)
      : NodeBinding.fromJson(json['managed'] as Map<String, dynamic>),
  scriptEnable: json['scriptEnable'] as bool? ?? true,
  script: json['script'] == null
      ? const NodeBinding()
      : NodeBinding.fromJson(json['script'] as Map<String, dynamic>),
  bindings:
      (json['bindings'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, NodeBinding.fromJson(e as Map<String, dynamic>)),
      ) ??
      const {},
  autoConnect: json['autoConnect'] as bool? ?? false,
  warpId: json['warpId'] as String?,
  warpToken: json['warpToken'] as String?,
);

Map<String, dynamic> _$ProxyNodeToJson(_ProxyNode instance) =>
    <String, dynamic>{
      'id': instance.id,
      'proxy': instance.proxy,
      'enable': instance.enable,
      'role': _$NodeRoleEnumMap[instance.role]!,
      'managedEnable': instance.managedEnable,
      'managed': instance.managed,
      'scriptEnable': instance.scriptEnable,
      'script': instance.script,
      'bindings': instance.bindings,
      'autoConnect': instance.autoConnect,
      'warpId': instance.warpId,
      'warpToken': instance.warpToken,
    };

const _$NodeRoleEnumMap = {
  NodeRole.landing: 'landing',
  NodeRole.regular: 'regular',
};

_OverlayPeer _$OverlayPeerFromJson(Map<String, dynamic> json) => _OverlayPeer(
  name: json['name'] as String? ?? '',
  ip: json['ip'] as String? ?? '',
  online: json['online'] as bool? ?? false,
  direct: json['direct'] as bool? ?? false,
  relay: json['relay'] as bool? ?? false,
  latency: (json['latency'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$OverlayPeerToJson(_OverlayPeer instance) =>
    <String, dynamic>{
      'name': instance.name,
      'ip': instance.ip,
      'online': instance.online,
      'direct': instance.direct,
      'relay': instance.relay,
      'latency': instance.latency,
    };

_OverlayStatus _$OverlayStatusFromJson(Map<String, dynamic> json) =>
    _OverlayStatus(
      state:
          $enumDecodeNullable(
            _$OverlayPhaseEnumMap,
            json['state'],
            unknownValue: OverlayPhase.error,
          ) ??
          OverlayPhase.unloaded,
      authUrl: json['auth-url'] as String? ?? '',
      network: json['network'] as String? ?? '',
      node: json['node'] as String? ?? '',
      ips:
          (json['ips'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      routes:
          (json['routes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      error: json['error'] as String? ?? '',
      peers:
          (json['peers'] as List<dynamic>?)
              ?.map((e) => OverlayPeer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$OverlayStatusToJson(_OverlayStatus instance) =>
    <String, dynamic>{
      'state': _$OverlayPhaseEnumMap[instance.state]!,
      'auth-url': instance.authUrl,
      'network': instance.network,
      'node': instance.node,
      'ips': instance.ips,
      'routes': instance.routes,
      'error': instance.error,
      'peers': instance.peers,
    };

const _$OverlayPhaseEnumMap = {
  OverlayPhase.unloaded: 'unloaded',
  OverlayPhase.idle: 'idle',
  OverlayPhase.starting: 'starting',
  OverlayPhase.connected: 'connected',
  OverlayPhase.needsLogin: 'needs-login',
  OverlayPhase.needsApproval: 'needs-approval',
  OverlayPhase.error: 'error',
};
