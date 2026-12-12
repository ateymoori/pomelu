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
/// Talk protocol on its events. A dropped line is dialled again with a
/// fresh session, retried while the network is still down for a short
/// window; a second drop in a row ends the call. A server switch, a
/// sign-out, the plugin going away, a phone call or the provider's limit
/// end it, each with one reason ([CallState.ended]). Kept alive (and
/// watched at the app's root, so never paused), so a rotation or a fold
/// changes nothing.
@Riverpod(keepAlive: true)
class VoiceCall extends _$VoiceCall {
  /// Bumped by each line and each end: work of an older one is dropped.
  int _epoch = 0;
  _Line? _line;
  CallPlatform? _platform;
  HermesApi? _api;
  Timer? _grace;
  StreamSubscription<void>? _routeWatch;

  /// The last line's close while it runs: a new line waits for it, or the
  /// old line's release of the audio could land on the new one.
  Future<void>? _closing;

  /// A drop since the line last opened was already dialled again, and how
  /// many more times a redial over a dead network may try.
  bool _redialled = false;
  int _redialTries = 0;

  /// The loudspeaker over the earpiece, when no headset is chosen.
  bool _speakerWanted = true;

  /// Call pages on screen now (see [CallState.endOnPage]).
  int _pages = 0;

  StreamSubscription<CallLevels>? _levelFeed;
  late final StreamController<CallLevels> _levels =
      StreamController<CallLevels>.broadcast(
        onListen: _feedLevels,
        onCancel: _stopLevels,
      );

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
      unawaited(_levels.close());
    });
    return const CallState();
  }

  /// Whether [start] would dial now: no call runs, and a server and a
  /// phone that can take one are there.
  bool canStart() =>
      !state.active &&
      ref.read(hermesApiProvider) != null &&
      ref.read(callPlatformProvider).supported;

  /// Starts a call; does nothing unless [canStart] (a double tap included).
  Future<void> start(CallNotice notice) async {
    if (!canStart()) return;
    final api = ref.read(hermesApiProvider)!;
    final platform = ref.read(callPlatformProvider);
    final epoch = ++_epoch;
    _api = api;
    _platform = platform;
    _redialled = false;
    _redialTries = 0;
    state = CallState(
      phase: CallPhase.starting,
      route: _speakerWanted ? AudioRoute.speaker : AudioRoute.earpiece,
      endCount: state.endCount,
    );
    final mic = await platform.requestMicrophone();
    if (epoch != _epoch) return;
    if (mic != MicAccess.granted) {
      return _end(
        mic == MicAccess.blocked ? CallEnd.micBlocked : CallEnd.micDenied,
      );
    }
    await platform.callStarted(notice);
    if (epoch != _epoch) return;
    _routeWatch = platform.routesChanged.listen((_) => _syncRoutes());
    await _dial(epoch);
  }

  /// Ends the call the user's way: no message.
  void hangUp() => _end(CallEnd.hungUp);

  void toggleMute() {
    if (!state.active) return;
    state = state.copyWith(muted: !state.muted);
    unawaited(_line?.link.setMuted(state.muted));
  }

  /// Sends the voice to [route]: the loudspeaker, the earpiece, or a
  /// headset that is there.
  void useRoute(AudioRoute route) {
    if (!state.active || route == state.route) return;
    if (!route.headset) _speakerWanted = route == AudioRoute.speaker;
    state = state.copyWith(route: route);
    final platform = _platform;
    if (platform != null && state.routes.contains(route)) {
      unawaited(platform.useRoute(route));
    }
  }

  /// The audio levels of the line, for as long as it is listened to.
  Stream<CallLevels> levels() => _levels.stream;

  /// A call page came on screen ([shown]) or went.
  void pageShown({required bool shown}) => _pages += shown ? 1 : -1;

  Future<void> _dial(int epoch) async {
    final api = _api!;
    final TalkSession session;
    try {
      session = await api.talkSession();
      final closing = _closing;
      if (closing != null) {
        await closing;
        if (identical(_closing, closing)) _closing = null;
      }
    } on Object catch (e) {
      if (epoch == _epoch) _dialFailed(epoch, e);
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
    if (_levels.hasListener) _feedLevels();
    if (state.phase != CallPhase.reconnecting) {
      state = state.copyWith(phase: CallPhase.connecting);
    }
    try {
      await link.open(session, muted: state.muted);
      if (epoch != _epoch) return;
      // The audio is up now: route it (a headset there is taken).
      unawaited(_syncRoutes());
      // Offer answered, but ICE may hang in "checking" without a word:
      // a line not open by then is dialled again (or the call ends).
      _grace?.cancel();
      _grace = Timer(AppConfig.callConnectDeadline, () {
        if (epoch == _epoch && state.phase != CallPhase.live) _redial();
      });
    } on Object catch (e) {
      if (epoch == _epoch) _dialFailed(epoch, e);
    }
  }

  /// A mint or an offer that failed: on a redial over a network still
  /// down, try again a little later; a first offer refused or unanswered
  /// gets one fresh session; anything else ends the call.
  void _dialFailed(int epoch, Object e) {
    final noAnswer =
        e is NetworkFailure || (e is OfferFailure && e.status == null);
    if (noAnswer && _redialTries > 0) {
      _redialTries--;
      _closeLine();
      _grace = Timer(AppConfig.callRedialBackoff, () {
        if (epoch == _epoch) unawaited(_dial(epoch));
      });
      return;
    }
    final retry = e is OfferFailure && (e.secretRefused || e.status == null);
    if (retry && !_redialled) return _redial();
    _fail(e);
  }

  void _onLink(int epoch, LinkState s) {
    if (epoch != _epoch) return;
    switch (s) {
      case LinkState.open:
        _grace?.cancel();
        _redialled = false;
        _redialTries = 0;
        state = state.copyWith(
          phase: CallPhase.live,
          liveSince: state.liveSince ?? DateTime.now(),
        );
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
    _redialTries = AppConfig.callRedialTries;
    _closeLine();
    final epoch = ++_epoch;
    state = state.copyWith(
      phase: CallPhase.reconnecting,
      activity: CallActivity.listening,
    );
    unawaited(_dial(epoch));
  }

  /// Reads where the voice can go; a headset that just came is taken, a
  /// route that went falls back to the speaker or the earpiece.
  Future<void> _syncRoutes() async {
    final platform = _platform;
    if (platform == null) return;
    final routes = await platform.audioRoutes();
    if (!state.active || routes.isEmpty) return;
    final known = state.routes;
    final came = routes.where((r) => r.headset && !known.contains(r));
    var route = state.route;
    if (came.isNotEmpty) {
      route = came.first;
    } else if (!routes.contains(route)) {
      final builtIn = _speakerWanted ? AudioRoute.speaker : AudioRoute.earpiece;
      route = routes.contains(builtIn) ? builtIn : routes.first;
    }
    state = state.copyWith(routes: routes, route: route);
    await platform.useRoute(route);
  }

  void _onSignal(CallSignal signal) {
    switch (signal) {
      case HangUpPressed():
        hangUp();
      case PhoneCallStarted():
        _end(CallEnd.phoneCall);
      case MicSilenced(:final silenced):
        if (state.active) state = state.copyWith(micSilenced: silenced);
      case CallPageWanted():
      // The app's root opens the page.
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
    log.i('voice call ended: ${reason.name}');
    _epoch++;
    _teardown();
    state = CallState(
      route: state.route,
      ended: reason,
      endCount: state.endCount + 1,
      endOnPage: _pages > 0,
      liveSince: state.liveSince,
    );
  }

  void _feedLevels() {
    _stopLevels();
    _levelFeed = _line?.link.levels().listen(_levels.add);
  }

  void _stopLevels() {
    unawaited(_levelFeed?.cancel());
    _levelFeed = null;
  }

  void _closeLine() {
    _grace?.cancel();
    _grace = null;
    _stopLevels();
    final line = _line;
    _line = null;
    if (line != null) _closing = line.close();
  }

  void _teardown() {
    _closeLine();
    unawaited(_routeWatch?.cancel());
    _routeWatch = null;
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

  /// Done when the microphone and the peer are released; never throws.
  Future<void> close() async {
    protocol.close();
    unawaited(_events.cancel());
    unawaited(_states.cancel());
    try {
      await link.close();
    } on Object catch (e) {
      log.w('voice line did not close cleanly', error: e);
    }
  }
}
