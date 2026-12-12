// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CallState {

 CallPhase get phase; CallActivity get activity; bool get muted;/// Loudspeaker (a headset still wins); false is the earpiece.
 bool get speaker;/// The system gave the microphone to another app (or a phone call).
 bool get micSilenced;/// Why the last call ended, and a count that changes with each end, so
/// the same reason twice is still said twice.
 CallEnd? get ended; int get endCount;
/// Create a copy of CallState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CallStateCopyWith<CallState> get copyWith => _$CallStateCopyWithImpl<CallState>(this as CallState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CallState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CallState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.activity, _this.activity) || other.activity == _this.activity)&&(identical(other.muted, _this.muted) || other.muted == _this.muted)&&(identical(other.speaker, _this.speaker) || other.speaker == _this.speaker)&&(identical(other.micSilenced, _this.micSilenced) || other.micSilenced == _this.micSilenced)&&(identical(other.ended, _this.ended) || other.ended == _this.ended)&&(identical(other.endCount, _this.endCount) || other.endCount == _this.endCount));
}


@override
int get hashCode {
  final _this = this as CallState;
  return Object.hash(runtimeType,_this.phase,_this.activity,_this.muted,_this.speaker,_this.micSilenced,_this.ended,_this.endCount);
}

@override
String toString() {
  final _this = this as CallState;
  return 'CallState(phase: ${_this.phase}, activity: ${_this.activity}, muted: ${_this.muted}, speaker: ${_this.speaker}, micSilenced: ${_this.micSilenced}, ended: ${_this.ended}, endCount: ${_this.endCount})';
}


}

/// @nodoc
abstract mixin class $CallStateCopyWith<$Res>  {
  factory $CallStateCopyWith(CallState value, $Res Function(CallState) _then) = _$CallStateCopyWithImpl;
@useResult
$Res call({
 CallPhase phase, CallActivity activity, bool muted, bool speaker, bool micSilenced, CallEnd? ended, int endCount
});




}
/// @nodoc
class _$CallStateCopyWithImpl<$Res>
    implements $CallStateCopyWith<$Res> {
  _$CallStateCopyWithImpl(this._self, this._then);

  final CallState _self;
  final $Res Function(CallState) _then;

/// Create a copy of CallState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? activity = null,Object? muted = null,Object? speaker = null,Object? micSilenced = null,Object? ended = freezed,Object? endCount = null,}) {
  return _then(CallState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CallPhase,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as CallActivity,muted: null == muted ? _self.muted : muted // ignore: cast_nullable_to_non_nullable
as bool,speaker: null == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as bool,micSilenced: null == micSilenced ? _self.micSilenced : micSilenced // ignore: cast_nullable_to_non_nullable
as bool,ended: freezed == ended ? _self.ended : ended // ignore: cast_nullable_to_non_nullable
as CallEnd?,endCount: null == endCount ? _self.endCount : endCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CallState].
extension CallStatePatterns on CallState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CallState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CallState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CallState value)  $default,){
final _that = this;
switch (_that) {
case _CallState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CallState value)?  $default,){
final _that = this;
switch (_that) {
case _CallState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CallPhase phase,  CallActivity activity,  bool muted,  bool speaker,  bool micSilenced,  CallEnd? ended,  int endCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CallState() when $default != null:
return $default(_that.phase,_that.activity,_that.muted,_that.speaker,_that.micSilenced,_that.ended,_that.endCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CallPhase phase,  CallActivity activity,  bool muted,  bool speaker,  bool micSilenced,  CallEnd? ended,  int endCount)  $default,) {final _that = this;
switch (_that) {
case _CallState():
return $default(_that.phase,_that.activity,_that.muted,_that.speaker,_that.micSilenced,_that.ended,_that.endCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CallPhase phase,  CallActivity activity,  bool muted,  bool speaker,  bool micSilenced,  CallEnd? ended,  int endCount)?  $default,) {final _that = this;
switch (_that) {
case _CallState() when $default != null:
return $default(_that.phase,_that.activity,_that.muted,_that.speaker,_that.micSilenced,_that.ended,_that.endCount);case _:
  return null;

}
}

}

/// @nodoc


class _CallState extends CallState {
  const _CallState({this.phase = CallPhase.idle, this.activity = CallActivity.listening, this.muted = false, this.speaker = true, this.micSilenced = false, this.ended, this.endCount = 0}): super._();
  

@override@JsonKey() final  CallPhase phase;
@override@JsonKey() final  CallActivity activity;
@override@JsonKey() final  bool muted;
/// Loudspeaker (a headset still wins); false is the earpiece.
@override@JsonKey() final  bool speaker;
/// The system gave the microphone to another app (or a phone call).
@override@JsonKey() final  bool micSilenced;
/// Why the last call ended, and a count that changes with each end, so
/// the same reason twice is still said twice.
@override final  CallEnd? ended;
@override@JsonKey() final  int endCount;

/// Create a copy of CallState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CallStateCopyWith<_CallState> get copyWith => __$CallStateCopyWithImpl<_CallState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CallState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.muted, muted) || other.muted == muted)&&(identical(other.speaker, speaker) || other.speaker == speaker)&&(identical(other.micSilenced, micSilenced) || other.micSilenced == micSilenced)&&(identical(other.ended, ended) || other.ended == ended)&&(identical(other.endCount, endCount) || other.endCount == endCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,activity,muted,speaker,micSilenced,ended,endCount);
}

@override
String toString() {
    return 'CallState(phase: $phase, activity: $activity, muted: $muted, speaker: $speaker, micSilenced: $micSilenced, ended: $ended, endCount: $endCount)';
}


}

/// @nodoc
abstract mixin class _$CallStateCopyWith<$Res> implements $CallStateCopyWith<$Res> {
  factory _$CallStateCopyWith(_CallState value, $Res Function(_CallState) _then) = __$CallStateCopyWithImpl;
@override @useResult
$Res call({
 CallPhase phase, CallActivity activity, bool muted, bool speaker, bool micSilenced, CallEnd? ended, int endCount
});




}
/// @nodoc
class __$CallStateCopyWithImpl<$Res>
    implements _$CallStateCopyWith<$Res> {
  __$CallStateCopyWithImpl(this._self, this._then);

  final _CallState _self;
  final $Res Function(_CallState) _then;

/// Create a copy of CallState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? activity = null,Object? muted = null,Object? speaker = null,Object? micSilenced = null,Object? ended = freezed,Object? endCount = null,}) {
  return _then(_CallState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CallPhase,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as CallActivity,muted: null == muted ? _self.muted : muted // ignore: cast_nullable_to_non_nullable
as bool,speaker: null == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as bool,micSilenced: null == micSilenced ? _self.micSilenced : micSilenced // ignore: cast_nullable_to_non_nullable
as bool,ended: freezed == ended ? _self.ended : ended // ignore: cast_nullable_to_non_nullable
as CallEnd?,endCount: null == endCount ? _self.endCount : endCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
