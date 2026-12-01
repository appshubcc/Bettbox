// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../traceroute.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TracerouteHop _$TracerouteHopFromJson(Map<String, dynamic> json) =>
    _TracerouteHop(
      ttl: (json['ttl'] as num?)?.toInt() ?? 0,
      addrs:
          (json['addrs'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      sent: (json['sent'] as num?)?.toInt() ?? 0,
      received: (json['received'] as num?)?.toInt() ?? 0,
      last: (json['last'] as num?)?.toDouble() ?? 0,
      best: (json['best'] as num?)?.toDouble() ?? 0,
      worst: (json['worst'] as num?)?.toDouble() ?? 0,
      avg: (json['avg'] as num?)?.toDouble() ?? 0,
      stdev: (json['stdev'] as num?)?.toDouble() ?? 0,
      unreachable: json['unreachable'] as bool? ?? false,
    );

Map<String, dynamic> _$TracerouteHopToJson(_TracerouteHop instance) =>
    <String, dynamic>{
      'ttl': instance.ttl,
      'addrs': instance.addrs,
      'sent': instance.sent,
      'received': instance.received,
      'last': instance.last,
      'best': instance.best,
      'worst': instance.worst,
      'avg': instance.avg,
      'stdev': instance.stdev,
      'unreachable': instance.unreachable,
    };

_TracerouteState _$TracerouteStateFromJson(Map<String, dynamic> json) =>
    _TracerouteState(
      session: (json['session'] as num?)?.toInt() ?? 0,
      phase:
          $enumDecodeNullable(
            _$LocalPingPhaseEnumMap,
            json['phase'],
            unknownValue: LocalPingPhase.done,
          ) ??
          LocalPingPhase.resolving,
      target: json['target'] as String? ?? '',
      address: json['address'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
      round: (json['round'] as num?)?.toInt() ?? 0,
      reached: (json['reached'] as num?)?.toInt() ?? 0,
      elapsed: (json['elapsed'] as num?)?.toDouble() ?? 0,
      hops:
          (json['hops'] as List<dynamic>?)
              ?.map((e) => TracerouteHop.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      error: json['error'] as String? ?? '',
    );

Map<String, dynamic> _$TracerouteStateToJson(_TracerouteState instance) =>
    <String, dynamic>{
      'session': instance.session,
      'phase': _$LocalPingPhaseEnumMap[instance.phase]!,
      'target': instance.target,
      'address': instance.address,
      'count': instance.count,
      'round': instance.round,
      'reached': instance.reached,
      'elapsed': instance.elapsed,
      'hops': instance.hops,
      'error': instance.error,
    };

const _$LocalPingPhaseEnumMap = {
  LocalPingPhase.resolving: 'resolving',
  LocalPingPhase.running: 'running',
  LocalPingPhase.done: 'done',
};

_TracerouteOptions _$TracerouteOptionsFromJson(Map<String, dynamic> json) =>
    _TracerouteOptions(count: (json['count'] as num?)?.toInt() ?? 10);

Map<String, dynamic> _$TracerouteOptionsToJson(_TracerouteOptions instance) =>
    <String, dynamic>{'count': instance.count};
