import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_converters.dart';

part 'talk.freezed.dart';
part 'talk.g.dart';

/// The Hermes Talk plugin's readiness: `GET /api/plugins/hermes-talk/status`.
/// [source] names the auth lane (never a credential); [detail] is the
/// server's own words, for logs only.
@freezed
abstract class TalkStatus with _$TalkStatus {
  const factory TalkStatus({
    @LooseBool() @Default(false) bool ok,
    @LooseBool() @Default(false) bool configured,
    @LooseString() @Default('') String source,
    @LooseString() @Default('') String detail,
    @LooseString() @Default('') String model,
    @LooseString() @Default('') String voice,
    @LooseString() @Default('') String voiceMode,
    @LooseString() @Default('') String version,
  }) = _TalkStatus;

  factory TalkStatus.fromJson(Map<String, dynamic> json) =>
      _$TalkStatusFromJson(json);
}

/// One ephemeral OpenAI Realtime session the plugin minted
/// (`POST /api/plugins/hermes-talk/session`). The phone dials [offerUrl]
/// over WebRTC with [clientSecret]; a secret is used once, never again.
@freezed
abstract class TalkSession with _$TalkSession {
  const TalkSession._();

  const factory TalkSession({
    @LooseString() @Default('') String clientSecret,
    @LooseString() @Default('') String offerUrl,

    /// Epoch milliseconds; null when the provider did not say.
    @LooseIntOrNull() int? expiresAt,
    @LooseString() @Default('') String model,
    @LooseString() @Default('') String voice,
    @LooseString() @Default('') String voiceMode,
    @LooseString() @Default('') String authSource,
  }) = _TalkSession;

  factory TalkSession.fromJson(Map<String, dynamic> json) =>
      _$TalkSessionFromJson(json);

  /// The secret stays out of logs and error text.
  @override
  String toString() =>
      'TalkSession(model: $model, voice: $voice, voiceMode: $voiceMode)';
}

/// A background run a Talk tool started (`GET /api/plugins/hermes-talk/runs`).
@freezed
abstract class TalkRun with _$TalkRun {
  const TalkRun._();

  const factory TalkRun({
    @LooseInt() @Default(0) int runId,
    @LooseString() @Default('') String kind,

    /// `running`, a terminal status, or `lost`.
    @LooseString() @Default('') String status,
    @LooseString() @Default('') String output,
  }) = _TalkRun;

  factory TalkRun.fromJson(Map<String, dynamic> json) =>
      _$TalkRunFromJson(json);

  bool get running => status == 'running';
}
