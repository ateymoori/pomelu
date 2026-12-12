import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/features/voice_call/data/call_platform.dart';
import 'package:hermes/features/voice_call/presentation/call_host.dart';
import 'package:hermes/features/voice_call/presentation/voice_call_controller.dart';
import 'package:hermes/features/voice_call/presentation/widgets/call_action.dart';
import 'package:hermes/hermes/hermes_failure.dart';

import '../../support/app_host.dart';
import '../../support/fake_gateway.dart';
import '../../support/finders.dart';
import 'call_harness.dart';

/// The chat header's call button follows the one capability flag; the
/// app's root says why a call ended when no call page was open.
void main() {
  late FakeCallPlatform phone;

  Future<ProviderContainer> mount(
    WidgetTester tester, {
    FakeTalkApi? api,
    CallPlatform? platform,
  }) async {
    phone = FakeCallPlatform();
    final container = ProviderContainer(
      overrides: callOverrides(
        api: api ?? FakeTalkApi(),
        platform: platform ?? phone,
        client: FakeClient(),
      ),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      appHost(const CallHost(child: CallAction()), container: container),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('shown when the server can take a call', (tester) async {
    await mount(tester);
    expect(findByTooltip('Voice call'), findsOneWidget);
  });

  testWidgets('hidden without the plugin, or when it is not ready', (
    tester,
  ) async {
    await mount(tester, api: FakeTalkApi(status: const NotSupportedFailure('')));
    expect(findByTooltip('Voice call'), findsNothing);

    await mount(
      tester,
      api: FakeTalkApi(status: readyStatus.copyWith(configured: false)),
    );
    expect(findByTooltip('Voice call'), findsNothing);
  });

  testWidgets('hidden on a phone that cannot call', (tester) async {
    await mount(tester, platform: const NoCallPlatform());
    expect(findByTooltip('Voice call'), findsNothing);
  });

  testWidgets('during a call it leads back to it, and says once why it '
      'ended', (tester) async {
    final container = await mount(tester);
    final call = container.read(voiceCallProvider.notifier);
    await tester.runAsync(
      () => call.start((title: 't', body: 'b', hangUp: 'h')),
    );
    await tester.pump();
    expect(findByTooltip('Back to the voice call'), findsOneWidget);

    phone.link.emit({
      'type': 'error',
      'error': {'code': 'insufficient_quota'},
    });
    await tester.pump();
    // The root says it on the next frame.
    await tester.pump();
    await tester.pump();
    expect(find.text('Voice limit reached. Try again later.'), findsOneWidget);
    expect(findByTooltip('Voice call'), findsOneWidget);
  });
}
