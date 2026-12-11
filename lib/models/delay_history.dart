// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/delay_history.freezed.dart';
part 'generated/delay_history.g.dart';

@freezed
abstract class DelayStats with _$DelayStats {
  const factory DelayStats({
    @Default(0) int samples,
    @Default(0) int tests,
    @Default(0) double availability,
    @Default(0) int median,
    @Default(-1) int swing,
    @JsonKey(name: 'spike-rate') @Default(-1) double spikeRate,
    @Default(-1) int score,
  }) = _DelayStats;

  factory DelayStats.fromJson(Map<String, Object?> json) =>
      _$DelayStatsFromJson(json);
}

@freezed
abstract class DelayHistory with _$DelayHistory {
  const factory DelayHistory({
    @Default([]) List<List<int>> points,
    @Default(DelayStats()) DelayStats stats,
    @Default(0) int rank,
    @JsonKey(name: 'rank-total') @Default(0) int rankTotal,
  }) = _DelayHistory;

  factory DelayHistory.fromJson(Map<String, Object?> json) =>
      _$DelayHistoryFromJson(json);
}

@freezed
abstract class DelayRankItem with _$DelayRankItem {
  const factory DelayRankItem({
    required String name,
    @Default('') String proxy,
    @Default(DelayStats()) DelayStats stats,
  }) = _DelayRankItem;

  factory DelayRankItem.fromJson(Map<String, Object?> json) =>
      _$DelayRankItemFromJson(json);
}

@freezed
abstract class DelayRankTarget with _$DelayRankTarget {
  const factory DelayRankTarget({
    required String name,
    required String proxy,
    required String url,
  }) = _DelayRankTarget;

  factory DelayRankTarget.fromJson(Map<String, Object?> json) =>
      _$DelayRankTargetFromJson(json);
}

@freezed
abstract class DelayHistoryUsage with _$DelayHistoryUsage {
  const factory DelayHistoryUsage({
    @Default(0) int size,
    @Default(0) int points,
  }) = _DelayHistoryUsage;

  factory DelayHistoryUsage.fromJson(Map<String, Object?> json) =>
      _$DelayHistoryUsageFromJson(json);
}
