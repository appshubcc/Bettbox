// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../node.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NodeBinding {

 String? get front; List<String> get groups; bool get all;
/// Create a copy of NodeBinding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NodeBindingCopyWith<NodeBinding> get copyWith => _$NodeBindingCopyWithImpl<NodeBinding>(this as NodeBinding, _$identity);

  /// Serializes this NodeBinding to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NodeBinding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NodeBinding&&(identical(other.front, _this.front) || other.front == _this.front)&&const DeepCollectionEquality().equals(other.groups, _this.groups)&&(identical(other.all, _this.all) || other.all == _this.all));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NodeBinding;
  return Object.hash(runtimeType,_this.front,const DeepCollectionEquality().hash(_this.groups),_this.all);
}

@override
String toString() {
  final _this = this as NodeBinding;
  return 'NodeBinding(front: ${_this.front}, groups: ${_this.groups}, all: ${_this.all})';
}


}

/// @nodoc
abstract mixin class $NodeBindingCopyWith<$Res>  {
  factory $NodeBindingCopyWith(NodeBinding value, $Res Function(NodeBinding) _then) = _$NodeBindingCopyWithImpl;
@useResult
$Res call({
 String? front, List<String> groups, bool all
});




}
/// @nodoc
class _$NodeBindingCopyWithImpl<$Res>
    implements $NodeBindingCopyWith<$Res> {
  _$NodeBindingCopyWithImpl(this._self, this._then);

  final NodeBinding _self;
  final $Res Function(NodeBinding) _then;

/// Create a copy of NodeBinding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? front = freezed,Object? groups = null,Object? all = null,}) {
  return _then(NodeBinding(
front: freezed == front ? _self.front : front // ignore: cast_nullable_to_non_nullable
as String?,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<String>,all: null == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NodeBinding].
extension NodeBindingPatterns on NodeBinding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NodeBinding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NodeBinding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NodeBinding value)  $default,){
final _that = this;
switch (_that) {
case _NodeBinding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NodeBinding value)?  $default,){
final _that = this;
switch (_that) {
case _NodeBinding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? front,  List<String> groups,  bool all)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NodeBinding() when $default != null:
return $default(_that.front,_that.groups,_that.all);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? front,  List<String> groups,  bool all)  $default,) {final _that = this;
switch (_that) {
case _NodeBinding():
return $default(_that.front,_that.groups,_that.all);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? front,  List<String> groups,  bool all)?  $default,) {final _that = this;
switch (_that) {
case _NodeBinding() when $default != null:
return $default(_that.front,_that.groups,_that.all);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NodeBinding implements NodeBinding {
  const _NodeBinding({this.front,  List<String> groups = const [], this.all = false}): _groups = groups;
  factory _NodeBinding.fromJson(Map<String, dynamic> json) => _$NodeBindingFromJson(json);

@override final  String? front;
 final  List<String> _groups;
@override@JsonKey() List<String> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

@override@JsonKey() final  bool all;

/// Create a copy of NodeBinding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NodeBindingCopyWith<_NodeBinding> get copyWith => __$NodeBindingCopyWithImpl<_NodeBinding>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NodeBindingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NodeBinding&&(identical(other.front, front) || other.front == front)&&const DeepCollectionEquality().equals(other.groups, _groups)&&(identical(other.all, all) || other.all == all));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,front,const DeepCollectionEquality().hash(_groups),all);
}

@override
String toString() {
    return 'NodeBinding(front: $front, groups: $groups, all: $all)';
}


}

/// @nodoc
abstract mixin class _$NodeBindingCopyWith<$Res> implements $NodeBindingCopyWith<$Res> {
  factory _$NodeBindingCopyWith(_NodeBinding value, $Res Function(_NodeBinding) _then) = __$NodeBindingCopyWithImpl;
@override @useResult
$Res call({
 String? front, List<String> groups, bool all
});




}
/// @nodoc
class __$NodeBindingCopyWithImpl<$Res>
    implements _$NodeBindingCopyWith<$Res> {
  __$NodeBindingCopyWithImpl(this._self, this._then);

  final _NodeBinding _self;
  final $Res Function(_NodeBinding) _then;

/// Create a copy of NodeBinding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? front = freezed,Object? groups = null,Object? all = null,}) {
  return _then(_NodeBinding(
front: freezed == front ? _self.front : front // ignore: cast_nullable_to_non_nullable
as String?,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<String>,all: null == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ProxyNode {

 String get id; Map<String, dynamic> get proxy; bool get enable;@JsonKey(unknownEnumValue: NodeRole.landing) NodeRole get role; bool get managedEnable; NodeBinding get managed; bool get scriptEnable; NodeBinding get script; Map<String, NodeBinding> get bindings; bool get autoConnect; String? get warpId; String? get warpToken;
/// Create a copy of ProxyNode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProxyNodeCopyWith<ProxyNode> get copyWith => _$ProxyNodeCopyWithImpl<ProxyNode>(this as ProxyNode, _$identity);

  /// Serializes this ProxyNode to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProxyNode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProxyNode&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.proxy, _this.proxy)&&(identical(other.enable, _this.enable) || other.enable == _this.enable)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.managedEnable, _this.managedEnable) || other.managedEnable == _this.managedEnable)&&(identical(other.managed, _this.managed) || other.managed == _this.managed)&&(identical(other.scriptEnable, _this.scriptEnable) || other.scriptEnable == _this.scriptEnable)&&(identical(other.script, _this.script) || other.script == _this.script)&&const DeepCollectionEquality().equals(other.bindings, _this.bindings)&&(identical(other.autoConnect, _this.autoConnect) || other.autoConnect == _this.autoConnect)&&(identical(other.warpId, _this.warpId) || other.warpId == _this.warpId)&&(identical(other.warpToken, _this.warpToken) || other.warpToken == _this.warpToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProxyNode;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.proxy),_this.enable,_this.role,_this.managedEnable,_this.managed,_this.scriptEnable,_this.script,const DeepCollectionEquality().hash(_this.bindings),_this.autoConnect,_this.warpId,_this.warpToken);
}

@override
String toString() {
  final _this = this as ProxyNode;
  return 'ProxyNode(id: ${_this.id}, proxy: ${_this.proxy}, enable: ${_this.enable}, role: ${_this.role}, managedEnable: ${_this.managedEnable}, managed: ${_this.managed}, scriptEnable: ${_this.scriptEnable}, script: ${_this.script}, bindings: ${_this.bindings}, autoConnect: ${_this.autoConnect}, warpId: ${_this.warpId}, warpToken: ${_this.warpToken})';
}


}

/// @nodoc
abstract mixin class $ProxyNodeCopyWith<$Res>  {
  factory $ProxyNodeCopyWith(ProxyNode value, $Res Function(ProxyNode) _then) = _$ProxyNodeCopyWithImpl;
@useResult
$Res call({
 String id, Map<String, dynamic> proxy, bool enable,@JsonKey(unknownEnumValue: NodeRole.landing) NodeRole role, bool managedEnable, NodeBinding managed, bool scriptEnable, NodeBinding script, Map<String, NodeBinding> bindings, bool autoConnect, String? warpId, String? warpToken
});


$NodeBindingCopyWith<$Res> get managed;$NodeBindingCopyWith<$Res> get script;

}
/// @nodoc
class _$ProxyNodeCopyWithImpl<$Res>
    implements $ProxyNodeCopyWith<$Res> {
  _$ProxyNodeCopyWithImpl(this._self, this._then);

  final ProxyNode _self;
  final $Res Function(ProxyNode) _then;

/// Create a copy of ProxyNode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? proxy = null,Object? enable = null,Object? role = null,Object? managedEnable = null,Object? managed = null,Object? scriptEnable = null,Object? script = null,Object? bindings = null,Object? autoConnect = null,Object? warpId = freezed,Object? warpToken = freezed,}) {
  return _then(ProxyNode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,proxy: null == proxy ? _self.proxy : proxy // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as NodeRole,managedEnable: null == managedEnable ? _self.managedEnable : managedEnable // ignore: cast_nullable_to_non_nullable
as bool,managed: null == managed ? _self.managed : managed // ignore: cast_nullable_to_non_nullable
as NodeBinding,scriptEnable: null == scriptEnable ? _self.scriptEnable : scriptEnable // ignore: cast_nullable_to_non_nullable
as bool,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as NodeBinding,bindings: null == bindings ? _self.bindings : bindings // ignore: cast_nullable_to_non_nullable
as Map<String, NodeBinding>,autoConnect: null == autoConnect ? _self.autoConnect : autoConnect // ignore: cast_nullable_to_non_nullable
as bool,warpId: freezed == warpId ? _self.warpId : warpId // ignore: cast_nullable_to_non_nullable
as String?,warpToken: freezed == warpToken ? _self.warpToken : warpToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ProxyNode
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NodeBindingCopyWith<$Res> get managed {
  
  return $NodeBindingCopyWith<$Res>(_self.managed, (value) {
    return _then(_self.copyWith(managed: value));
  });
}/// Create a copy of ProxyNode
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NodeBindingCopyWith<$Res> get script {
  
  return $NodeBindingCopyWith<$Res>(_self.script, (value) {
    return _then(_self.copyWith(script: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProxyNode].
extension ProxyNodePatterns on ProxyNode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProxyNode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProxyNode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProxyNode value)  $default,){
final _that = this;
switch (_that) {
case _ProxyNode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProxyNode value)?  $default,){
final _that = this;
switch (_that) {
case _ProxyNode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  Map<String, dynamic> proxy,  bool enable, @JsonKey(unknownEnumValue: NodeRole.landing)  NodeRole role,  bool managedEnable,  NodeBinding managed,  bool scriptEnable,  NodeBinding script,  Map<String, NodeBinding> bindings,  bool autoConnect,  String? warpId,  String? warpToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProxyNode() when $default != null:
return $default(_that.id,_that.proxy,_that.enable,_that.role,_that.managedEnable,_that.managed,_that.scriptEnable,_that.script,_that.bindings,_that.autoConnect,_that.warpId,_that.warpToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  Map<String, dynamic> proxy,  bool enable, @JsonKey(unknownEnumValue: NodeRole.landing)  NodeRole role,  bool managedEnable,  NodeBinding managed,  bool scriptEnable,  NodeBinding script,  Map<String, NodeBinding> bindings,  bool autoConnect,  String? warpId,  String? warpToken)  $default,) {final _that = this;
switch (_that) {
case _ProxyNode():
return $default(_that.id,_that.proxy,_that.enable,_that.role,_that.managedEnable,_that.managed,_that.scriptEnable,_that.script,_that.bindings,_that.autoConnect,_that.warpId,_that.warpToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  Map<String, dynamic> proxy,  bool enable, @JsonKey(unknownEnumValue: NodeRole.landing)  NodeRole role,  bool managedEnable,  NodeBinding managed,  bool scriptEnable,  NodeBinding script,  Map<String, NodeBinding> bindings,  bool autoConnect,  String? warpId,  String? warpToken)?  $default,) {final _that = this;
switch (_that) {
case _ProxyNode() when $default != null:
return $default(_that.id,_that.proxy,_that.enable,_that.role,_that.managedEnable,_that.managed,_that.scriptEnable,_that.script,_that.bindings,_that.autoConnect,_that.warpId,_that.warpToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProxyNode implements ProxyNode {
  const _ProxyNode({required this.id, required  Map<String, dynamic> proxy, this.enable = true, @JsonKey(unknownEnumValue: NodeRole.landing) this.role = NodeRole.landing, this.managedEnable = true, this.managed = const NodeBinding(all: true), this.scriptEnable = true, this.script = const NodeBinding(),  Map<String, NodeBinding> bindings = const {}, this.autoConnect = false, this.warpId, this.warpToken}): _proxy = proxy,_bindings = bindings;
  factory _ProxyNode.fromJson(Map<String, dynamic> json) => _$ProxyNodeFromJson(json);

@override final  String id;
 final  Map<String, dynamic> _proxy;
@override Map<String, dynamic> get proxy {
  if (_proxy is EqualUnmodifiableMapView) return _proxy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_proxy);
}

@override@JsonKey() final  bool enable;
@override@JsonKey(unknownEnumValue: NodeRole.landing) final  NodeRole role;
@override@JsonKey() final  bool managedEnable;
@override@JsonKey() final  NodeBinding managed;
@override@JsonKey() final  bool scriptEnable;
@override@JsonKey() final  NodeBinding script;
 final  Map<String, NodeBinding> _bindings;
@override@JsonKey() Map<String, NodeBinding> get bindings {
  if (_bindings is EqualUnmodifiableMapView) return _bindings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_bindings);
}

@override@JsonKey() final  bool autoConnect;
@override final  String? warpId;
@override final  String? warpToken;

/// Create a copy of ProxyNode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProxyNodeCopyWith<_ProxyNode> get copyWith => __$ProxyNodeCopyWithImpl<_ProxyNode>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProxyNodeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProxyNode&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.proxy, _proxy)&&(identical(other.enable, enable) || other.enable == enable)&&(identical(other.role, role) || other.role == role)&&(identical(other.managedEnable, managedEnable) || other.managedEnable == managedEnable)&&(identical(other.managed, managed) || other.managed == managed)&&(identical(other.scriptEnable, scriptEnable) || other.scriptEnable == scriptEnable)&&(identical(other.script, script) || other.script == script)&&const DeepCollectionEquality().equals(other.bindings, _bindings)&&(identical(other.autoConnect, autoConnect) || other.autoConnect == autoConnect)&&(identical(other.warpId, warpId) || other.warpId == warpId)&&(identical(other.warpToken, warpToken) || other.warpToken == warpToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_proxy),enable,role,managedEnable,managed,scriptEnable,script,const DeepCollectionEquality().hash(_bindings),autoConnect,warpId,warpToken);
}

@override
String toString() {
    return 'ProxyNode(id: $id, proxy: $proxy, enable: $enable, role: $role, managedEnable: $managedEnable, managed: $managed, scriptEnable: $scriptEnable, script: $script, bindings: $bindings, autoConnect: $autoConnect, warpId: $warpId, warpToken: $warpToken)';
}


}

/// @nodoc
abstract mixin class _$ProxyNodeCopyWith<$Res> implements $ProxyNodeCopyWith<$Res> {
  factory _$ProxyNodeCopyWith(_ProxyNode value, $Res Function(_ProxyNode) _then) = __$ProxyNodeCopyWithImpl;
@override @useResult
$Res call({
 String id, Map<String, dynamic> proxy, bool enable,@JsonKey(unknownEnumValue: NodeRole.landing) NodeRole role, bool managedEnable, NodeBinding managed, bool scriptEnable, NodeBinding script, Map<String, NodeBinding> bindings, bool autoConnect, String? warpId, String? warpToken
});


@override $NodeBindingCopyWith<$Res> get managed;@override $NodeBindingCopyWith<$Res> get script;

}
/// @nodoc
class __$ProxyNodeCopyWithImpl<$Res>
    implements _$ProxyNodeCopyWith<$Res> {
  __$ProxyNodeCopyWithImpl(this._self, this._then);

  final _ProxyNode _self;
  final $Res Function(_ProxyNode) _then;

/// Create a copy of ProxyNode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? proxy = null,Object? enable = null,Object? role = null,Object? managedEnable = null,Object? managed = null,Object? scriptEnable = null,Object? script = null,Object? bindings = null,Object? autoConnect = null,Object? warpId = freezed,Object? warpToken = freezed,}) {
  return _then(_ProxyNode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,proxy: null == proxy ? _self._proxy : proxy // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as NodeRole,managedEnable: null == managedEnable ? _self.managedEnable : managedEnable // ignore: cast_nullable_to_non_nullable
as bool,managed: null == managed ? _self.managed : managed // ignore: cast_nullable_to_non_nullable
as NodeBinding,scriptEnable: null == scriptEnable ? _self.scriptEnable : scriptEnable // ignore: cast_nullable_to_non_nullable
as bool,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as NodeBinding,bindings: null == bindings ? _self._bindings : bindings // ignore: cast_nullable_to_non_nullable
as Map<String, NodeBinding>,autoConnect: null == autoConnect ? _self.autoConnect : autoConnect // ignore: cast_nullable_to_non_nullable
as bool,warpId: freezed == warpId ? _self.warpId : warpId // ignore: cast_nullable_to_non_nullable
as String?,warpToken: freezed == warpToken ? _self.warpToken : warpToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ProxyNode
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NodeBindingCopyWith<$Res> get managed {
  
  return $NodeBindingCopyWith<$Res>(_self.managed, (value) {
    return _then(_self.copyWith(managed: value));
  });
}/// Create a copy of ProxyNode
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NodeBindingCopyWith<$Res> get script {
  
  return $NodeBindingCopyWith<$Res>(_self.script, (value) {
    return _then(_self.copyWith(script: value));
  });
}
}


/// @nodoc
mixin _$OverlayPeer {

 String get name; String get ip; bool get online; bool get direct; bool get relay; int get latency;
/// Create a copy of OverlayPeer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverlayPeerCopyWith<OverlayPeer> get copyWith => _$OverlayPeerCopyWithImpl<OverlayPeer>(this as OverlayPeer, _$identity);

  /// Serializes this OverlayPeer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OverlayPeer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverlayPeer&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.ip, _this.ip) || other.ip == _this.ip)&&(identical(other.online, _this.online) || other.online == _this.online)&&(identical(other.direct, _this.direct) || other.direct == _this.direct)&&(identical(other.relay, _this.relay) || other.relay == _this.relay)&&(identical(other.latency, _this.latency) || other.latency == _this.latency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OverlayPeer;
  return Object.hash(runtimeType,_this.name,_this.ip,_this.online,_this.direct,_this.relay,_this.latency);
}

@override
String toString() {
  final _this = this as OverlayPeer;
  return 'OverlayPeer(name: ${_this.name}, ip: ${_this.ip}, online: ${_this.online}, direct: ${_this.direct}, relay: ${_this.relay}, latency: ${_this.latency})';
}


}

/// @nodoc
abstract mixin class $OverlayPeerCopyWith<$Res>  {
  factory $OverlayPeerCopyWith(OverlayPeer value, $Res Function(OverlayPeer) _then) = _$OverlayPeerCopyWithImpl;
@useResult
$Res call({
 String name, String ip, bool online, bool direct, bool relay, int latency
});




}
/// @nodoc
class _$OverlayPeerCopyWithImpl<$Res>
    implements $OverlayPeerCopyWith<$Res> {
  _$OverlayPeerCopyWithImpl(this._self, this._then);

  final OverlayPeer _self;
  final $Res Function(OverlayPeer) _then;

/// Create a copy of OverlayPeer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? ip = null,Object? online = null,Object? direct = null,Object? relay = null,Object? latency = null,}) {
  return _then(OverlayPeer(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,direct: null == direct ? _self.direct : direct // ignore: cast_nullable_to_non_nullable
as bool,relay: null == relay ? _self.relay : relay // ignore: cast_nullable_to_non_nullable
as bool,latency: null == latency ? _self.latency : latency // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [OverlayPeer].
extension OverlayPeerPatterns on OverlayPeer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverlayPeer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverlayPeer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverlayPeer value)  $default,){
final _that = this;
switch (_that) {
case _OverlayPeer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverlayPeer value)?  $default,){
final _that = this;
switch (_that) {
case _OverlayPeer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String ip,  bool online,  bool direct,  bool relay,  int latency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverlayPeer() when $default != null:
return $default(_that.name,_that.ip,_that.online,_that.direct,_that.relay,_that.latency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String ip,  bool online,  bool direct,  bool relay,  int latency)  $default,) {final _that = this;
switch (_that) {
case _OverlayPeer():
return $default(_that.name,_that.ip,_that.online,_that.direct,_that.relay,_that.latency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String ip,  bool online,  bool direct,  bool relay,  int latency)?  $default,) {final _that = this;
switch (_that) {
case _OverlayPeer() when $default != null:
return $default(_that.name,_that.ip,_that.online,_that.direct,_that.relay,_that.latency);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OverlayPeer implements OverlayPeer {
  const _OverlayPeer({this.name = '', this.ip = '', this.online = false, this.direct = false, this.relay = false, this.latency = 0});
  factory _OverlayPeer.fromJson(Map<String, dynamic> json) => _$OverlayPeerFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String ip;
@override@JsonKey() final  bool online;
@override@JsonKey() final  bool direct;
@override@JsonKey() final  bool relay;
@override@JsonKey() final  int latency;

/// Create a copy of OverlayPeer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverlayPeerCopyWith<_OverlayPeer> get copyWith => __$OverlayPeerCopyWithImpl<_OverlayPeer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OverlayPeerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverlayPeer&&(identical(other.name, name) || other.name == name)&&(identical(other.ip, ip) || other.ip == ip)&&(identical(other.online, online) || other.online == online)&&(identical(other.direct, direct) || other.direct == direct)&&(identical(other.relay, relay) || other.relay == relay)&&(identical(other.latency, latency) || other.latency == latency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,ip,online,direct,relay,latency);
}

@override
String toString() {
    return 'OverlayPeer(name: $name, ip: $ip, online: $online, direct: $direct, relay: $relay, latency: $latency)';
}


}

/// @nodoc
abstract mixin class _$OverlayPeerCopyWith<$Res> implements $OverlayPeerCopyWith<$Res> {
  factory _$OverlayPeerCopyWith(_OverlayPeer value, $Res Function(_OverlayPeer) _then) = __$OverlayPeerCopyWithImpl;
@override @useResult
$Res call({
 String name, String ip, bool online, bool direct, bool relay, int latency
});




}
/// @nodoc
class __$OverlayPeerCopyWithImpl<$Res>
    implements _$OverlayPeerCopyWith<$Res> {
  __$OverlayPeerCopyWithImpl(this._self, this._then);

  final _OverlayPeer _self;
  final $Res Function(_OverlayPeer) _then;

/// Create a copy of OverlayPeer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? ip = null,Object? online = null,Object? direct = null,Object? relay = null,Object? latency = null,}) {
  return _then(_OverlayPeer(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,direct: null == direct ? _self.direct : direct // ignore: cast_nullable_to_non_nullable
as bool,relay: null == relay ? _self.relay : relay // ignore: cast_nullable_to_non_nullable
as bool,latency: null == latency ? _self.latency : latency // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$OverlayStatus {

@JsonKey(unknownEnumValue: OverlayPhase.error) OverlayPhase get state;@JsonKey(name: 'auth-url') String get authUrl; String get network; String get node; List<String> get ips; List<String> get routes; String get error; List<OverlayPeer> get peers;
/// Create a copy of OverlayStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverlayStatusCopyWith<OverlayStatus> get copyWith => _$OverlayStatusCopyWithImpl<OverlayStatus>(this as OverlayStatus, _$identity);

  /// Serializes this OverlayStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OverlayStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverlayStatus&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.authUrl, _this.authUrl) || other.authUrl == _this.authUrl)&&(identical(other.network, _this.network) || other.network == _this.network)&&(identical(other.node, _this.node) || other.node == _this.node)&&const DeepCollectionEquality().equals(other.ips, _this.ips)&&const DeepCollectionEquality().equals(other.routes, _this.routes)&&(identical(other.error, _this.error) || other.error == _this.error)&&const DeepCollectionEquality().equals(other.peers, _this.peers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OverlayStatus;
  return Object.hash(runtimeType,_this.state,_this.authUrl,_this.network,_this.node,const DeepCollectionEquality().hash(_this.ips),const DeepCollectionEquality().hash(_this.routes),_this.error,const DeepCollectionEquality().hash(_this.peers));
}

@override
String toString() {
  final _this = this as OverlayStatus;
  return 'OverlayStatus(state: ${_this.state}, authUrl: ${_this.authUrl}, network: ${_this.network}, node: ${_this.node}, ips: ${_this.ips}, routes: ${_this.routes}, error: ${_this.error}, peers: ${_this.peers})';
}


}

/// @nodoc
abstract mixin class $OverlayStatusCopyWith<$Res>  {
  factory $OverlayStatusCopyWith(OverlayStatus value, $Res Function(OverlayStatus) _then) = _$OverlayStatusCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: OverlayPhase.error) OverlayPhase state,@JsonKey(name: 'auth-url') String authUrl, String network, String node, List<String> ips, List<String> routes, String error, List<OverlayPeer> peers
});




}
/// @nodoc
class _$OverlayStatusCopyWithImpl<$Res>
    implements $OverlayStatusCopyWith<$Res> {
  _$OverlayStatusCopyWithImpl(this._self, this._then);

  final OverlayStatus _self;
  final $Res Function(OverlayStatus) _then;

/// Create a copy of OverlayStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = null,Object? authUrl = null,Object? network = null,Object? node = null,Object? ips = null,Object? routes = null,Object? error = null,Object? peers = null,}) {
  return _then(OverlayStatus(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as OverlayPhase,authUrl: null == authUrl ? _self.authUrl : authUrl // ignore: cast_nullable_to_non_nullable
as String,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,node: null == node ? _self.node : node // ignore: cast_nullable_to_non_nullable
as String,ips: null == ips ? _self.ips : ips // ignore: cast_nullable_to_non_nullable
as List<String>,routes: null == routes ? _self.routes : routes // ignore: cast_nullable_to_non_nullable
as List<String>,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,peers: null == peers ? _self.peers : peers // ignore: cast_nullable_to_non_nullable
as List<OverlayPeer>,
  ));
}

}


/// Adds pattern-matching-related methods to [OverlayStatus].
extension OverlayStatusPatterns on OverlayStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverlayStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverlayStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverlayStatus value)  $default,){
final _that = this;
switch (_that) {
case _OverlayStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverlayStatus value)?  $default,){
final _that = this;
switch (_that) {
case _OverlayStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: OverlayPhase.error)  OverlayPhase state, @JsonKey(name: 'auth-url')  String authUrl,  String network,  String node,  List<String> ips,  List<String> routes,  String error,  List<OverlayPeer> peers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverlayStatus() when $default != null:
return $default(_that.state,_that.authUrl,_that.network,_that.node,_that.ips,_that.routes,_that.error,_that.peers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: OverlayPhase.error)  OverlayPhase state, @JsonKey(name: 'auth-url')  String authUrl,  String network,  String node,  List<String> ips,  List<String> routes,  String error,  List<OverlayPeer> peers)  $default,) {final _that = this;
switch (_that) {
case _OverlayStatus():
return $default(_that.state,_that.authUrl,_that.network,_that.node,_that.ips,_that.routes,_that.error,_that.peers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: OverlayPhase.error)  OverlayPhase state, @JsonKey(name: 'auth-url')  String authUrl,  String network,  String node,  List<String> ips,  List<String> routes,  String error,  List<OverlayPeer> peers)?  $default,) {final _that = this;
switch (_that) {
case _OverlayStatus() when $default != null:
return $default(_that.state,_that.authUrl,_that.network,_that.node,_that.ips,_that.routes,_that.error,_that.peers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OverlayStatus implements OverlayStatus {
  const _OverlayStatus({@JsonKey(unknownEnumValue: OverlayPhase.error) this.state = OverlayPhase.unloaded, @JsonKey(name: 'auth-url') this.authUrl = '', this.network = '', this.node = '',  List<String> ips = const [],  List<String> routes = const [], this.error = '',  List<OverlayPeer> peers = const []}): _ips = ips,_routes = routes,_peers = peers;
  factory _OverlayStatus.fromJson(Map<String, dynamic> json) => _$OverlayStatusFromJson(json);

@override@JsonKey(unknownEnumValue: OverlayPhase.error) final  OverlayPhase state;
@override@JsonKey(name: 'auth-url') final  String authUrl;
@override@JsonKey() final  String network;
@override@JsonKey() final  String node;
 final  List<String> _ips;
@override@JsonKey() List<String> get ips {
  if (_ips is EqualUnmodifiableListView) return _ips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ips);
}

 final  List<String> _routes;
@override@JsonKey() List<String> get routes {
  if (_routes is EqualUnmodifiableListView) return _routes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_routes);
}

@override@JsonKey() final  String error;
 final  List<OverlayPeer> _peers;
@override@JsonKey() List<OverlayPeer> get peers {
  if (_peers is EqualUnmodifiableListView) return _peers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_peers);
}


/// Create a copy of OverlayStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverlayStatusCopyWith<_OverlayStatus> get copyWith => __$OverlayStatusCopyWithImpl<_OverlayStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OverlayStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverlayStatus&&(identical(other.state, state) || other.state == state)&&(identical(other.authUrl, authUrl) || other.authUrl == authUrl)&&(identical(other.network, network) || other.network == network)&&(identical(other.node, node) || other.node == node)&&const DeepCollectionEquality().equals(other.ips, _ips)&&const DeepCollectionEquality().equals(other.routes, _routes)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other.peers, _peers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,state,authUrl,network,node,const DeepCollectionEquality().hash(_ips),const DeepCollectionEquality().hash(_routes),error,const DeepCollectionEquality().hash(_peers));
}

@override
String toString() {
    return 'OverlayStatus(state: $state, authUrl: $authUrl, network: $network, node: $node, ips: $ips, routes: $routes, error: $error, peers: $peers)';
}


}

/// @nodoc
abstract mixin class _$OverlayStatusCopyWith<$Res> implements $OverlayStatusCopyWith<$Res> {
  factory _$OverlayStatusCopyWith(_OverlayStatus value, $Res Function(_OverlayStatus) _then) = __$OverlayStatusCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: OverlayPhase.error) OverlayPhase state,@JsonKey(name: 'auth-url') String authUrl, String network, String node, List<String> ips, List<String> routes, String error, List<OverlayPeer> peers
});




}
/// @nodoc
class __$OverlayStatusCopyWithImpl<$Res>
    implements _$OverlayStatusCopyWith<$Res> {
  __$OverlayStatusCopyWithImpl(this._self, this._then);

  final _OverlayStatus _self;
  final $Res Function(_OverlayStatus) _then;

/// Create a copy of OverlayStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = null,Object? authUrl = null,Object? network = null,Object? node = null,Object? ips = null,Object? routes = null,Object? error = null,Object? peers = null,}) {
  return _then(_OverlayStatus(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as OverlayPhase,authUrl: null == authUrl ? _self.authUrl : authUrl // ignore: cast_nullable_to_non_nullable
as String,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,node: null == node ? _self.node : node // ignore: cast_nullable_to_non_nullable
as String,ips: null == ips ? _self._ips : ips // ignore: cast_nullable_to_non_nullable
as List<String>,routes: null == routes ? _self._routes : routes // ignore: cast_nullable_to_non_nullable
as List<String>,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,peers: null == peers ? _self._peers : peers // ignore: cast_nullable_to_non_nullable
as List<OverlayPeer>,
  ));
}


}

// dart format on
