import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hermes/app/routes.dart';
import 'package:hermes/core/theme/app_theme.dart';
import 'package:hermes/core/theme/tokens.dart';
import 'package:hermes/features/voice_call/data/call_platform.dart';
import 'package:hermes/features/voice_call/presentation/call_page.dart';
import 'package:hermes/features/voice_call/presentation/voice_call_controller.dart';
import 'package:hermes/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_gateway.dart';
import 'call_harness.dart';

/// The call page: what it shows while the call runs, and how it ends.
void main() {
  late FakeCallPlatform phone;
  late ProviderContainer container;

  /// A call started as the header button does, with its page on top of
  /// the chat; [live] also brings its line up.
  Future<void> openCall(WidgetTester tester, {bool live = true}) async {
    phone = FakeCallPlatform();
    if (!live) {
      phone
        ..mic = MicAccess.blocked
        ..asking = Completer<void>();
    }
    container = ProviderContainer(
      overrides: callOverrides(
        api: FakeTalkApi(),
        platform: phone,
        client: FakeClient(),
      ),
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (_, _) => const Scaffold(body: Text('chat')),
        ),
        GoRoute(path: Routes.call, builder: (_, _) => const CallPage()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    container.read(voiceCallProvider.notifier).start((
      title: 't',
      body: 'b',
      hangUp: 'h',
    )).ignore();
    router.push<void>(Routes.call).ignore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    if (live) {
      phone.link.ready();
    } else {
      phone.asking!.complete();
    }
    await tester.pump();
  }

  testWidgets('a live call can be muted, and hanging up leaves the page', (
    tester,
  ) async {
    await openCall(tester);
    expect(find.text('Hermes voice'), findsOneWidget);
    expect(find.textContaining('Listening'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Mute'));
    await tester.pump();
    expect(phone.link.muted, isTrue);
    expect(find.textContaining('Muted'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('End call'));
    await tester.pump();
    expect(find.textContaining('Call ended'), findsOneWidget);
    final hold = tester.element(find.byType(CallPage)).motion.callEndHold;
    await tester.pump(hold);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CallPage), findsNothing);
    expect(find.text('chat'), findsOneWidget);
  });

  testWidgets('a call the phone ended stays, says why, and can call again', (
    tester,
  ) async {
    await openCall(tester);
    phone.signal(const PhoneCallStarted());
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(CallPage), findsOneWidget);
    expect(find.text('The voice call ended for a phone call'), findsOneWidget);
    expect(find.bySemanticsLabel('Close'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.bySemanticsLabel('Call again'));
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pump();
    expect(phone.links, hasLength(2));
  });

  testWidgets('a blocked microphone points to the settings', (tester) async {
    await openCall(tester, live: false);
    expect(find.byType(CallPage), findsOneWidget);
    expect(find.bySemanticsLabel('Open settings'), findsOneWidget);
    expect(find.bySemanticsLabel('Call again'), findsNothing);
  });
}
