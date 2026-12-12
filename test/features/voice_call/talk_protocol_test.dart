import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/features/voice_call/domain/call_state.dart';
import 'package:hermes/features/voice_call/domain/talk_protocol.dart';
import 'package:hermes/hermes/hermes_constants.dart';
import 'package:hermes/hermes/hermes_failure.dart';
import 'package:hermes/hermes/models/talk.dart';

/// The Talk tab's standalone lane, event by event.
class _Wire {
  _Wire() {
    protocol = TalkProtocol(
      send: (e) {
        sent.add(e);
        return true;
      },
      runTool: (name, args) {
        tools.add((name, args));
        return toolAnswer(name);
      },
      readRuns: () async {
        runReads++;
        return runs;
      },
      onActivity: activity.add,
      onLimit: () => limits++,
      onUnavailable: () => unavailable++,
    );
  }

  late final TalkProtocol protocol;
  final List<Map<String, Object?>> sent = [];
  final List<(String, Map<String, dynamic>)> tools = [];
  Future<String> Function(String) toolAnswer = (n) async => '$n done';
  List<TalkRun> runs = const [];
  int runReads = 0;
  final List<CallActivity> activity = [];
  int limits = 0;
  int unavailable = 0;

  void event(String type, [Map<String, dynamic> more = const {}]) =>
      protocol.handle({'type': type, ...more});

  void call(String id, String name, [String args = '{}']) => event(
    'response.function_call_arguments.done',
    {'call_id': id, 'name': name, 'arguments': args},
  );

  List<Object?> get types => [for (final e in sent) e['type']];
}

void main() {
  test('tool outputs go back in call order, after the response, then one '
      'response.create', () async {
    final w = _Wire();
    final slow = Completer<String>();
    w.toolAnswer = (n) => n == 'first' ? slow.future : Future.value('second');
    w.event('response.created');
    w.call('c1', 'first', '{"q": "weather"}');
    w.call('c2', 'second');
    w.event('response.done');
    await pumpEventQueue();
    expect(w.sent, isEmpty, reason: 'the first tool still runs');

    slow.complete('sunny');
    await pumpEventQueue();
    expect(w.types, [
      'conversation.item.create',
      'conversation.item.create',
      'response.create',
    ]);
    expect([for (final e in w.sent.take(2)) (e['item']! as Map)['call_id']], [
      'c1',
      'c2',
    ]);
    expect((w.sent.first['item']! as Map)['output'], 'sunny');
    expect(w.tools.first.$2, {'q': 'weather'});
    expect(w.activity, contains(CallActivity.working));
  });

  test('malformed arguments run with none; a failed tool is spoken', () async {
    final w = _Wire();
    w.toolAnswer = (_) => throw const NetworkFailure('down');
    w.call('c1', 'search', 'not json');
    w.event('response.done');
    await pumpEventQueue();
    expect(w.tools.single.$2, isEmpty);
    expect(
      (w.sent.first['item']! as Map)['output'],
      'search failed: Hermes could not be reached.',
    );
  });

  test('a tool route that is gone says the plugin left', () async {
    final w = _Wire();
    w.toolAnswer = (_) => throw const NotSupportedFailure('gone');
    w.call('c1', 'search');
    w.event('response.done');
    await pumpEventQueue();
    expect(w.unavailable, 1);
  });

  test('talking over the voice cancels its answer, only while it answers', () {
    final w = _Wire();
    w.event('input_audio_buffer.speech_started');
    expect(w.sent, isEmpty);
    w.event('response.created');
    w.event('input_audio_buffer.speech_started');
    expect(w.types, ['response.cancel']);
  });

  test('the voice says what it does', () {
    final w = _Wire();
    w.event('input_audio_buffer.speech_stopped');
    w.event('output_audio_buffer.started');
    w.event('response.done');
    expect(w.activity, [
      CallActivity.thinking,
      CallActivity.speaking,
      CallActivity.listening,
    ]);
  });

  test('the provider limit ends the call, from an error or a failed '
      'response', () {
    final w = _Wire();
    w.event('error', {
      'error': {'type': 'invalid_request_error', 'code': 'no active response'},
    });
    expect(w.limits, 0);
    w.event('error', {
      'error': {'code': 'rate_limit_exceeded'},
    });
    w.event('response.done', {
      'response': {
        'status': 'failed',
        'status_details': {
          'error': {'type': 'insufficient_quota'},
        },
      },
    });
    expect(w.limits, 2);
  });

  test('background work is polled while the call lasts and its result '
      'spoken', () {
    fakeAsync((time) {
      final w = _Wire();
      w.toolAnswer = (_) async => 'WORK_STARTED #7 kind=agent (research)';
      w.call('c1', 'delegate');
      w.event('response.done');
      time.flushMicrotasks();
      // The tool's own response.create is still pending.
      w.event('response.created');
      w.event('response.done');
      w.runs = const [TalkRun(runId: 7, kind: 'agent', status: 'running')];
      time.elapse(HermesTimeouts.talkRunPoll);
      expect(w.runReads, greaterThanOrEqualTo(1));
      final before = w.sent.length;

      w.runs = const [
        TalkRun(runId: 7, kind: 'agent', status: 'done', output: 'Found 3'),
      ];
      time.elapse(HermesTimeouts.talkRunPoll);
      final spoken = w.sent.sublist(before);
      expect([for (final e in spoken) e['type']], [
        'conversation.item.create',
        'response.create',
      ]);
      final text = '${spoken.first['item']}';
      expect(text, contains("Work run #7 (agent) finished with status 'done'"));
      expect(text, contains('Result: Found 3'));
    });
  });

  test('closing stops every poll and drops late results', () {
    fakeAsync((time) {
      final w = _Wire();
      w.toolAnswer = (_) async => 'WORK_STARTED #1 kind=skill (x)';
      w.call('c1', 'skill');
      w.event('response.done');
      time.flushMicrotasks();
      w.event('response.created');
      w.event('response.done');
      w.runs = const [TalkRun(runId: 1, status: 'running')];
      time.elapse(HermesTimeouts.talkRunPoll);
      final reads = w.runReads;

      w.protocol.close();
      time.elapse(const Duration(minutes: 5));
      expect(w.runReads, reads);
      expect(time.pendingTimers, isEmpty);
    });
  });
}
