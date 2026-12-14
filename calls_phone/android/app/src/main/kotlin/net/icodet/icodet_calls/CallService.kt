package net.icodet.icodet_calls

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.telephony.TelephonyManager
import org.json.JSONObject
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

class CallService : Service() {
    private val worker = Executors.newSingleThreadScheduledExecutor()
    private var lastNumber: String? = null
    private var lastAt = 0L

    private val ringing = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.getStringExtra(TelephonyManager.EXTRA_STATE) != TelephonyManager.EXTRA_STATE_RINGING) return
            // Android sends the ring twice; only the copy carrying the number counts, once.
            @Suppress("DEPRECATION")
            val number = intent.getStringExtra(TelephonyManager.EXTRA_INCOMING_NUMBER) ?: return
            val now = System.currentTimeMillis()
            if (number == lastNumber && now - lastAt < 20_000) return
            lastNumber = number
            lastAt = now
            worker.execute { report(number) }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        val channel = NotificationChannel(CHANNEL, "رقم المتصل", NotificationManager.IMPORTANCE_LOW)
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        val open = PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
        val notification = Notification.Builder(this, CHANNEL)
            .setContentTitle("iCodet المكالمات")
            .setContentText("يعرض رقم المتصل على أجهزة الكاشير")
            .setSmallIcon(android.R.drawable.sym_call_incoming)
            .setContentIntent(open)
            .setOngoing(true)
            .build()
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(1, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(1, notification)
        }
        registerReceiver(ringing, IntentFilter(TelephonyManager.ACTION_PHONE_STATE_CHANGED))
        // Keeps the phone listed as connected on the main till.
        worker.scheduleWithFixedDelay({ heartbeat() }, 0, 30, TimeUnit.SECONDS)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int) = START_STICKY

    override fun onDestroy() {
        unregisterReceiver(ringing)
        worker.shutdownNow()
        super.onDestroy()
    }

    private fun report(number: String) {
        val body = JSONObject().put("number", number)
        if (!send("POST", "/hub/call", body)) {
            // The main till may have a new address on the network: look for it and try once more.
            if (rediscover()) send("POST", "/hub/call", body)
        }
    }

    private fun heartbeat() {
        if (!send("GET", "/hub/status", null)) rediscover()
    }

    private fun send(method: String, path: String, body: JSONObject?): Boolean {
        val prefs = Hub.prefs(this)
        val hub = prefs.getString("hub", null) ?: return false
        val token = prefs.getString("token", null) ?: return false
        return try {
            Hub.request(method, "$hub$path", token, body).optBoolean("success", false)
        } catch (unreachable: Exception) {
            false
        }
    }

    private fun rediscover(): Boolean {
        val prefs = Hub.prefs(this)
        val name = prefs.getString("hub_name", null) ?: return false
        val match = try { Hub.find().firstOrNull { it.substringAfter('|') == name } } catch (failed: Exception) { null }
        val address = match?.substringBefore('|') ?: return false
        prefs.edit().putString("hub", address).apply()
        return true
    }

    companion object {
        private const val CHANNEL = "calls"

        fun start(context: Context) {
            if (Hub.prefs(context).getString("token", null) == null) return
            context.startForegroundService(Intent(context, CallService::class.java))
        }
    }
}

// SUMMARY
// Background service that keeps running while the phone is on: when a call rings it sends the
// caller's number to the paired main till, finding the till again if its network address changed,
// and checks in every 30 seconds so the till shows the phone as connected.
