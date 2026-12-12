# Voice call (Hermes Talk)

A live voice call with the server's Hermes, through the
[Hermes Talk](https://github.com/TheSmokeDev/hermes-talk) plugin. Android
only for now. The app shows it only when the connected server has the
plugin installed, enabled and ready; otherwise the app looks and acts as
without it. Code: `lib/features/voice_call/`, SDK routes
`lib/hermes/api/talk_routes.dart`, Android `CallService.kt` and
`MainActivity.kt` (permission).

Checked against hermes-talk **0.25.0**
(`7dca8badd5983627d52689fb867bd5bcf300bc47`), on Hermes Agent 1.0.2.

## Detection

One flag drives all UI: `voiceCallAvailableProvider` =
`talkCallable(talkCapabilityProvider)` (`domain/talk_support.dart`).

`GET /api/plugins/hermes-talk/status` (dashboard auth, as every REST call:
`PROTOCOL.md`) must answer 2xx JSON with all of:

- `ok == true` and `configured == true` (the plugin's auth lane is ready);
- `voiceMode` the app carries: `native` only (`HermesProtocol.talkVoiceModes`);
- `version` at least `HermesProtocol.talkMinVersion` (0.25.0); unreadable
  counts as older.

404 (no plugin), 401, 403, a timeout, bad JSON, `configured: false`
(installed, not signed in), `cascade` / `live`: hidden, logged at debug or
info, never shown. The routes are not profile-scoped: the plugin talks to
one Hermes agent profile of its own (`TALK_AGENT_PROFILE`), so the call is
per server, and the header button is the same in every bot's chat.

When it is read: once per gateway client (so again on a server switch), on
each reconnect (`Connected`), on app resume, and on the sidebar's pull to
refresh. Never polled, never before chat loads (its own provider). A phone
without voice calls (`CallPlatform.supported` false: iOS, tests) asks
nothing. A network failure or a server error (5xx) after a good answer
keeps the good answer (a blip neither hides the button nor ends a call); a
definite answer replaces it.

## Protocol (the plugin tab's standalone lane)

Mirrors `ui/talk-surface.js` (the plugin's dashboard tab and Desktop) with
no task binding:

1. `POST /api/plugins/hermes-talk/session` body `{}` → `{clientSecret,
   expiresAt, offerUrl, model, voice, voiceMode, authSource}`. One per dial;
   a secret is never reused or logged (`TalkSession.toString` hides it).
2. WebRTC (`flutter_webrtc`): microphone track out, the voice's track in,
   data channel `oai-events`; the SDP offer is `POST offerUrl` with
   `Authorization: Bearer <clientSecret>`, `Content-Type: application/sdp`
   (https only; the answer is the SDP text). Not through `HermesHttp`: it
   is the provider's origin, not the gateway's.
3. Events (`domain/talk_protocol.dart`): `response.function_call_arguments.done`
   → `POST tool {name, arguments}` → `{output}`; outputs go back as
   `conversation.item.create {function_call_output}` in call order after
   `response.done`, then one `response.create`. `speech_started` while a
   response runs → `response.cancel`. An output with
   `WORK_STARTED #<id> kind=<kind>` starts a `GET runs` poll every 5 s (45
   min for `agent`, 10 min else) while the call lasts; a finished run is
   handed to the model as a user message to speak.
4. Close: the line is closed and the microphone released. The standalone
   lane has no `close` route (`close`, `result`, `event`, `state` are the
   task lane's, which the app does not use).

## States and corner cases

`CallPhase`: idle → starting (mic) → connecting → live ⇄ reconnecting.
Each end has one `CallEnd`, said once (`callEndText`): on the call page when
it is open (the page stays with the reason and offers "Call again", or "Open
settings" for a blocked mic), else as a snack bar from `CallHost` at the
app's root. The user's own hang-up shows "Call ended" with the time, then
the page closes. `CallHost` also keeps the call's provider awake (a covered
page's listeners pause) and opens the page when the notification row is
tapped.

| Case | What happens |
|---|---|
| Double tap, a tap during a call, rotate, fold/unfold | One call: the controller is kept alive and ignores `start` while active (the page opens only when a call can start); the page holds no call state |
| Mic denied / denied for good | No session minted; message; for good: "Open settings" action |
| Mic held by another app at start | `getUserMedia` fails → "in use by another app" |
| Another app or a phone call takes the mic mid-call | `micSilenced` → a warning under the status and on the orb; the call stays |
| Phone call answered (Android 12+: audio mode `IN_CALL`), or already on at the start | Call ends with its message |
| Mic permission revoked in Settings mid-call | Android kills the process; nothing to clean up |
| Headsets, Bluetooth, earpiece/speaker | Focus: flutter_webrtc's AudioSwitch (communication mode). Route: the controller (`CallPlatform.audioRoutes` / `useRoute`, AudioSwitch device ids): a headset that comes is taken, one that goes falls back to the speaker or earpiece the user picked last. The page toggles speaker/earpiece, or with a headset opens a menu of all routes. Bluetooth needs `BLUETOOTH_CONNECT`, asked once with the mic (refusal: no Bluetooth route) |
| Screen locked / app in background | Foreground service type `microphone` (`CallService.kt`) with a call-style row on Android 12+ (on top, hang-up always shown, status bar chip; tap opens the call page); started in the foreground after the mic is granted (Android 14+ rule; the service refuses without `RECORD_AUDIO`) |
| App swiped away / engine gone | Service stops; the call goes with the process |
| Network drop | ICE `disconnected`: 8 s grace (`AppConfig.callRecoverGrace`) to recover; then, or on `failed`, one redial with a fresh session. While the network is still down the redial tries again every 3 s, 10 times (`callRedialBackoff`, `callRedialTries`); a second drop in a row ends the call. A new line waits until the old one has released the audio |
| ICE stuck in "checking" | A line not open 15 s after its offer was answered (`callConnectDeadline`) counts as a drop |
| Muted during a redial | The new line is muted from its first sample |
| Refused secret (401/403 on the offer) | One redial with a new session |
| Mint errors | 503 sign-in on the server expired; 502 provider (or limit when its detail says rate limit / quota); 409 voice mode; 400 server settings; 401/403 not allowed; 404 plugin gone (button hidden); network. The server's text is never shown |
| Provider limit (`error` or failed `response.done` with rate limit / quota) | Ends with "Voice limit reached. Try again later." |
| Plugin removed, disabled, downgraded mid-call | Next status read (or a 404 from `tool` / `runs`) ends the call once and hides the button |
| Server switch, sign-out | Call ends, line closed, mic released, service stopped |
| Long tool runs | The call goes on; the plugin detaches a tool after 5 s and its run reports through `runs` |
| Battery | No timers or requests without a call; every poll and timer stops on end. Audio levels (the orb) are read every 100 ms only while the page is on screen, the line is live and motion is allowed |

## Not done yet

- **iOS**: gated off (`NoCallPlatform`). Needs an `AVAudioSession`
  voice-chat setup, background audio mode (`UIBackgroundModes: audio`), a
  CallKit decision, and a check that App Review accepts it. The iOS build
  includes `flutter_webrtc` (Swift Package Manager) but never opens it.
- `cascade` and `live` voice modes (need the cascade TTS relay and the task
  lane).
- The task lane (`task`, `close`, `result`, `event`, `state`): binding a call
  to a bot's chat session. The call is server-wide.
- A Settings row with the server's `detail` when the plugin is installed
  but not configured (hidden instead).
- Live captions of what was said, typed input during a call, a voice picker
  (the plugin's `session` takes a `voice`; the server's `TALK_VOICE` rules).
- A redial loses the conversation so far (a fresh Realtime session).
- A server with `TALK_DASHBOARD_TOKEN` set answers the app 401: the app
  renews its own credential once per read, then hides the call.
