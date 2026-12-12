import '../../../hermes/hermes_constants.dart';
import '../../../hermes/models/talk.dart';

/// Whether a server whose Talk plugin answered [status] can take a call
/// from the app: the plugin says ok, its auth lane is ready, it speaks in a
/// voice mode the app carries, and it is no older than the release the app
/// follows. Anything else (no answer at all included) hides the feature.
bool talkCallable(TalkStatus? status) {
  if (status == null || !status.ok || !status.configured) return false;
  if (!HermesProtocol.talkVoiceModes.contains(status.voiceMode)) return false;
  return !_older(status.version, HermesProtocol.talkMinVersion);
}

/// [version] is older than [minimum], or unreadable (which counts as old:
/// a protocol the app was not checked against is not guessed at).
bool _older(String version, String minimum) {
  List<int>? numbers(String v) => RegExp(
    r'^\s*v?(\d+(?:\.\d+)*)',
  ).firstMatch(v)?[1]!.split('.').map(int.parse).toList();
  final have = numbers(version);
  final need = numbers(minimum)!;
  if (have == null) return true;
  for (var i = 0; i < need.length; i++) {
    final h = i < have.length ? have[i] : 0;
    if (h != need[i]) return h < need[i];
  }
  return false;
}
