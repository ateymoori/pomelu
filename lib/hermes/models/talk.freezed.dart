// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'talk.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TalkStatus {

@LooseBool() bool get ok;@LooseBool() bool get configured;@LooseString() String get source;@LooseString() String get detail;@LooseString() String get model;@LooseString() String get voice;@LooseString() String get voiceMode;@LooseString() String get version;
/// Create a copy of TalkStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TalkStatusCopyWith<TalkStatus> get copyWith => _$TalkStatusCopyWithImpl<TalkStatus>(this as TalkStatus, _$identity);

  /// Serializes this TalkStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TalkStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TalkStatus&&(identical(other.ok, _this.ok) || other.ok == _this.ok)&&(identical(other.configured, _this.configured) || other.configured == _this.configured)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.detail, _this.detail) || other.detail == _this.detail)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.voice, _this.voice) || other.voice == _this.voice)&&(identical(other.voiceMode, _this.voiceMode) || other.voiceMode == _this.voiceMode)&&(identical(other.version, _this.version) || other.version == _this.version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TalkStatus;
  return Object.hash(runtimeType,_this.ok,_this.configured,_this.source,_this.detail,_this.model,_this.voice,_this.voiceMode,_this.version);
}

@override
String toString() {
  final _this = this as TalkStatus;
  return 'TalkStatus(ok: ${_this.ok}, configured: ${_this.configured}, source: ${_this.source}, detail: ${_this.detail}, model: ${_this.model}, voice: ${_this.voice}, voiceMode: ${_this.voiceMode}, version: ${_this.version})';
}


}

/// @nodoc
abstract mixin class $TalkStatusCopyWith<$Res>  {
  factory $TalkStatusCopyWith(TalkStatus value, $Res Function(TalkStatus) _then) = _$TalkStatusCopyWithImpl;
@useResult
$Res call({
@LooseBool() bool ok,@LooseBool() bool configured,@LooseString() String source,@LooseString() String detail,@LooseString() String model,@LooseString() String voice,@LooseString() String voiceMode,@LooseString() String version
});




}
/// @nodoc
class _$TalkStatusCopyWithImpl<$Res>
    implements $TalkStatusCopyWith<$Res> {
  _$TalkStatusCopyWithImpl(this._self, this._then);

  final TalkStatus _self;
  final $Res Function(TalkStatus) _then;

/// Create a copy of TalkStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ok = null,Object? configured = null,Object? source = null,Object? detail = null,Object? model = null,Object? voice = null,Object? voiceMode = null,Object? version = null,}) {
  return _then(TalkStatus(
ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,configured: null == configured ? _self.configured : configured // ignore: cast_nullable_to_non_nullable
as bool,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,voice: null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as String,voiceMode: null == voiceMode ? _self.voiceMode : voiceMode // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TalkStatus].
extension TalkStatusPatterns on TalkStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TalkStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TalkStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TalkStatus value)  $default,){
final _that = this;
switch (_that) {
case _TalkStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TalkStatus value)?  $default,){
final _that = this;
switch (_that) {
case _TalkStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@LooseBool()  bool ok, @LooseBool()  bool configured, @LooseString()  String source, @LooseString()  String detail, @LooseString()  String model, @LooseString()  String voice, @LooseString()  String voiceMode, @LooseString()  String version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TalkStatus() when $default != null:
return $default(_that.ok,_that.configured,_that.source,_that.detail,_that.model,_that.voice,_that.voiceMode,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@LooseBool()  bool ok, @LooseBool()  bool configured, @LooseString()  String source, @LooseString()  String detail, @LooseString()  String model, @LooseString()  String voice, @LooseString()  String voiceMode, @LooseString()  String version)  $default,) {final _that = this;
switch (_that) {
case _TalkStatus():
return $default(_that.ok,_that.configured,_that.source,_that.detail,_that.model,_that.voice,_that.voiceMode,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@LooseBool()  bool ok, @LooseBool()  bool configured, @LooseString()  String source, @LooseString()  String detail, @LooseString()  String model, @LooseString()  String voice, @LooseString()  String voiceMode, @LooseString()  String version)?  $default,) {final _that = this;
switch (_that) {
case _TalkStatus() when $default != null:
return $default(_that.ok,_that.configured,_that.source,_that.detail,_that.model,_that.voice,_that.voiceMode,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TalkStatus implements TalkStatus {
  const _TalkStatus({@LooseBool() this.ok = false, @LooseBool() this.configured = false, @LooseString() this.source = '', @LooseString() this.detail = '', @LooseString() this.model = '', @LooseString() this.voice = '', @LooseString() this.voiceMode = '', @LooseString() this.version = ''});
  factory _TalkStatus.fromJson(Map<String, dynamic> json) => _$TalkStatusFromJson(json);

@override@JsonKey()@LooseBool() final  bool ok;
@override@JsonKey()@LooseBool() final  bool configured;
@override@JsonKey()@LooseString() final  String source;
@override@JsonKey()@LooseString() final  String detail;
@override@JsonKey()@LooseString() final  String model;
@override@JsonKey()@LooseString() final  String voice;
@override@JsonKey()@LooseString() final  String voiceMode;
@override@JsonKey()@LooseString() final  String version;

/// Create a copy of TalkStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TalkStatusCopyWith<_TalkStatus> get copyWith => __$TalkStatusCopyWithImpl<_TalkStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TalkStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TalkStatus&&(identical(other.ok, ok) || other.ok == ok)&&(identical(other.configured, configured) || other.configured == configured)&&(identical(other.source, source) || other.source == source)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.model, model) || other.model == model)&&(identical(other.voice, voice) || other.voice == voice)&&(identical(other.voiceMode, voiceMode) || other.voiceMode == voiceMode)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ok,configured,source,detail,model,voice,voiceMode,version);
}

@override
String toString() {
    return 'TalkStatus(ok: $ok, configured: $configured, source: $source, detail: $detail, model: $model, voice: $voice, voiceMode: $voiceMode, version: $version)';
}


}

/// @nodoc
abstract mixin class _$TalkStatusCopyWith<$Res> implements $TalkStatusCopyWith<$Res> {
  factory _$TalkStatusCopyWith(_TalkStatus value, $Res Function(_TalkStatus) _then) = __$TalkStatusCopyWithImpl;
@override @useResult
$Res call({
@LooseBool() bool ok,@LooseBool() bool configured,@LooseString() String source,@LooseString() String detail,@LooseString() String model,@LooseString() String voice,@LooseString() String voiceMode,@LooseString() String version
});




}
/// @nodoc
class __$TalkStatusCopyWithImpl<$Res>
    implements _$TalkStatusCopyWith<$Res> {
  __$TalkStatusCopyWithImpl(this._self, this._then);

  final _TalkStatus _self;
  final $Res Function(_TalkStatus) _then;

/// Create a copy of TalkStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ok = null,Object? configured = null,Object? source = null,Object? detail = null,Object? model = null,Object? voice = null,Object? voiceMode = null,Object? version = null,}) {
  return _then(_TalkStatus(
ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,configured: null == configured ? _self.configured : configured // ignore: cast_nullable_to_non_nullable
as bool,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,voice: null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as String,voiceMode: null == voiceMode ? _self.voiceMode : voiceMode // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TalkSession {

@LooseString() String get clientSecret;@LooseString() String get offerUrl;/// Epoch milliseconds; null when the provider did not say.
@LooseIntOrNull() int? get expiresAt;@LooseString() String get model;@LooseString() String get voice;@LooseString() String get voiceMode;@LooseString() String get authSource;
/// Create a copy of TalkSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TalkSessionCopyWith<TalkSession> get copyWith => _$TalkSessionCopyWithImpl<TalkSession>(this as TalkSession, _$identity);

  /// Serializes this TalkSession to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TalkSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TalkSession&&(identical(other.clientSecret, _this.clientSecret) || other.clientSecret == _this.clientSecret)&&(identical(other.offerUrl, _this.offerUrl) || other.offerUrl == _this.offerUrl)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.voice, _this.voice) || other.voice == _this.voice)&&(identical(other.voiceMode, _this.voiceMode) || other.voiceMode == _this.voiceMode)&&(identical(other.authSource, _this.authSource) || other.authSource == _this.authSource));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TalkSession;
  return Object.hash(runtimeType,_this.clientSecret,_this.offerUrl,_this.expiresAt,_this.model,_this.voice,_this.voiceMode,_this.authSource);
}



}

/// @nodoc
abstract mixin class $TalkSessionCopyWith<$Res>  {
  factory $TalkSessionCopyWith(TalkSession value, $Res Function(TalkSession) _then) = _$TalkSessionCopyWithImpl;
@useResult
$Res call({
@LooseString() String clientSecret,@LooseString() String offerUrl,@LooseIntOrNull() int? expiresAt,@LooseString() String model,@LooseString() String voice,@LooseString() String voiceMode,@LooseString() String authSource
});




}
/// @nodoc
class _$TalkSessionCopyWithImpl<$Res>
    implements $TalkSessionCopyWith<$Res> {
  _$TalkSessionCopyWithImpl(this._self, this._then);

  final TalkSession _self;
  final $Res Function(TalkSession) _then;

/// Create a copy of TalkSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientSecret = null,Object? offerUrl = null,Object? expiresAt = freezed,Object? model = null,Object? voice = null,Object? voiceMode = null,Object? authSource = null,}) {
  return _then(TalkSession(
clientSecret: null == clientSecret ? _self.clientSecret : clientSecret // ignore: cast_nullable_to_non_nullable
as String,offerUrl: null == offerUrl ? _self.offerUrl : offerUrl // ignore: cast_nullable_to_non_nullable
as String,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as int?,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,voice: null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as String,voiceMode: null == voiceMode ? _self.voiceMode : voiceMode // ignore: cast_nullable_to_non_nullable
as String,authSource: null == authSource ? _self.authSource : authSource // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TalkSession].
extension TalkSessionPatterns on TalkSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TalkSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TalkSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TalkSession value)  $default,){
final _that = this;
switch (_that) {
case _TalkSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TalkSession value)?  $default,){
final _that = this;
switch (_that) {
case _TalkSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@LooseString()  String clientSecret, @LooseString()  String offerUrl, @LooseIntOrNull()  int? expiresAt, @LooseString()  String model, @LooseString()  String voice, @LooseString()  String voiceMode, @LooseString()  String authSource)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TalkSession() when $default != null:
return $default(_that.clientSecret,_that.offerUrl,_that.expiresAt,_that.model,_that.voice,_that.voiceMode,_that.authSource);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@LooseString()  String clientSecret, @LooseString()  String offerUrl, @LooseIntOrNull()  int? expiresAt, @LooseString()  String model, @LooseString()  String voice, @LooseString()  String voiceMode, @LooseString()  String authSource)  $default,) {final _that = this;
switch (_that) {
case _TalkSession():
return $default(_that.clientSecret,_that.offerUrl,_that.expiresAt,_that.model,_that.voice,_that.voiceMode,_that.authSource);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@LooseString()  String clientSecret, @LooseString()  String offerUrl, @LooseIntOrNull()  int? expiresAt, @LooseString()  String model, @LooseString()  String voice, @LooseString()  String voiceMode, @LooseString()  String authSource)?  $default,) {final _that = this;
switch (_that) {
case _TalkSession() when $default != null:
return $default(_that.clientSecret,_that.offerUrl,_that.expiresAt,_that.model,_that.voice,_that.voiceMode,_that.authSource);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TalkSession extends TalkSession {
  const _TalkSession({@LooseString() this.clientSecret = '', @LooseString() this.offerUrl = '', @LooseIntOrNull() this.expiresAt, @LooseString() this.model = '', @LooseString() this.voice = '', @LooseString() this.voiceMode = '', @LooseString() this.authSource = ''}): super._();
  factory _TalkSession.fromJson(Map<String, dynamic> json) => _$TalkSessionFromJson(json);

@override@JsonKey()@LooseString() final  String clientSecret;
@override@JsonKey()@LooseString() final  String offerUrl;
/// Epoch milliseconds; null when the provider did not say.
@override@LooseIntOrNull() final  int? expiresAt;
@override@JsonKey()@LooseString() final  String model;
@override@JsonKey()@LooseString() final  String voice;
@override@JsonKey()@LooseString() final  String voiceMode;
@override@JsonKey()@LooseString() final  String authSource;

/// Create a copy of TalkSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TalkSessionCopyWith<_TalkSession> get copyWith => __$TalkSessionCopyWithImpl<_TalkSession>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TalkSessionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TalkSession&&(identical(other.clientSecret, clientSecret) || other.clientSecret == clientSecret)&&(identical(other.offerUrl, offerUrl) || other.offerUrl == offerUrl)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.model, model) || other.model == model)&&(identical(other.voice, voice) || other.voice == voice)&&(identical(other.voiceMode, voiceMode) || other.voiceMode == voiceMode)&&(identical(other.authSource, authSource) || other.authSource == authSource));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clientSecret,offerUrl,expiresAt,model,voice,voiceMode,authSource);
}



}

/// @nodoc
abstract mixin class _$TalkSessionCopyWith<$Res> implements $TalkSessionCopyWith<$Res> {
  factory _$TalkSessionCopyWith(_TalkSession value, $Res Function(_TalkSession) _then) = __$TalkSessionCopyWithImpl;
@override @useResult
$Res call({
@LooseString() String clientSecret,@LooseString() String offerUrl,@LooseIntOrNull() int? expiresAt,@LooseString() String model,@LooseString() String voice,@LooseString() String voiceMode,@LooseString() String authSource
});




}
/// @nodoc
class __$TalkSessionCopyWithImpl<$Res>
    implements _$TalkSessionCopyWith<$Res> {
  __$TalkSessionCopyWithImpl(this._self, this._then);

  final _TalkSession _self;
  final $Res Function(_TalkSession) _then;

/// Create a copy of TalkSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientSecret = null,Object? offerUrl = null,Object? expiresAt = freezed,Object? model = null,Object? voice = null,Object? voiceMode = null,Object? authSource = null,}) {
  return _then(_TalkSession(
clientSecret: null == clientSecret ? _self.clientSecret : clientSecret // ignore: cast_nullable_to_non_nullable
as String,offerUrl: null == offerUrl ? _self.offerUrl : offerUrl // ignore: cast_nullable_to_non_nullable
as String,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as int?,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,voice: null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as String,voiceMode: null == voiceMode ? _self.voiceMode : voiceMode // ignore: cast_nullable_to_non_nullable
as String,authSource: null == authSource ? _self.authSource : authSource // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TalkRun {

@LooseInt() int get runId;@LooseString() String get kind;/// `running`, a terminal status, or `lost`.
@LooseString() String get status;@LooseString() String get output;
/// Create a copy of TalkRun
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TalkRunCopyWith<TalkRun> get copyWith => _$TalkRunCopyWithImpl<TalkRun>(this as TalkRun, _$identity);

  /// Serializes this TalkRun to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TalkRun;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TalkRun&&(identical(other.runId, _this.runId) || other.runId == _this.runId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.output, _this.output) || other.output == _this.output));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TalkRun;
  return Object.hash(runtimeType,_this.runId,_this.kind,_this.status,_this.output);
}

@override
String toString() {
  final _this = this as TalkRun;
  return 'TalkRun(runId: ${_this.runId}, kind: ${_this.kind}, status: ${_this.status}, output: ${_this.output})';
}


}

/// @nodoc
abstract mixin class $TalkRunCopyWith<$Res>  {
  factory $TalkRunCopyWith(TalkRun value, $Res Function(TalkRun) _then) = _$TalkRunCopyWithImpl;
@useResult
$Res call({
@LooseInt() int runId,@LooseString() String kind,@LooseString() String status,@LooseString() String output
});




}
/// @nodoc
class _$TalkRunCopyWithImpl<$Res>
    implements $TalkRunCopyWith<$Res> {
  _$TalkRunCopyWithImpl(this._self, this._then);

  final TalkRun _self;
  final $Res Function(TalkRun) _then;

/// Create a copy of TalkRun
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? runId = null,Object? kind = null,Object? status = null,Object? output = null,}) {
  return _then(TalkRun(
runId: null == runId ? _self.runId : runId // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,output: null == output ? _self.output : output // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TalkRun].
extension TalkRunPatterns on TalkRun {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TalkRun value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TalkRun() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TalkRun value)  $default,){
final _that = this;
switch (_that) {
case _TalkRun():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TalkRun value)?  $default,){
final _that = this;
switch (_that) {
case _TalkRun() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@LooseInt()  int runId, @LooseString()  String kind, @LooseString()  String status, @LooseString()  String output)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TalkRun() when $default != null:
return $default(_that.runId,_that.kind,_that.status,_that.output);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@LooseInt()  int runId, @LooseString()  String kind, @LooseString()  String status, @LooseString()  String output)  $default,) {final _that = this;
switch (_that) {
case _TalkRun():
return $default(_that.runId,_that.kind,_that.status,_that.output);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@LooseInt()  int runId, @LooseString()  String kind, @LooseString()  String status, @LooseString()  String output)?  $default,) {final _that = this;
switch (_that) {
case _TalkRun() when $default != null:
return $default(_that.runId,_that.kind,_that.status,_that.output);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TalkRun extends TalkRun {
  const _TalkRun({@LooseInt() this.runId = 0, @LooseString() this.kind = '', @LooseString() this.status = '', @LooseString() this.output = ''}): super._();
  factory _TalkRun.fromJson(Map<String, dynamic> json) => _$TalkRunFromJson(json);

@override@JsonKey()@LooseInt() final  int runId;
@override@JsonKey()@LooseString() final  String kind;
/// `running`, a terminal status, or `lost`.
@override@JsonKey()@LooseString() final  String status;
@override@JsonKey()@LooseString() final  String output;

/// Create a copy of TalkRun
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TalkRunCopyWith<_TalkRun> get copyWith => __$TalkRunCopyWithImpl<_TalkRun>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TalkRunToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TalkRun&&(identical(other.runId, runId) || other.runId == runId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.status, status) || other.status == status)&&(identical(other.output, output) || other.output == output));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,runId,kind,status,output);
}

@override
String toString() {
    return 'TalkRun(runId: $runId, kind: $kind, status: $status, output: $output)';
}


}

/// @nodoc
abstract mixin class _$TalkRunCopyWith<$Res> implements $TalkRunCopyWith<$Res> {
  factory _$TalkRunCopyWith(_TalkRun value, $Res Function(_TalkRun) _then) = __$TalkRunCopyWithImpl;
@override @useResult
$Res call({
@LooseInt() int runId,@LooseString() String kind,@LooseString() String status,@LooseString() String output
});




}
/// @nodoc
class __$TalkRunCopyWithImpl<$Res>
    implements _$TalkRunCopyWith<$Res> {
  __$TalkRunCopyWithImpl(this._self, this._then);

  final _TalkRun _self;
  final $Res Function(_TalkRun) _then;

/// Create a copy of TalkRun
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? runId = null,Object? kind = null,Object? status = null,Object? output = null,}) {
  return _then(_TalkRun(
runId: null == runId ? _self.runId : runId // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,output: null == output ? _self.output : output // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
