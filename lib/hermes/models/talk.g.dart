// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'talk.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TalkStatus _$TalkStatusFromJson(Map<String, dynamic> json) => _TalkStatus(
  ok: json['ok'] == null ? false : const LooseBool().fromJson(json['ok']),
  configured: json['configured'] == null
      ? false
      : const LooseBool().fromJson(json['configured']),
  source: json['source'] == null
      ? ''
      : const LooseString().fromJson(json['source']),
  detail: json['detail'] == null
      ? ''
      : const LooseString().fromJson(json['detail']),
  model: json['model'] == null
      ? ''
      : const LooseString().fromJson(json['model']),
  voice: json['voice'] == null
      ? ''
      : const LooseString().fromJson(json['voice']),
  voiceMode: json['voiceMode'] == null
      ? ''
      : const LooseString().fromJson(json['voiceMode']),
  version: json['version'] == null
      ? ''
      : const LooseString().fromJson(json['version']),
);

Map<String, dynamic> _$TalkStatusToJson(_TalkStatus instance) =>
    <String, dynamic>{
      'ok': const LooseBool().toJson(instance.ok),
      'configured': const LooseBool().toJson(instance.configured),
      'source': const LooseString().toJson(instance.source),
      'detail': const LooseString().toJson(instance.detail),
      'model': const LooseString().toJson(instance.model),
      'voice': const LooseString().toJson(instance.voice),
      'voiceMode': const LooseString().toJson(instance.voiceMode),
      'version': const LooseString().toJson(instance.version),
    };

_TalkSession _$TalkSessionFromJson(Map<String, dynamic> json) => _TalkSession(
  clientSecret: json['clientSecret'] == null
      ? ''
      : const LooseString().fromJson(json['clientSecret']),
  offerUrl: json['offerUrl'] == null
      ? ''
      : const LooseString().fromJson(json['offerUrl']),
  expiresAt: const LooseIntOrNull().fromJson(json['expiresAt']),
  model: json['model'] == null
      ? ''
      : const LooseString().fromJson(json['model']),
  voice: json['voice'] == null
      ? ''
      : const LooseString().fromJson(json['voice']),
  voiceMode: json['voiceMode'] == null
      ? ''
      : const LooseString().fromJson(json['voiceMode']),
  authSource: json['authSource'] == null
      ? ''
      : const LooseString().fromJson(json['authSource']),
);

Map<String, dynamic> _$TalkSessionToJson(_TalkSession instance) =>
    <String, dynamic>{
      'clientSecret': const LooseString().toJson(instance.clientSecret),
      'offerUrl': const LooseString().toJson(instance.offerUrl),
      'expiresAt': const LooseIntOrNull().toJson(instance.expiresAt),
      'model': const LooseString().toJson(instance.model),
      'voice': const LooseString().toJson(instance.voice),
      'voiceMode': const LooseString().toJson(instance.voiceMode),
      'authSource': const LooseString().toJson(instance.authSource),
    };

_TalkRun _$TalkRunFromJson(Map<String, dynamic> json) => _TalkRun(
  runId: json['runId'] == null ? 0 : const LooseInt().fromJson(json['runId']),
  kind: json['kind'] == null ? '' : const LooseString().fromJson(json['kind']),
  status: json['status'] == null
      ? ''
      : const LooseString().fromJson(json['status']),
  output: json['output'] == null
      ? ''
      : const LooseString().fromJson(json['output']),
);

Map<String, dynamic> _$TalkRunToJson(_TalkRun instance) => <String, dynamic>{
  'runId': const LooseInt().toJson(instance.runId),
  'kind': const LooseString().toJson(instance.kind),
  'status': const LooseString().toJson(instance.status),
  'output': const LooseString().toJson(instance.output),
};
