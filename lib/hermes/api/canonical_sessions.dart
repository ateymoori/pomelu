part of 'hermes_api.dart';

/// Session edits on a canonical gateway (Hermes 1.0.3+). Its relay no longer
/// serves `session.title`, `.archive`, `.compress`, `.undo` or `.close`
/// (`-32601`); they are a revision-fenced `session.mutate` there, and a
/// close is a `session.detach`. Older gateways keep the old verbs.
mixin _CanonicalSessions {
  HermesClient get _client;

  /// [legacy], or [canonical] when the gateway does not know its verb.
  Future<T> _orCanonical<T>(
    Future<T> Function() legacy,
    Future<T> Function() canonical,
  ) async {
    try {
      return await legacy();
    } on ServerFailure catch (e) {
      if (e.rpcCode != HermesProtocol.errMethodNotFound) rethrow;
      return canonical();
    }
  }

  /// One `session.mutate` of [runtimeId]. The fences (revision, turn number)
  /// come from a fresh `session.resume`, as Hermes's own clients read them;
  /// [payload] may read that snapshot and return null for "nothing to do".
  /// [fenced] edits also name the turn (all but a rename or an archive).
  Future<Map<String, dynamic>?> _mutate(
    String runtimeId,
    String operation,
    Map<String, dynamic>? Function(Map<String, dynamic> snapshot) payload, {
    bool fenced = false,
    bool withMessages = false,
    Duration? timeout,
  }) async {
    final snapshot = await _client.call(HermesMethods.sessionResume, {
      ..._client.sessionParams(runtimeId),
      if (!withMessages) 'omit_messages': true,
    }, HermesTimeouts.rpcStartup);
    _client.noteSession(runtimeId, snapshot);
    final revision = snapshot['revision'];
    final generation = snapshot['execution_generation'];
    if (revision is! int || (fenced && generation is! int)) {
      throw ProtocolFailure('the gateway gave no revision for $operation');
    }
    final body = payload(snapshot);
    if (body == null) return null;
    return _client.call(HermesMethods.sessionMutate, {
      ..._client.sessionParams(runtimeId),
      'request_id': const Uuid().v4(),
      'expected_revision': revision,
      if (fenced) 'expected_generation': generation,
      'operation': operation,
      'payload': body,
    }, timeout);
  }

  /// The rewind of the newest user turn in [snapshot]; null when it has none.
  static Map<String, dynamic>? _lastTurn(Map<String, dynamic> snapshot) {
    final rows = snapshot['stored_messages'] ?? snapshot['messages'];
    if (rows is! List) return null;
    for (final row in rows.reversed) {
      if (row case {'role': 'user', 'row_id': final int id}
          when row['archived'] != true) {
        return {'target_message_id': id};
      }
    }
    return null;
  }
}
