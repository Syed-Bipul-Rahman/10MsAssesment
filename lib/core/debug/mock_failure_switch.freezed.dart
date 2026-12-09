// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mock_failure_switch.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MockFailureState {

 bool get failNextLoad; bool get failNextSave; bool get serveEmpty;
/// Create a copy of MockFailureState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MockFailureStateCopyWith<MockFailureState> get copyWith => _$MockFailureStateCopyWithImpl<MockFailureState>(this as MockFailureState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MockFailureState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MockFailureState&&(identical(other.failNextLoad, _this.failNextLoad) || other.failNextLoad == _this.failNextLoad)&&(identical(other.failNextSave, _this.failNextSave) || other.failNextSave == _this.failNextSave)&&(identical(other.serveEmpty, _this.serveEmpty) || other.serveEmpty == _this.serveEmpty));
}


@override
int get hashCode {
  final _this = this as MockFailureState;
  return Object.hash(runtimeType,_this.failNextLoad,_this.failNextSave,_this.serveEmpty);
}

@override
String toString() {
  final _this = this as MockFailureState;
  return 'MockFailureState(failNextLoad: ${_this.failNextLoad}, failNextSave: ${_this.failNextSave}, serveEmpty: ${_this.serveEmpty})';
}


}

/// @nodoc
abstract mixin class $MockFailureStateCopyWith<$Res>  {
  factory $MockFailureStateCopyWith(MockFailureState value, $Res Function(MockFailureState) _then) = _$MockFailureStateCopyWithImpl;
@useResult
$Res call({
 bool failNextLoad, bool failNextSave, bool serveEmpty
});




}
/// @nodoc
class _$MockFailureStateCopyWithImpl<$Res>
    implements $MockFailureStateCopyWith<$Res> {
  _$MockFailureStateCopyWithImpl(this._self, this._then);

  final MockFailureState _self;
  final $Res Function(MockFailureState) _then;

/// Create a copy of MockFailureState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failNextLoad = null,Object? failNextSave = null,Object? serveEmpty = null,}) {
  return _then(MockFailureState(
failNextLoad: null == failNextLoad ? _self.failNextLoad : failNextLoad // ignore: cast_nullable_to_non_nullable
as bool,failNextSave: null == failNextSave ? _self.failNextSave : failNextSave // ignore: cast_nullable_to_non_nullable
as bool,serveEmpty: null == serveEmpty ? _self.serveEmpty : serveEmpty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MockFailureState].
extension MockFailureStatePatterns on MockFailureState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MockFailureState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MockFailureState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MockFailureState value)  $default,){
final _that = this;
switch (_that) {
case _MockFailureState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MockFailureState value)?  $default,){
final _that = this;
switch (_that) {
case _MockFailureState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool failNextLoad,  bool failNextSave,  bool serveEmpty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MockFailureState() when $default != null:
return $default(_that.failNextLoad,_that.failNextSave,_that.serveEmpty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool failNextLoad,  bool failNextSave,  bool serveEmpty)  $default,) {final _that = this;
switch (_that) {
case _MockFailureState():
return $default(_that.failNextLoad,_that.failNextSave,_that.serveEmpty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool failNextLoad,  bool failNextSave,  bool serveEmpty)?  $default,) {final _that = this;
switch (_that) {
case _MockFailureState() when $default != null:
return $default(_that.failNextLoad,_that.failNextSave,_that.serveEmpty);case _:
  return null;

}
}

}

/// @nodoc


class _MockFailureState implements MockFailureState {
  const _MockFailureState({this.failNextLoad = false, this.failNextSave = false, this.serveEmpty = false});
  

@override@JsonKey() final  bool failNextLoad;
@override@JsonKey() final  bool failNextSave;
@override@JsonKey() final  bool serveEmpty;

/// Create a copy of MockFailureState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MockFailureStateCopyWith<_MockFailureState> get copyWith => __$MockFailureStateCopyWithImpl<_MockFailureState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MockFailureState&&(identical(other.failNextLoad, failNextLoad) || other.failNextLoad == failNextLoad)&&(identical(other.failNextSave, failNextSave) || other.failNextSave == failNextSave)&&(identical(other.serveEmpty, serveEmpty) || other.serveEmpty == serveEmpty));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failNextLoad,failNextSave,serveEmpty);
}

@override
String toString() {
    return 'MockFailureState(failNextLoad: $failNextLoad, failNextSave: $failNextSave, serveEmpty: $serveEmpty)';
}


}

/// @nodoc
abstract mixin class _$MockFailureStateCopyWith<$Res> implements $MockFailureStateCopyWith<$Res> {
  factory _$MockFailureStateCopyWith(_MockFailureState value, $Res Function(_MockFailureState) _then) = __$MockFailureStateCopyWithImpl;
@override @useResult
$Res call({
 bool failNextLoad, bool failNextSave, bool serveEmpty
});




}
/// @nodoc
class __$MockFailureStateCopyWithImpl<$Res>
    implements _$MockFailureStateCopyWith<$Res> {
  __$MockFailureStateCopyWithImpl(this._self, this._then);

  final _MockFailureState _self;
  final $Res Function(_MockFailureState) _then;

/// Create a copy of MockFailureState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failNextLoad = null,Object? failNextSave = null,Object? serveEmpty = null,}) {
  return _then(_MockFailureState(
failNextLoad: null == failNextLoad ? _self.failNextLoad : failNextLoad // ignore: cast_nullable_to_non_nullable
as bool,failNextSave: null == failNextSave ? _self.failNextSave : failNextSave // ignore: cast_nullable_to_non_nullable
as bool,serveEmpty: null == serveEmpty ? _self.serveEmpty : serveEmpty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
