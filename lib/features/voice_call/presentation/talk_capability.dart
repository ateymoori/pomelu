import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/utils/app_logger.dart';
import '../../../hermes/client/connection_state.dart';
import '../../../hermes/client/hermes_client.dart';
import '../../../hermes/hermes_failure.dart';
import '../../../hermes/models/talk.dart';
import '../../connection/presentation/connection_providers.dart';
import '../data/call_platform.dart';
import '../domain/talk_support.dart';

part 'talk_capability.g.dart';

/// What the connected server's Hermes Talk plugin said; null when it said
/// nothing usable (no plugin, refused, timed out, a malformed answer).
///
/// Read once per gateway client (so again on a server switch), and again on
/// each reconnect, app resume and the sidebar's pull to refresh. Never
/// polled. On a platform without voice calls it asks nothing. A failed
/// network read or a server error (5xx) after a good answer keeps the good
/// one: a blip does not hide the button or end a call; a definite answer
/// (404, 401, 403, a bad answer) does.
@Riverpod(keepAlive: true)
class TalkCapability extends _$TalkCapability {
  bool _reading = false;

  @override
  Future<TalkStatus?> build() async {
    if (!ref.watch(callPlatformProvider).supported) return null;
    final client = ref.watch(hermesClientProvider);
    final api = ref.watch(hermesApiProvider);
    if (client == null || api == null) return null;
    ref.listen(connectionStateProvider, (_, next) {
      // Not while the first read waits for the socket itself.
      if (next.value is Connected && (state.hasValue || state.hasError)) {
        unawaited(refresh());
      }
    });
    final lifecycle = AppLifecycleListener(onResume: () => unawaited(refresh()));
    ref.onDispose(lifecycle.dispose);
    try {
      await client.whenConnected(
        timeout: AppConfig.rosterConnectTimeout,
        failOnSignIn: true,
      );
      return await api.talkStatus();
    } on HermesFailure catch (e) {
      _note(e);
      return null;
    }
  }

  /// Asks the server again; one read at a time.
  Future<void> refresh() async {
    final api = ref.read(hermesApiProvider);
    if (api == null || _reading || !ref.read(callPlatformProvider).supported) {
      return;
    }
    _reading = true;
    try {
      final status = await api.talkStatus();
      if (ref.mounted) state = AsyncData(status);
    } on HermesFailure catch (e) {
      _note(e);
      // A blip (no network, the server's own 5xx) keeps a good answer.
      final transient =
          e is NetworkFailure ||
          (e is ServerFailure && (e.httpStatus ?? 0) >= 500);
      final blip = transient && state.value != null;
      if (ref.mounted && !blip) state = const AsyncData(null);
    } finally {
      _reading = false;
    }
  }

  /// No plugin is the usual case: not worth a warning.
  void _note(HermesFailure e) => e is NotSupportedFailure
      ? log.d('no voice calls on this server')
      : log.i('voice calls hidden', error: e);
}

/// The one flag behind every voice-call control: this phone can call, and
/// the connected server's Talk plugin is there, ready and in a mode the app
/// carries.
@riverpod
bool voiceCallAvailable(Ref ref) =>
    talkCallable(ref.watch(talkCapabilityProvider).value);
