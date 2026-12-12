import 'dart:async';
import 'dart:convert';

import '../../../hermes/hermes_constants.dart';
import '../../../hermes/hermes_failure.dart';
import '../../../hermes/models/talk.dart';
import 'call_failure.dart';
import 'call_state.dart';

/// The Realtime events of one call, as the Hermes Talk plugin's own
/// dashboard tab (standalone lane) handles them: the model's function calls
/// go to Hermes (`POST tool`), their outputs come back in call order once
/// the response is done, then one `response.create`; a tool that announced
/// background work (`WORK_STARTED #id kind=...`) is polled (`GET runs`) and
/// its result handed to the model to speak. Talking over the voice cancels
/// its answer.
///
/// Pure Dart: [send] writes to the data channel, the rest are the plugin's
/// routes. [close] stops every timer; nothing runs between calls.
class TalkProtocol {
  TalkProtocol({
    required this.send,
    required this.runTool,
    required this.readRuns,
    required this.onActivity,
    required this.onLimit,
    required this.onUnavailable,
  });

  /// Writes one event; false when the channel is not open.
  final bool Function(Map<String, Object?> event) send;
  final Future<String> Function(String name, Map<String, dynamic> arguments)
  runTool;
  final Future<List<TalkRun>> Function() readRuns;
  final void Function(CallActivity activity) onActivity;

  /// The provider's limit is reached: the call cannot go on.
  final void Function() onLimit;

  /// The plugin is gone from the server.
  final void Function() onUnavailable;

  static final RegExp _workStarted = RegExp(r'WORK_STARTED #(\d+) kind=(\w+)');

  bool _closed = false;
  bool _responseActive = false;
  bool _continuationPending = false;
  _ToolBatch? _batch;
  Future<void> _toolTail = Future<void>.value();
  final Set<Timer> _timers = {};

  /// Handles one event from the data channel.
  void handle(Map<String, dynamic> event) {
    if (_closed) return;
    switch (event['type']) {
      case 'response.created':
        _continuationPending = false;
        _responseActive = true;
        onActivity(CallActivity.thinking);
      case 'response.done':
        _responseActive = false;
        final response = event['response'];
        if (response is Map &&
            response['status'] == 'failed' &&
            isVoiceLimit((response['status_details'] as Map?)?['error'])) {
          onLimit();
          return;
        }
        _finishBatch();
        onActivity(CallActivity.listening);
      case 'output_audio_buffer.started':
        onActivity(CallActivity.speaking);
      case 'output_audio_buffer.stopped' || 'output_audio_buffer.cleared':
        if (!_responseActive && _batch == null) {
          onActivity(CallActivity.listening);
        }
      case 'input_audio_buffer.speech_started':
        onActivity(CallActivity.listening);
        // Barge-in: server VAD interrupts already; the explicit cancel is
        // the plugin's contract, gated so it does not error every turn.
        if (_responseActive) _send({'type': 'response.cancel'});
      case 'input_audio_buffer.speech_stopped':
        onActivity(CallActivity.thinking);
      case 'response.function_call_arguments.done':
        _enqueue(event);
      case 'error':
        if (isVoiceLimit(event['error'])) onLimit();
    }
  }

  /// Stops every poll; later events and tool results are dropped.
  void close() {
    _closed = true;
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    _batch = null;
  }

  bool _send(Map<String, Object?> event) {
    if (_closed) return false;
    if (event['type'] == 'response.create') _continuationPending = true;
    return send(event);
  }

  void _enqueue(Map<String, dynamic> event) {
    final callId = event['call_id'];
    final name = event['name'];
    if (callId is! String || name is! String || callId.isEmpty || name.isEmpty) {
      return;
    }
    onActivity(CallActivity.working);
    final batch = _batch ??= _ToolBatch();
    final slot = batch.outputs.length;
    batch.outputs.add(null);
    _toolTail = _toolTail.then((_) async {
      final output = await _call(name, event['arguments']);
      if (_closed) return;
      batch.outputs[slot] = (callId, output);
      _flush(batch);
    });
  }

  Future<String> _call(String name, Object? rawArguments) async {
    var arguments = <String, dynamic>{};
    try {
      final parsed = jsonDecode(rawArguments is String ? rawArguments : '{}');
      if (parsed is Map<String, dynamic>) arguments = parsed;
    } on FormatException {
      // A malformed arguments blob runs with {}, as in the plugin's tab.
    }
    try {
      return await runTool(name, arguments);
    } on NotSupportedFailure {
      onUnavailable();
      return '$name failed: voice tools are gone from the server.';
    } on ServerFailure catch (e) {
      return '$name failed: ${e.message}';
    } on HermesFailure {
      return '$name failed: Hermes could not be reached.';
    } on Object {
      // Never break the chain: the calls after this one still answer.
      return '$name failed.';
    }
  }

  void _finishBatch() {
    final batch = _batch;
    if (batch == null) return;
    batch.done = true;
    _flush(batch);
  }

  void _flush(_ToolBatch batch) {
    if (_batch != batch || !batch.done || batch.outputs.contains(null)) return;
    _batch = null;
    for (final (callId, output) in batch.outputs.nonNulls) {
      _send({
        'type': 'conversation.item.create',
        'item': {
          'type': 'function_call_output',
          'call_id': callId,
          'output': output,
        },
      });
    }
    _send({'type': 'response.create'});
    for (final (_, output) in batch.outputs.nonNulls) {
      _watchForRun(output);
    }
  }

  void _watchForRun(String text) {
    final started = _workStarted.firstMatch(text);
    if (started == null) return;
    final kind = started[2]!;
    _pollRun(
      int.parse(started[1]!),
      kind,
      HermesTimeouts.talkRunWatch[kind] ?? HermesTimeouts.talkRunWatchDefault,
    );
  }

  void _pollRun(int runId, String kind, Duration cap) {
    final watched = Stopwatch()..start();
    Future<void> tick() async {
      if (_closed || watched.elapsed > cap) return;
      final List<TalkRun> runs;
      try {
        runs = await readRuns();
      } on NotSupportedFailure {
        onUnavailable();
        return;
      } on HermesFailure {
        _later(tick);
        return;
      }
      if (_closed) return;
      final run = runs.where((r) => r.runId == runId).firstOrNull;
      if (run == null ||
          run.running ||
          _responseActive ||
          _continuationPending ||
          _batch != null) {
        _later(tick);
        return;
      }
      final result = run.output.isEmpty ? '(no output)' : run.output;
      final runKind = run.kind.isEmpty ? kind : run.kind;
      _send({
        'type': 'conversation.item.create',
        'item': {
          'type': 'message',
          'role': 'user',
          'content': [
            {
              'type': 'input_text',
              'text':
                  'Work run #$runId ($runKind) finished with status '
                  "'${run.status}'. Result: $result\n\n"
                  'Summarize this aloud in one to three spoken sentences.',
            },
          ],
        },
      });
      _send({'type': 'response.create'});
      _watchForRun(result);
    }

    unawaited(tick());
  }

  void _later(Future<void> Function() tick) {
    if (_closed) return;
    late final Timer timer;
    timer = Timer(HermesTimeouts.talkRunPoll, () {
      _timers.remove(timer);
      unawaited(tick());
    });
    _timers.add(timer);
  }
}

/// The function calls of one response, in call order: null until each
/// output is back. [done] once the response itself is.
class _ToolBatch {
  final List<(String, String)?> outputs = [];
  bool done = false;
}
