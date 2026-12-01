// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../toolbox.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RouteTraceStep {

 int get index; String get type; String get payload; String get adapter; bool get matched; bool get resolve; String get skipped; int get duration;
/// Create a copy of RouteTraceStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteTraceStepCopyWith<RouteTraceStep> get copyWith => _$RouteTraceStepCopyWithImpl<RouteTraceStep>(this as RouteTraceStep, _$identity);

  /// Serializes this RouteTraceStep to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RouteTraceStep;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteTraceStep&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.payload, _this.payload) || other.payload == _this.payload)&&(identical(other.adapter, _this.adapter) || other.adapter == _this.adapter)&&(identical(other.matched, _this.matched) || other.matched == _this.matched)&&(identical(other.resolve, _this.resolve) || other.resolve == _this.resolve)&&(identical(other.skipped, _this.skipped) || other.skipped == _this.skipped)&&(identical(other.duration, _this.duration) || other.duration == _this.duration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RouteTraceStep;
  return Object.hash(runtimeType,_this.index,_this.type,_this.payload,_this.adapter,_this.matched,_this.resolve,_this.skipped,_this.duration);
}

@override
String toString() {
  final _this = this as RouteTraceStep;
  return 'RouteTraceStep(index: ${_this.index}, type: ${_this.type}, payload: ${_this.payload}, adapter: ${_this.adapter}, matched: ${_this.matched}, resolve: ${_this.resolve}, skipped: ${_this.skipped}, duration: ${_this.duration})';
}


}

/// @nodoc
abstract mixin class $RouteTraceStepCopyWith<$Res>  {
  factory $RouteTraceStepCopyWith(RouteTraceStep value, $Res Function(RouteTraceStep) _then) = _$RouteTraceStepCopyWithImpl;
@useResult
$Res call({
 int index, String type, String payload, String adapter, bool matched, bool resolve, String skipped, int duration
});




}
/// @nodoc
class _$RouteTraceStepCopyWithImpl<$Res>
    implements $RouteTraceStepCopyWith<$Res> {
  _$RouteTraceStepCopyWithImpl(this._self, this._then);

  final RouteTraceStep _self;
  final $Res Function(RouteTraceStep) _then;

/// Create a copy of RouteTraceStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? index = null,Object? type = null,Object? payload = null,Object? adapter = null,Object? matched = null,Object? resolve = null,Object? skipped = null,Object? duration = null,}) {
  return _then(RouteTraceStep(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as String,adapter: null == adapter ? _self.adapter : adapter // ignore: cast_nullable_to_non_nullable
as String,matched: null == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as bool,resolve: null == resolve ? _self.resolve : resolve // ignore: cast_nullable_to_non_nullable
as bool,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RouteTraceStep].
extension RouteTraceStepPatterns on RouteTraceStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteTraceStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteTraceStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteTraceStep value)  $default,){
final _that = this;
switch (_that) {
case _RouteTraceStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteTraceStep value)?  $default,){
final _that = this;
switch (_that) {
case _RouteTraceStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int index,  String type,  String payload,  String adapter,  bool matched,  bool resolve,  String skipped,  int duration)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteTraceStep() when $default != null:
return $default(_that.index,_that.type,_that.payload,_that.adapter,_that.matched,_that.resolve,_that.skipped,_that.duration);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int index,  String type,  String payload,  String adapter,  bool matched,  bool resolve,  String skipped,  int duration)  $default,) {final _that = this;
switch (_that) {
case _RouteTraceStep():
return $default(_that.index,_that.type,_that.payload,_that.adapter,_that.matched,_that.resolve,_that.skipped,_that.duration);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int index,  String type,  String payload,  String adapter,  bool matched,  bool resolve,  String skipped,  int duration)?  $default,) {final _that = this;
switch (_that) {
case _RouteTraceStep() when $default != null:
return $default(_that.index,_that.type,_that.payload,_that.adapter,_that.matched,_that.resolve,_that.skipped,_that.duration);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteTraceStep implements RouteTraceStep {
  const _RouteTraceStep({this.index = 0, this.type = '', this.payload = '', this.adapter = '', this.matched = false, this.resolve = false, this.skipped = '', this.duration = 0});
  factory _RouteTraceStep.fromJson(Map<String, dynamic> json) => _$RouteTraceStepFromJson(json);

@override@JsonKey() final  int index;
@override@JsonKey() final  String type;
@override@JsonKey() final  String payload;
@override@JsonKey() final  String adapter;
@override@JsonKey() final  bool matched;
@override@JsonKey() final  bool resolve;
@override@JsonKey() final  String skipped;
@override@JsonKey() final  int duration;

/// Create a copy of RouteTraceStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteTraceStepCopyWith<_RouteTraceStep> get copyWith => __$RouteTraceStepCopyWithImpl<_RouteTraceStep>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteTraceStepToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteTraceStep&&(identical(other.index, index) || other.index == index)&&(identical(other.type, type) || other.type == type)&&(identical(other.payload, payload) || other.payload == payload)&&(identical(other.adapter, adapter) || other.adapter == adapter)&&(identical(other.matched, matched) || other.matched == matched)&&(identical(other.resolve, resolve) || other.resolve == resolve)&&(identical(other.skipped, skipped) || other.skipped == skipped)&&(identical(other.duration, duration) || other.duration == duration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,index,type,payload,adapter,matched,resolve,skipped,duration);
}

@override
String toString() {
    return 'RouteTraceStep(index: $index, type: $type, payload: $payload, adapter: $adapter, matched: $matched, resolve: $resolve, skipped: $skipped, duration: $duration)';
}


}

/// @nodoc
abstract mixin class _$RouteTraceStepCopyWith<$Res> implements $RouteTraceStepCopyWith<$Res> {
  factory _$RouteTraceStepCopyWith(_RouteTraceStep value, $Res Function(_RouteTraceStep) _then) = __$RouteTraceStepCopyWithImpl;
@override @useResult
$Res call({
 int index, String type, String payload, String adapter, bool matched, bool resolve, String skipped, int duration
});




}
/// @nodoc
class __$RouteTraceStepCopyWithImpl<$Res>
    implements _$RouteTraceStepCopyWith<$Res> {
  __$RouteTraceStepCopyWithImpl(this._self, this._then);

  final _RouteTraceStep _self;
  final $Res Function(_RouteTraceStep) _then;

/// Create a copy of RouteTraceStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? index = null,Object? type = null,Object? payload = null,Object? adapter = null,Object? matched = null,Object? resolve = null,Object? skipped = null,Object? duration = null,}) {
  return _then(_RouteTraceStep(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as String,adapter: null == adapter ? _self.adapter : adapter // ignore: cast_nullable_to_non_nullable
as String,matched: null == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as bool,resolve: null == resolve ? _self.resolve : resolve // ignore: cast_nullable_to_non_nullable
as bool,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$RouteTraceChain {

 String get name; String get type;
/// Create a copy of RouteTraceChain
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteTraceChainCopyWith<RouteTraceChain> get copyWith => _$RouteTraceChainCopyWithImpl<RouteTraceChain>(this as RouteTraceChain, _$identity);

  /// Serializes this RouteTraceChain to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RouteTraceChain;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteTraceChain&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RouteTraceChain;
  return Object.hash(runtimeType,_this.name,_this.type);
}

@override
String toString() {
  final _this = this as RouteTraceChain;
  return 'RouteTraceChain(name: ${_this.name}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $RouteTraceChainCopyWith<$Res>  {
  factory $RouteTraceChainCopyWith(RouteTraceChain value, $Res Function(RouteTraceChain) _then) = _$RouteTraceChainCopyWithImpl;
@useResult
$Res call({
 String name, String type
});




}
/// @nodoc
class _$RouteTraceChainCopyWithImpl<$Res>
    implements $RouteTraceChainCopyWith<$Res> {
  _$RouteTraceChainCopyWithImpl(this._self, this._then);

  final RouteTraceChain _self;
  final $Res Function(RouteTraceChain) _then;

/// Create a copy of RouteTraceChain
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? type = null,}) {
  return _then(RouteTraceChain(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RouteTraceChain].
extension RouteTraceChainPatterns on RouteTraceChain {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteTraceChain value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteTraceChain() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteTraceChain value)  $default,){
final _that = this;
switch (_that) {
case _RouteTraceChain():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteTraceChain value)?  $default,){
final _that = this;
switch (_that) {
case _RouteTraceChain() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteTraceChain() when $default != null:
return $default(_that.name,_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String type)  $default,) {final _that = this;
switch (_that) {
case _RouteTraceChain():
return $default(_that.name,_that.type);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String type)?  $default,) {final _that = this;
switch (_that) {
case _RouteTraceChain() when $default != null:
return $default(_that.name,_that.type);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteTraceChain implements RouteTraceChain {
  const _RouteTraceChain({this.name = '', this.type = ''});
  factory _RouteTraceChain.fromJson(Map<String, dynamic> json) => _$RouteTraceChainFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String type;

/// Create a copy of RouteTraceChain
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteTraceChainCopyWith<_RouteTraceChain> get copyWith => __$RouteTraceChainCopyWithImpl<_RouteTraceChain>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteTraceChainToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteTraceChain&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,type);
}

@override
String toString() {
    return 'RouteTraceChain(name: $name, type: $type)';
}


}

/// @nodoc
abstract mixin class _$RouteTraceChainCopyWith<$Res> implements $RouteTraceChainCopyWith<$Res> {
  factory _$RouteTraceChainCopyWith(_RouteTraceChain value, $Res Function(_RouteTraceChain) _then) = __$RouteTraceChainCopyWithImpl;
@override @useResult
$Res call({
 String name, String type
});




}
/// @nodoc
class __$RouteTraceChainCopyWithImpl<$Res>
    implements _$RouteTraceChainCopyWith<$Res> {
  __$RouteTraceChainCopyWithImpl(this._self, this._then);

  final _RouteTraceChain _self;
  final $Res Function(_RouteTraceChain) _then;

/// Create a copy of RouteTraceChain
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? type = null,}) {
  return _then(_RouteTraceChain(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RouteTraceResult {

 String get target; String get host; String get network; int get port; String get mode;@JsonKey(name: 'dns-mode') String get dnsMode;@JsonKey(name: 'hosts-ips') List<String> get hostsIps;@JsonKey(name: 'resolved-ips') List<String> get resolvedIps;@JsonKey(name: 'resolve-time') double get resolveTime;@JsonKey(name: 'resolve-error') String get resolveError;@JsonKey(name: 'resolved-by') int get resolvedBy;@JsonKey(name: 'dst-ip') String get dstIp; int get total; int get checked; bool get truncated; List<RouteTraceStep> get steps; RouteTraceStep? get matched; List<RouteTraceChain> get chains;@JsonKey(name: 'support-udp') bool get supportUdp;@JsonKey(name: 'match-time') double get matchTime;@JsonKey(name: 'fallback-direct') bool get fallbackDirect; String get error;
/// Create a copy of RouteTraceResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteTraceResultCopyWith<RouteTraceResult> get copyWith => _$RouteTraceResultCopyWithImpl<RouteTraceResult>(this as RouteTraceResult, _$identity);

  /// Serializes this RouteTraceResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RouteTraceResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteTraceResult&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.host, _this.host) || other.host == _this.host)&&(identical(other.network, _this.network) || other.network == _this.network)&&(identical(other.port, _this.port) || other.port == _this.port)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.dnsMode, _this.dnsMode) || other.dnsMode == _this.dnsMode)&&const DeepCollectionEquality().equals(other.hostsIps, _this.hostsIps)&&const DeepCollectionEquality().equals(other.resolvedIps, _this.resolvedIps)&&(identical(other.resolveTime, _this.resolveTime) || other.resolveTime == _this.resolveTime)&&(identical(other.resolveError, _this.resolveError) || other.resolveError == _this.resolveError)&&(identical(other.resolvedBy, _this.resolvedBy) || other.resolvedBy == _this.resolvedBy)&&(identical(other.dstIp, _this.dstIp) || other.dstIp == _this.dstIp)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.checked, _this.checked) || other.checked == _this.checked)&&(identical(other.truncated, _this.truncated) || other.truncated == _this.truncated)&&const DeepCollectionEquality().equals(other.steps, _this.steps)&&(identical(other.matched, _this.matched) || other.matched == _this.matched)&&const DeepCollectionEquality().equals(other.chains, _this.chains)&&(identical(other.supportUdp, _this.supportUdp) || other.supportUdp == _this.supportUdp)&&(identical(other.matchTime, _this.matchTime) || other.matchTime == _this.matchTime)&&(identical(other.fallbackDirect, _this.fallbackDirect) || other.fallbackDirect == _this.fallbackDirect)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RouteTraceResult;
  return Object.hashAll([runtimeType,_this.target,_this.host,_this.network,_this.port,_this.mode,_this.dnsMode,const DeepCollectionEquality().hash(_this.hostsIps),const DeepCollectionEquality().hash(_this.resolvedIps),_this.resolveTime,_this.resolveError,_this.resolvedBy,_this.dstIp,_this.total,_this.checked,_this.truncated,const DeepCollectionEquality().hash(_this.steps),_this.matched,const DeepCollectionEquality().hash(_this.chains),_this.supportUdp,_this.matchTime,_this.fallbackDirect,_this.error]);
}

@override
String toString() {
  final _this = this as RouteTraceResult;
  return 'RouteTraceResult(target: ${_this.target}, host: ${_this.host}, network: ${_this.network}, port: ${_this.port}, mode: ${_this.mode}, dnsMode: ${_this.dnsMode}, hostsIps: ${_this.hostsIps}, resolvedIps: ${_this.resolvedIps}, resolveTime: ${_this.resolveTime}, resolveError: ${_this.resolveError}, resolvedBy: ${_this.resolvedBy}, dstIp: ${_this.dstIp}, total: ${_this.total}, checked: ${_this.checked}, truncated: ${_this.truncated}, steps: ${_this.steps}, matched: ${_this.matched}, chains: ${_this.chains}, supportUdp: ${_this.supportUdp}, matchTime: ${_this.matchTime}, fallbackDirect: ${_this.fallbackDirect}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $RouteTraceResultCopyWith<$Res>  {
  factory $RouteTraceResultCopyWith(RouteTraceResult value, $Res Function(RouteTraceResult) _then) = _$RouteTraceResultCopyWithImpl;
@useResult
$Res call({
 String target, String host, String network, int port, String mode,@JsonKey(name: 'dns-mode') String dnsMode,@JsonKey(name: 'hosts-ips') List<String> hostsIps,@JsonKey(name: 'resolved-ips') List<String> resolvedIps,@JsonKey(name: 'resolve-time') double resolveTime,@JsonKey(name: 'resolve-error') String resolveError,@JsonKey(name: 'resolved-by') int resolvedBy,@JsonKey(name: 'dst-ip') String dstIp, int total, int checked, bool truncated, List<RouteTraceStep> steps, RouteTraceStep? matched, List<RouteTraceChain> chains,@JsonKey(name: 'support-udp') bool supportUdp,@JsonKey(name: 'match-time') double matchTime,@JsonKey(name: 'fallback-direct') bool fallbackDirect, String error
});


$RouteTraceStepCopyWith<$Res>? get matched;

}
/// @nodoc
class _$RouteTraceResultCopyWithImpl<$Res>
    implements $RouteTraceResultCopyWith<$Res> {
  _$RouteTraceResultCopyWithImpl(this._self, this._then);

  final RouteTraceResult _self;
  final $Res Function(RouteTraceResult) _then;

/// Create a copy of RouteTraceResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? target = null,Object? host = null,Object? network = null,Object? port = null,Object? mode = null,Object? dnsMode = null,Object? hostsIps = null,Object? resolvedIps = null,Object? resolveTime = null,Object? resolveError = null,Object? resolvedBy = null,Object? dstIp = null,Object? total = null,Object? checked = null,Object? truncated = null,Object? steps = null,Object? matched = freezed,Object? chains = null,Object? supportUdp = null,Object? matchTime = null,Object? fallbackDirect = null,Object? error = null,}) {
  return _then(RouteTraceResult(
target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,dnsMode: null == dnsMode ? _self.dnsMode : dnsMode // ignore: cast_nullable_to_non_nullable
as String,hostsIps: null == hostsIps ? _self.hostsIps : hostsIps // ignore: cast_nullable_to_non_nullable
as List<String>,resolvedIps: null == resolvedIps ? _self.resolvedIps : resolvedIps // ignore: cast_nullable_to_non_nullable
as List<String>,resolveTime: null == resolveTime ? _self.resolveTime : resolveTime // ignore: cast_nullable_to_non_nullable
as double,resolveError: null == resolveError ? _self.resolveError : resolveError // ignore: cast_nullable_to_non_nullable
as String,resolvedBy: null == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as int,dstIp: null == dstIp ? _self.dstIp : dstIp // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as int,truncated: null == truncated ? _self.truncated : truncated // ignore: cast_nullable_to_non_nullable
as bool,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<RouteTraceStep>,matched: freezed == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as RouteTraceStep?,chains: null == chains ? _self.chains : chains // ignore: cast_nullable_to_non_nullable
as List<RouteTraceChain>,supportUdp: null == supportUdp ? _self.supportUdp : supportUdp // ignore: cast_nullable_to_non_nullable
as bool,matchTime: null == matchTime ? _self.matchTime : matchTime // ignore: cast_nullable_to_non_nullable
as double,fallbackDirect: null == fallbackDirect ? _self.fallbackDirect : fallbackDirect // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of RouteTraceResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteTraceStepCopyWith<$Res>? get matched {
    if (_self.matched == null) {
    return null;
  }

  return $RouteTraceStepCopyWith<$Res>(_self.matched!, (value) {
    return _then(_self.copyWith(matched: value));
  });
}
}


/// Adds pattern-matching-related methods to [RouteTraceResult].
extension RouteTraceResultPatterns on RouteTraceResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteTraceResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteTraceResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteTraceResult value)  $default,){
final _that = this;
switch (_that) {
case _RouteTraceResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteTraceResult value)?  $default,){
final _that = this;
switch (_that) {
case _RouteTraceResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String target,  String host,  String network,  int port,  String mode, @JsonKey(name: 'dns-mode')  String dnsMode, @JsonKey(name: 'hosts-ips')  List<String> hostsIps, @JsonKey(name: 'resolved-ips')  List<String> resolvedIps, @JsonKey(name: 'resolve-time')  double resolveTime, @JsonKey(name: 'resolve-error')  String resolveError, @JsonKey(name: 'resolved-by')  int resolvedBy, @JsonKey(name: 'dst-ip')  String dstIp,  int total,  int checked,  bool truncated,  List<RouteTraceStep> steps,  RouteTraceStep? matched,  List<RouteTraceChain> chains, @JsonKey(name: 'support-udp')  bool supportUdp, @JsonKey(name: 'match-time')  double matchTime, @JsonKey(name: 'fallback-direct')  bool fallbackDirect,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteTraceResult() when $default != null:
return $default(_that.target,_that.host,_that.network,_that.port,_that.mode,_that.dnsMode,_that.hostsIps,_that.resolvedIps,_that.resolveTime,_that.resolveError,_that.resolvedBy,_that.dstIp,_that.total,_that.checked,_that.truncated,_that.steps,_that.matched,_that.chains,_that.supportUdp,_that.matchTime,_that.fallbackDirect,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String target,  String host,  String network,  int port,  String mode, @JsonKey(name: 'dns-mode')  String dnsMode, @JsonKey(name: 'hosts-ips')  List<String> hostsIps, @JsonKey(name: 'resolved-ips')  List<String> resolvedIps, @JsonKey(name: 'resolve-time')  double resolveTime, @JsonKey(name: 'resolve-error')  String resolveError, @JsonKey(name: 'resolved-by')  int resolvedBy, @JsonKey(name: 'dst-ip')  String dstIp,  int total,  int checked,  bool truncated,  List<RouteTraceStep> steps,  RouteTraceStep? matched,  List<RouteTraceChain> chains, @JsonKey(name: 'support-udp')  bool supportUdp, @JsonKey(name: 'match-time')  double matchTime, @JsonKey(name: 'fallback-direct')  bool fallbackDirect,  String error)  $default,) {final _that = this;
switch (_that) {
case _RouteTraceResult():
return $default(_that.target,_that.host,_that.network,_that.port,_that.mode,_that.dnsMode,_that.hostsIps,_that.resolvedIps,_that.resolveTime,_that.resolveError,_that.resolvedBy,_that.dstIp,_that.total,_that.checked,_that.truncated,_that.steps,_that.matched,_that.chains,_that.supportUdp,_that.matchTime,_that.fallbackDirect,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String target,  String host,  String network,  int port,  String mode, @JsonKey(name: 'dns-mode')  String dnsMode, @JsonKey(name: 'hosts-ips')  List<String> hostsIps, @JsonKey(name: 'resolved-ips')  List<String> resolvedIps, @JsonKey(name: 'resolve-time')  double resolveTime, @JsonKey(name: 'resolve-error')  String resolveError, @JsonKey(name: 'resolved-by')  int resolvedBy, @JsonKey(name: 'dst-ip')  String dstIp,  int total,  int checked,  bool truncated,  List<RouteTraceStep> steps,  RouteTraceStep? matched,  List<RouteTraceChain> chains, @JsonKey(name: 'support-udp')  bool supportUdp, @JsonKey(name: 'match-time')  double matchTime, @JsonKey(name: 'fallback-direct')  bool fallbackDirect,  String error)?  $default,) {final _that = this;
switch (_that) {
case _RouteTraceResult() when $default != null:
return $default(_that.target,_that.host,_that.network,_that.port,_that.mode,_that.dnsMode,_that.hostsIps,_that.resolvedIps,_that.resolveTime,_that.resolveError,_that.resolvedBy,_that.dstIp,_that.total,_that.checked,_that.truncated,_that.steps,_that.matched,_that.chains,_that.supportUdp,_that.matchTime,_that.fallbackDirect,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteTraceResult implements RouteTraceResult {
  const _RouteTraceResult({this.target = '', this.host = '', this.network = 'tcp', this.port = 443, this.mode = '', @JsonKey(name: 'dns-mode') this.dnsMode = '', @JsonKey(name: 'hosts-ips')  List<String> hostsIps = const [], @JsonKey(name: 'resolved-ips')  List<String> resolvedIps = const [], @JsonKey(name: 'resolve-time') this.resolveTime = 0, @JsonKey(name: 'resolve-error') this.resolveError = '', @JsonKey(name: 'resolved-by') this.resolvedBy = -1, @JsonKey(name: 'dst-ip') this.dstIp = '', this.total = 0, this.checked = 0, this.truncated = false,  List<RouteTraceStep> steps = const [], this.matched,  List<RouteTraceChain> chains = const [], @JsonKey(name: 'support-udp') this.supportUdp = false, @JsonKey(name: 'match-time') this.matchTime = 0, @JsonKey(name: 'fallback-direct') this.fallbackDirect = false, this.error = ''}): _hostsIps = hostsIps,_resolvedIps = resolvedIps,_steps = steps,_chains = chains;
  factory _RouteTraceResult.fromJson(Map<String, dynamic> json) => _$RouteTraceResultFromJson(json);

@override@JsonKey() final  String target;
@override@JsonKey() final  String host;
@override@JsonKey() final  String network;
@override@JsonKey() final  int port;
@override@JsonKey() final  String mode;
@override@JsonKey(name: 'dns-mode') final  String dnsMode;
 final  List<String> _hostsIps;
@override@JsonKey(name: 'hosts-ips') List<String> get hostsIps {
  if (_hostsIps is EqualUnmodifiableListView) return _hostsIps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hostsIps);
}

 final  List<String> _resolvedIps;
@override@JsonKey(name: 'resolved-ips') List<String> get resolvedIps {
  if (_resolvedIps is EqualUnmodifiableListView) return _resolvedIps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_resolvedIps);
}

@override@JsonKey(name: 'resolve-time') final  double resolveTime;
@override@JsonKey(name: 'resolve-error') final  String resolveError;
@override@JsonKey(name: 'resolved-by') final  int resolvedBy;
@override@JsonKey(name: 'dst-ip') final  String dstIp;
@override@JsonKey() final  int total;
@override@JsonKey() final  int checked;
@override@JsonKey() final  bool truncated;
 final  List<RouteTraceStep> _steps;
@override@JsonKey() List<RouteTraceStep> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}

@override final  RouteTraceStep? matched;
 final  List<RouteTraceChain> _chains;
@override@JsonKey() List<RouteTraceChain> get chains {
  if (_chains is EqualUnmodifiableListView) return _chains;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chains);
}

@override@JsonKey(name: 'support-udp') final  bool supportUdp;
@override@JsonKey(name: 'match-time') final  double matchTime;
@override@JsonKey(name: 'fallback-direct') final  bool fallbackDirect;
@override@JsonKey() final  String error;

/// Create a copy of RouteTraceResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteTraceResultCopyWith<_RouteTraceResult> get copyWith => __$RouteTraceResultCopyWithImpl<_RouteTraceResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteTraceResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteTraceResult&&(identical(other.target, target) || other.target == target)&&(identical(other.host, host) || other.host == host)&&(identical(other.network, network) || other.network == network)&&(identical(other.port, port) || other.port == port)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.dnsMode, dnsMode) || other.dnsMode == dnsMode)&&const DeepCollectionEquality().equals(other.hostsIps, _hostsIps)&&const DeepCollectionEquality().equals(other.resolvedIps, _resolvedIps)&&(identical(other.resolveTime, resolveTime) || other.resolveTime == resolveTime)&&(identical(other.resolveError, resolveError) || other.resolveError == resolveError)&&(identical(other.resolvedBy, resolvedBy) || other.resolvedBy == resolvedBy)&&(identical(other.dstIp, dstIp) || other.dstIp == dstIp)&&(identical(other.total, total) || other.total == total)&&(identical(other.checked, checked) || other.checked == checked)&&(identical(other.truncated, truncated) || other.truncated == truncated)&&const DeepCollectionEquality().equals(other.steps, _steps)&&(identical(other.matched, matched) || other.matched == matched)&&const DeepCollectionEquality().equals(other.chains, _chains)&&(identical(other.supportUdp, supportUdp) || other.supportUdp == supportUdp)&&(identical(other.matchTime, matchTime) || other.matchTime == matchTime)&&(identical(other.fallbackDirect, fallbackDirect) || other.fallbackDirect == fallbackDirect)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,target,host,network,port,mode,dnsMode,const DeepCollectionEquality().hash(_hostsIps),const DeepCollectionEquality().hash(_resolvedIps),resolveTime,resolveError,resolvedBy,dstIp,total,checked,truncated,const DeepCollectionEquality().hash(_steps),matched,const DeepCollectionEquality().hash(_chains),supportUdp,matchTime,fallbackDirect,error]);
}

@override
String toString() {
    return 'RouteTraceResult(target: $target, host: $host, network: $network, port: $port, mode: $mode, dnsMode: $dnsMode, hostsIps: $hostsIps, resolvedIps: $resolvedIps, resolveTime: $resolveTime, resolveError: $resolveError, resolvedBy: $resolvedBy, dstIp: $dstIp, total: $total, checked: $checked, truncated: $truncated, steps: $steps, matched: $matched, chains: $chains, supportUdp: $supportUdp, matchTime: $matchTime, fallbackDirect: $fallbackDirect, error: $error)';
}


}

/// @nodoc
abstract mixin class _$RouteTraceResultCopyWith<$Res> implements $RouteTraceResultCopyWith<$Res> {
  factory _$RouteTraceResultCopyWith(_RouteTraceResult value, $Res Function(_RouteTraceResult) _then) = __$RouteTraceResultCopyWithImpl;
@override @useResult
$Res call({
 String target, String host, String network, int port, String mode,@JsonKey(name: 'dns-mode') String dnsMode,@JsonKey(name: 'hosts-ips') List<String> hostsIps,@JsonKey(name: 'resolved-ips') List<String> resolvedIps,@JsonKey(name: 'resolve-time') double resolveTime,@JsonKey(name: 'resolve-error') String resolveError,@JsonKey(name: 'resolved-by') int resolvedBy,@JsonKey(name: 'dst-ip') String dstIp, int total, int checked, bool truncated, List<RouteTraceStep> steps, RouteTraceStep? matched, List<RouteTraceChain> chains,@JsonKey(name: 'support-udp') bool supportUdp,@JsonKey(name: 'match-time') double matchTime,@JsonKey(name: 'fallback-direct') bool fallbackDirect, String error
});


@override $RouteTraceStepCopyWith<$Res>? get matched;

}
/// @nodoc
class __$RouteTraceResultCopyWithImpl<$Res>
    implements _$RouteTraceResultCopyWith<$Res> {
  __$RouteTraceResultCopyWithImpl(this._self, this._then);

  final _RouteTraceResult _self;
  final $Res Function(_RouteTraceResult) _then;

/// Create a copy of RouteTraceResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? target = null,Object? host = null,Object? network = null,Object? port = null,Object? mode = null,Object? dnsMode = null,Object? hostsIps = null,Object? resolvedIps = null,Object? resolveTime = null,Object? resolveError = null,Object? resolvedBy = null,Object? dstIp = null,Object? total = null,Object? checked = null,Object? truncated = null,Object? steps = null,Object? matched = freezed,Object? chains = null,Object? supportUdp = null,Object? matchTime = null,Object? fallbackDirect = null,Object? error = null,}) {
  return _then(_RouteTraceResult(
target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,dnsMode: null == dnsMode ? _self.dnsMode : dnsMode // ignore: cast_nullable_to_non_nullable
as String,hostsIps: null == hostsIps ? _self._hostsIps : hostsIps // ignore: cast_nullable_to_non_nullable
as List<String>,resolvedIps: null == resolvedIps ? _self._resolvedIps : resolvedIps // ignore: cast_nullable_to_non_nullable
as List<String>,resolveTime: null == resolveTime ? _self.resolveTime : resolveTime // ignore: cast_nullable_to_non_nullable
as double,resolveError: null == resolveError ? _self.resolveError : resolveError // ignore: cast_nullable_to_non_nullable
as String,resolvedBy: null == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as int,dstIp: null == dstIp ? _self.dstIp : dstIp // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as int,truncated: null == truncated ? _self.truncated : truncated // ignore: cast_nullable_to_non_nullable
as bool,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<RouteTraceStep>,matched: freezed == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as RouteTraceStep?,chains: null == chains ? _self._chains : chains // ignore: cast_nullable_to_non_nullable
as List<RouteTraceChain>,supportUdp: null == supportUdp ? _self.supportUdp : supportUdp // ignore: cast_nullable_to_non_nullable
as bool,matchTime: null == matchTime ? _self.matchTime : matchTime // ignore: cast_nullable_to_non_nullable
as double,fallbackDirect: null == fallbackDirect ? _self.fallbackDirect : fallbackDirect // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of RouteTraceResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteTraceStepCopyWith<$Res>? get matched {
    if (_self.matched == null) {
    return null;
  }

  return $RouteTraceStepCopyWith<$Res>(_self.matched!, (value) {
    return _then(_self.copyWith(matched: value));
  });
}
}


/// @nodoc
mixin _$DnsQueryRecord {

 String get name; String get type; int get ttl; String get data;
/// Create a copy of DnsQueryRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DnsQueryRecordCopyWith<DnsQueryRecord> get copyWith => _$DnsQueryRecordCopyWithImpl<DnsQueryRecord>(this as DnsQueryRecord, _$identity);

  /// Serializes this DnsQueryRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DnsQueryRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DnsQueryRecord&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.ttl, _this.ttl) || other.ttl == _this.ttl)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DnsQueryRecord;
  return Object.hash(runtimeType,_this.name,_this.type,_this.ttl,_this.data);
}

@override
String toString() {
  final _this = this as DnsQueryRecord;
  return 'DnsQueryRecord(name: ${_this.name}, type: ${_this.type}, ttl: ${_this.ttl}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $DnsQueryRecordCopyWith<$Res>  {
  factory $DnsQueryRecordCopyWith(DnsQueryRecord value, $Res Function(DnsQueryRecord) _then) = _$DnsQueryRecordCopyWithImpl;
@useResult
$Res call({
 String name, String type, int ttl, String data
});




}
/// @nodoc
class _$DnsQueryRecordCopyWithImpl<$Res>
    implements $DnsQueryRecordCopyWith<$Res> {
  _$DnsQueryRecordCopyWithImpl(this._self, this._then);

  final DnsQueryRecord _self;
  final $Res Function(DnsQueryRecord) _then;

/// Create a copy of DnsQueryRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? type = null,Object? ttl = null,Object? data = null,}) {
  return _then(DnsQueryRecord(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,ttl: null == ttl ? _self.ttl : ttl // ignore: cast_nullable_to_non_nullable
as int,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DnsQueryRecord].
extension DnsQueryRecordPatterns on DnsQueryRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DnsQueryRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DnsQueryRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DnsQueryRecord value)  $default,){
final _that = this;
switch (_that) {
case _DnsQueryRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DnsQueryRecord value)?  $default,){
final _that = this;
switch (_that) {
case _DnsQueryRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String type,  int ttl,  String data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DnsQueryRecord() when $default != null:
return $default(_that.name,_that.type,_that.ttl,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String type,  int ttl,  String data)  $default,) {final _that = this;
switch (_that) {
case _DnsQueryRecord():
return $default(_that.name,_that.type,_that.ttl,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String type,  int ttl,  String data)?  $default,) {final _that = this;
switch (_that) {
case _DnsQueryRecord() when $default != null:
return $default(_that.name,_that.type,_that.ttl,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DnsQueryRecord implements DnsQueryRecord {
  const _DnsQueryRecord({this.name = '', this.type = '', this.ttl = 0, this.data = ''});
  factory _DnsQueryRecord.fromJson(Map<String, dynamic> json) => _$DnsQueryRecordFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String type;
@override@JsonKey() final  int ttl;
@override@JsonKey() final  String data;

/// Create a copy of DnsQueryRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DnsQueryRecordCopyWith<_DnsQueryRecord> get copyWith => __$DnsQueryRecordCopyWithImpl<_DnsQueryRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DnsQueryRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DnsQueryRecord&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.ttl, ttl) || other.ttl == ttl)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,type,ttl,data);
}

@override
String toString() {
    return 'DnsQueryRecord(name: $name, type: $type, ttl: $ttl, data: $data)';
}


}

/// @nodoc
abstract mixin class _$DnsQueryRecordCopyWith<$Res> implements $DnsQueryRecordCopyWith<$Res> {
  factory _$DnsQueryRecordCopyWith(_DnsQueryRecord value, $Res Function(_DnsQueryRecord) _then) = __$DnsQueryRecordCopyWithImpl;
@override @useResult
$Res call({
 String name, String type, int ttl, String data
});




}
/// @nodoc
class __$DnsQueryRecordCopyWithImpl<$Res>
    implements _$DnsQueryRecordCopyWith<$Res> {
  __$DnsQueryRecordCopyWithImpl(this._self, this._then);

  final _DnsQueryRecord _self;
  final $Res Function(_DnsQueryRecord) _then;

/// Create a copy of DnsQueryRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? type = null,Object? ttl = null,Object? data = null,}) {
  return _then(_DnsQueryRecord(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,ttl: null == ttl ? _self.ttl : ttl // ignore: cast_nullable_to_non_nullable
as int,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DnsQueryResult {

 String get domain; String get type; String get mode; String get server; String get rcode; List<DnsQueryRecord> get answers; double get elapsed; String get route; List<String> get hosts;@JsonKey(name: 'fake-ip-range') String get fakeIpRange;@JsonKey(name: 'filter-mode') String get filterMode; String get outbound;@JsonKey(name: 'outbound-type') String get outboundType;@JsonKey(name: 'outbound-hosts') bool get outboundHosts; String get error;
/// Create a copy of DnsQueryResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DnsQueryResultCopyWith<DnsQueryResult> get copyWith => _$DnsQueryResultCopyWithImpl<DnsQueryResult>(this as DnsQueryResult, _$identity);

  /// Serializes this DnsQueryResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DnsQueryResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DnsQueryResult&&(identical(other.domain, _this.domain) || other.domain == _this.domain)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.server, _this.server) || other.server == _this.server)&&(identical(other.rcode, _this.rcode) || other.rcode == _this.rcode)&&const DeepCollectionEquality().equals(other.answers, _this.answers)&&(identical(other.elapsed, _this.elapsed) || other.elapsed == _this.elapsed)&&(identical(other.route, _this.route) || other.route == _this.route)&&const DeepCollectionEquality().equals(other.hosts, _this.hosts)&&(identical(other.fakeIpRange, _this.fakeIpRange) || other.fakeIpRange == _this.fakeIpRange)&&(identical(other.filterMode, _this.filterMode) || other.filterMode == _this.filterMode)&&(identical(other.outbound, _this.outbound) || other.outbound == _this.outbound)&&(identical(other.outboundType, _this.outboundType) || other.outboundType == _this.outboundType)&&(identical(other.outboundHosts, _this.outboundHosts) || other.outboundHosts == _this.outboundHosts)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DnsQueryResult;
  return Object.hash(runtimeType,_this.domain,_this.type,_this.mode,_this.server,_this.rcode,const DeepCollectionEquality().hash(_this.answers),_this.elapsed,_this.route,const DeepCollectionEquality().hash(_this.hosts),_this.fakeIpRange,_this.filterMode,_this.outbound,_this.outboundType,_this.outboundHosts,_this.error);
}

@override
String toString() {
  final _this = this as DnsQueryResult;
  return 'DnsQueryResult(domain: ${_this.domain}, type: ${_this.type}, mode: ${_this.mode}, server: ${_this.server}, rcode: ${_this.rcode}, answers: ${_this.answers}, elapsed: ${_this.elapsed}, route: ${_this.route}, hosts: ${_this.hosts}, fakeIpRange: ${_this.fakeIpRange}, filterMode: ${_this.filterMode}, outbound: ${_this.outbound}, outboundType: ${_this.outboundType}, outboundHosts: ${_this.outboundHosts}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $DnsQueryResultCopyWith<$Res>  {
  factory $DnsQueryResultCopyWith(DnsQueryResult value, $Res Function(DnsQueryResult) _then) = _$DnsQueryResultCopyWithImpl;
@useResult
$Res call({
 String domain, String type, String mode, String server, String rcode, List<DnsQueryRecord> answers, double elapsed, String route, List<String> hosts,@JsonKey(name: 'fake-ip-range') String fakeIpRange,@JsonKey(name: 'filter-mode') String filterMode, String outbound,@JsonKey(name: 'outbound-type') String outboundType,@JsonKey(name: 'outbound-hosts') bool outboundHosts, String error
});




}
/// @nodoc
class _$DnsQueryResultCopyWithImpl<$Res>
    implements $DnsQueryResultCopyWith<$Res> {
  _$DnsQueryResultCopyWithImpl(this._self, this._then);

  final DnsQueryResult _self;
  final $Res Function(DnsQueryResult) _then;

/// Create a copy of DnsQueryResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? domain = null,Object? type = null,Object? mode = null,Object? server = null,Object? rcode = null,Object? answers = null,Object? elapsed = null,Object? route = null,Object? hosts = null,Object? fakeIpRange = null,Object? filterMode = null,Object? outbound = null,Object? outboundType = null,Object? outboundHosts = null,Object? error = null,}) {
  return _then(DnsQueryResult(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,server: null == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as String,rcode: null == rcode ? _self.rcode : rcode // ignore: cast_nullable_to_non_nullable
as String,answers: null == answers ? _self.answers : answers // ignore: cast_nullable_to_non_nullable
as List<DnsQueryRecord>,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as double,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String,hosts: null == hosts ? _self.hosts : hosts // ignore: cast_nullable_to_non_nullable
as List<String>,fakeIpRange: null == fakeIpRange ? _self.fakeIpRange : fakeIpRange // ignore: cast_nullable_to_non_nullable
as String,filterMode: null == filterMode ? _self.filterMode : filterMode // ignore: cast_nullable_to_non_nullable
as String,outbound: null == outbound ? _self.outbound : outbound // ignore: cast_nullable_to_non_nullable
as String,outboundType: null == outboundType ? _self.outboundType : outboundType // ignore: cast_nullable_to_non_nullable
as String,outboundHosts: null == outboundHosts ? _self.outboundHosts : outboundHosts // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DnsQueryResult].
extension DnsQueryResultPatterns on DnsQueryResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DnsQueryResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DnsQueryResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DnsQueryResult value)  $default,){
final _that = this;
switch (_that) {
case _DnsQueryResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DnsQueryResult value)?  $default,){
final _that = this;
switch (_that) {
case _DnsQueryResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String domain,  String type,  String mode,  String server,  String rcode,  List<DnsQueryRecord> answers,  double elapsed,  String route,  List<String> hosts, @JsonKey(name: 'fake-ip-range')  String fakeIpRange, @JsonKey(name: 'filter-mode')  String filterMode,  String outbound, @JsonKey(name: 'outbound-type')  String outboundType, @JsonKey(name: 'outbound-hosts')  bool outboundHosts,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DnsQueryResult() when $default != null:
return $default(_that.domain,_that.type,_that.mode,_that.server,_that.rcode,_that.answers,_that.elapsed,_that.route,_that.hosts,_that.fakeIpRange,_that.filterMode,_that.outbound,_that.outboundType,_that.outboundHosts,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String domain,  String type,  String mode,  String server,  String rcode,  List<DnsQueryRecord> answers,  double elapsed,  String route,  List<String> hosts, @JsonKey(name: 'fake-ip-range')  String fakeIpRange, @JsonKey(name: 'filter-mode')  String filterMode,  String outbound, @JsonKey(name: 'outbound-type')  String outboundType, @JsonKey(name: 'outbound-hosts')  bool outboundHosts,  String error)  $default,) {final _that = this;
switch (_that) {
case _DnsQueryResult():
return $default(_that.domain,_that.type,_that.mode,_that.server,_that.rcode,_that.answers,_that.elapsed,_that.route,_that.hosts,_that.fakeIpRange,_that.filterMode,_that.outbound,_that.outboundType,_that.outboundHosts,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String domain,  String type,  String mode,  String server,  String rcode,  List<DnsQueryRecord> answers,  double elapsed,  String route,  List<String> hosts, @JsonKey(name: 'fake-ip-range')  String fakeIpRange, @JsonKey(name: 'filter-mode')  String filterMode,  String outbound, @JsonKey(name: 'outbound-type')  String outboundType, @JsonKey(name: 'outbound-hosts')  bool outboundHosts,  String error)?  $default,) {final _that = this;
switch (_that) {
case _DnsQueryResult() when $default != null:
return $default(_that.domain,_that.type,_that.mode,_that.server,_that.rcode,_that.answers,_that.elapsed,_that.route,_that.hosts,_that.fakeIpRange,_that.filterMode,_that.outbound,_that.outboundType,_that.outboundHosts,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DnsQueryResult implements DnsQueryResult {
  const _DnsQueryResult({this.domain = '', this.type = 'A', this.mode = '', this.server = '', this.rcode = '',  List<DnsQueryRecord> answers = const [], this.elapsed = 0, this.route = '',  List<String> hosts = const [], @JsonKey(name: 'fake-ip-range') this.fakeIpRange = '', @JsonKey(name: 'filter-mode') this.filterMode = '', this.outbound = '', @JsonKey(name: 'outbound-type') this.outboundType = '', @JsonKey(name: 'outbound-hosts') this.outboundHosts = false, this.error = ''}): _answers = answers,_hosts = hosts;
  factory _DnsQueryResult.fromJson(Map<String, dynamic> json) => _$DnsQueryResultFromJson(json);

@override@JsonKey() final  String domain;
@override@JsonKey() final  String type;
@override@JsonKey() final  String mode;
@override@JsonKey() final  String server;
@override@JsonKey() final  String rcode;
 final  List<DnsQueryRecord> _answers;
@override@JsonKey() List<DnsQueryRecord> get answers {
  if (_answers is EqualUnmodifiableListView) return _answers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_answers);
}

@override@JsonKey() final  double elapsed;
@override@JsonKey() final  String route;
 final  List<String> _hosts;
@override@JsonKey() List<String> get hosts {
  if (_hosts is EqualUnmodifiableListView) return _hosts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hosts);
}

@override@JsonKey(name: 'fake-ip-range') final  String fakeIpRange;
@override@JsonKey(name: 'filter-mode') final  String filterMode;
@override@JsonKey() final  String outbound;
@override@JsonKey(name: 'outbound-type') final  String outboundType;
@override@JsonKey(name: 'outbound-hosts') final  bool outboundHosts;
@override@JsonKey() final  String error;

/// Create a copy of DnsQueryResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DnsQueryResultCopyWith<_DnsQueryResult> get copyWith => __$DnsQueryResultCopyWithImpl<_DnsQueryResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DnsQueryResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DnsQueryResult&&(identical(other.domain, domain) || other.domain == domain)&&(identical(other.type, type) || other.type == type)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.server, server) || other.server == server)&&(identical(other.rcode, rcode) || other.rcode == rcode)&&const DeepCollectionEquality().equals(other.answers, _answers)&&(identical(other.elapsed, elapsed) || other.elapsed == elapsed)&&(identical(other.route, route) || other.route == route)&&const DeepCollectionEquality().equals(other.hosts, _hosts)&&(identical(other.fakeIpRange, fakeIpRange) || other.fakeIpRange == fakeIpRange)&&(identical(other.filterMode, filterMode) || other.filterMode == filterMode)&&(identical(other.outbound, outbound) || other.outbound == outbound)&&(identical(other.outboundType, outboundType) || other.outboundType == outboundType)&&(identical(other.outboundHosts, outboundHosts) || other.outboundHosts == outboundHosts)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,domain,type,mode,server,rcode,const DeepCollectionEquality().hash(_answers),elapsed,route,const DeepCollectionEquality().hash(_hosts),fakeIpRange,filterMode,outbound,outboundType,outboundHosts,error);
}

@override
String toString() {
    return 'DnsQueryResult(domain: $domain, type: $type, mode: $mode, server: $server, rcode: $rcode, answers: $answers, elapsed: $elapsed, route: $route, hosts: $hosts, fakeIpRange: $fakeIpRange, filterMode: $filterMode, outbound: $outbound, outboundType: $outboundType, outboundHosts: $outboundHosts, error: $error)';
}


}

/// @nodoc
abstract mixin class _$DnsQueryResultCopyWith<$Res> implements $DnsQueryResultCopyWith<$Res> {
  factory _$DnsQueryResultCopyWith(_DnsQueryResult value, $Res Function(_DnsQueryResult) _then) = __$DnsQueryResultCopyWithImpl;
@override @useResult
$Res call({
 String domain, String type, String mode, String server, String rcode, List<DnsQueryRecord> answers, double elapsed, String route, List<String> hosts,@JsonKey(name: 'fake-ip-range') String fakeIpRange,@JsonKey(name: 'filter-mode') String filterMode, String outbound,@JsonKey(name: 'outbound-type') String outboundType,@JsonKey(name: 'outbound-hosts') bool outboundHosts, String error
});




}
/// @nodoc
class __$DnsQueryResultCopyWithImpl<$Res>
    implements _$DnsQueryResultCopyWith<$Res> {
  __$DnsQueryResultCopyWithImpl(this._self, this._then);

  final _DnsQueryResult _self;
  final $Res Function(_DnsQueryResult) _then;

/// Create a copy of DnsQueryResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,Object? type = null,Object? mode = null,Object? server = null,Object? rcode = null,Object? answers = null,Object? elapsed = null,Object? route = null,Object? hosts = null,Object? fakeIpRange = null,Object? filterMode = null,Object? outbound = null,Object? outboundType = null,Object? outboundHosts = null,Object? error = null,}) {
  return _then(_DnsQueryResult(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,server: null == server ? _self.server : server // ignore: cast_nullable_to_non_nullable
as String,rcode: null == rcode ? _self.rcode : rcode // ignore: cast_nullable_to_non_nullable
as String,answers: null == answers ? _self._answers : answers // ignore: cast_nullable_to_non_nullable
as List<DnsQueryRecord>,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as double,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String,hosts: null == hosts ? _self._hosts : hosts // ignore: cast_nullable_to_non_nullable
as List<String>,fakeIpRange: null == fakeIpRange ? _self.fakeIpRange : fakeIpRange // ignore: cast_nullable_to_non_nullable
as String,filterMode: null == filterMode ? _self.filterMode : filterMode // ignore: cast_nullable_to_non_nullable
as String,outbound: null == outbound ? _self.outbound : outbound // ignore: cast_nullable_to_non_nullable
as String,outboundType: null == outboundType ? _self.outboundType : outboundType // ignore: cast_nullable_to_non_nullable
as String,outboundHosts: null == outboundHosts ? _self.outboundHosts : outboundHosts // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DnsTracePolicy {

 String get match; List<String> get servers;
/// Create a copy of DnsTracePolicy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DnsTracePolicyCopyWith<DnsTracePolicy> get copyWith => _$DnsTracePolicyCopyWithImpl<DnsTracePolicy>(this as DnsTracePolicy, _$identity);

  /// Serializes this DnsTracePolicy to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DnsTracePolicy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DnsTracePolicy&&(identical(other.match, _this.match) || other.match == _this.match)&&const DeepCollectionEquality().equals(other.servers, _this.servers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DnsTracePolicy;
  return Object.hash(runtimeType,_this.match,const DeepCollectionEquality().hash(_this.servers));
}

@override
String toString() {
  final _this = this as DnsTracePolicy;
  return 'DnsTracePolicy(match: ${_this.match}, servers: ${_this.servers})';
}


}

/// @nodoc
abstract mixin class $DnsTracePolicyCopyWith<$Res>  {
  factory $DnsTracePolicyCopyWith(DnsTracePolicy value, $Res Function(DnsTracePolicy) _then) = _$DnsTracePolicyCopyWithImpl;
@useResult
$Res call({
 String match, List<String> servers
});




}
/// @nodoc
class _$DnsTracePolicyCopyWithImpl<$Res>
    implements $DnsTracePolicyCopyWith<$Res> {
  _$DnsTracePolicyCopyWithImpl(this._self, this._then);

  final DnsTracePolicy _self;
  final $Res Function(DnsTracePolicy) _then;

/// Create a copy of DnsTracePolicy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? match = null,Object? servers = null,}) {
  return _then(DnsTracePolicy(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as String,servers: null == servers ? _self.servers : servers // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [DnsTracePolicy].
extension DnsTracePolicyPatterns on DnsTracePolicy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DnsTracePolicy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DnsTracePolicy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DnsTracePolicy value)  $default,){
final _that = this;
switch (_that) {
case _DnsTracePolicy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DnsTracePolicy value)?  $default,){
final _that = this;
switch (_that) {
case _DnsTracePolicy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String match,  List<String> servers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DnsTracePolicy() when $default != null:
return $default(_that.match,_that.servers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String match,  List<String> servers)  $default,) {final _that = this;
switch (_that) {
case _DnsTracePolicy():
return $default(_that.match,_that.servers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String match,  List<String> servers)?  $default,) {final _that = this;
switch (_that) {
case _DnsTracePolicy() when $default != null:
return $default(_that.match,_that.servers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DnsTracePolicy implements DnsTracePolicy {
  const _DnsTracePolicy({this.match = '',  List<String> servers = const []}): _servers = servers;
  factory _DnsTracePolicy.fromJson(Map<String, dynamic> json) => _$DnsTracePolicyFromJson(json);

@override@JsonKey() final  String match;
 final  List<String> _servers;
@override@JsonKey() List<String> get servers {
  if (_servers is EqualUnmodifiableListView) return _servers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_servers);
}


/// Create a copy of DnsTracePolicy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DnsTracePolicyCopyWith<_DnsTracePolicy> get copyWith => __$DnsTracePolicyCopyWithImpl<_DnsTracePolicy>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DnsTracePolicyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DnsTracePolicy&&(identical(other.match, match) || other.match == match)&&const DeepCollectionEquality().equals(other.servers, _servers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,match,const DeepCollectionEquality().hash(_servers));
}

@override
String toString() {
    return 'DnsTracePolicy(match: $match, servers: $servers)';
}


}

/// @nodoc
abstract mixin class _$DnsTracePolicyCopyWith<$Res> implements $DnsTracePolicyCopyWith<$Res> {
  factory _$DnsTracePolicyCopyWith(_DnsTracePolicy value, $Res Function(_DnsTracePolicy) _then) = __$DnsTracePolicyCopyWithImpl;
@override @useResult
$Res call({
 String match, List<String> servers
});




}
/// @nodoc
class __$DnsTracePolicyCopyWithImpl<$Res>
    implements _$DnsTracePolicyCopyWith<$Res> {
  __$DnsTracePolicyCopyWithImpl(this._self, this._then);

  final _DnsTracePolicy _self;
  final $Res Function(_DnsTracePolicy) _then;

/// Create a copy of DnsTracePolicy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? match = null,Object? servers = null,}) {
  return _then(_DnsTracePolicy(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as String,servers: null == servers ? _self._servers : servers // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$DnsTraceResult {

 bool get enable;@JsonKey(name: 'enhanced-mode') String get enhancedMode;@JsonKey(name: 'use-hosts') bool get useHosts;@JsonKey(name: 'use-system-hosts') bool get useSystemHosts;@JsonKey(name: 'fake-ip-range') String get fakeIpRange;@JsonKey(name: 'filter-mode') String get filterMode; List<String> get filter; List<DnsTracePolicy> get policies; List<String> get nameservers; List<String> get fallback;@JsonKey(name: 'fallback-geoip') String get fallbackGeoip;@JsonKey(name: 'fallback-ipcidr') List<String> get fallbackIpcidr;@JsonKey(name: 'fallback-domain') List<String> get fallbackDomain; String get domain; List<String> get hosts;@JsonKey(name: 'hosts-mapped') String get hostsMapped;@JsonKey(name: 'dial-hosts') List<String> get dialHosts; String get route;@JsonKey(name: 'fake-ip') String get fakeIp; bool get remote; String get stage;@JsonKey(name: 'policy-match') String get policyMatch;@JsonKey(name: 'policy-servers') List<String> get policyServers; List<String> get ips; double get elapsed;@JsonKey(name: 'resolve-error') String get resolveError; String get mode;@JsonKey(name: 'rule-index') int get ruleIndex; String get rule;@JsonKey(name: 'fallback-direct') bool get fallbackDirect; List<RouteTraceChain> get chains; String get error;
/// Create a copy of DnsTraceResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DnsTraceResultCopyWith<DnsTraceResult> get copyWith => _$DnsTraceResultCopyWithImpl<DnsTraceResult>(this as DnsTraceResult, _$identity);

  /// Serializes this DnsTraceResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DnsTraceResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DnsTraceResult&&(identical(other.enable, _this.enable) || other.enable == _this.enable)&&(identical(other.enhancedMode, _this.enhancedMode) || other.enhancedMode == _this.enhancedMode)&&(identical(other.useHosts, _this.useHosts) || other.useHosts == _this.useHosts)&&(identical(other.useSystemHosts, _this.useSystemHosts) || other.useSystemHosts == _this.useSystemHosts)&&(identical(other.fakeIpRange, _this.fakeIpRange) || other.fakeIpRange == _this.fakeIpRange)&&(identical(other.filterMode, _this.filterMode) || other.filterMode == _this.filterMode)&&const DeepCollectionEquality().equals(other.filter, _this.filter)&&const DeepCollectionEquality().equals(other.policies, _this.policies)&&const DeepCollectionEquality().equals(other.nameservers, _this.nameservers)&&const DeepCollectionEquality().equals(other.fallback, _this.fallback)&&(identical(other.fallbackGeoip, _this.fallbackGeoip) || other.fallbackGeoip == _this.fallbackGeoip)&&const DeepCollectionEquality().equals(other.fallbackIpcidr, _this.fallbackIpcidr)&&const DeepCollectionEquality().equals(other.fallbackDomain, _this.fallbackDomain)&&(identical(other.domain, _this.domain) || other.domain == _this.domain)&&const DeepCollectionEquality().equals(other.hosts, _this.hosts)&&(identical(other.hostsMapped, _this.hostsMapped) || other.hostsMapped == _this.hostsMapped)&&const DeepCollectionEquality().equals(other.dialHosts, _this.dialHosts)&&(identical(other.route, _this.route) || other.route == _this.route)&&(identical(other.fakeIp, _this.fakeIp) || other.fakeIp == _this.fakeIp)&&(identical(other.remote, _this.remote) || other.remote == _this.remote)&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.policyMatch, _this.policyMatch) || other.policyMatch == _this.policyMatch)&&const DeepCollectionEquality().equals(other.policyServers, _this.policyServers)&&const DeepCollectionEquality().equals(other.ips, _this.ips)&&(identical(other.elapsed, _this.elapsed) || other.elapsed == _this.elapsed)&&(identical(other.resolveError, _this.resolveError) || other.resolveError == _this.resolveError)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.ruleIndex, _this.ruleIndex) || other.ruleIndex == _this.ruleIndex)&&(identical(other.rule, _this.rule) || other.rule == _this.rule)&&(identical(other.fallbackDirect, _this.fallbackDirect) || other.fallbackDirect == _this.fallbackDirect)&&const DeepCollectionEquality().equals(other.chains, _this.chains)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DnsTraceResult;
  return Object.hashAll([runtimeType,_this.enable,_this.enhancedMode,_this.useHosts,_this.useSystemHosts,_this.fakeIpRange,_this.filterMode,const DeepCollectionEquality().hash(_this.filter),const DeepCollectionEquality().hash(_this.policies),const DeepCollectionEquality().hash(_this.nameservers),const DeepCollectionEquality().hash(_this.fallback),_this.fallbackGeoip,const DeepCollectionEquality().hash(_this.fallbackIpcidr),const DeepCollectionEquality().hash(_this.fallbackDomain),_this.domain,const DeepCollectionEquality().hash(_this.hosts),_this.hostsMapped,const DeepCollectionEquality().hash(_this.dialHosts),_this.route,_this.fakeIp,_this.remote,_this.stage,_this.policyMatch,const DeepCollectionEquality().hash(_this.policyServers),const DeepCollectionEquality().hash(_this.ips),_this.elapsed,_this.resolveError,_this.mode,_this.ruleIndex,_this.rule,_this.fallbackDirect,const DeepCollectionEquality().hash(_this.chains),_this.error]);
}

@override
String toString() {
  final _this = this as DnsTraceResult;
  return 'DnsTraceResult(enable: ${_this.enable}, enhancedMode: ${_this.enhancedMode}, useHosts: ${_this.useHosts}, useSystemHosts: ${_this.useSystemHosts}, fakeIpRange: ${_this.fakeIpRange}, filterMode: ${_this.filterMode}, filter: ${_this.filter}, policies: ${_this.policies}, nameservers: ${_this.nameservers}, fallback: ${_this.fallback}, fallbackGeoip: ${_this.fallbackGeoip}, fallbackIpcidr: ${_this.fallbackIpcidr}, fallbackDomain: ${_this.fallbackDomain}, domain: ${_this.domain}, hosts: ${_this.hosts}, hostsMapped: ${_this.hostsMapped}, dialHosts: ${_this.dialHosts}, route: ${_this.route}, fakeIp: ${_this.fakeIp}, remote: ${_this.remote}, stage: ${_this.stage}, policyMatch: ${_this.policyMatch}, policyServers: ${_this.policyServers}, ips: ${_this.ips}, elapsed: ${_this.elapsed}, resolveError: ${_this.resolveError}, mode: ${_this.mode}, ruleIndex: ${_this.ruleIndex}, rule: ${_this.rule}, fallbackDirect: ${_this.fallbackDirect}, chains: ${_this.chains}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $DnsTraceResultCopyWith<$Res>  {
  factory $DnsTraceResultCopyWith(DnsTraceResult value, $Res Function(DnsTraceResult) _then) = _$DnsTraceResultCopyWithImpl;
@useResult
$Res call({
 bool enable,@JsonKey(name: 'enhanced-mode') String enhancedMode,@JsonKey(name: 'use-hosts') bool useHosts,@JsonKey(name: 'use-system-hosts') bool useSystemHosts,@JsonKey(name: 'fake-ip-range') String fakeIpRange,@JsonKey(name: 'filter-mode') String filterMode, List<String> filter, List<DnsTracePolicy> policies, List<String> nameservers, List<String> fallback,@JsonKey(name: 'fallback-geoip') String fallbackGeoip,@JsonKey(name: 'fallback-ipcidr') List<String> fallbackIpcidr,@JsonKey(name: 'fallback-domain') List<String> fallbackDomain, String domain, List<String> hosts,@JsonKey(name: 'hosts-mapped') String hostsMapped,@JsonKey(name: 'dial-hosts') List<String> dialHosts, String route,@JsonKey(name: 'fake-ip') String fakeIp, bool remote, String stage,@JsonKey(name: 'policy-match') String policyMatch,@JsonKey(name: 'policy-servers') List<String> policyServers, List<String> ips, double elapsed,@JsonKey(name: 'resolve-error') String resolveError, String mode,@JsonKey(name: 'rule-index') int ruleIndex, String rule,@JsonKey(name: 'fallback-direct') bool fallbackDirect, List<RouteTraceChain> chains, String error
});




}
/// @nodoc
class _$DnsTraceResultCopyWithImpl<$Res>
    implements $DnsTraceResultCopyWith<$Res> {
  _$DnsTraceResultCopyWithImpl(this._self, this._then);

  final DnsTraceResult _self;
  final $Res Function(DnsTraceResult) _then;

/// Create a copy of DnsTraceResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enable = null,Object? enhancedMode = null,Object? useHosts = null,Object? useSystemHosts = null,Object? fakeIpRange = null,Object? filterMode = null,Object? filter = null,Object? policies = null,Object? nameservers = null,Object? fallback = null,Object? fallbackGeoip = null,Object? fallbackIpcidr = null,Object? fallbackDomain = null,Object? domain = null,Object? hosts = null,Object? hostsMapped = null,Object? dialHosts = null,Object? route = null,Object? fakeIp = null,Object? remote = null,Object? stage = null,Object? policyMatch = null,Object? policyServers = null,Object? ips = null,Object? elapsed = null,Object? resolveError = null,Object? mode = null,Object? ruleIndex = null,Object? rule = null,Object? fallbackDirect = null,Object? chains = null,Object? error = null,}) {
  return _then(DnsTraceResult(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,enhancedMode: null == enhancedMode ? _self.enhancedMode : enhancedMode // ignore: cast_nullable_to_non_nullable
as String,useHosts: null == useHosts ? _self.useHosts : useHosts // ignore: cast_nullable_to_non_nullable
as bool,useSystemHosts: null == useSystemHosts ? _self.useSystemHosts : useSystemHosts // ignore: cast_nullable_to_non_nullable
as bool,fakeIpRange: null == fakeIpRange ? _self.fakeIpRange : fakeIpRange // ignore: cast_nullable_to_non_nullable
as String,filterMode: null == filterMode ? _self.filterMode : filterMode // ignore: cast_nullable_to_non_nullable
as String,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as List<String>,policies: null == policies ? _self.policies : policies // ignore: cast_nullable_to_non_nullable
as List<DnsTracePolicy>,nameservers: null == nameservers ? _self.nameservers : nameservers // ignore: cast_nullable_to_non_nullable
as List<String>,fallback: null == fallback ? _self.fallback : fallback // ignore: cast_nullable_to_non_nullable
as List<String>,fallbackGeoip: null == fallbackGeoip ? _self.fallbackGeoip : fallbackGeoip // ignore: cast_nullable_to_non_nullable
as String,fallbackIpcidr: null == fallbackIpcidr ? _self.fallbackIpcidr : fallbackIpcidr // ignore: cast_nullable_to_non_nullable
as List<String>,fallbackDomain: null == fallbackDomain ? _self.fallbackDomain : fallbackDomain // ignore: cast_nullable_to_non_nullable
as List<String>,domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as String,hosts: null == hosts ? _self.hosts : hosts // ignore: cast_nullable_to_non_nullable
as List<String>,hostsMapped: null == hostsMapped ? _self.hostsMapped : hostsMapped // ignore: cast_nullable_to_non_nullable
as String,dialHosts: null == dialHosts ? _self.dialHosts : dialHosts // ignore: cast_nullable_to_non_nullable
as List<String>,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String,fakeIp: null == fakeIp ? _self.fakeIp : fakeIp // ignore: cast_nullable_to_non_nullable
as String,remote: null == remote ? _self.remote : remote // ignore: cast_nullable_to_non_nullable
as bool,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,policyMatch: null == policyMatch ? _self.policyMatch : policyMatch // ignore: cast_nullable_to_non_nullable
as String,policyServers: null == policyServers ? _self.policyServers : policyServers // ignore: cast_nullable_to_non_nullable
as List<String>,ips: null == ips ? _self.ips : ips // ignore: cast_nullable_to_non_nullable
as List<String>,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as double,resolveError: null == resolveError ? _self.resolveError : resolveError // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,ruleIndex: null == ruleIndex ? _self.ruleIndex : ruleIndex // ignore: cast_nullable_to_non_nullable
as int,rule: null == rule ? _self.rule : rule // ignore: cast_nullable_to_non_nullable
as String,fallbackDirect: null == fallbackDirect ? _self.fallbackDirect : fallbackDirect // ignore: cast_nullable_to_non_nullable
as bool,chains: null == chains ? _self.chains : chains // ignore: cast_nullable_to_non_nullable
as List<RouteTraceChain>,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DnsTraceResult].
extension DnsTraceResultPatterns on DnsTraceResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DnsTraceResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DnsTraceResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DnsTraceResult value)  $default,){
final _that = this;
switch (_that) {
case _DnsTraceResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DnsTraceResult value)?  $default,){
final _that = this;
switch (_that) {
case _DnsTraceResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enable, @JsonKey(name: 'enhanced-mode')  String enhancedMode, @JsonKey(name: 'use-hosts')  bool useHosts, @JsonKey(name: 'use-system-hosts')  bool useSystemHosts, @JsonKey(name: 'fake-ip-range')  String fakeIpRange, @JsonKey(name: 'filter-mode')  String filterMode,  List<String> filter,  List<DnsTracePolicy> policies,  List<String> nameservers,  List<String> fallback, @JsonKey(name: 'fallback-geoip')  String fallbackGeoip, @JsonKey(name: 'fallback-ipcidr')  List<String> fallbackIpcidr, @JsonKey(name: 'fallback-domain')  List<String> fallbackDomain,  String domain,  List<String> hosts, @JsonKey(name: 'hosts-mapped')  String hostsMapped, @JsonKey(name: 'dial-hosts')  List<String> dialHosts,  String route, @JsonKey(name: 'fake-ip')  String fakeIp,  bool remote,  String stage, @JsonKey(name: 'policy-match')  String policyMatch, @JsonKey(name: 'policy-servers')  List<String> policyServers,  List<String> ips,  double elapsed, @JsonKey(name: 'resolve-error')  String resolveError,  String mode, @JsonKey(name: 'rule-index')  int ruleIndex,  String rule, @JsonKey(name: 'fallback-direct')  bool fallbackDirect,  List<RouteTraceChain> chains,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DnsTraceResult() when $default != null:
return $default(_that.enable,_that.enhancedMode,_that.useHosts,_that.useSystemHosts,_that.fakeIpRange,_that.filterMode,_that.filter,_that.policies,_that.nameservers,_that.fallback,_that.fallbackGeoip,_that.fallbackIpcidr,_that.fallbackDomain,_that.domain,_that.hosts,_that.hostsMapped,_that.dialHosts,_that.route,_that.fakeIp,_that.remote,_that.stage,_that.policyMatch,_that.policyServers,_that.ips,_that.elapsed,_that.resolveError,_that.mode,_that.ruleIndex,_that.rule,_that.fallbackDirect,_that.chains,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enable, @JsonKey(name: 'enhanced-mode')  String enhancedMode, @JsonKey(name: 'use-hosts')  bool useHosts, @JsonKey(name: 'use-system-hosts')  bool useSystemHosts, @JsonKey(name: 'fake-ip-range')  String fakeIpRange, @JsonKey(name: 'filter-mode')  String filterMode,  List<String> filter,  List<DnsTracePolicy> policies,  List<String> nameservers,  List<String> fallback, @JsonKey(name: 'fallback-geoip')  String fallbackGeoip, @JsonKey(name: 'fallback-ipcidr')  List<String> fallbackIpcidr, @JsonKey(name: 'fallback-domain')  List<String> fallbackDomain,  String domain,  List<String> hosts, @JsonKey(name: 'hosts-mapped')  String hostsMapped, @JsonKey(name: 'dial-hosts')  List<String> dialHosts,  String route, @JsonKey(name: 'fake-ip')  String fakeIp,  bool remote,  String stage, @JsonKey(name: 'policy-match')  String policyMatch, @JsonKey(name: 'policy-servers')  List<String> policyServers,  List<String> ips,  double elapsed, @JsonKey(name: 'resolve-error')  String resolveError,  String mode, @JsonKey(name: 'rule-index')  int ruleIndex,  String rule, @JsonKey(name: 'fallback-direct')  bool fallbackDirect,  List<RouteTraceChain> chains,  String error)  $default,) {final _that = this;
switch (_that) {
case _DnsTraceResult():
return $default(_that.enable,_that.enhancedMode,_that.useHosts,_that.useSystemHosts,_that.fakeIpRange,_that.filterMode,_that.filter,_that.policies,_that.nameservers,_that.fallback,_that.fallbackGeoip,_that.fallbackIpcidr,_that.fallbackDomain,_that.domain,_that.hosts,_that.hostsMapped,_that.dialHosts,_that.route,_that.fakeIp,_that.remote,_that.stage,_that.policyMatch,_that.policyServers,_that.ips,_that.elapsed,_that.resolveError,_that.mode,_that.ruleIndex,_that.rule,_that.fallbackDirect,_that.chains,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enable, @JsonKey(name: 'enhanced-mode')  String enhancedMode, @JsonKey(name: 'use-hosts')  bool useHosts, @JsonKey(name: 'use-system-hosts')  bool useSystemHosts, @JsonKey(name: 'fake-ip-range')  String fakeIpRange, @JsonKey(name: 'filter-mode')  String filterMode,  List<String> filter,  List<DnsTracePolicy> policies,  List<String> nameservers,  List<String> fallback, @JsonKey(name: 'fallback-geoip')  String fallbackGeoip, @JsonKey(name: 'fallback-ipcidr')  List<String> fallbackIpcidr, @JsonKey(name: 'fallback-domain')  List<String> fallbackDomain,  String domain,  List<String> hosts, @JsonKey(name: 'hosts-mapped')  String hostsMapped, @JsonKey(name: 'dial-hosts')  List<String> dialHosts,  String route, @JsonKey(name: 'fake-ip')  String fakeIp,  bool remote,  String stage, @JsonKey(name: 'policy-match')  String policyMatch, @JsonKey(name: 'policy-servers')  List<String> policyServers,  List<String> ips,  double elapsed, @JsonKey(name: 'resolve-error')  String resolveError,  String mode, @JsonKey(name: 'rule-index')  int ruleIndex,  String rule, @JsonKey(name: 'fallback-direct')  bool fallbackDirect,  List<RouteTraceChain> chains,  String error)?  $default,) {final _that = this;
switch (_that) {
case _DnsTraceResult() when $default != null:
return $default(_that.enable,_that.enhancedMode,_that.useHosts,_that.useSystemHosts,_that.fakeIpRange,_that.filterMode,_that.filter,_that.policies,_that.nameservers,_that.fallback,_that.fallbackGeoip,_that.fallbackIpcidr,_that.fallbackDomain,_that.domain,_that.hosts,_that.hostsMapped,_that.dialHosts,_that.route,_that.fakeIp,_that.remote,_that.stage,_that.policyMatch,_that.policyServers,_that.ips,_that.elapsed,_that.resolveError,_that.mode,_that.ruleIndex,_that.rule,_that.fallbackDirect,_that.chains,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DnsTraceResult implements DnsTraceResult {
  const _DnsTraceResult({this.enable = false, @JsonKey(name: 'enhanced-mode') this.enhancedMode = '', @JsonKey(name: 'use-hosts') this.useHosts = false, @JsonKey(name: 'use-system-hosts') this.useSystemHosts = false, @JsonKey(name: 'fake-ip-range') this.fakeIpRange = '', @JsonKey(name: 'filter-mode') this.filterMode = '',  List<String> filter = const [],  List<DnsTracePolicy> policies = const [],  List<String> nameservers = const [],  List<String> fallback = const [], @JsonKey(name: 'fallback-geoip') this.fallbackGeoip = '', @JsonKey(name: 'fallback-ipcidr')  List<String> fallbackIpcidr = const [], @JsonKey(name: 'fallback-domain')  List<String> fallbackDomain = const [], this.domain = '',  List<String> hosts = const [], @JsonKey(name: 'hosts-mapped') this.hostsMapped = '', @JsonKey(name: 'dial-hosts')  List<String> dialHosts = const [], this.route = '', @JsonKey(name: 'fake-ip') this.fakeIp = '', this.remote = false, this.stage = '', @JsonKey(name: 'policy-match') this.policyMatch = '', @JsonKey(name: 'policy-servers')  List<String> policyServers = const [],  List<String> ips = const [], this.elapsed = 0, @JsonKey(name: 'resolve-error') this.resolveError = '', this.mode = '', @JsonKey(name: 'rule-index') this.ruleIndex = -1, this.rule = '', @JsonKey(name: 'fallback-direct') this.fallbackDirect = false,  List<RouteTraceChain> chains = const [], this.error = ''}): _filter = filter,_policies = policies,_nameservers = nameservers,_fallback = fallback,_fallbackIpcidr = fallbackIpcidr,_fallbackDomain = fallbackDomain,_hosts = hosts,_dialHosts = dialHosts,_policyServers = policyServers,_ips = ips,_chains = chains;
  factory _DnsTraceResult.fromJson(Map<String, dynamic> json) => _$DnsTraceResultFromJson(json);

@override@JsonKey() final  bool enable;
@override@JsonKey(name: 'enhanced-mode') final  String enhancedMode;
@override@JsonKey(name: 'use-hosts') final  bool useHosts;
@override@JsonKey(name: 'use-system-hosts') final  bool useSystemHosts;
@override@JsonKey(name: 'fake-ip-range') final  String fakeIpRange;
@override@JsonKey(name: 'filter-mode') final  String filterMode;
 final  List<String> _filter;
@override@JsonKey() List<String> get filter {
  if (_filter is EqualUnmodifiableListView) return _filter;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_filter);
}

 final  List<DnsTracePolicy> _policies;
@override@JsonKey() List<DnsTracePolicy> get policies {
  if (_policies is EqualUnmodifiableListView) return _policies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_policies);
}

 final  List<String> _nameservers;
@override@JsonKey() List<String> get nameservers {
  if (_nameservers is EqualUnmodifiableListView) return _nameservers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nameservers);
}

 final  List<String> _fallback;
@override@JsonKey() List<String> get fallback {
  if (_fallback is EqualUnmodifiableListView) return _fallback;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fallback);
}

@override@JsonKey(name: 'fallback-geoip') final  String fallbackGeoip;
 final  List<String> _fallbackIpcidr;
@override@JsonKey(name: 'fallback-ipcidr') List<String> get fallbackIpcidr {
  if (_fallbackIpcidr is EqualUnmodifiableListView) return _fallbackIpcidr;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fallbackIpcidr);
}

 final  List<String> _fallbackDomain;
@override@JsonKey(name: 'fallback-domain') List<String> get fallbackDomain {
  if (_fallbackDomain is EqualUnmodifiableListView) return _fallbackDomain;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fallbackDomain);
}

@override@JsonKey() final  String domain;
 final  List<String> _hosts;
@override@JsonKey() List<String> get hosts {
  if (_hosts is EqualUnmodifiableListView) return _hosts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hosts);
}

@override@JsonKey(name: 'hosts-mapped') final  String hostsMapped;
 final  List<String> _dialHosts;
@override@JsonKey(name: 'dial-hosts') List<String> get dialHosts {
  if (_dialHosts is EqualUnmodifiableListView) return _dialHosts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dialHosts);
}

@override@JsonKey() final  String route;
@override@JsonKey(name: 'fake-ip') final  String fakeIp;
@override@JsonKey() final  bool remote;
@override@JsonKey() final  String stage;
@override@JsonKey(name: 'policy-match') final  String policyMatch;
 final  List<String> _policyServers;
@override@JsonKey(name: 'policy-servers') List<String> get policyServers {
  if (_policyServers is EqualUnmodifiableListView) return _policyServers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_policyServers);
}

 final  List<String> _ips;
@override@JsonKey() List<String> get ips {
  if (_ips is EqualUnmodifiableListView) return _ips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ips);
}

@override@JsonKey() final  double elapsed;
@override@JsonKey(name: 'resolve-error') final  String resolveError;
@override@JsonKey() final  String mode;
@override@JsonKey(name: 'rule-index') final  int ruleIndex;
@override@JsonKey() final  String rule;
@override@JsonKey(name: 'fallback-direct') final  bool fallbackDirect;
 final  List<RouteTraceChain> _chains;
@override@JsonKey() List<RouteTraceChain> get chains {
  if (_chains is EqualUnmodifiableListView) return _chains;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chains);
}

@override@JsonKey() final  String error;

/// Create a copy of DnsTraceResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DnsTraceResultCopyWith<_DnsTraceResult> get copyWith => __$DnsTraceResultCopyWithImpl<_DnsTraceResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DnsTraceResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DnsTraceResult&&(identical(other.enable, enable) || other.enable == enable)&&(identical(other.enhancedMode, enhancedMode) || other.enhancedMode == enhancedMode)&&(identical(other.useHosts, useHosts) || other.useHosts == useHosts)&&(identical(other.useSystemHosts, useSystemHosts) || other.useSystemHosts == useSystemHosts)&&(identical(other.fakeIpRange, fakeIpRange) || other.fakeIpRange == fakeIpRange)&&(identical(other.filterMode, filterMode) || other.filterMode == filterMode)&&const DeepCollectionEquality().equals(other.filter, _filter)&&const DeepCollectionEquality().equals(other.policies, _policies)&&const DeepCollectionEquality().equals(other.nameservers, _nameservers)&&const DeepCollectionEquality().equals(other.fallback, _fallback)&&(identical(other.fallbackGeoip, fallbackGeoip) || other.fallbackGeoip == fallbackGeoip)&&const DeepCollectionEquality().equals(other.fallbackIpcidr, _fallbackIpcidr)&&const DeepCollectionEquality().equals(other.fallbackDomain, _fallbackDomain)&&(identical(other.domain, domain) || other.domain == domain)&&const DeepCollectionEquality().equals(other.hosts, _hosts)&&(identical(other.hostsMapped, hostsMapped) || other.hostsMapped == hostsMapped)&&const DeepCollectionEquality().equals(other.dialHosts, _dialHosts)&&(identical(other.route, route) || other.route == route)&&(identical(other.fakeIp, fakeIp) || other.fakeIp == fakeIp)&&(identical(other.remote, remote) || other.remote == remote)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.policyMatch, policyMatch) || other.policyMatch == policyMatch)&&const DeepCollectionEquality().equals(other.policyServers, _policyServers)&&const DeepCollectionEquality().equals(other.ips, _ips)&&(identical(other.elapsed, elapsed) || other.elapsed == elapsed)&&(identical(other.resolveError, resolveError) || other.resolveError == resolveError)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.ruleIndex, ruleIndex) || other.ruleIndex == ruleIndex)&&(identical(other.rule, rule) || other.rule == rule)&&(identical(other.fallbackDirect, fallbackDirect) || other.fallbackDirect == fallbackDirect)&&const DeepCollectionEquality().equals(other.chains, _chains)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,enable,enhancedMode,useHosts,useSystemHosts,fakeIpRange,filterMode,const DeepCollectionEquality().hash(_filter),const DeepCollectionEquality().hash(_policies),const DeepCollectionEquality().hash(_nameservers),const DeepCollectionEquality().hash(_fallback),fallbackGeoip,const DeepCollectionEquality().hash(_fallbackIpcidr),const DeepCollectionEquality().hash(_fallbackDomain),domain,const DeepCollectionEquality().hash(_hosts),hostsMapped,const DeepCollectionEquality().hash(_dialHosts),route,fakeIp,remote,stage,policyMatch,const DeepCollectionEquality().hash(_policyServers),const DeepCollectionEquality().hash(_ips),elapsed,resolveError,mode,ruleIndex,rule,fallbackDirect,const DeepCollectionEquality().hash(_chains),error]);
}

@override
String toString() {
    return 'DnsTraceResult(enable: $enable, enhancedMode: $enhancedMode, useHosts: $useHosts, useSystemHosts: $useSystemHosts, fakeIpRange: $fakeIpRange, filterMode: $filterMode, filter: $filter, policies: $policies, nameservers: $nameservers, fallback: $fallback, fallbackGeoip: $fallbackGeoip, fallbackIpcidr: $fallbackIpcidr, fallbackDomain: $fallbackDomain, domain: $domain, hosts: $hosts, hostsMapped: $hostsMapped, dialHosts: $dialHosts, route: $route, fakeIp: $fakeIp, remote: $remote, stage: $stage, policyMatch: $policyMatch, policyServers: $policyServers, ips: $ips, elapsed: $elapsed, resolveError: $resolveError, mode: $mode, ruleIndex: $ruleIndex, rule: $rule, fallbackDirect: $fallbackDirect, chains: $chains, error: $error)';
}


}

/// @nodoc
abstract mixin class _$DnsTraceResultCopyWith<$Res> implements $DnsTraceResultCopyWith<$Res> {
  factory _$DnsTraceResultCopyWith(_DnsTraceResult value, $Res Function(_DnsTraceResult) _then) = __$DnsTraceResultCopyWithImpl;
@override @useResult
$Res call({
 bool enable,@JsonKey(name: 'enhanced-mode') String enhancedMode,@JsonKey(name: 'use-hosts') bool useHosts,@JsonKey(name: 'use-system-hosts') bool useSystemHosts,@JsonKey(name: 'fake-ip-range') String fakeIpRange,@JsonKey(name: 'filter-mode') String filterMode, List<String> filter, List<DnsTracePolicy> policies, List<String> nameservers, List<String> fallback,@JsonKey(name: 'fallback-geoip') String fallbackGeoip,@JsonKey(name: 'fallback-ipcidr') List<String> fallbackIpcidr,@JsonKey(name: 'fallback-domain') List<String> fallbackDomain, String domain, List<String> hosts,@JsonKey(name: 'hosts-mapped') String hostsMapped,@JsonKey(name: 'dial-hosts') List<String> dialHosts, String route,@JsonKey(name: 'fake-ip') String fakeIp, bool remote, String stage,@JsonKey(name: 'policy-match') String policyMatch,@JsonKey(name: 'policy-servers') List<String> policyServers, List<String> ips, double elapsed,@JsonKey(name: 'resolve-error') String resolveError, String mode,@JsonKey(name: 'rule-index') int ruleIndex, String rule,@JsonKey(name: 'fallback-direct') bool fallbackDirect, List<RouteTraceChain> chains, String error
});




}
/// @nodoc
class __$DnsTraceResultCopyWithImpl<$Res>
    implements _$DnsTraceResultCopyWith<$Res> {
  __$DnsTraceResultCopyWithImpl(this._self, this._then);

  final _DnsTraceResult _self;
  final $Res Function(_DnsTraceResult) _then;

/// Create a copy of DnsTraceResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enable = null,Object? enhancedMode = null,Object? useHosts = null,Object? useSystemHosts = null,Object? fakeIpRange = null,Object? filterMode = null,Object? filter = null,Object? policies = null,Object? nameservers = null,Object? fallback = null,Object? fallbackGeoip = null,Object? fallbackIpcidr = null,Object? fallbackDomain = null,Object? domain = null,Object? hosts = null,Object? hostsMapped = null,Object? dialHosts = null,Object? route = null,Object? fakeIp = null,Object? remote = null,Object? stage = null,Object? policyMatch = null,Object? policyServers = null,Object? ips = null,Object? elapsed = null,Object? resolveError = null,Object? mode = null,Object? ruleIndex = null,Object? rule = null,Object? fallbackDirect = null,Object? chains = null,Object? error = null,}) {
  return _then(_DnsTraceResult(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,enhancedMode: null == enhancedMode ? _self.enhancedMode : enhancedMode // ignore: cast_nullable_to_non_nullable
as String,useHosts: null == useHosts ? _self.useHosts : useHosts // ignore: cast_nullable_to_non_nullable
as bool,useSystemHosts: null == useSystemHosts ? _self.useSystemHosts : useSystemHosts // ignore: cast_nullable_to_non_nullable
as bool,fakeIpRange: null == fakeIpRange ? _self.fakeIpRange : fakeIpRange // ignore: cast_nullable_to_non_nullable
as String,filterMode: null == filterMode ? _self.filterMode : filterMode // ignore: cast_nullable_to_non_nullable
as String,filter: null == filter ? _self._filter : filter // ignore: cast_nullable_to_non_nullable
as List<String>,policies: null == policies ? _self._policies : policies // ignore: cast_nullable_to_non_nullable
as List<DnsTracePolicy>,nameservers: null == nameservers ? _self._nameservers : nameservers // ignore: cast_nullable_to_non_nullable
as List<String>,fallback: null == fallback ? _self._fallback : fallback // ignore: cast_nullable_to_non_nullable
as List<String>,fallbackGeoip: null == fallbackGeoip ? _self.fallbackGeoip : fallbackGeoip // ignore: cast_nullable_to_non_nullable
as String,fallbackIpcidr: null == fallbackIpcidr ? _self._fallbackIpcidr : fallbackIpcidr // ignore: cast_nullable_to_non_nullable
as List<String>,fallbackDomain: null == fallbackDomain ? _self._fallbackDomain : fallbackDomain // ignore: cast_nullable_to_non_nullable
as List<String>,domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as String,hosts: null == hosts ? _self._hosts : hosts // ignore: cast_nullable_to_non_nullable
as List<String>,hostsMapped: null == hostsMapped ? _self.hostsMapped : hostsMapped // ignore: cast_nullable_to_non_nullable
as String,dialHosts: null == dialHosts ? _self._dialHosts : dialHosts // ignore: cast_nullable_to_non_nullable
as List<String>,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String,fakeIp: null == fakeIp ? _self.fakeIp : fakeIp // ignore: cast_nullable_to_non_nullable
as String,remote: null == remote ? _self.remote : remote // ignore: cast_nullable_to_non_nullable
as bool,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,policyMatch: null == policyMatch ? _self.policyMatch : policyMatch // ignore: cast_nullable_to_non_nullable
as String,policyServers: null == policyServers ? _self._policyServers : policyServers // ignore: cast_nullable_to_non_nullable
as List<String>,ips: null == ips ? _self._ips : ips // ignore: cast_nullable_to_non_nullable
as List<String>,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as double,resolveError: null == resolveError ? _self.resolveError : resolveError // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,ruleIndex: null == ruleIndex ? _self.ruleIndex : ruleIndex // ignore: cast_nullable_to_non_nullable
as int,rule: null == rule ? _self.rule : rule // ignore: cast_nullable_to_non_nullable
as String,fallbackDirect: null == fallbackDirect ? _self.fallbackDirect : fallbackDirect // ignore: cast_nullable_to_non_nullable
as bool,chains: null == chains ? _self._chains : chains // ignore: cast_nullable_to_non_nullable
as List<RouteTraceChain>,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MrsPrepareResult {

 String get version; int get geosite; int get geoip; bool get extracted; double get elapsed; String get error;
/// Create a copy of MrsPrepareResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MrsPrepareResultCopyWith<MrsPrepareResult> get copyWith => _$MrsPrepareResultCopyWithImpl<MrsPrepareResult>(this as MrsPrepareResult, _$identity);

  /// Serializes this MrsPrepareResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MrsPrepareResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MrsPrepareResult&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.geosite, _this.geosite) || other.geosite == _this.geosite)&&(identical(other.geoip, _this.geoip) || other.geoip == _this.geoip)&&(identical(other.extracted, _this.extracted) || other.extracted == _this.extracted)&&(identical(other.elapsed, _this.elapsed) || other.elapsed == _this.elapsed)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MrsPrepareResult;
  return Object.hash(runtimeType,_this.version,_this.geosite,_this.geoip,_this.extracted,_this.elapsed,_this.error);
}

@override
String toString() {
  final _this = this as MrsPrepareResult;
  return 'MrsPrepareResult(version: ${_this.version}, geosite: ${_this.geosite}, geoip: ${_this.geoip}, extracted: ${_this.extracted}, elapsed: ${_this.elapsed}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $MrsPrepareResultCopyWith<$Res>  {
  factory $MrsPrepareResultCopyWith(MrsPrepareResult value, $Res Function(MrsPrepareResult) _then) = _$MrsPrepareResultCopyWithImpl;
@useResult
$Res call({
 String version, int geosite, int geoip, bool extracted, double elapsed, String error
});




}
/// @nodoc
class _$MrsPrepareResultCopyWithImpl<$Res>
    implements $MrsPrepareResultCopyWith<$Res> {
  _$MrsPrepareResultCopyWithImpl(this._self, this._then);

  final MrsPrepareResult _self;
  final $Res Function(MrsPrepareResult) _then;

/// Create a copy of MrsPrepareResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? geosite = null,Object? geoip = null,Object? extracted = null,Object? elapsed = null,Object? error = null,}) {
  return _then(MrsPrepareResult(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,geosite: null == geosite ? _self.geosite : geosite // ignore: cast_nullable_to_non_nullable
as int,geoip: null == geoip ? _self.geoip : geoip // ignore: cast_nullable_to_non_nullable
as int,extracted: null == extracted ? _self.extracted : extracted // ignore: cast_nullable_to_non_nullable
as bool,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as double,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MrsPrepareResult].
extension MrsPrepareResultPatterns on MrsPrepareResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MrsPrepareResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MrsPrepareResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MrsPrepareResult value)  $default,){
final _that = this;
switch (_that) {
case _MrsPrepareResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MrsPrepareResult value)?  $default,){
final _that = this;
switch (_that) {
case _MrsPrepareResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String version,  int geosite,  int geoip,  bool extracted,  double elapsed,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MrsPrepareResult() when $default != null:
return $default(_that.version,_that.geosite,_that.geoip,_that.extracted,_that.elapsed,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String version,  int geosite,  int geoip,  bool extracted,  double elapsed,  String error)  $default,) {final _that = this;
switch (_that) {
case _MrsPrepareResult():
return $default(_that.version,_that.geosite,_that.geoip,_that.extracted,_that.elapsed,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String version,  int geosite,  int geoip,  bool extracted,  double elapsed,  String error)?  $default,) {final _that = this;
switch (_that) {
case _MrsPrepareResult() when $default != null:
return $default(_that.version,_that.geosite,_that.geoip,_that.extracted,_that.elapsed,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MrsPrepareResult implements MrsPrepareResult {
  const _MrsPrepareResult({this.version = '', this.geosite = 0, this.geoip = 0, this.extracted = false, this.elapsed = 0, this.error = ''});
  factory _MrsPrepareResult.fromJson(Map<String, dynamic> json) => _$MrsPrepareResultFromJson(json);

@override@JsonKey() final  String version;
@override@JsonKey() final  int geosite;
@override@JsonKey() final  int geoip;
@override@JsonKey() final  bool extracted;
@override@JsonKey() final  double elapsed;
@override@JsonKey() final  String error;

/// Create a copy of MrsPrepareResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MrsPrepareResultCopyWith<_MrsPrepareResult> get copyWith => __$MrsPrepareResultCopyWithImpl<_MrsPrepareResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MrsPrepareResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MrsPrepareResult&&(identical(other.version, version) || other.version == version)&&(identical(other.geosite, geosite) || other.geosite == geosite)&&(identical(other.geoip, geoip) || other.geoip == geoip)&&(identical(other.extracted, extracted) || other.extracted == extracted)&&(identical(other.elapsed, elapsed) || other.elapsed == elapsed)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,geosite,geoip,extracted,elapsed,error);
}

@override
String toString() {
    return 'MrsPrepareResult(version: $version, geosite: $geosite, geoip: $geoip, extracted: $extracted, elapsed: $elapsed, error: $error)';
}


}

/// @nodoc
abstract mixin class _$MrsPrepareResultCopyWith<$Res> implements $MrsPrepareResultCopyWith<$Res> {
  factory _$MrsPrepareResultCopyWith(_MrsPrepareResult value, $Res Function(_MrsPrepareResult) _then) = __$MrsPrepareResultCopyWithImpl;
@override @useResult
$Res call({
 String version, int geosite, int geoip, bool extracted, double elapsed, String error
});




}
/// @nodoc
class __$MrsPrepareResultCopyWithImpl<$Res>
    implements _$MrsPrepareResultCopyWith<$Res> {
  __$MrsPrepareResultCopyWithImpl(this._self, this._then);

  final _MrsPrepareResult _self;
  final $Res Function(_MrsPrepareResult) _then;

/// Create a copy of MrsPrepareResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? geosite = null,Object? geoip = null,Object? extracted = null,Object? elapsed = null,Object? error = null,}) {
  return _then(_MrsPrepareResult(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,geosite: null == geosite ? _self.geosite : geosite // ignore: cast_nullable_to_non_nullable
as int,geoip: null == geoip ? _self.geoip : geoip // ignore: cast_nullable_to_non_nullable
as int,extracted: null == extracted ? _self.extracted : extracted // ignore: cast_nullable_to_non_nullable
as bool,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as double,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MrsMatch {

 String get kind; String get name; String get file; int get count; String get via; bool get referenced;
/// Create a copy of MrsMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MrsMatchCopyWith<MrsMatch> get copyWith => _$MrsMatchCopyWithImpl<MrsMatch>(this as MrsMatch, _$identity);

  /// Serializes this MrsMatch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MrsMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MrsMatch&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.file, _this.file) || other.file == _this.file)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.via, _this.via) || other.via == _this.via)&&(identical(other.referenced, _this.referenced) || other.referenced == _this.referenced));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MrsMatch;
  return Object.hash(runtimeType,_this.kind,_this.name,_this.file,_this.count,_this.via,_this.referenced);
}

@override
String toString() {
  final _this = this as MrsMatch;
  return 'MrsMatch(kind: ${_this.kind}, name: ${_this.name}, file: ${_this.file}, count: ${_this.count}, via: ${_this.via}, referenced: ${_this.referenced})';
}


}

/// @nodoc
abstract mixin class $MrsMatchCopyWith<$Res>  {
  factory $MrsMatchCopyWith(MrsMatch value, $Res Function(MrsMatch) _then) = _$MrsMatchCopyWithImpl;
@useResult
$Res call({
 String kind, String name, String file, int count, String via, bool referenced
});




}
/// @nodoc
class _$MrsMatchCopyWithImpl<$Res>
    implements $MrsMatchCopyWith<$Res> {
  _$MrsMatchCopyWithImpl(this._self, this._then);

  final MrsMatch _self;
  final $Res Function(MrsMatch) _then;

/// Create a copy of MrsMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? name = null,Object? file = null,Object? count = null,Object? via = null,Object? referenced = null,}) {
  return _then(MrsMatch(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,file: null == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,via: null == via ? _self.via : via // ignore: cast_nullable_to_non_nullable
as String,referenced: null == referenced ? _self.referenced : referenced // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MrsMatch].
extension MrsMatchPatterns on MrsMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MrsMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MrsMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MrsMatch value)  $default,){
final _that = this;
switch (_that) {
case _MrsMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MrsMatch value)?  $default,){
final _that = this;
switch (_that) {
case _MrsMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  String name,  String file,  int count,  String via,  bool referenced)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MrsMatch() when $default != null:
return $default(_that.kind,_that.name,_that.file,_that.count,_that.via,_that.referenced);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  String name,  String file,  int count,  String via,  bool referenced)  $default,) {final _that = this;
switch (_that) {
case _MrsMatch():
return $default(_that.kind,_that.name,_that.file,_that.count,_that.via,_that.referenced);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  String name,  String file,  int count,  String via,  bool referenced)?  $default,) {final _that = this;
switch (_that) {
case _MrsMatch() when $default != null:
return $default(_that.kind,_that.name,_that.file,_that.count,_that.via,_that.referenced);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MrsMatch implements MrsMatch {
  const _MrsMatch({this.kind = '', this.name = '', this.file = '', this.count = 0, this.via = '', this.referenced = false});
  factory _MrsMatch.fromJson(Map<String, dynamic> json) => _$MrsMatchFromJson(json);

@override@JsonKey() final  String kind;
@override@JsonKey() final  String name;
@override@JsonKey() final  String file;
@override@JsonKey() final  int count;
@override@JsonKey() final  String via;
@override@JsonKey() final  bool referenced;

/// Create a copy of MrsMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MrsMatchCopyWith<_MrsMatch> get copyWith => __$MrsMatchCopyWithImpl<_MrsMatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MrsMatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MrsMatch&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.name, name) || other.name == name)&&(identical(other.file, file) || other.file == file)&&(identical(other.count, count) || other.count == count)&&(identical(other.via, via) || other.via == via)&&(identical(other.referenced, referenced) || other.referenced == referenced));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,name,file,count,via,referenced);
}

@override
String toString() {
    return 'MrsMatch(kind: $kind, name: $name, file: $file, count: $count, via: $via, referenced: $referenced)';
}


}

/// @nodoc
abstract mixin class _$MrsMatchCopyWith<$Res> implements $MrsMatchCopyWith<$Res> {
  factory _$MrsMatchCopyWith(_MrsMatch value, $Res Function(_MrsMatch) _then) = __$MrsMatchCopyWithImpl;
@override @useResult
$Res call({
 String kind, String name, String file, int count, String via, bool referenced
});




}
/// @nodoc
class __$MrsMatchCopyWithImpl<$Res>
    implements _$MrsMatchCopyWith<$Res> {
  __$MrsMatchCopyWithImpl(this._self, this._then);

  final _MrsMatch _self;
  final $Res Function(_MrsMatch) _then;

/// Create a copy of MrsMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? name = null,Object? file = null,Object? count = null,Object? via = null,Object? referenced = null,}) {
  return _then(_MrsMatch(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,file: null == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,via: null == via ? _self.via : via // ignore: cast_nullable_to_non_nullable
as String,referenced: null == referenced ? _self.referenced : referenced // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MrsLookupResult {

 String get target; String get host; List<String> get ips; List<MrsMatch> get matches; double get elapsed; String get error;
/// Create a copy of MrsLookupResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MrsLookupResultCopyWith<MrsLookupResult> get copyWith => _$MrsLookupResultCopyWithImpl<MrsLookupResult>(this as MrsLookupResult, _$identity);

  /// Serializes this MrsLookupResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MrsLookupResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MrsLookupResult&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.host, _this.host) || other.host == _this.host)&&const DeepCollectionEquality().equals(other.ips, _this.ips)&&const DeepCollectionEquality().equals(other.matches, _this.matches)&&(identical(other.elapsed, _this.elapsed) || other.elapsed == _this.elapsed)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MrsLookupResult;
  return Object.hash(runtimeType,_this.target,_this.host,const DeepCollectionEquality().hash(_this.ips),const DeepCollectionEquality().hash(_this.matches),_this.elapsed,_this.error);
}

@override
String toString() {
  final _this = this as MrsLookupResult;
  return 'MrsLookupResult(target: ${_this.target}, host: ${_this.host}, ips: ${_this.ips}, matches: ${_this.matches}, elapsed: ${_this.elapsed}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $MrsLookupResultCopyWith<$Res>  {
  factory $MrsLookupResultCopyWith(MrsLookupResult value, $Res Function(MrsLookupResult) _then) = _$MrsLookupResultCopyWithImpl;
@useResult
$Res call({
 String target, String host, List<String> ips, List<MrsMatch> matches, double elapsed, String error
});




}
/// @nodoc
class _$MrsLookupResultCopyWithImpl<$Res>
    implements $MrsLookupResultCopyWith<$Res> {
  _$MrsLookupResultCopyWithImpl(this._self, this._then);

  final MrsLookupResult _self;
  final $Res Function(MrsLookupResult) _then;

/// Create a copy of MrsLookupResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? target = null,Object? host = null,Object? ips = null,Object? matches = null,Object? elapsed = null,Object? error = null,}) {
  return _then(MrsLookupResult(
target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,ips: null == ips ? _self.ips : ips // ignore: cast_nullable_to_non_nullable
as List<String>,matches: null == matches ? _self.matches : matches // ignore: cast_nullable_to_non_nullable
as List<MrsMatch>,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as double,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MrsLookupResult].
extension MrsLookupResultPatterns on MrsLookupResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MrsLookupResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MrsLookupResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MrsLookupResult value)  $default,){
final _that = this;
switch (_that) {
case _MrsLookupResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MrsLookupResult value)?  $default,){
final _that = this;
switch (_that) {
case _MrsLookupResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String target,  String host,  List<String> ips,  List<MrsMatch> matches,  double elapsed,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MrsLookupResult() when $default != null:
return $default(_that.target,_that.host,_that.ips,_that.matches,_that.elapsed,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String target,  String host,  List<String> ips,  List<MrsMatch> matches,  double elapsed,  String error)  $default,) {final _that = this;
switch (_that) {
case _MrsLookupResult():
return $default(_that.target,_that.host,_that.ips,_that.matches,_that.elapsed,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String target,  String host,  List<String> ips,  List<MrsMatch> matches,  double elapsed,  String error)?  $default,) {final _that = this;
switch (_that) {
case _MrsLookupResult() when $default != null:
return $default(_that.target,_that.host,_that.ips,_that.matches,_that.elapsed,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MrsLookupResult implements MrsLookupResult {
  const _MrsLookupResult({this.target = '', this.host = '',  List<String> ips = const [],  List<MrsMatch> matches = const [], this.elapsed = 0, this.error = ''}): _ips = ips,_matches = matches;
  factory _MrsLookupResult.fromJson(Map<String, dynamic> json) => _$MrsLookupResultFromJson(json);

@override@JsonKey() final  String target;
@override@JsonKey() final  String host;
 final  List<String> _ips;
@override@JsonKey() List<String> get ips {
  if (_ips is EqualUnmodifiableListView) return _ips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ips);
}

 final  List<MrsMatch> _matches;
@override@JsonKey() List<MrsMatch> get matches {
  if (_matches is EqualUnmodifiableListView) return _matches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_matches);
}

@override@JsonKey() final  double elapsed;
@override@JsonKey() final  String error;

/// Create a copy of MrsLookupResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MrsLookupResultCopyWith<_MrsLookupResult> get copyWith => __$MrsLookupResultCopyWithImpl<_MrsLookupResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MrsLookupResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MrsLookupResult&&(identical(other.target, target) || other.target == target)&&(identical(other.host, host) || other.host == host)&&const DeepCollectionEquality().equals(other.ips, _ips)&&const DeepCollectionEquality().equals(other.matches, _matches)&&(identical(other.elapsed, elapsed) || other.elapsed == elapsed)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,target,host,const DeepCollectionEquality().hash(_ips),const DeepCollectionEquality().hash(_matches),elapsed,error);
}

@override
String toString() {
    return 'MrsLookupResult(target: $target, host: $host, ips: $ips, matches: $matches, elapsed: $elapsed, error: $error)';
}


}

/// @nodoc
abstract mixin class _$MrsLookupResultCopyWith<$Res> implements $MrsLookupResultCopyWith<$Res> {
  factory _$MrsLookupResultCopyWith(_MrsLookupResult value, $Res Function(_MrsLookupResult) _then) = __$MrsLookupResultCopyWithImpl;
@override @useResult
$Res call({
 String target, String host, List<String> ips, List<MrsMatch> matches, double elapsed, String error
});




}
/// @nodoc
class __$MrsLookupResultCopyWithImpl<$Res>
    implements _$MrsLookupResultCopyWith<$Res> {
  __$MrsLookupResultCopyWithImpl(this._self, this._then);

  final _MrsLookupResult _self;
  final $Res Function(_MrsLookupResult) _then;

/// Create a copy of MrsLookupResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? target = null,Object? host = null,Object? ips = null,Object? matches = null,Object? elapsed = null,Object? error = null,}) {
  return _then(_MrsLookupResult(
target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,ips: null == ips ? _self._ips : ips // ignore: cast_nullable_to_non_nullable
as List<String>,matches: null == matches ? _self._matches : matches // ignore: cast_nullable_to_non_nullable
as List<MrsMatch>,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as double,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AgeCryptResult {

 String get data; String get error;
/// Create a copy of AgeCryptResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgeCryptResultCopyWith<AgeCryptResult> get copyWith => _$AgeCryptResultCopyWithImpl<AgeCryptResult>(this as AgeCryptResult, _$identity);

  /// Serializes this AgeCryptResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgeCryptResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgeCryptResult&&(identical(other.data, _this.data) || other.data == _this.data)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgeCryptResult;
  return Object.hash(runtimeType,_this.data,_this.error);
}

@override
String toString() {
  final _this = this as AgeCryptResult;
  return 'AgeCryptResult(data: ${_this.data}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $AgeCryptResultCopyWith<$Res>  {
  factory $AgeCryptResultCopyWith(AgeCryptResult value, $Res Function(AgeCryptResult) _then) = _$AgeCryptResultCopyWithImpl;
@useResult
$Res call({
 String data, String error
});




}
/// @nodoc
class _$AgeCryptResultCopyWithImpl<$Res>
    implements $AgeCryptResultCopyWith<$Res> {
  _$AgeCryptResultCopyWithImpl(this._self, this._then);

  final AgeCryptResult _self;
  final $Res Function(AgeCryptResult) _then;

/// Create a copy of AgeCryptResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,Object? error = null,}) {
  return _then(AgeCryptResult(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AgeCryptResult].
extension AgeCryptResultPatterns on AgeCryptResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgeCryptResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgeCryptResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgeCryptResult value)  $default,){
final _that = this;
switch (_that) {
case _AgeCryptResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgeCryptResult value)?  $default,){
final _that = this;
switch (_that) {
case _AgeCryptResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String data,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgeCryptResult() when $default != null:
return $default(_that.data,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String data,  String error)  $default,) {final _that = this;
switch (_that) {
case _AgeCryptResult():
return $default(_that.data,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String data,  String error)?  $default,) {final _that = this;
switch (_that) {
case _AgeCryptResult() when $default != null:
return $default(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgeCryptResult implements AgeCryptResult {
  const _AgeCryptResult({this.data = '', this.error = ''});
  factory _AgeCryptResult.fromJson(Map<String, dynamic> json) => _$AgeCryptResultFromJson(json);

@override@JsonKey() final  String data;
@override@JsonKey() final  String error;

/// Create a copy of AgeCryptResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgeCryptResultCopyWith<_AgeCryptResult> get copyWith => __$AgeCryptResultCopyWithImpl<_AgeCryptResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgeCryptResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgeCryptResult&&(identical(other.data, data) || other.data == data)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data,error);
}

@override
String toString() {
    return 'AgeCryptResult(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class _$AgeCryptResultCopyWith<$Res> implements $AgeCryptResultCopyWith<$Res> {
  factory _$AgeCryptResultCopyWith(_AgeCryptResult value, $Res Function(_AgeCryptResult) _then) = __$AgeCryptResultCopyWithImpl;
@override @useResult
$Res call({
 String data, String error
});




}
/// @nodoc
class __$AgeCryptResultCopyWithImpl<$Res>
    implements _$AgeCryptResultCopyWith<$Res> {
  __$AgeCryptResultCopyWithImpl(this._self, this._then);

  final _AgeCryptResult _self;
  final $Res Function(_AgeCryptResult) _then;

/// Create a copy of AgeCryptResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(_AgeCryptResult(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
