import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../../core/config/app_config.dart';
import '../../../core/utils/app_logger.dart';
import '../../../hermes/hermes_constants.dart';
import '../../../hermes/hermes_failure.dart';
import '../../../hermes/models/talk.dart';
import '../domain/call_failure.dart';

/// How the line to the Realtime provider is.
enum LinkState {
  /// The data channel is open: audio and events flow.
  open,

  /// The network dropped (ICE disconnected); it may come back by itself.
  interrupted,

  /// Gone for good (ICE failed, the channel closed on its own).
  failed,
}

/// How loud the microphone ([mine]) and the voice ([voice]) are now, each
/// 0 (silence) to 1 (full scale), as WebRTC measures them.
typedef CallLevels = ({double mine, double voice});

/// One WebRTC line to the Realtime provider, as the Hermes Talk tab dials
/// it: the microphone's track out, the voice's track in (played by the
/// platform), events on the `oai-events` data channel, the SDP offer posted
/// to the session's `offerUrl` with its ephemeral secret. A real seam:
/// tests fake it.
abstract interface class RealtimeLink {
  /// The provider's events, decoded; an undecodable one is dropped.
  Stream<Map<String, dynamic>> get events;
  Stream<LinkState> get states;

  /// Opens the microphone ([muted] from its first sample) and dials.
  /// Throws [MicUnavailable], an [OfferFailure], or a [ProtocolFailure]
  /// for an offer address that is not https (the secret would go out in
  /// the clear).
  Future<void> open(TalkSession session, {required bool muted});

  /// Writes one event; false when the channel is not open.
  bool send(Map<String, Object?> event);
  Future<void> setMuted(bool muted);

  /// The audio levels, measured only while someone listens.
  Stream<CallLevels> levels();

  /// Hangs up and releases the microphone. Safe to call twice.
  Future<void> close();
}

/// [RealtimeLink] over `flutter_webrtc`. Android's audio focus is the
/// plugin's AudioSwitch in communication mode; the route is the
/// `CallPlatform`'s.
class WebRtcRealtimeLink implements RealtimeLink {
  WebRtcRealtimeLink({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: HermesTimeouts.talkOffer,
              sendTimeout: HermesTimeouts.talkOffer,
              receiveTimeout: HermesTimeouts.talkOffer,
              followRedirects: false,
              validateStatus: (_) => true,
              responseType: ResponseType.plain,
            ),
          );

  final Dio _dio;
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  final _states = StreamController<LinkState>.broadcast();
  RTCPeerConnection? _peer;
  RTCDataChannel? _channel;
  MediaStream? _mic;
  bool _closed = false;
  bool _channelOpen = false;
  bool _interrupted = false;

  @override
  Stream<Map<String, dynamic>> get events => _events.stream;

  @override
  Stream<LinkState> get states => _states.stream;

  @override
  Future<void> open(TalkSession session, {required bool muted}) async {
    final offerUrl = Uri.tryParse(session.offerUrl);
    if (offerUrl == null || offerUrl.scheme != 'https') {
      throw const ProtocolFailure('voice offer address is not https');
    }
    await Helper.setAndroidAudioConfiguration(
      AndroidAudioConfiguration.communication,
    );
    final MediaStream mic;
    try {
      mic = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': false,
      });
    } on Object catch (e) {
      log.w('microphone did not open', error: e);
      throw const MicUnavailable();
    }
    // Hung up while the system opened it: [close] has run, release it here.
    if (_closed) return _release(mic);
    _mic = mic;
    // Muted before a redial: not one sample goes out.
    await setMuted(muted);
    final peer = await createPeerConnection({'sdpSemantics': 'unified-plan'});
    if (_closed) {
      await peer.close();
      return peer.dispose();
    }
    _peer = peer;
    peer.onConnectionState = _onPeerState;
    for (final track in mic.getAudioTracks()) {
      await peer.addTrack(track, mic);
    }
    final channel = _channel = await peer.createDataChannel(
      HermesProtocol.talkEventsChannel,
      RTCDataChannelInit(),
    );
    channel
      ..onDataChannelState = _onChannelState
      ..onMessage = _onMessage;
    final offer = await peer.createOffer({});
    await peer.setLocalDescription(offer);
    final answer = await _postOffer(offerUrl, session.clientSecret, offer.sdp);
    if (_closed) return;
    await peer.setRemoteDescription(RTCSessionDescription(answer, 'answer'));
  }

  /// The SDP answer. Nothing of the request or the answer's body is
  /// logged: both are bound to the secret.
  Future<String> _postOffer(Uri url, String secret, String? sdp) async {
    final Response<dynamic> res;
    try {
      res = await _dio.postUri<dynamic>(
        url,
        data: sdp,
        options: Options(
          headers: {'Authorization': 'Bearer $secret'},
          contentType: 'application/sdp',
        ),
      );
    } on DioException catch (e) {
      log.w('voice offer got no answer (${e.type.name})');
      throw const OfferFailure();
    }
    final code = res.statusCode ?? 0;
    final body = res.data;
    if (code < 200 || code >= 300 || body is! String || body.isEmpty) {
      log.w('voice offer refused: HTTP $code');
      throw OfferFailure(code);
    }
    return body;
  }

  void _onPeerState(RTCPeerConnectionState state) {
    if (_closed) return;
    switch (state) {
      case RTCPeerConnectionState.RTCPeerConnectionStateDisconnected:
        _interrupted = true;
        _states.add(LinkState.interrupted);
      case RTCPeerConnectionState.RTCPeerConnectionStateConnected:
        if (_interrupted && _channelOpen) {
          _interrupted = false;
          _states.add(LinkState.open);
        }
      case RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          RTCPeerConnectionState.RTCPeerConnectionStateClosed:
        _states.add(LinkState.failed);
      default:
    }
  }

  void _onChannelState(RTCDataChannelState state) {
    if (_closed) return;
    switch (state) {
      case RTCDataChannelState.RTCDataChannelOpen:
        _channelOpen = true;
        _states.add(LinkState.open);
      case RTCDataChannelState.RTCDataChannelClosed:
        _channelOpen = false;
        _states.add(LinkState.failed);
      default:
    }
  }

  void _onMessage(RTCDataChannelMessage message) {
    if (_closed || message.isBinary) return;
    try {
      final event = jsonDecode(message.text);
      if (event is Map<String, dynamic>) _events.add(event);
    } on FormatException {
      // Not an event; the plugin's tab drops these too.
    }
  }

  @override
  bool send(Map<String, Object?> event) {
    final channel = _channel;
    if (_closed || channel == null || !_channelOpen) return false;
    unawaited(
      channel.send(RTCDataChannelMessage(jsonEncode(event))).catchError((
        Object e,
      ) {
        log.w('a voice event did not go out', error: e);
      }),
    );
    return true;
  }

  @override
  Future<void> setMuted(bool muted) async {
    for (final track in _mic?.getAudioTracks() ?? const <MediaStreamTrack>[]) {
      track.enabled = !muted;
    }
  }

  @override
  Stream<CallLevels> levels() {
    Timer? timer;
    var reading = false;
    late final StreamController<CallLevels> out;
    Future<void> read() async {
      final peer = _peer;
      if (reading || _closed || peer == null) return;
      reading = true;
      try {
        final level = _levelsOf(await peer.getStats());
        if (!out.isClosed && out.hasListener) out.add(level);
      } on Object {
        // A missed reading: the next tick tries again.
      } finally {
        reading = false;
      }
    }

    out = StreamController<CallLevels>(
      onListen: () =>
          timer = Timer.periodic(AppConfig.callLevelPoll, (_) => read()),
      onCancel: () {
        timer?.cancel();
        unawaited(out.close());
      },
    );
    return out.stream;
  }

  /// The microphone's level (`media-source`) and the voice's
  /// (`inbound-rtp`), audio only.
  static CallLevels _levelsOf(List<StatsReport> reports) {
    var mine = 0.0;
    var voice = 0.0;
    for (final r in reports) {
      if (r.values['kind'] != 'audio') continue;
      final level = r.values['audioLevel'];
      if (level is! num) continue;
      if (r.type == 'media-source') mine = level.toDouble();
      if (r.type == 'inbound-rtp') voice = level.toDouble();
    }
    return (mine: mine.clamp(0, 1), voice: voice.clamp(0, 1));
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    final channel = _channel;
    final peer = _peer;
    final mic = _mic;
    _channel = null;
    _peer = null;
    _mic = null;
    // Each step on its own: a throw in one must not keep the mic open.
    Future<void> quietly(String what, Future<void> Function() step) async {
      try {
        await step();
      } on Object catch (e) {
        log.w('voice call: $what failed', error: e);
      }
    }

    await quietly('channel close', () async => channel?.close());
    await quietly('peer close', () async {
      await peer?.close();
      await peer?.dispose();
    });
    if (mic != null) await quietly('mic release', () => _release(mic));
    _dio.close(force: true);
    await _events.close();
    await _states.close();
  }

  static Future<void> _release(MediaStream mic) async {
    for (final track in mic.getTracks()) {
      await track.stop();
    }
    await mic.dispose();
  }
}
