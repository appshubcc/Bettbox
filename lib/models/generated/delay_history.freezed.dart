// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../delay_history.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DelayStats {

 int get samples; int get tests; double get availability; int get median; int get swing;@JsonKey(name: 'spike-rate') double get spikeRate; int get score;
/// Create a copy of DelayStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DelayStatsCopyWith<DelayStats> get copyWith => _$DelayStatsCopyWithImpl<DelayStats>(this as DelayStats, _$identity);

  /// Serializes this DelayStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DelayStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DelayStats&&(identical(other.samples, _this.samples) || other.samples == _this.samples)&&(identical(other.tests, _this.tests) || other.tests == _this.tests)&&(identical(other.availability, _this.availability) || other.availability == _this.availability)&&(identical(other.median, _this.median) || other.median == _this.median)&&(identical(other.swing, _this.swing) || other.swing == _this.swing)&&(identical(other.spikeRate, _this.spikeRate) || other.spikeRate == _this.spikeRate)&&(identical(other.score, _this.score) || other.score == _this.score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DelayStats;
  return Object.hash(runtimeType,_this.samples,_this.tests,_this.availability,_this.median,_this.swing,_this.spikeRate,_this.score);
}

@override
String toString() {
  final _this = this as DelayStats;
  return 'DelayStats(samples: ${_this.samples}, tests: ${_this.tests}, availability: ${_this.availability}, median: ${_this.median}, swing: ${_this.swing}, spikeRate: ${_this.spikeRate}, score: ${_this.score})';
}


}

/// @nodoc
abstract mixin class $DelayStatsCopyWith<$Res>  {
  factory $DelayStatsCopyWith(DelayStats value, $Res Function(DelayStats) _then) = _$DelayStatsCopyWithImpl;
@useResult
$Res call({
 int samples, int tests, double availability, int median, int swing,@JsonKey(name: 'spike-rate') double spikeRate, int score
});




}
/// @nodoc
class _$DelayStatsCopyWithImpl<$Res>
    implements $DelayStatsCopyWith<$Res> {
  _$DelayStatsCopyWithImpl(this._self, this._then);

  final DelayStats _self;
  final $Res Function(DelayStats) _then;

/// Create a copy of DelayStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? samples = null,Object? tests = null,Object? availability = null,Object? median = null,Object? swing = null,Object? spikeRate = null,Object? score = null,}) {
  return _then(DelayStats(
samples: null == samples ? _self.samples : samples // ignore: cast_nullable_to_non_nullable
as int,tests: null == tests ? _self.tests : tests // ignore: cast_nullable_to_non_nullable
as int,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as double,median: null == median ? _self.median : median // ignore: cast_nullable_to_non_nullable
as int,swing: null == swing ? _self.swing : swing // ignore: cast_nullable_to_non_nullable
as int,spikeRate: null == spikeRate ? _self.spikeRate : spikeRate // ignore: cast_nullable_to_non_nullable
as double,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DelayStats].
extension DelayStatsPatterns on DelayStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DelayStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DelayStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DelayStats value)  $default,){
final _that = this;
switch (_that) {
case _DelayStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DelayStats value)?  $default,){
final _that = this;
switch (_that) {
case _DelayStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int samples,  int tests,  double availability,  int median,  int swing, @JsonKey(name: 'spike-rate')  double spikeRate,  int score)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DelayStats() when $default != null:
return $default(_that.samples,_that.tests,_that.availability,_that.median,_that.swing,_that.spikeRate,_that.score);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int samples,  int tests,  double availability,  int median,  int swing, @JsonKey(name: 'spike-rate')  double spikeRate,  int score)  $default,) {final _that = this;
switch (_that) {
case _DelayStats():
return $default(_that.samples,_that.tests,_that.availability,_that.median,_that.swing,_that.spikeRate,_that.score);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int samples,  int tests,  double availability,  int median,  int swing, @JsonKey(name: 'spike-rate')  double spikeRate,  int score)?  $default,) {final _that = this;
switch (_that) {
case _DelayStats() when $default != null:
return $default(_that.samples,_that.tests,_that.availability,_that.median,_that.swing,_that.spikeRate,_that.score);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DelayStats implements DelayStats {
  const _DelayStats({this.samples = 0, this.tests = 0, this.availability = 0, this.median = 0, this.swing = -1, @JsonKey(name: 'spike-rate') this.spikeRate = -1, this.score = -1});
  factory _DelayStats.fromJson(Map<String, dynamic> json) => _$DelayStatsFromJson(json);

@override@JsonKey() final  int samples;
@override@JsonKey() final  int tests;
@override@JsonKey() final  double availability;
@override@JsonKey() final  int median;
@override@JsonKey() final  int swing;
@override@JsonKey(name: 'spike-rate') final  double spikeRate;
@override@JsonKey() final  int score;

/// Create a copy of DelayStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DelayStatsCopyWith<_DelayStats> get copyWith => __$DelayStatsCopyWithImpl<_DelayStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DelayStatsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DelayStats&&(identical(other.samples, samples) || other.samples == samples)&&(identical(other.tests, tests) || other.tests == tests)&&(identical(other.availability, availability) || other.availability == availability)&&(identical(other.median, median) || other.median == median)&&(identical(other.swing, swing) || other.swing == swing)&&(identical(other.spikeRate, spikeRate) || other.spikeRate == spikeRate)&&(identical(other.score, score) || other.score == score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,samples,tests,availability,median,swing,spikeRate,score);
}

@override
String toString() {
    return 'DelayStats(samples: $samples, tests: $tests, availability: $availability, median: $median, swing: $swing, spikeRate: $spikeRate, score: $score)';
}


}

/// @nodoc
abstract mixin class _$DelayStatsCopyWith<$Res> implements $DelayStatsCopyWith<$Res> {
  factory _$DelayStatsCopyWith(_DelayStats value, $Res Function(_DelayStats) _then) = __$DelayStatsCopyWithImpl;
@override @useResult
$Res call({
 int samples, int tests, double availability, int median, int swing,@JsonKey(name: 'spike-rate') double spikeRate, int score
});




}
/// @nodoc
class __$DelayStatsCopyWithImpl<$Res>
    implements _$DelayStatsCopyWith<$Res> {
  __$DelayStatsCopyWithImpl(this._self, this._then);

  final _DelayStats _self;
  final $Res Function(_DelayStats) _then;

/// Create a copy of DelayStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? samples = null,Object? tests = null,Object? availability = null,Object? median = null,Object? swing = null,Object? spikeRate = null,Object? score = null,}) {
  return _then(_DelayStats(
samples: null == samples ? _self.samples : samples // ignore: cast_nullable_to_non_nullable
as int,tests: null == tests ? _self.tests : tests // ignore: cast_nullable_to_non_nullable
as int,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as double,median: null == median ? _self.median : median // ignore: cast_nullable_to_non_nullable
as int,swing: null == swing ? _self.swing : swing // ignore: cast_nullable_to_non_nullable
as int,spikeRate: null == spikeRate ? _self.spikeRate : spikeRate // ignore: cast_nullable_to_non_nullable
as double,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DelayHistory {

 List<List<int>> get points; DelayStats get stats; int get rank;@JsonKey(name: 'rank-total') int get rankTotal;
/// Create a copy of DelayHistory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DelayHistoryCopyWith<DelayHistory> get copyWith => _$DelayHistoryCopyWithImpl<DelayHistory>(this as DelayHistory, _$identity);

  /// Serializes this DelayHistory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DelayHistory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DelayHistory&&const DeepCollectionEquality().equals(other.points, _this.points)&&(identical(other.stats, _this.stats) || other.stats == _this.stats)&&(identical(other.rank, _this.rank) || other.rank == _this.rank)&&(identical(other.rankTotal, _this.rankTotal) || other.rankTotal == _this.rankTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DelayHistory;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.points),_this.stats,_this.rank,_this.rankTotal);
}

@override
String toString() {
  final _this = this as DelayHistory;
  return 'DelayHistory(points: ${_this.points}, stats: ${_this.stats}, rank: ${_this.rank}, rankTotal: ${_this.rankTotal})';
}


}

/// @nodoc
abstract mixin class $DelayHistoryCopyWith<$Res>  {
  factory $DelayHistoryCopyWith(DelayHistory value, $Res Function(DelayHistory) _then) = _$DelayHistoryCopyWithImpl;
@useResult
$Res call({
 List<List<int>> points, DelayStats stats, int rank,@JsonKey(name: 'rank-total') int rankTotal
});


$DelayStatsCopyWith<$Res> get stats;

}
/// @nodoc
class _$DelayHistoryCopyWithImpl<$Res>
    implements $DelayHistoryCopyWith<$Res> {
  _$DelayHistoryCopyWithImpl(this._self, this._then);

  final DelayHistory _self;
  final $Res Function(DelayHistory) _then;

/// Create a copy of DelayHistory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? points = null,Object? stats = null,Object? rank = null,Object? rankTotal = null,}) {
  return _then(DelayHistory(
points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<List<int>>,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as DelayStats,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,rankTotal: null == rankTotal ? _self.rankTotal : rankTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of DelayHistory
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DelayStatsCopyWith<$Res> get stats {
  
  return $DelayStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// Adds pattern-matching-related methods to [DelayHistory].
extension DelayHistoryPatterns on DelayHistory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DelayHistory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DelayHistory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DelayHistory value)  $default,){
final _that = this;
switch (_that) {
case _DelayHistory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DelayHistory value)?  $default,){
final _that = this;
switch (_that) {
case _DelayHistory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<List<int>> points,  DelayStats stats,  int rank, @JsonKey(name: 'rank-total')  int rankTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DelayHistory() when $default != null:
return $default(_that.points,_that.stats,_that.rank,_that.rankTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<List<int>> points,  DelayStats stats,  int rank, @JsonKey(name: 'rank-total')  int rankTotal)  $default,) {final _that = this;
switch (_that) {
case _DelayHistory():
return $default(_that.points,_that.stats,_that.rank,_that.rankTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<List<int>> points,  DelayStats stats,  int rank, @JsonKey(name: 'rank-total')  int rankTotal)?  $default,) {final _that = this;
switch (_that) {
case _DelayHistory() when $default != null:
return $default(_that.points,_that.stats,_that.rank,_that.rankTotal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DelayHistory implements DelayHistory {
  const _DelayHistory({ List<List<int>> points = const [], this.stats = const DelayStats(), this.rank = 0, @JsonKey(name: 'rank-total') this.rankTotal = 0}): _points = points;
  factory _DelayHistory.fromJson(Map<String, dynamic> json) => _$DelayHistoryFromJson(json);

 final  List<List<int>> _points;
@override@JsonKey() List<List<int>> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

@override@JsonKey() final  DelayStats stats;
@override@JsonKey() final  int rank;
@override@JsonKey(name: 'rank-total') final  int rankTotal;

/// Create a copy of DelayHistory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DelayHistoryCopyWith<_DelayHistory> get copyWith => __$DelayHistoryCopyWithImpl<_DelayHistory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DelayHistoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DelayHistory&&const DeepCollectionEquality().equals(other.points, _points)&&(identical(other.stats, stats) || other.stats == stats)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.rankTotal, rankTotal) || other.rankTotal == rankTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_points),stats,rank,rankTotal);
}

@override
String toString() {
    return 'DelayHistory(points: $points, stats: $stats, rank: $rank, rankTotal: $rankTotal)';
}


}

/// @nodoc
abstract mixin class _$DelayHistoryCopyWith<$Res> implements $DelayHistoryCopyWith<$Res> {
  factory _$DelayHistoryCopyWith(_DelayHistory value, $Res Function(_DelayHistory) _then) = __$DelayHistoryCopyWithImpl;
@override @useResult
$Res call({
 List<List<int>> points, DelayStats stats, int rank,@JsonKey(name: 'rank-total') int rankTotal
});


@override $DelayStatsCopyWith<$Res> get stats;

}
/// @nodoc
class __$DelayHistoryCopyWithImpl<$Res>
    implements _$DelayHistoryCopyWith<$Res> {
  __$DelayHistoryCopyWithImpl(this._self, this._then);

  final _DelayHistory _self;
  final $Res Function(_DelayHistory) _then;

/// Create a copy of DelayHistory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? points = null,Object? stats = null,Object? rank = null,Object? rankTotal = null,}) {
  return _then(_DelayHistory(
points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<List<int>>,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as DelayStats,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,rankTotal: null == rankTotal ? _self.rankTotal : rankTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of DelayHistory
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DelayStatsCopyWith<$Res> get stats {
  
  return $DelayStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// @nodoc
mixin _$DelayRankItem {

 String get name; String get proxy; DelayStats get stats;
/// Create a copy of DelayRankItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DelayRankItemCopyWith<DelayRankItem> get copyWith => _$DelayRankItemCopyWithImpl<DelayRankItem>(this as DelayRankItem, _$identity);

  /// Serializes this DelayRankItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DelayRankItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DelayRankItem&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.proxy, _this.proxy) || other.proxy == _this.proxy)&&(identical(other.stats, _this.stats) || other.stats == _this.stats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DelayRankItem;
  return Object.hash(runtimeType,_this.name,_this.proxy,_this.stats);
}

@override
String toString() {
  final _this = this as DelayRankItem;
  return 'DelayRankItem(name: ${_this.name}, proxy: ${_this.proxy}, stats: ${_this.stats})';
}


}

/// @nodoc
abstract mixin class $DelayRankItemCopyWith<$Res>  {
  factory $DelayRankItemCopyWith(DelayRankItem value, $Res Function(DelayRankItem) _then) = _$DelayRankItemCopyWithImpl;
@useResult
$Res call({
 String name, String proxy, DelayStats stats
});


$DelayStatsCopyWith<$Res> get stats;

}
/// @nodoc
class _$DelayRankItemCopyWithImpl<$Res>
    implements $DelayRankItemCopyWith<$Res> {
  _$DelayRankItemCopyWithImpl(this._self, this._then);

  final DelayRankItem _self;
  final $Res Function(DelayRankItem) _then;

/// Create a copy of DelayRankItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? proxy = null,Object? stats = null,}) {
  return _then(DelayRankItem(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,proxy: null == proxy ? _self.proxy : proxy // ignore: cast_nullable_to_non_nullable
as String,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as DelayStats,
  ));
}
/// Create a copy of DelayRankItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DelayStatsCopyWith<$Res> get stats {
  
  return $DelayStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// Adds pattern-matching-related methods to [DelayRankItem].
extension DelayRankItemPatterns on DelayRankItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DelayRankItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DelayRankItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DelayRankItem value)  $default,){
final _that = this;
switch (_that) {
case _DelayRankItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DelayRankItem value)?  $default,){
final _that = this;
switch (_that) {
case _DelayRankItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String proxy,  DelayStats stats)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DelayRankItem() when $default != null:
return $default(_that.name,_that.proxy,_that.stats);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String proxy,  DelayStats stats)  $default,) {final _that = this;
switch (_that) {
case _DelayRankItem():
return $default(_that.name,_that.proxy,_that.stats);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String proxy,  DelayStats stats)?  $default,) {final _that = this;
switch (_that) {
case _DelayRankItem() when $default != null:
return $default(_that.name,_that.proxy,_that.stats);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DelayRankItem implements DelayRankItem {
  const _DelayRankItem({required this.name, this.proxy = '', this.stats = const DelayStats()});
  factory _DelayRankItem.fromJson(Map<String, dynamic> json) => _$DelayRankItemFromJson(json);

@override final  String name;
@override@JsonKey() final  String proxy;
@override@JsonKey() final  DelayStats stats;

/// Create a copy of DelayRankItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DelayRankItemCopyWith<_DelayRankItem> get copyWith => __$DelayRankItemCopyWithImpl<_DelayRankItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DelayRankItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DelayRankItem&&(identical(other.name, name) || other.name == name)&&(identical(other.proxy, proxy) || other.proxy == proxy)&&(identical(other.stats, stats) || other.stats == stats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,proxy,stats);
}

@override
String toString() {
    return 'DelayRankItem(name: $name, proxy: $proxy, stats: $stats)';
}


}

/// @nodoc
abstract mixin class _$DelayRankItemCopyWith<$Res> implements $DelayRankItemCopyWith<$Res> {
  factory _$DelayRankItemCopyWith(_DelayRankItem value, $Res Function(_DelayRankItem) _then) = __$DelayRankItemCopyWithImpl;
@override @useResult
$Res call({
 String name, String proxy, DelayStats stats
});


@override $DelayStatsCopyWith<$Res> get stats;

}
/// @nodoc
class __$DelayRankItemCopyWithImpl<$Res>
    implements _$DelayRankItemCopyWith<$Res> {
  __$DelayRankItemCopyWithImpl(this._self, this._then);

  final _DelayRankItem _self;
  final $Res Function(_DelayRankItem) _then;

/// Create a copy of DelayRankItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? proxy = null,Object? stats = null,}) {
  return _then(_DelayRankItem(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,proxy: null == proxy ? _self.proxy : proxy // ignore: cast_nullable_to_non_nullable
as String,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as DelayStats,
  ));
}

/// Create a copy of DelayRankItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DelayStatsCopyWith<$Res> get stats {
  
  return $DelayStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// @nodoc
mixin _$DelayRankTarget {

 String get name; String get proxy; String get url;
/// Create a copy of DelayRankTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DelayRankTargetCopyWith<DelayRankTarget> get copyWith => _$DelayRankTargetCopyWithImpl<DelayRankTarget>(this as DelayRankTarget, _$identity);

  /// Serializes this DelayRankTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DelayRankTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DelayRankTarget&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.proxy, _this.proxy) || other.proxy == _this.proxy)&&(identical(other.url, _this.url) || other.url == _this.url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DelayRankTarget;
  return Object.hash(runtimeType,_this.name,_this.proxy,_this.url);
}

@override
String toString() {
  final _this = this as DelayRankTarget;
  return 'DelayRankTarget(name: ${_this.name}, proxy: ${_this.proxy}, url: ${_this.url})';
}


}

/// @nodoc
abstract mixin class $DelayRankTargetCopyWith<$Res>  {
  factory $DelayRankTargetCopyWith(DelayRankTarget value, $Res Function(DelayRankTarget) _then) = _$DelayRankTargetCopyWithImpl;
@useResult
$Res call({
 String name, String proxy, String url
});




}
/// @nodoc
class _$DelayRankTargetCopyWithImpl<$Res>
    implements $DelayRankTargetCopyWith<$Res> {
  _$DelayRankTargetCopyWithImpl(this._self, this._then);

  final DelayRankTarget _self;
  final $Res Function(DelayRankTarget) _then;

/// Create a copy of DelayRankTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? proxy = null,Object? url = null,}) {
  return _then(DelayRankTarget(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,proxy: null == proxy ? _self.proxy : proxy // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DelayRankTarget].
extension DelayRankTargetPatterns on DelayRankTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DelayRankTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DelayRankTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DelayRankTarget value)  $default,){
final _that = this;
switch (_that) {
case _DelayRankTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DelayRankTarget value)?  $default,){
final _that = this;
switch (_that) {
case _DelayRankTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String proxy,  String url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DelayRankTarget() when $default != null:
return $default(_that.name,_that.proxy,_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String proxy,  String url)  $default,) {final _that = this;
switch (_that) {
case _DelayRankTarget():
return $default(_that.name,_that.proxy,_that.url);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String proxy,  String url)?  $default,) {final _that = this;
switch (_that) {
case _DelayRankTarget() when $default != null:
return $default(_that.name,_that.proxy,_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DelayRankTarget implements DelayRankTarget {
  const _DelayRankTarget({required this.name, required this.proxy, required this.url});
  factory _DelayRankTarget.fromJson(Map<String, dynamic> json) => _$DelayRankTargetFromJson(json);

@override final  String name;
@override final  String proxy;
@override final  String url;

/// Create a copy of DelayRankTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DelayRankTargetCopyWith<_DelayRankTarget> get copyWith => __$DelayRankTargetCopyWithImpl<_DelayRankTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DelayRankTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DelayRankTarget&&(identical(other.name, name) || other.name == name)&&(identical(other.proxy, proxy) || other.proxy == proxy)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,proxy,url);
}

@override
String toString() {
    return 'DelayRankTarget(name: $name, proxy: $proxy, url: $url)';
}


}

/// @nodoc
abstract mixin class _$DelayRankTargetCopyWith<$Res> implements $DelayRankTargetCopyWith<$Res> {
  factory _$DelayRankTargetCopyWith(_DelayRankTarget value, $Res Function(_DelayRankTarget) _then) = __$DelayRankTargetCopyWithImpl;
@override @useResult
$Res call({
 String name, String proxy, String url
});




}
/// @nodoc
class __$DelayRankTargetCopyWithImpl<$Res>
    implements _$DelayRankTargetCopyWith<$Res> {
  __$DelayRankTargetCopyWithImpl(this._self, this._then);

  final _DelayRankTarget _self;
  final $Res Function(_DelayRankTarget) _then;

/// Create a copy of DelayRankTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? proxy = null,Object? url = null,}) {
  return _then(_DelayRankTarget(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,proxy: null == proxy ? _self.proxy : proxy // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DelayHistoryUsage {

 int get size; int get points;
/// Create a copy of DelayHistoryUsage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DelayHistoryUsageCopyWith<DelayHistoryUsage> get copyWith => _$DelayHistoryUsageCopyWithImpl<DelayHistoryUsage>(this as DelayHistoryUsage, _$identity);

  /// Serializes this DelayHistoryUsage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DelayHistoryUsage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DelayHistoryUsage&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.points, _this.points) || other.points == _this.points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DelayHistoryUsage;
  return Object.hash(runtimeType,_this.size,_this.points);
}

@override
String toString() {
  final _this = this as DelayHistoryUsage;
  return 'DelayHistoryUsage(size: ${_this.size}, points: ${_this.points})';
}


}

/// @nodoc
abstract mixin class $DelayHistoryUsageCopyWith<$Res>  {
  factory $DelayHistoryUsageCopyWith(DelayHistoryUsage value, $Res Function(DelayHistoryUsage) _then) = _$DelayHistoryUsageCopyWithImpl;
@useResult
$Res call({
 int size, int points
});




}
/// @nodoc
class _$DelayHistoryUsageCopyWithImpl<$Res>
    implements $DelayHistoryUsageCopyWith<$Res> {
  _$DelayHistoryUsageCopyWithImpl(this._self, this._then);

  final DelayHistoryUsage _self;
  final $Res Function(DelayHistoryUsage) _then;

/// Create a copy of DelayHistoryUsage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? size = null,Object? points = null,}) {
  return _then(DelayHistoryUsage(
size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DelayHistoryUsage].
extension DelayHistoryUsagePatterns on DelayHistoryUsage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DelayHistoryUsage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DelayHistoryUsage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DelayHistoryUsage value)  $default,){
final _that = this;
switch (_that) {
case _DelayHistoryUsage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DelayHistoryUsage value)?  $default,){
final _that = this;
switch (_that) {
case _DelayHistoryUsage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int size,  int points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DelayHistoryUsage() when $default != null:
return $default(_that.size,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int size,  int points)  $default,) {final _that = this;
switch (_that) {
case _DelayHistoryUsage():
return $default(_that.size,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int size,  int points)?  $default,) {final _that = this;
switch (_that) {
case _DelayHistoryUsage() when $default != null:
return $default(_that.size,_that.points);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DelayHistoryUsage implements DelayHistoryUsage {
  const _DelayHistoryUsage({this.size = 0, this.points = 0});
  factory _DelayHistoryUsage.fromJson(Map<String, dynamic> json) => _$DelayHistoryUsageFromJson(json);

@override@JsonKey() final  int size;
@override@JsonKey() final  int points;

/// Create a copy of DelayHistoryUsage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DelayHistoryUsageCopyWith<_DelayHistoryUsage> get copyWith => __$DelayHistoryUsageCopyWithImpl<_DelayHistoryUsage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DelayHistoryUsageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DelayHistoryUsage&&(identical(other.size, size) || other.size == size)&&(identical(other.points, points) || other.points == points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,size,points);
}

@override
String toString() {
    return 'DelayHistoryUsage(size: $size, points: $points)';
}


}

/// @nodoc
abstract mixin class _$DelayHistoryUsageCopyWith<$Res> implements $DelayHistoryUsageCopyWith<$Res> {
  factory _$DelayHistoryUsageCopyWith(_DelayHistoryUsage value, $Res Function(_DelayHistoryUsage) _then) = __$DelayHistoryUsageCopyWithImpl;
@override @useResult
$Res call({
 int size, int points
});




}
/// @nodoc
class __$DelayHistoryUsageCopyWithImpl<$Res>
    implements _$DelayHistoryUsageCopyWith<$Res> {
  __$DelayHistoryUsageCopyWithImpl(this._self, this._then);

  final _DelayHistoryUsage _self;
  final $Res Function(_DelayHistoryUsage) _then;

/// Create a copy of DelayHistoryUsage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? size = null,Object? points = null,}) {
  return _then(_DelayHistoryUsage(
size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
