import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/core/storage/key_value_store.dart';
import 'package:hermes/core/storage/secret_store.dart';
import 'package:hermes/features/connection/presentation/connection_providers.dart';
import 'package:hermes/features/settings/domain/preference_keys.dart';
import 'package:hermes/features/voice_call/data/call_platform.dart';
import 'package:hermes/features/voice_call/data/realtime_link.dart';
import 'package:hermes/features/voice_call/domain/call_state.dart';
import 'package:hermes/hermes/api/hermes_api.dart';
import 'package:hermes/hermes/auth/auth_credential.dart';
import 'package:hermes/hermes/client/hermes_client.dart';
import 'package:hermes/hermes/models/talk.dart';

import '../../support/fake_gateway.dart';
import '../../support/memory_stores.dart';

/// What the Talk plugin on this server answers `status` with: ready, in
/// native mode.
const readyStatus = TalkStatus(
  ok: true,
  configured: true,
  source: 'codex-oauth',
  model: 'gpt-realtime-2.1',
  voice: 'cedar',
  voiceMode: 'native',
  version: '0.25.0',
);

const _session = TalkSession(
  clientSecret: 'ek_secret',
  offerUrl: 'https://api.openai.com/v1/realtime/calls',
  model: 'gpt-realtime-2.1',
  voice: 'cedar',
  voiceMode: 'native',
);

/// The Talk plugin's routes, scripted. A queued failure answers the next
/// call of its route, then the route works again.
class FakeTalkApi extends Fake implements HermesApi {
  FakeTalkApi({this.status = readyStatus});

  /// `status`; an [Exception] in it is thrown.
  Object status;
  int statusReads = 0;
  int sessions = 0;
  final Queue<Exception> sessionFailures = Queue();
  final List<(String, Map<String, dynamic>)> tools = [];
  String Function(String name)? toolOutput;
  List<TalkRun> runs = const [];
  int runReads = 0;

  @override
  Future<TalkStatus> talkStatus() async {
    statusReads++;
    final s = status;
    if (s is TalkStatus) return s;
    throw s as Exception;
  }

  @override
  Future<TalkSession> talkSession() async {
    sessions++;
    if (sessionFailures.isNotEmpty) throw sessionFailures.removeFirst();
    return _session.copyWith(clientSecret: 'ek_$sessions');
  }

  @override
  Future<String> talkTool(String name, Map<String, dynamic> arguments) async {
    tools.add((name, arguments));
    return toolOutput?.call(name) ?? '$name done';
  }

  @override
  Future<List<TalkRun>> talkRuns() async {
    runReads++;
    return runs;
  }
}

/// A WebRTC line the test drives: [ready], [drop], [fail], [emit].
class FakeLink implements RealtimeLink {
  FakeLink({this.openFailure});

  final Exception? openFailure;
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  final _states = StreamController<LinkState>.broadcast();
  TalkSession? session;
  final List<Map<String, Object?>> sent = [];
  bool muted = false;

  /// Muted from its first sample, as [open] was asked.
  bool? openedMuted;
  bool closed = false;

  /// Completes [close]; a test holds it to keep the line closing.
  Completer<void>? closing;

  @override
  Stream<Map<String, dynamic>> get events => _events.stream;

  @override
  Stream<LinkState> get states => _states.stream;

  @override
  Future<void> open(TalkSession session, {required bool muted}) async {
    this.session = session;
    openedMuted = muted;
    this.muted = muted;
    final failure = openFailure;
    if (failure != null) throw failure;
  }

  void ready() => _states.add(LinkState.open);
  void drop() => _states.add(LinkState.interrupted);
  void fail() => _states.add(LinkState.failed);
  void emit(Map<String, dynamic> event) => _events.add(event);

  @override
  bool send(Map<String, Object?> event) {
    if (closed) return false;
    sent.add(event);
    return true;
  }

  @override
  Future<void> setMuted(bool muted) async => this.muted = muted;

  @override
  Stream<CallLevels> levels() => const Stream.empty();

  @override
  Future<void> close() async {
    closed = true;
    await closing?.future;
    await _events.close();
    await _states.close();
  }
}

/// Android's side, scripted: the microphone answer, the service, signals.
class FakeCallPlatform implements CallPlatform {
  MicAccess mic = MicAccess.granted;
  int micAsks = 0;

  /// Holds the microphone answer, as the system's dialog does.
  Completer<void>? asking;
  int started = 0;
  int ended = 0;
  final _signals = StreamController<CallSignal>.broadcast();
  final List<FakeLink> links = [];

  /// Failures for the next lines' `open`, in order.
  final Queue<Exception> openFailures = Queue();

  /// Where the voice can go, and where it was last sent.
  List<AudioRoute> routes = const [AudioRoute.speaker, AudioRoute.earpiece];
  AudioRoute? used;
  final _routesChanged = StreamController<void>.broadcast();

  /// A headset came or went: [routes] is now [now].
  void routesNow(List<AudioRoute> now) {
    routes = now;
    _routesChanged.add(null);
  }

  FakeLink get link => links.last;

  void signal(CallSignal s) => _signals.add(s);

  @override
  bool get supported => true;

  @override
  Future<MicAccess> requestMicrophone() async {
    micAsks++;
    await asking?.future;
    return mic;
  }

  @override
  Future<void> callStarted(CallNotice notice) async => started++;

  @override
  Future<void> callEnded() async => ended++;

  @override
  Stream<CallSignal> get signals => _signals.stream;

  @override
  Future<List<AudioRoute>> audioRoutes() async => routes;

  @override
  Future<void> useRoute(AudioRoute route) async => used = route;

  @override
  Stream<void> get routesChanged => _routesChanged.stream;

  @override
  RealtimeLink newLink() {
    final link = FakeLink(
      openFailure: openFailures.isEmpty ? null : openFailures.removeFirst(),
    );
    links.add(link);
    return link;
  }
}

/// The gateway the app is on; [gateway] switches servers.
class TestGateway extends Notifier<HermesClient?> {
  TestGateway(this._first);

  final HermesClient? _first;

  @override
  HermesClient? build() => _first;

  set gateway(HermesClient? client) => state = client;
}

final testGatewayProvider = NotifierProvider<TestGateway, HermesClient?>(
  () => throw UnimplementedError('override testGatewayProvider'),
);

/// A server with the Talk plugin ([api]) and a phone that can call
/// ([platform]); signed in with a session token.
List<Override> callOverrides({
  required FakeTalkApi api,
  required CallPlatform platform,
  required FakeClient client,
}) => [
  testGatewayProvider.overrideWith(() => TestGateway(client)),
  hermesClientProvider.overrideWith((ref) => ref.watch(testGatewayProvider)),
  hermesApiProvider.overrideWith(
    (ref) => ref.watch(testGatewayProvider) == null ? null : api,
  ),
  callPlatformProvider.overrideWithValue(platform),
  initialCredentialProvider.overrideWithValue(
    const SessionTokenCredential('tok'),
  ),
  secretStoreProvider.overrideWithValue(MemorySecretStore()),
  keyValueStoreProvider.overrideWithValue(
    MemoryKeyValueStore({PreferenceKeys.gatewayUrl: 'http://gw.test:9119'}),
  ),
];
