import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/hermes/api/hermes_api.dart';
import 'package:hermes/hermes/auth/auth_credential.dart';
import 'package:hermes/hermes/client/connection_state.dart';
import 'package:hermes/hermes/client/hermes_client.dart';

import 'loopback_gateway.dart';

/// Shared setup of the [HermesApi] wire tests: a scripted gateway and a
/// client signed in to it, fresh for each test.
late LoopbackGateway gateway;
late HermesClient client;
late HermesApi api;
late List<String> logs;

/// Registers the per-test gateway and client; [connect] also opens the
/// socket and waits until it is up.
void setUpApi({bool connect = false}) {
  setUp(() async {
    gateway = LoopbackGateway();
    await gateway.start();
    logs = [];
    client = HermesClient(
      baseUrl: gateway.url,
      credential: () => const SessionTokenCredential('tok'),
      onCredentialRotated: (_) async {},
      log: (m, [_]) => logs.add(m),
    );
    api = HermesApi(client);
    if (!connect) return;
    final ready = client.states.firstWhere((s) => s is Connected);
    await client.connect();
    await ready.timeout(const Duration(seconds: 5));
  });

  tearDown(() async {
    await client.dispose();
    await gateway.stop();
  });
}

/// The value or the error [f] ends with.
Future<Object?> caught(Future<Object?> f) =>
    f.then<Object?>((v) => v, onError: (Object e) => e);
