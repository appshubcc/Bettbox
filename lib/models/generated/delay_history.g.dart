// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../delay_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DelayStats _$DelayStatsFromJson(Map<String, dynamic> json) => _DelayStats(
  samples: (json['samples'] as num?)?.toInt() ?? 0,
  tests: (json['tests'] as num?)?.toInt() ?? 0,
  availability: (json['availability'] as num?)?.toDouble() ?? 0,
  median: (json['median'] as num?)?.toInt() ?? 0,
  swing: (json['swing'] as num?)?.toInt() ?? -1,
  spikeRate: (json['spike-rate'] as num?)?.toDouble() ?? -1,
  score: (json['score'] as num?)?.toInt() ?? -1,
);

Map<String, dynamic> _$DelayStatsToJson(_DelayStats instance) =>
    <String, dynamic>{
      'samples': instance.samples,
      'tests': instance.tests,
      'availability': instance.availability,
      'median': instance.median,
      'swing': instance.swing,
      'spike-rate': instance.spikeRate,
      'score': instance.score,
    };

_DelayHistory _$DelayHistoryFromJson(Map<String, dynamic> json) =>
    _DelayHistory(
      points:
          (json['points'] as List<dynamic>?)
              ?.map(
                (e) => (e as List<dynamic>)
                    .map((e) => (e as num).toInt())
                    .toList(),
              )
              .toList() ??
          const [],
      stats: json['stats'] == null
          ? const DelayStats()
          : DelayStats.fromJson(json['stats'] as Map<String, dynamic>),
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      rankTotal: (json['rank-total'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$DelayHistoryToJson(_DelayHistory instance) =>
    <String, dynamic>{
      'points': instance.points,
      'stats': instance.stats,
      'rank': instance.rank,
      'rank-total': instance.rankTotal,
    };

_DelayRankItem _$DelayRankItemFromJson(Map<String, dynamic> json) =>
    _DelayRankItem(
      name: json['name'] as String,
      proxy: json['proxy'] as String? ?? '',
      stats: json['stats'] == null
          ? const DelayStats()
          : DelayStats.fromJson(json['stats'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$DelayRankItemToJson(_DelayRankItem instance) =>
    <String, dynamic>{
      'name': instance.name,
      'proxy': instance.proxy,
      'stats': instance.stats,
    };

_DelayRankTarget _$DelayRankTargetFromJson(Map<String, dynamic> json) =>
    _DelayRankTarget(
      name: json['name'] as String,
      proxy: json['proxy'] as String,
      url: json['url'] as String,
    );

Map<String, dynamic> _$DelayRankTargetToJson(_DelayRankTarget instance) =>
    <String, dynamic>{
      'name': instance.name,
      'proxy': instance.proxy,
      'url': instance.url,
    };

_DelayHistoryUsage _$DelayHistoryUsageFromJson(Map<String, dynamic> json) =>
    _DelayHistoryUsage(
      size: (json['size'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$DelayHistoryUsageToJson(_DelayHistoryUsage instance) =>
    <String, dynamic>{'size': instance.size, 'points': instance.points};
