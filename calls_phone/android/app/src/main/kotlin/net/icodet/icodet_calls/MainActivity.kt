package net.icodet.icodet_calls

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private var pendingPermission: MethodChannel.Result? = null

    private val needed: Array<String>
        get() = buildList {
            add(Manifest.permission.READ_PHONE_STATE)
            add(Manifest.permission.READ_CALL_LOG)
            if (Build.VERSION.SDK_INT >= 33) add(Manifest.permission.POST_NOTIFICATIONS)
        }.toTypedArray()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "icodet/calls").setMethodCallHandler { call, result ->
            val prefs = Hub.prefs(this)
            when (call.method) {
                "state" -> result.success(
                    mapOf(
                        "hub" to prefs.getString("hub", null),
                        "hub_name" to prefs.getString("hub_name", null),
                        "token" to prefs.getString("token", null),
                        "permitted" to needed.all { checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED },
                    ),
                )
                "find" -> background(result) { Hub.find() }
                "join" -> background(result) {
                    val hub = call.argument<String>("hub")!!
                    val reply = Hub.request(
                        "POST",
                        "$hub/hub/join",
                        null,
                        JSONObject()
                            .put("device_id", Hub.deviceId(this))
                            .put("alias", call.argument<String>("alias") ?: "موبايل المكالمات")
                            .put("kind", "phone"),
                    )
                    val token = reply.optString("token")
                    if (token.isNotEmpty()) {
                        prefs.edit()
                            .putString("hub", hub)
                            .putString("hub_name", reply.optString("name"))
                            .putString("token", token)
                            .apply()
                    }
                    reply.optString("status", "unreachable")
                }
                "status" -> background(result) {
                    val hub = prefs.getString("hub", null)
                    val token = prefs.getString("token", null)
                    if (hub == null || token == null) "none"
                    else try { Hub.request("GET", "$hub/hub/status", token).optString("status", "removed") } catch (e: Exception) { "unreachable" }
                }
                "permit" -> {
                    if (needed.all { checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }) {
                        result.success(true)
                    } else {
                        pendingPermission = result
                        requestPermissions(needed, 7)
                    }
                }
                "start" -> {
                    CallService.start(this)
                    result.success(null)
                }
                "forget" -> {
                    stopService(Intent(this, CallService::class.java))
                    prefs.edit().remove("hub").remove("hub_name").remove("token").apply()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        pendingPermission?.success(grantResults.isNotEmpty() && grantResults.all { it == PackageManager.PERMISSION_GRANTED })
        pendingPermission = null
    }

    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            val outcome = try { Result.success(work()) } catch (e: Exception) { Result.failure(e) }
            runOnUiThread {
                outcome.fold({ result.success(it) }, { result.error("failed", it.message, null) })
            }
        }
    }
}

// SUMMARY
// The app's screen host: lets the Flutter screen find main tills, pair this phone with one,
// ask for the phone and notification permissions, and start or stop the call service.
