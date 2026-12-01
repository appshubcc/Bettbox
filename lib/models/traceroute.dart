// ignore_for_file: invalid_annotation_target

import 'package:bett_box/enum/enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/traceroute.freezed.dart';
part 'generated/traceroute.g.dart';

@freezed
abstract class TracerouteHop with _$TracerouteHop {
  const factory TracerouteHop({
    @Default(0) int ttl,
    @Default([]) List<String> addrs,
    @Default(0) int sent,
    @Default(0) int received,
    @Default(0) double last,
    @Default(0) double best,
    @Default(0) double worst,
    @Default(0) double avg,
    @Default(0) double stdev,
    @Default(false) bool unreachable,
  }) = _TracerouteHop;

  factory TracerouteHop.fromJson(Map<String, Object?> json) =>
      _$TracerouteHopFromJson(json);
}

extension TracerouteHopExt on TracerouteHop {
  double get loss => sent == 0 ? 0 : (sent - received) / sent;
}

@freezed
abstract class TracerouteState with _$TracerouteState {
  const factory TracerouteState({
    @Default(0) int session,
    @JsonKey(unknownEnumValue: LocalPingPhase.done)
    @Default(LocalPingPhase.resolving)
    LocalPingPhase phase,
    @Default('') String target,
    @Default('') String address,
    @Default(0) int count,
    @Default(0) int round,
    @Default(0) int reached,
    @Default(0) double elapsed,
    @Default([]) List<TracerouteHop> hops,
    @Default('') String error,
  }) = _TracerouteState;

  factory TracerouteState.fromJson(Map<String, Object?> json) =>
      _$TracerouteStateFromJson(json);
}

extension TracerouteStateExt on TracerouteState {
  bool get isDone => phase == LocalPingPhase.done;

  bool get hasError => error.isNotEmpty;
}

@freezed
abstract class TracerouteOptions with _$TracerouteOptions {
  const factory TracerouteOptions({@Default(10) int count}) =
      _TracerouteOptions;

  factory TracerouteOptions.fromJson(Map<String, Object?> json) =>
      _$TracerouteOptionsFromJson(json);
}
