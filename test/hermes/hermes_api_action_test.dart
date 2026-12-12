import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/hermes/hermes_constants.dart';
import 'package:hermes/hermes/hermes_failure.dart';
import 'package:hermes/hermes/models/gateway_action.dart';

import 'support/api_harness.dart';
import 'support/loopback_gateway.dart';

/// `HermesApi.awaitAction`: waiting out a dashboard action.
void main() {
  setUpApi();

  const action = 'gateway-restart';
  const route = 'GET /api/actions/gateway-restart/status';
  var polls = 0;

  setUp(() => polls = 0);

  Future<void> noWait(Duration _) async {}

  /// The status route answers what [answer] says for poll number n.
  void script(HttpReply Function(int n) answer) =>
      gateway.routes[route] = (_) => answer(++polls);

  HttpReply done(int _) =>
      reply({'name': action, 'running': false, 'exit_code': 0});

  Future<Object?> wait({
    bool Function()? cancelled,
    Duration timeout = const Duration(minutes: 5),
  }) => caught(
    api.awaitAction(
      action,
      timeout: timeout,
      wait: noWait,
      cancelled: cancelled,
    ),
  );

  test('rides out a restarting dashboard, then returns the result', () async {
    script(
      (n) => switch (n) {
        1 => reply({}, status: 503),
        2 => reply({}, status: 401),
        3 => reply({'name': action, 'running': true}),
        _ => done(n),
      },
    );

    expect(
      await wait(),
      isA<ActionStatus>().having((s) => s.succeeded, 'succeeded', isTrue),
    );
    expect(polls, 4);
    expect(logs.where((l) => l.startsWith('skipped a poll')), hasLength(2));
  });

  test(
    'gives up after a long run of failures; a good poll resets it',
    () async {
      script((_) => reply({}, status: 401));
      expect(await wait(), isA<UnauthorizedFailure>());
      expect(polls, HermesLimits.actionPollMaxFailures);

      polls = 0;
      const run = HermesLimits.actionPollMaxFailures - 1;
      script(
        (n) => n == run + 1
            ? reply({'name': action, 'running': true})
            : n == 2 * run + 2
            ? done(n)
            : reply({}, status: 503),
      );
      expect(await wait(), isA<ActionStatus>());
    },
  );

  test('a failure waiting cannot cure ends it at once', () async {
    for (final (status, body, failure) in [
      (403, <String, Object?>{}, isA<ForbiddenFailure>()),
      (404, {'detail': 'Not Found'}, isA<ServerFailure>()),
      (200, <Object?>[], isA<ProtocolFailure>()),
    ]) {
      polls = 0;
      script((_) => reply(body, status: status));
      expect(await wait(), failure);
      expect(polls, 1);
    }
  });

  test(
    'a lost action is of unknown outcome; a running one is not lost',
    () async {
      script((_) => reply({'name': action, 'running': false}));
      expect(await wait(), isA<OutcomeUnknownFailure>());
      expect(polls, HermesLimits.actionNoResultPolls);

      polls = 0;
      script(
        (n) => n == 60 ? done(n) : reply({'name': action, 'running': n.isEven}),
      );
      expect(await wait(), isA<ActionStatus>());
    },
  );

  test('cancel and timeout end the wait', () async {
    script((_) => reply({'name': action, 'running': true}));

    expect(await wait(cancelled: () => true), isA<CancelledFailure>());
    expect(polls, 0);
    expect(await wait(cancelled: () => polls >= 2), isA<CancelledFailure>());
    expect(polls, 2);
    expect(await wait(timeout: Duration.zero), isA<NetworkFailure>());
  });
}
