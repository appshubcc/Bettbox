// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../traceroute.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TracerouteHop {

 int get ttl; List<String> get addrs; int get sent; int get received; double get last; double get best; double get worst; double get avg; double get stdev; bool get unreachable;
/// Create a copy of TracerouteHop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TracerouteHopCopyWith<TracerouteHop> get copyWith => _$TracerouteHopCopyWithImpl<TracerouteHop>(this as TracerouteHop, _$identity);

  /// Serializes this TracerouteHop to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TracerouteHop;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TracerouteHop&&(identical(other.ttl, _this.ttl) || other.ttl == _this.ttl)&&const DeepCollectionEquality().equals(other.addrs, _this.addrs)&&(identical(other.sent, _this.sent) || other.sent == _this.sent)&&(identical(other.received, _this.received) || other.received == _this.received)&&(identical(other.last, _this.last) || other.last == _this.last)&&(identical(other.best, _this.best) || other.best == _this.best)&&(identical(other.worst, _this.worst) || other.worst == _this.worst)&&(identical(other.avg, _this.avg) || other.avg == _this.avg)&&(identical(other.stdev, _this.stdev) || other.stdev == _this.stdev)&&(identical(other.unreachable, _this.unreachable) || other.unreachable == _this.unreachable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TracerouteHop;
  return Object.hash(runtimeType,_this.ttl,const DeepCollectionEquality().hash(_this.addrs),_this.sent,_this.received,_this.last,_this.best,_this.worst,_this.avg,_this.stdev,_this.unreachable);
}

@override
String toString() {
  final _this = this as TracerouteHop;
  return 'TracerouteHop(ttl: ${_this.ttl}, addrs: ${_this.addrs}, sent: ${_this.sent}, received: ${_this.received}, last: ${_this.last}, best: ${_this.best}, worst: ${_this.worst}, avg: ${_this.avg}, stdev: ${_this.stdev}, unreachable: ${_this.unreachable})';
}


}

/// @nodoc
abstract mixin class $TracerouteHopCopyWith<$Res>  {
  factory $TracerouteHopCopyWith(TracerouteHop value, $Res Function(TracerouteHop) _then) = _$TracerouteHopCopyWithImpl;
@useResult
$Res call({
 int ttl, List<String> addrs, int sent, int received, double last, double best, double worst, double avg, double stdev, bool unreachable
});




}
/// @nodoc
class _$TracerouteHopCopyWithImpl<$Res>
    implements $TracerouteHopCopyWith<$Res> {
  _$TracerouteHopCopyWithImpl(this._self, this._then);

  final TracerouteHop _self;
  final $Res Function(TracerouteHop) _then;

/// Create a copy of TracerouteHop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ttl = null,Object? addrs = null,Object? sent = null,Object? received = null,Object? last = null,Object? best = null,Object? worst = null,Object? avg = null,Object? stdev = null,Object? unreachable = null,}) {
  return _then(TracerouteHop(
ttl: null == ttl ? _self.ttl : ttl // ignore: cast_nullable_to_non_nullable
as int,addrs: null == addrs ? _self.addrs : addrs // ignore: cast_nullable_to_non_nullable
as List<String>,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as int,received: null == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as int,last: null == last ? _self.last : last // ignore: cast_nullable_to_non_nullable
as double,best: null == best ? _self.best : best // ignore: cast_nullable_to_non_nullable
as double,worst: null == worst ? _self.worst : worst // ignore: cast_nullable_to_non_nullable
as double,avg: null == avg ? _self.avg : avg // ignore: cast_nullable_to_non_nullable
as double,stdev: null == stdev ? _self.stdev : stdev // ignore: cast_nullable_to_non_nullable
as double,unreachable: null == unreachable ? _self.unreachable : unreachable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TracerouteHop].
extension TracerouteHopPatterns on TracerouteHop {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TracerouteHop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TracerouteHop() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TracerouteHop value)  $default,){
final _that = this;
switch (_that) {
case _TracerouteHop():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TracerouteHop value)?  $default,){
final _that = this;
switch (_that) {
case _TracerouteHop() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int ttl,  List<String> addrs,  int sent,  int received,  double last,  double best,  double worst,  double avg,  double stdev,  bool unreachable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TracerouteHop() when $default != null:
return $default(_that.ttl,_that.addrs,_that.sent,_that.received,_that.last,_that.best,_that.worst,_that.avg,_that.stdev,_that.unreachable);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int ttl,  List<String> addrs,  int sent,  int received,  double last,  double best,  double worst,  double avg,  double stdev,  bool unreachable)  $default,) {final _that = this;
switch (_that) {
case _TracerouteHop():
return $default(_that.ttl,_that.addrs,_that.sent,_that.received,_that.last,_that.best,_that.worst,_that.avg,_that.stdev,_that.unreachable);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int ttl,  List<String> addrs,  int sent,  int received,  double last,  double best,  double worst,  double avg,  double stdev,  bool unreachable)?  $default,) {final _that = this;
switch (_that) {
case _TracerouteHop() when $default != null:
return $default(_that.ttl,_that.addrs,_that.sent,_that.received,_that.last,_that.best,_that.worst,_that.avg,_that.stdev,_that.unreachable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TracerouteHop implements TracerouteHop {
  const _TracerouteHop({this.ttl = 0,  List<String> addrs = const [], this.sent = 0, this.received = 0, this.last = 0, this.best = 0, this.worst = 0, this.avg = 0, this.stdev = 0, this.unreachable = false}): _addrs = addrs;
  factory _TracerouteHop.fromJson(Map<String, dynamic> json) => _$TracerouteHopFromJson(json);

@override@JsonKey() final  int ttl;
 final  List<String> _addrs;
@override@JsonKey() List<String> get addrs {
  if (_addrs is EqualUnmodifiableListView) return _addrs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addrs);
}

@override@JsonKey() final  int sent;
@override@JsonKey() final  int received;
@override@JsonKey() final  double last;
@override@JsonKey() final  double best;
@override@JsonKey() final  double worst;
@override@JsonKey() final  double avg;
@override@JsonKey() final  double stdev;
@override@JsonKey() final  bool unreachable;

/// Create a copy of TracerouteHop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TracerouteHopCopyWith<_TracerouteHop> get copyWith => __$TracerouteHopCopyWithImpl<_TracerouteHop>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TracerouteHopToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TracerouteHop&&(identical(other.ttl, ttl) || other.ttl == ttl)&&const DeepCollectionEquality().equals(other.addrs, _addrs)&&(identical(other.sent, sent) || other.sent == sent)&&(identical(other.received, received) || other.received == received)&&(identical(other.last, last) || other.last == last)&&(identical(other.best, best) || other.best == best)&&(identical(other.worst, worst) || other.worst == worst)&&(identical(other.avg, avg) || other.avg == avg)&&(identical(other.stdev, stdev) || other.stdev == stdev)&&(identical(other.unreachable, unreachable) || other.unreachable == unreachable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ttl,const DeepCollectionEquality().hash(_addrs),sent,received,last,best,worst,avg,stdev,unreachable);
}

@override
String toString() {
    return 'TracerouteHop(ttl: $ttl, addrs: $addrs, sent: $sent, received: $received, last: $last, best: $best, worst: $worst, avg: $avg, stdev: $stdev, unreachable: $unreachable)';
}


}

/// @nodoc
abstract mixin class _$TracerouteHopCopyWith<$Res> implements $TracerouteHopCopyWith<$Res> {
  factory _$TracerouteHopCopyWith(_TracerouteHop value, $Res Function(_TracerouteHop) _then) = __$TracerouteHopCopyWithImpl;
@override @useResult
$Res call({
 int ttl, List<String> addrs, int sent, int received, double last, double best, double worst, double avg, double stdev, bool unreachable
});




}
/// @nodoc
class __$TracerouteHopCopyWithImpl<$Res>
    implements _$TracerouteHopCopyWith<$Res> {
  __$TracerouteHopCopyWithImpl(this._self, this._then);

  final _TracerouteHop _self;
  final $Res Function(_TracerouteHop) _then;

/// Create a copy of TracerouteHop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ttl = null,Object? addrs = null,Object? sent = null,Object? received = null,Object? last = null,Object? best = null,Object? worst = null,Object? avg = null,Object? stdev = null,Object? unreachable = null,}) {
  return _then(_TracerouteHop(
ttl: null == ttl ? _self.ttl : ttl // ignore: cast_nullable_to_non_nullable
as int,addrs: null == addrs ? _self._addrs : addrs // ignore: cast_nullable_to_non_nullable
as List<String>,sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as int,received: null == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as int,last: null == last ? _self.last : last // ignore: cast_nullable_to_non_nullable
as double,best: null == best ? _self.best : best // ignore: cast_nullable_to_non_nullable
as double,worst: null == worst ? _self.worst : worst // ignore: cast_nullable_to_non_nullable
as double,avg: null == avg ? _self.avg : avg // ignore: cast_nullable_to_non_nullable
as double,stdev: null == stdev ? _self.stdev : stdev // ignore: cast_nullable_to_non_nullable
as double,unreachable: null == unreachable ? _self.unreachable : unreachable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TracerouteState {

 int get session;@JsonKey(unknownEnumValue: LocalPingPhase.done) LocalPingPhase get phase; String get target; String get address; int get count; int get round; int get reached; double get elapsed; List<TracerouteHop> get hops; String get error;
/// Create a copy of TracerouteState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TracerouteStateCopyWith<TracerouteState> get copyWith => _$TracerouteStateCopyWithImpl<TracerouteState>(this as TracerouteState, _$identity);

  /// Serializes this TracerouteState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TracerouteState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TracerouteState&&(identical(other.session, _this.session) || other.session == _this.session)&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.reached, _this.reached) || other.reached == _this.reached)&&(identical(other.elapsed, _this.elapsed) || other.elapsed == _this.elapsed)&&const DeepCollectionEquality().equals(other.hops, _this.hops)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TracerouteState;
  return Object.hash(runtimeType,_this.session,_this.phase,_this.target,_this.address,_this.count,_this.round,_this.reached,_this.elapsed,const DeepCollectionEquality().hash(_this.hops),_this.error);
}

@override
String toString() {
  final _this = this as TracerouteState;
  return 'TracerouteState(session: ${_this.session}, phase: ${_this.phase}, target: ${_this.target}, address: ${_this.address}, count: ${_this.count}, round: ${_this.round}, reached: ${_this.reached}, elapsed: ${_this.elapsed}, hops: ${_this.hops}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $TracerouteStateCopyWith<$Res>  {
  factory $TracerouteStateCopyWith(TracerouteState value, $Res Function(TracerouteState) _then) = _$TracerouteStateCopyWithImpl;
@useResult
$Res call({
 int session,@JsonKey(unknownEnumValue: LocalPingPhase.done) LocalPingPhase phase, String target, String address, int count, int round, int reached, double elapsed, List<TracerouteHop> hops, String error
});




}
/// @nodoc
class _$TracerouteStateCopyWithImpl<$Res>
    implements $TracerouteStateCopyWith<$Res> {
  _$TracerouteStateCopyWithImpl(this._self, this._then);

  final TracerouteState _self;
  final $Res Function(TracerouteState) _then;

/// Create a copy of TracerouteState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? session = null,Object? phase = null,Object? target = null,Object? address = null,Object? count = null,Object? round = null,Object? reached = null,Object? elapsed = null,Object? hops = null,Object? error = null,}) {
  return _then(TracerouteState(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as LocalPingPhase,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,reached: null == reached ? _self.reached : reached // ignore: cast_nullable_to_non_nullable
as int,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as double,hops: null == hops ? _self.hops : hops // ignore: cast_nullable_to_non_nullable
as List<TracerouteHop>,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TracerouteState].
extension TracerouteStatePatterns on TracerouteState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TracerouteState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TracerouteState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TracerouteState value)  $default,){
final _that = this;
switch (_that) {
case _TracerouteState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TracerouteState value)?  $default,){
final _that = this;
switch (_that) {
case _TracerouteState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int session, @JsonKey(unknownEnumValue: LocalPingPhase.done)  LocalPingPhase phase,  String target,  String address,  int count,  int round,  int reached,  double elapsed,  List<TracerouteHop> hops,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TracerouteState() when $default != null:
return $default(_that.session,_that.phase,_that.target,_that.address,_that.count,_that.round,_that.reached,_that.elapsed,_that.hops,_that.error);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int session, @JsonKey(unknownEnumValue: LocalPingPhase.done)  LocalPingPhase phase,  String target,  String address,  int count,  int round,  int reached,  double elapsed,  List<TracerouteHop> hops,  String error)  $default,) {final _that = this;
switch (_that) {
case _TracerouteState():
return $default(_that.session,_that.phase,_that.target,_that.address,_that.count,_that.round,_that.reached,_that.elapsed,_that.hops,_that.error);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int session, @JsonKey(unknownEnumValue: LocalPingPhase.done)  LocalPingPhase phase,  String target,  String address,  int count,  int round,  int reached,  double elapsed,  List<TracerouteHop> hops,  String error)?  $default,) {final _that = this;
switch (_that) {
case _TracerouteState() when $default != null:
return $default(_that.session,_that.phase,_that.target,_that.address,_that.count,_that.round,_that.reached,_that.elapsed,_that.hops,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TracerouteState implements TracerouteState {
  const _TracerouteState({this.session = 0, @JsonKey(unknownEnumValue: LocalPingPhase.done) this.phase = LocalPingPhase.resolving, this.target = '', this.address = '', this.count = 0, this.round = 0, this.reached = 0, this.elapsed = 0,  List<TracerouteHop> hops = const [], this.error = ''}): _hops = hops;
  factory _TracerouteState.fromJson(Map<String, dynamic> json) => _$TracerouteStateFromJson(json);

@override@JsonKey() final  int session;
@override@JsonKey(unknownEnumValue: LocalPingPhase.done) final  LocalPingPhase phase;
@override@JsonKey() final  String target;
@override@JsonKey() final  String address;
@override@JsonKey() final  int count;
@override@JsonKey() final  int round;
@override@JsonKey() final  int reached;
@override@JsonKey() final  double elapsed;
 final  List<TracerouteHop> _hops;
@override@JsonKey() List<TracerouteHop> get hops {
  if (_hops is EqualUnmodifiableListView) return _hops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hops);
}

@override@JsonKey() final  String error;

/// Create a copy of TracerouteState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TracerouteStateCopyWith<_TracerouteState> get copyWith => __$TracerouteStateCopyWithImpl<_TracerouteState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TracerouteStateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TracerouteState&&(identical(other.session, session) || other.session == session)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.target, target) || other.target == target)&&(identical(other.address, address) || other.address == address)&&(identical(other.count, count) || other.count == count)&&(identical(other.round, round) || other.round == round)&&(identical(other.reached, reached) || other.reached == reached)&&(identical(other.elapsed, elapsed) || other.elapsed == elapsed)&&const DeepCollectionEquality().equals(other.hops, _hops)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,session,phase,target,address,count,round,reached,elapsed,const DeepCollectionEquality().hash(_hops),error);
}

@override
String toString() {
    return 'TracerouteState(session: $session, phase: $phase, target: $target, address: $address, count: $count, round: $round, reached: $reached, elapsed: $elapsed, hops: $hops, error: $error)';
}


}

/// @nodoc
abstract mixin class _$TracerouteStateCopyWith<$Res> implements $TracerouteStateCopyWith<$Res> {
  factory _$TracerouteStateCopyWith(_TracerouteState value, $Res Function(_TracerouteState) _then) = __$TracerouteStateCopyWithImpl;
@override @useResult
$Res call({
 int session,@JsonKey(unknownEnumValue: LocalPingPhase.done) LocalPingPhase phase, String target, String address, int count, int round, int reached, double elapsed, List<TracerouteHop> hops, String error
});




}
/// @nodoc
class __$TracerouteStateCopyWithImpl<$Res>
    implements _$TracerouteStateCopyWith<$Res> {
  __$TracerouteStateCopyWithImpl(this._self, this._then);

  final _TracerouteState _self;
  final $Res Function(_TracerouteState) _then;

/// Create a copy of TracerouteState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? session = null,Object? phase = null,Object? target = null,Object? address = null,Object? count = null,Object? round = null,Object? reached = null,Object? elapsed = null,Object? hops = null,Object? error = null,}) {
  return _then(_TracerouteState(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as LocalPingPhase,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,reached: null == reached ? _self.reached : reached // ignore: cast_nullable_to_non_nullable
as int,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as double,hops: null == hops ? _self._hops : hops // ignore: cast_nullable_to_non_nullable
as List<TracerouteHop>,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TracerouteOptions {

 int get count;
/// Create a copy of TracerouteOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TracerouteOptionsCopyWith<TracerouteOptions> get copyWith => _$TracerouteOptionsCopyWithImpl<TracerouteOptions>(this as TracerouteOptions, _$identity);

  /// Serializes this TracerouteOptions to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TracerouteOptions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TracerouteOptions&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TracerouteOptions;
  return Object.hash(runtimeType,_this.count);
}

@override
String toString() {
  final _this = this as TracerouteOptions;
  return 'TracerouteOptions(count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $TracerouteOptionsCopyWith<$Res>  {
  factory $TracerouteOptionsCopyWith(TracerouteOptions value, $Res Function(TracerouteOptions) _then) = _$TracerouteOptionsCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$TracerouteOptionsCopyWithImpl<$Res>
    implements $TracerouteOptionsCopyWith<$Res> {
  _$TracerouteOptionsCopyWithImpl(this._self, this._then);

  final TracerouteOptions _self;
  final $Res Function(TracerouteOptions) _then;

/// Create a copy of TracerouteOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,}) {
  return _then(TracerouteOptions(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TracerouteOptions].
extension TracerouteOptionsPatterns on TracerouteOptions {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TracerouteOptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TracerouteOptions() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TracerouteOptions value)  $default,){
final _that = this;
switch (_that) {
case _TracerouteOptions():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TracerouteOptions value)?  $default,){
final _that = this;
switch (_that) {
case _TracerouteOptions() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TracerouteOptions() when $default != null:
return $default(_that.count);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count)  $default,) {final _that = this;
switch (_that) {
case _TracerouteOptions():
return $default(_that.count);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count)?  $default,) {final _that = this;
switch (_that) {
case _TracerouteOptions() when $default != null:
return $default(_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TracerouteOptions implements TracerouteOptions {
  const _TracerouteOptions({this.count = 10});
  factory _TracerouteOptions.fromJson(Map<String, dynamic> json) => _$TracerouteOptionsFromJson(json);

@override@JsonKey() final  int count;

/// Create a copy of TracerouteOptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TracerouteOptionsCopyWith<_TracerouteOptions> get copyWith => __$TracerouteOptionsCopyWithImpl<_TracerouteOptions>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TracerouteOptionsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TracerouteOptions&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'TracerouteOptions(count: $count)';
}


}

/// @nodoc
abstract mixin class _$TracerouteOptionsCopyWith<$Res> implements $TracerouteOptionsCopyWith<$Res> {
  factory _$TracerouteOptionsCopyWith(_TracerouteOptions value, $Res Function(_TracerouteOptions) _then) = __$TracerouteOptionsCopyWithImpl;
@override @useResult
$Res call({
 int count
});




}
/// @nodoc
class __$TracerouteOptionsCopyWithImpl<$Res>
    implements _$TracerouteOptionsCopyWith<$Res> {
  __$TracerouteOptionsCopyWithImpl(this._self, this._then);

  final _TracerouteOptions _self;
  final $Res Function(_TracerouteOptions) _then;

/// Create a copy of TracerouteOptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(_TracerouteOptions(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
