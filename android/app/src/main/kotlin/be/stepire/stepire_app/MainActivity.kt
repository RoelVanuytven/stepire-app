package be.stepire.stepire_app

import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hoofdscherm van de app, met twee kanalen naar Flutter:
 * - stepire/battery: de batterijoptimalisatie (die kan de opname stilleggen);
 * - stepire/links: de link van een gescande QR-code (stepire://groepswandeling/CODE);
 * - stepire/recording: km en punten live in de vaste melding tijdens het opnemen.
 */
class MainActivity : FlutterActivity() {
    private var links: MethodChannel? = null

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        intent.dataString?.let { links?.invokeMethod("link", it) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        links = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "stepire/links").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "initialLink") {
                    result.success(intent?.dataString)
                    intent?.data = null
                } else {
                    result.notImplemented()
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "stepire/battery")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isIgnoringOptimizations" -> {
                        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
                        result.success(power.isIgnoringBatteryOptimizations(packageName))
                    }
                    "requestIgnoreOptimizations" -> {
                        try {
                            startActivity(
                                Intent(
                                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                                    Uri.parse("package:$packageName"),
                                ),
                            )
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("unavailable", e.message, null)
                        }
                    }
                    "openOptimizationSettings" -> {
                        startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "stepire/recording")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "update" -> {
                        updateRecordingNotification(
                            call.argument<String>("title") ?: "",
                            call.argument<String>("text") ?: "",
                        )
                        result.success(null)
                    }
                    "clear" -> {
                        notifications().cancel(RECORDING_NOTIFICATION_ID)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Vervangt de tekst van de vaste melding van de opname. Die melding hoort bij de
     * voorgrondservice van geolocator: zelfde kanaal en zelfde id, dus Android werkt
     * dezelfde melding bij in plaats van een tweede te tonen. Zonder toestemming voor
     * meldingen (Android 13+) gebeurt er niets.
     */
    private fun updateRecordingNotification(title: String, text: String) {
        val launch = packageManager.getLaunchIntentForPackage(packageName)?.apply {
            setPackage(null)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
        }
        val content = launch?.let {
            PendingIntent.getActivity(
                this, 0, it,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, RECORDING_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val notification = builder
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle(title)
            .setContentText(text)
            .setContentIntent(content)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .build()
        try {
            notifications().notify(RECORDING_NOTIFICATION_ID, notification)
        } catch (ex: SecurityException) {
            // Geen toestemming voor meldingen: de vaste tekst van geolocator blijft staan.
        }
    }

    private fun notifications() =
        getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    private companion object {
        /** Id en kanaal van de melding van de voorgrondservice van geolocator. */
        const val RECORDING_NOTIFICATION_ID = 75415
        const val RECORDING_CHANNEL_ID = "geolocator_channel_01"
    }
}
