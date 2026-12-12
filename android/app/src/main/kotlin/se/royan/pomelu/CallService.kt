package se.royan.pomelu

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Person
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.media.AudioManager
import android.media.AudioRecordingConfiguration
import android.media.MediaRecorder
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import androidx.core.app.ServiceCompat
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * A voice call: a foreground service of type `microphone`, so the call goes
 * on with the screen off or the app in the background (Android 14+ needs the
 * type, its permission, and RECORD_AUDIO granted before the start, which
 * Dart asks first, in the foreground). Its ongoing row opens the app and has
 * a hang-up button.
 *
 * While it runs it tells Dart (over [events]) when the system silences this
 * app's recording (another app or a phone call took the microphone) and,
 * on Android 12+, when a phone call takes the audio. Audio routing and focus
 * are flutter_webrtc's (AudioSwitch); nothing here touches them.
 */
class CallService : Service() {

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_HANG_UP) {
            emit(mapOf("type" to "hangUp"))
            // A row left from an ended call: do not stay started for it.
            if (!running) stopSelf(startId)
            return START_NOT_STICKY
        }
        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE
        } else {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_MANIFEST
        }
        try {
            ServiceCompat.startForeground(this, NOTIFICATION_ID, buildNotification(this), type)
            running = !stopWanted
            watchAudio(this)
        } catch (e: RuntimeException) {
            // Started from the background, or the microphone was not granted:
            // the call still works while the app is on screen.
            Log.w(TAG, "startForeground refused", e)
            stopSelf()
        }
        starting = false
        if (stopWanted) shutDown()
        // A restart after a kill would have no call to carry.
        return START_NOT_STICKY
    }

    /** The app was swiped away: the engine, and the call, go too. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        shutDown()
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        running = false
        unwatchAudio(this)
        super.onDestroy()
    }

    private fun shutDown() {
        running = false
        unwatchAudio(this)
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    companion object {
        private const val TAG = "CallService"
        private const val CHANNEL_ID = "hermes.call"
        private const val NOTIFICATION_ID = 1002
        private const val ACTION_HANG_UP = "se.royan.pomelu.call.HANG_UP"

        /** On the row's launch intent: MainActivity asks Dart for the call page. */
        const val EXTRA_OPEN_CALL = "se.royan.pomelu.call.OPEN"
        private val main = Handler(Looper.getMainLooper())

        @Volatile
        private var running = false

        /** As in [ConnectionService]: a stop before the start lands waits for it. */
        private var starting = false
        private var stopWanted = false

        @Volatile
        private var title: String? = null

        @Volatile
        private var body: String? = null

        @Volatile
        private var hangUpLabel: String? = null

        private var sink: EventChannel.EventSink? = null
        private var silenced = false
        private var recordingWatch: AudioManager.AudioRecordingCallback? = null
        private var modeWatch: AudioManager.OnModeChangedListener? = null

        /** The Dart side of `PlatformChannels.callEvents`. */
        val events = object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                sink = events
            }

            override fun onCancel(arguments: Any?) {
                sink = null
            }
        }

        private fun emit(event: Map<String, Any>) = main.post { sink?.success(event) }

        /** The row was tapped: Dart shows the call page, if a call runs. */
        fun openPage() = emit(mapOf("type" to "open"))

        /** The Dart side of `PlatformChannels.call`: `start`, `stop` (`microphone` is MainActivity's). */
        fun handler(context: Context) = MethodChannel.MethodCallHandler { call, result ->
            when (call.method) {
                // Android 14+ refuses a microphone service without it,
                // after the start: refuse here, before.
                "start" -> if (context.checkSelfPermission(Manifest.permission.RECORD_AUDIO) !=
                    PackageManager.PERMISSION_GRANTED
                ) {
                    result.error("noMicrophone", "RECORD_AUDIO not granted", null)
                } else try {
                    title = call.argument("title")
                    body = call.argument("body")
                    hangUpLabel = call.argument("hangUp")
                    stopWanted = false
                    context.startForegroundService(Intent(context, CallService::class.java))
                    starting = true
                    result.success(true)
                } catch (e: RuntimeException) {
                    Log.w(TAG, "call service start refused", e)
                    result.error("refused", e.message, null)
                }
                "stop" -> {
                    stop(context)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        fun stop(context: Context) {
            if (starting) {
                stopWanted = true
            } else {
                context.stopService(Intent(context, CallService::class.java))
            }
            running = false
        }

        /**
         * The callback lists every app's recordings, those of others
         * anonymized (their source kept). Only a silenced voice-call capture,
         * as WebRTC records, stands for ours: another app's recorder that
         * the call silenced must not warn.
         */
        private fun watchAudio(context: Context) {
            val audio = context.getSystemService(AudioManager::class.java) ?: return
            if (recordingWatch == null) {
                val watch = object : AudioManager.AudioRecordingCallback() {
                    override fun onRecordingConfigChanged(configs: MutableList<AudioRecordingConfiguration>) {
                        val now = configs.any {
                            it.isClientSilenced &&
                                it.clientAudioSource == MediaRecorder.AudioSource.VOICE_COMMUNICATION
                        }
                        if (now != silenced) {
                            silenced = now
                            emit(mapOf("type" to "micSilenced", "silenced" to now))
                        }
                    }
                }
                audio.registerAudioRecordingCallback(watch, main)
                recordingWatch = watch
            }
            if (modeWatch == null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val watch = AudioManager.OnModeChangedListener { mode ->
                    if (mode == AudioManager.MODE_IN_CALL || mode == AudioManager.MODE_CALL_SCREENING) {
                        emit(mapOf("type" to "phoneCall"))
                    }
                }
                audio.addOnModeChangedListener(context.mainExecutor, watch)
                modeWatch = watch
            }
            // A phone call already on gives no change to hear.
            if (audio.mode == AudioManager.MODE_IN_CALL || audio.mode == AudioManager.MODE_CALL_SCREENING) {
                emit(mapOf("type" to "phoneCall"))
            }
        }

        private fun unwatchAudio(context: Context) {
            val audio = context.getSystemService(AudioManager::class.java) ?: return
            recordingWatch?.let { audio.unregisterAudioRecordingCallback(it) }
            recordingWatch = null
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                modeWatch?.let { audio.removeOnModeChangedListener(it) }
            }
            modeWatch = null
            silenced = false
        }

        private fun buildNotification(context: Context): Notification {
            ensureChannel(context)
            val launch = Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK)
                .putExtra(EXTRA_OPEN_CALL, true)
            val open = PendingIntent.getActivity(
                context,
                0,
                launch,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val hangUp = PendingIntent.getService(
                context,
                1,
                Intent(context, CallService::class.java).setAction(ACTION_HANG_UP),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val name = title ?: context.getString(R.string.call_default_title)
            val builder = Notification.Builder(context, CHANNEL_ID)
                .setContentTitle(name)
                .setContentText(body)
                .setSmallIcon(R.drawable.ic_stat_notify)
                .setContentIntent(open)
                .setOngoing(true)
                .setShowWhen(true)
                .setUsesChronometer(true)
                .setCategory(Notification.CATEGORY_CALL)
                // Its own group: never folded under the Stay connected row,
                // where the hang-up button would hide.
                .setGroup(CHANNEL_ID)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                // The system's call row: on top, a hang-up button always in
                // sight, and the status bar's call chip.
                val caller = Person.Builder().setName(name).setImportant(true).build()
                return builder
                    .setStyle(Notification.CallStyle.forOngoingCall(caller, hangUp))
                    .build()
            }
            return builder
                .addAction(
                    Notification.Action.Builder(
                        null,
                        hangUpLabel ?: context.getString(R.string.call_hang_up),
                        hangUp,
                    ).build(),
                )
                .build()
        }

        /** Low importance: the row is there, it does not ring. */
        private fun ensureChannel(context: Context) {
            val manager = context.getSystemService(NotificationManager::class.java) ?: return
            if (manager.getNotificationChannel(CHANNEL_ID) != null) return
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    context.getString(R.string.call_channel_name),
                    NotificationManager.IMPORTANCE_LOW,
                ).apply {
                    setShowBadge(false)
                    enableVibration(false)
                    setSound(null, null)
                },
            )
        }
    }
}
