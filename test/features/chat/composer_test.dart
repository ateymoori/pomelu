import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/features/share/presentation/composer_seeds_provider.dart';
import 'package:hermes/hermes/hermes_constants.dart';
import 'package:hermes/hermes/models/local_attachment.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../../support/memory_stores.dart';
import '../../support/scripted_api.dart';
import 'chat_harness.dart';

void main() {
  testWidgets('a half-written message survives the composer going away', (
    tester,
  ) async {
    final kv = MemoryKeyValueStore();
    var rig = bootChat(kv: kv);
    await pumpChat(tester, rig);
    await tester.enterText(find.byType(TextField), 'half a thought');
    await tester.pumpWidget(const SizedBox());
    rig = bootChat(kv: kv);
    await pumpChat(tester, rig);
    expect(find.text('half a thought'), findsOneWidget);
  });

  testWidgets('leaving the app lets go of the field, so the keyboard does '
      'not come back on return', (tester) async {
    await pumpChat(tester, bootChat());
    await tester.tap(find.byType(TextField));
    await tester.pump();
    bool focused() =>
        tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus;
    expect(focused(), isTrue);
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pump();
    expect(focused(), isFalse);
  });

  testWidgets(
    'a share lands in the composer, and an oversize file is refused',
    (tester) async {
      final rig = bootChat();
      await pumpChat(tester, rig);
      final picture = (await tester.runAsync(tempImage))!;
      rig.container
          .read(composerSeedsProvider.notifier)
          .put(
            rig.target.key,
            ComposerSeed(
              text: 'look at this',
              attachments: [
                picture,
                const LocalAttachment(
                  id: 'big',
                  path: '/tmp/big.mov',
                  name: 'big.mov',
                  mimeType: 'video/quicktime',
                  sizeBytes: HermesLimits.maxFileBytes + 1,
                  kind: AttachmentKind.video,
                ),
              ],
            ),
          );
      await tester.pumpAndSettle();
      expect(find.text('look at this'), findsOneWidget);
      expect(find.textContaining('big.mov is larger than'), findsOneWidget);
      expect(find.bySemanticsLabel('pic.png'), findsOneWidget);
    },
  );

  testWidgets('the palette shows while a command name is typed, not after', (
    tester,
  ) async {
    await pumpChat(tester, bootChat());
    await tester.enterText(find.byType(TextField), '/');
    await tester.pump();
    for (final c in ['/new', '/restart', '/update', '/compact']) {
      expect(find.text(c), findsOneWidget);
    }
    await tester.enterText(find.byType(TextField), '/clear the cache');
    await tester.pump();
    expect(find.text('/new'), findsNothing);
  });

  testWidgets('offline, the composer still takes a turn and says it waits', (
    tester,
  ) async {
    final rig = bootChat();
    await pumpChat(tester, rig);
    rig.client.goOffline();
    await tester.pumpAndSettle();
    expect(find.textContaining('Offline'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'later');
    await tester.pump();
    await tester.tap(find.byIcon(CupertinoIcons.arrow_up));
    await tester.pumpAndSettle();
    expect(find.text('1 message waiting to send'), findsOneWidget);
    expect(rig.api.prompts, isEmpty);
  });

  group('a picture as input', () {
    // A PNG's signature is enough for its type.
    final png = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 0, 0]);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    Finder pasted() => find.bySemanticsLabel(RegExp(r'^pasted-.*\.png$'));

    setUp(() {
      final temp = Directory.systemTemp.createTempSync('paste_test');
      addTearDown(() => temp.deleteSync(recursive: true));
      PathProviderPlatform.instance = _TempOnly(temp.path);
      messenger
        ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.hasStrings') return {'value': false};
          return null;
        })
        ..setMockMethodCallHandler(
          const MethodChannel('pasteboard'),
          (call) async => call.method == 'image' ? png : null,
        );
      addTearDown(() {
        messenger
          ..setMockMethodCallHandler(SystemChannels.platform, null)
          ..setMockMethodCallHandler(const MethodChannel('pasteboard'), null);
      });
    });

    testWidgets('Paste in the field takes the clipboard picture when it '
        'holds no text', (tester) async {
      await pumpChat(tester, bootChat());
      await tester.longPress(find.byType(TextField));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paste'));
      await settleFiles(tester, pasted());
      expect(pasted(), findsOne);
    });

    testWidgets('Ctrl+V takes the clipboard picture too', (tester) async {
      await pumpChat(tester, bootChat());
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settleFiles(tester, pasted());
      expect(pasted(), findsOne);
    });

    testWidgets('a picture from the keyboard joins the message; bytes that '
        'are no picture are refused', (tester) async {
      await pumpChat(tester, bootChat());
      final field = tester.widget<TextField>(find.byType(TextField));
      void insert(Uint8List data) =>
          field.contentInsertionConfiguration!.onContentInserted(
            KeyboardInsertedContent(
              mimeType: 'image/png',
              uri: 'content://keyboard/1',
              data: data,
            ),
          );
      insert(png);
      await settleFiles(tester, pasted());
      expect(pasted(), findsOne);
      insert(Uint8List(0));
      await tester.pumpAndSettle();
      expect(find.text('Nothing to paste.'), findsOneWidget);
    });
  });
}

/// Lets real file work started in the test's fake time run until [shown]
/// appears (or a few seconds pass).
Future<void> settleFiles(WidgetTester tester, Finder shown) async {
  for (var i = 0; i < 100 && shown.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

class _TempOnly extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _TempOnly(this.path);

  final String path;

  @override
  Future<String?> getTemporaryPath() async => path;
}
