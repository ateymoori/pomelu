import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/utils/app_logger.dart';
import '../../../hermes/api/hermes_api.dart';
import '../../../hermes/auth/auth_credential.dart';
import '../../../hermes/hermes_failure.dart';
import '../../../hermes/models/talk.dart';
import '../../connection/presentation/connection_providers.dart';
import '../data/call_platform.dart';
import '../data/realtime_link.dart';
import '../domain/call_failure.dart';
import '../domain/call_state.dart';
import '../domain/talk_protocol.dart';
import '../domain/talk_support.dart';
import 'talk_capability.dart';

part 'voice_call_controller.g.dart';

/// The app's one voice call with the server's Hermes Talk plugin.
///
/// A call: microphone permission, the foreground service, a fresh session
/// (`POST session`; a secret is never reused), the WebRTC line, then the
/// Talk protocol on its events. A dropped line is dialled again once with a
/// fresh session; a second drop in a row ends the call. A server switch, a
/// sign-out, the plugin going away, a phone call or the provider's limit end
/// it, each with one reason ([CallState.ended]). Kept alive, so a rotation
/// or a fold changes nothing.
@Riverpod(keepAlive: true)
class VoiceCall extends _$VoiceCall {
  /// Bumped by each line and each end: work of an older one is dropped.
  int _epoch = 0;
  _Line? _line;
  CallPlatform? _platform;
  HermesApi? _api;
  Timer? _grace;

  /// A drop since the line last opened was already dialled again.
  bool _redialled = false;

  @override
  CallState build() {
    ref.listen(hermesClientProvider, (prev, next) {
      if (prev != next) _end(CallEnd.serverChanged);
    });
    ref.listen(credentialProvider, (_, next) {
      if (next is NoCredential) _end(CallEnd.signedOut);
    });
    ref.listen(talkCapabilityProvider, (_, next) {
      if (next.hasValue && !talkCallable(next.value)) {
        _end(CallEnd.unavailable);
      }
    });
    final signals = ref.watch(callPlatformProvider).signals.listen(_onSignal);
    ref.onDispose(() {
      unawaited(signals.cancel());
      _teardown();
    });
    return const CallState();
  }

  /// Starts a call; does nothing while one runs (a double tap included).
  Future<void> start(CallNotice notice) async {
    final api = ref.read(hermesApiProvider);
    final platform = ref.read(callPlatformProvider);
    if (state.active || api == null || !platform.supported) return;
    final epoch = ++_epoch;
    _api = api;
    _platform = platform;
    _redialled = false;
    state = CallState(phase: CallPhase.starting, speaker: state.speaker);
    final mic = await platform.requestMicrophone();
    if (epoch != _epoch) return;
    if (mic != MicAccess.granted) {
      return _end(
        mic == MicAccess.blocked ? CallEnd.micBlocked : CallEnd.micDenied,
      );
    }
    await platform.callStarted(notice);
    if (epoch != _epoch) return;
    await _dial(epoch);
  }

  /// Ends the call the user's way: no message.
  void hangUp() => _end(CallEnd.hungUp);

  void toggleMute() {
    if (!state.active) return;
    state = state.copyWith(muted: !state.muted);
    unawaited(_line?.link.setMuted(state.muted));
  }

  void toggleSpeaker() {
    state = state.copyWith(speaker: !state.speaker);
    unawaited(_line?.link.setSpeaker(state.speaker));
  }

  Future<void> _dial(int epoch) async {
    final api = _api!;
    final TalkSession session;
    try {
      session = await api.talkSession();
    } on Object catch (e) {
      if (epoch == _epoch) _fail(e);
      return;
    }
    if (epoch != _epoch) return;
    final link = _platform!.newLink();
    final protocol = TalkProtocol(
      send: link.send,
      runTool: api.talkTool,
      readRuns: api.talkRuns,
      onActivity: (a) {
        if (epoch == _epoch) state = state.copyWith(activity: a);
      },
      onLimit: () {
        if (epoch == _epoch) _end(CallEnd.limit);
      },
      onUnavailable: () {
        if (epoch == _epoch) _fail(const NotSupportedFailure('voice tools'));
      },
    );
    _line = _Line(
      link,
      protocol,
      link.events.listen(protocol.handle),
      link.states.listen((s) => _onLink(epoch, s)),
    );
    if (state.phase != CallPhase.reconnecting) {
      state = state.copyWith(phase: CallPhase.connecting);
    }
    try {
      await link.open(session, speaker: state.speaker);
      if (epoch == _epoch && state.muted) await link.setMuted(true);
    } on Object catch (e) {
      if (epoch != _epoch) return;
      final retry = e is OfferFailure && (e.secretRefused || e.status == null);
      if (retry && !_redialled) return _redial();
      _fail(e);
    }
  }

  void _onLink(int epoch, LinkState s) {
    if (epoch != _epoch) return;
    switch (s) {
      case LinkState.open:
        _grace?.cancel();
        _redialled = false;
        state = state.copyWith(phase: CallPhase.live);
      case LinkState.interrupted:
        state = state.copyWith(phase: CallPhase.reconnecting);
        _grace?.cancel();
        _grace = Timer(AppConfig.callRecoverGrace, () {
          if (epoch == _epoch) _redial();
        });
      case LinkState.failed:
        _redial();
    }
  }

  /// The line is gone: dial once more with a fresh session, or end.
  void _redial() {
    if (!state.active) return;
    if (_redialled) return _end(CallEnd.connectionLost);
    _redialled = true;
    _closeLine();
    final epoch = ++_epoch;
    state = state.copyWith(
      phase: CallPhase.reconnecting,
      activity: CallActivity.listening,
    );
    unawaited(_dial(epoch));
  }

  void _onSignal(CallSignal signal) {
    switch (signal) {
      case HangUpPressed():
        hangUp();
      case PhoneCallStarted():
        _end(CallEnd.phoneCall);
      case MicSilenced(:final silenced):
        if (state.active) state = state.copyWith(micSilenced: silenced);
    }
  }

  void _fail(Object error) {
    final end = callEndFor(error);
    log.w('voice call ended: ${end.name}', error: error);
    // The plugin left: hide the button before the next tap.
    if (end == CallEnd.unavailable) {
      unawaited(ref.read(talkCapabilityProvider.notifier).refresh());
    }
    _end(end);
  }

  void _end(CallEnd reason) {
    if (!state.active) return;
    _epoch++;
    _teardown();
    state = CallState(
      speaker: state.speaker,
      ended: reason,
      endCount: state.endCount + 1,
    );
  }

  void _closeLine() {
    _grace?.cancel();
    _grace = null;
    _line?.close();
    _line = null;
  }

  void _teardown() {
    _closeLine();
    final platform = _platform;
    _platform = null;
    _api = null;
    if (platform != null) unawaited(platform.callEnded());
  }
}

/// One dialled line and what listens to it.
class _Line {
  _Line(this.link, this.protocol, this._events, this._states);

  final RealtimeLink link;
  final TalkProtocol protocol;
  final StreamSubscription<Map<String, dynamic>> _events;
  final StreamSubscription<LinkState> _states;

  void close() {
    protocol.close();
    unawaited(_events.cancel());
    unawaited(_states.cancel());
    unawaited(link.close());
  }
}
