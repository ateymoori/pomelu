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

 CallPhase get phase; CallActivity get activity; bool get muted;/// Where the voice is heard now, and where it could be ([routes] is
/// empty until the line is up).
 AudioRoute get route; List<AudioRoute> get routes;/// The system gave the microphone to another app (or a phone call).
 bool get micSilenced;/// When the line first opened; kept through a reconnect (the timer).
 DateTime? get liveSince;/// Why the last call ended, and a count that changes with each end, so
/// the same reason twice is still said twice.
 CallEnd? get ended; int get endCount;/// The call page was open when the call ended, so it says why (and
/// offers to call again); otherwise the app says it in a snack bar.
 bool get endOnPage;
/// Create a copy of CallState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CallStateCopyWith<CallState> get copyWith => _$CallStateCopyWithImpl<CallState>(this as CallState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CallState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CallState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.activity, _this.activity) || other.activity == _this.activity)&&(identical(other.muted, _this.muted) || other.muted == _this.muted)&&(identical(other.route, _this.route) || other.route == _this.route)&&const DeepCollectionEquality().equals(other.routes, _this.routes)&&(identical(other.micSilenced, _this.micSilenced) || other.micSilenced == _this.micSilenced)&&(identical(other.liveSince, _this.liveSince) || other.liveSince == _this.liveSince)&&(identical(other.ended, _this.ended) || other.ended == _this.ended)&&(identical(other.endCount, _this.endCount) || other.endCount == _this.endCount)&&(identical(other.endOnPage, _this.endOnPage) || other.endOnPage == _this.endOnPage));
}


@override
int get hashCode {
  final _this = this as CallState;
  return Object.hash(runtimeType,_this.phase,_this.activity,_this.muted,_this.route,const DeepCollectionEquality().hash(_this.routes),_this.micSilenced,_this.liveSince,_this.ended,_this.endCount,_this.endOnPage);
}

@override
String toString() {
  final _this = this as CallState;
  return 'CallState(phase: ${_this.phase}, activity: ${_this.activity}, muted: ${_this.muted}, route: ${_this.route}, routes: ${_this.routes}, micSilenced: ${_this.micSilenced}, liveSince: ${_this.liveSince}, ended: ${_this.ended}, endCount: ${_this.endCount}, endOnPage: ${_this.endOnPage})';
}


}

/// @nodoc
abstract mixin class $CallStateCopyWith<$Res>  {
  factory $CallStateCopyWith(CallState value, $Res Function(CallState) _then) = _$CallStateCopyWithImpl;
@useResult
$Res call({
 CallPhase phase, CallActivity activity, bool muted, AudioRoute route, List<AudioRoute> routes, bool micSilenced, DateTime? liveSince, CallEnd? ended, int endCount, bool endOnPage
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
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? activity = null,Object? muted = null,Object? route = null,Object? routes = null,Object? micSilenced = null,Object? liveSince = freezed,Object? ended = freezed,Object? endCount = null,Object? endOnPage = null,}) {
  return _then(CallState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CallPhase,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as CallActivity,muted: null == muted ? _self.muted : muted // ignore: cast_nullable_to_non_nullable
as bool,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as AudioRoute,routes: null == routes ? _self.routes : routes // ignore: cast_nullable_to_non_nullable
as List<AudioRoute>,micSilenced: null == micSilenced ? _self.micSilenced : micSilenced // ignore: cast_nullable_to_non_nullable
as bool,liveSince: freezed == liveSince ? _self.liveSince : liveSince // ignore: cast_nullable_to_non_nullable
as DateTime?,ended: freezed == ended ? _self.ended : ended // ignore: cast_nullable_to_non_nullable
as CallEnd?,endCount: null == endCount ? _self.endCount : endCount // ignore: cast_nullable_to_non_nullable
as int,endOnPage: null == endOnPage ? _self.endOnPage : endOnPage // ignore: cast_nullable_to_non_nullable
as bool,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CallPhase phase,  CallActivity activity,  bool muted,  AudioRoute route,  List<AudioRoute> routes,  bool micSilenced,  DateTime? liveSince,  CallEnd? ended,  int endCount,  bool endOnPage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CallState() when $default != null:
return $default(_that.phase,_that.activity,_that.muted,_that.route,_that.routes,_that.micSilenced,_that.liveSince,_that.ended,_that.endCount,_that.endOnPage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CallPhase phase,  CallActivity activity,  bool muted,  AudioRoute route,  List<AudioRoute> routes,  bool micSilenced,  DateTime? liveSince,  CallEnd? ended,  int endCount,  bool endOnPage)  $default,) {final _that = this;
switch (_that) {
case _CallState():
return $default(_that.phase,_that.activity,_that.muted,_that.route,_that.routes,_that.micSilenced,_that.liveSince,_that.ended,_that.endCount,_that.endOnPage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CallPhase phase,  CallActivity activity,  bool muted,  AudioRoute route,  List<AudioRoute> routes,  bool micSilenced,  DateTime? liveSince,  CallEnd? ended,  int endCount,  bool endOnPage)?  $default,) {final _that = this;
switch (_that) {
case _CallState() when $default != null:
return $default(_that.phase,_that.activity,_that.muted,_that.route,_that.routes,_that.micSilenced,_that.liveSince,_that.ended,_that.endCount,_that.endOnPage);case _:
  return null;

}
}

}

/// @nodoc


class _CallState extends CallState {
  const _CallState({this.phase = CallPhase.idle, this.activity = CallActivity.listening, this.muted = false, this.route = AudioRoute.speaker,  List<AudioRoute> routes = const <AudioRoute>[], this.micSilenced = false, this.liveSince, this.ended, this.endCount = 0, this.endOnPage = false}): _routes = routes,super._();
  

@override@JsonKey() final  CallPhase phase;
@override@JsonKey() final  CallActivity activity;
@override@JsonKey() final  bool muted;
/// Where the voice is heard now, and where it could be ([routes] is
/// empty until the line is up).
@override@JsonKey() final  AudioRoute route;
 final  List<AudioRoute> _routes;
@override@JsonKey() List<AudioRoute> get routes {
  if (_routes is EqualUnmodifiableListView) return _routes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_routes);
}

/// The system gave the microphone to another app (or a phone call).
@override@JsonKey() final  bool micSilenced;
/// When the line first opened; kept through a reconnect (the timer).
@override final  DateTime? liveSince;
/// Why the last call ended, and a count that changes with each end, so
/// the same reason twice is still said twice.
@override final  CallEnd? ended;
@override@JsonKey() final  int endCount;
/// The call page was open when the call ended, so it says why (and
/// offers to call again); otherwise the app says it in a snack bar.
@override@JsonKey() final  bool endOnPage;

/// Create a copy of CallState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CallStateCopyWith<_CallState> get copyWith => __$CallStateCopyWithImpl<_CallState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CallState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.muted, muted) || other.muted == muted)&&(identical(other.route, route) || other.route == route)&&const DeepCollectionEquality().equals(other.routes, _routes)&&(identical(other.micSilenced, micSilenced) || other.micSilenced == micSilenced)&&(identical(other.liveSince, liveSince) || other.liveSince == liveSince)&&(identical(other.ended, ended) || other.ended == ended)&&(identical(other.endCount, endCount) || other.endCount == endCount)&&(identical(other.endOnPage, endOnPage) || other.endOnPage == endOnPage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,activity,muted,route,const DeepCollectionEquality().hash(_routes),micSilenced,liveSince,ended,endCount,endOnPage);
}

@override
String toString() {
    return 'CallState(phase: $phase, activity: $activity, muted: $muted, route: $route, routes: $routes, micSilenced: $micSilenced, liveSince: $liveSince, ended: $ended, endCount: $endCount, endOnPage: $endOnPage)';
}


}

/// @nodoc
abstract mixin class _$CallStateCopyWith<$Res> implements $CallStateCopyWith<$Res> {
  factory _$CallStateCopyWith(_CallState value, $Res Function(_CallState) _then) = __$CallStateCopyWithImpl;
@override @useResult
$Res call({
 CallPhase phase, CallActivity activity, bool muted, AudioRoute route, List<AudioRoute> routes, bool micSilenced, DateTime? liveSince, CallEnd? ended, int endCount, bool endOnPage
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
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? activity = null,Object? muted = null,Object? route = null,Object? routes = null,Object? micSilenced = null,Object? liveSince = freezed,Object? ended = freezed,Object? endCount = null,Object? endOnPage = null,}) {
  return _then(_CallState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as CallPhase,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as CallActivity,muted: null == muted ? _self.muted : muted // ignore: cast_nullable_to_non_nullable
as bool,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as AudioRoute,routes: null == routes ? _self._routes : routes // ignore: cast_nullable_to_non_nullable
as List<AudioRoute>,micSilenced: null == micSilenced ? _self.micSilenced : micSilenced // ignore: cast_nullable_to_non_nullable
as bool,liveSince: freezed == liveSince ? _self.liveSince : liveSince // ignore: cast_nullable_to_non_nullable
as DateTime?,ended: freezed == ended ? _self.ended : ended // ignore: cast_nullable_to_non_nullable
as CallEnd?,endCount: null == endCount ? _self.endCount : endCount // ignore: cast_nullable_to_non_nullable
as int,endOnPage: null == endOnPage ? _self.endOnPage : endOnPage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
