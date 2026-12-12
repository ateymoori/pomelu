part of 'hermes_api.dart';

/// The Hermes Talk plugin's routes (`/api/plugins/hermes-talk/`), the
/// standalone browser lane of its own dashboard tab: mint a Realtime
/// session, hand the model's tool calls to Hermes, poll background runs.
/// A gateway without the plugin answers 404, a [NotSupportedFailure].
mixin _TalkRoutes {
  HermesClient get _client;

  List<T> _rows<T>(
    Object? raw,
    T Function(Map<String, dynamic>) fromJson,
    String what, [
    bool Function(T)? keep,
  ]);

  /// Whether the plugin is there and ready, and in which voice mode.
  Future<TalkStatus> talkStatus() async => parseObject(
    await _optionalRoute(
      'voice calls',
      () => _client.http.json(
        'GET',
        HermesPaths.talkStatus,
        timeout: HermesTimeouts.talkStatus,
      ),
    ),
    TalkStatus.fromJson,
    what: 'voice status',
  );

  /// Mints one ephemeral Realtime session. Each call spends a new one;
  /// never reuse its secret.
  Future<TalkSession> talkSession() async {
    final session = parseObject(
      await _optionalRoute(
        'voice calls',
        () => _client.http.json(
          'POST',
          HermesPaths.talkSession,
          body: const <String, Object?>{},
          timeout: HermesTimeouts.talkSession,
        ),
      ),
      TalkSession.fromJson,
      what: 'voice session',
    );
    if (session.clientSecret.isEmpty || session.offerUrl.isEmpty) {
      throw const ProtocolFailure('voice session without a secret or offer');
    }
    return session;
  }

  /// Runs one function call of the model through the plugin's tools; the
  /// text the model should speak back. A failed tool still answers 200.
  Future<String> talkTool(String name, Map<String, dynamic> arguments) async {
    final res = await _optionalRoute(
      'voice calls',
      () => _client.http.json(
        'POST',
        HermesPaths.talkTool,
        body: {'name': name, 'arguments': arguments},
        timeout: HermesTimeouts.talkTool,
      ),
    );
    final output = res['output'];
    return output is String && output.isNotEmpty ? output : '(no output)';
  }

  /// The plugin's recent background runs.
  Future<List<TalkRun>> talkRuns() async {
    final res = await _optionalRoute(
      'voice calls',
      () => _client.http.json('GET', HermesPaths.talkRuns),
    );
    return _rows(res['runs'], TalkRun.fromJson, 'voice run');
  }
}
