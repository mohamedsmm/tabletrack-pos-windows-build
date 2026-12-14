package net.icodet.icodet_calls

import android.content.Context
import org.json.JSONObject
import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.HttpURLConnection
import java.net.InetAddress
import java.net.URL
import java.util.UUID

// The main till on the restaurant network, as this phone paired with it.
object Hub {
    private const val PREFS = "calls"
    private const val DISCOVERY_PORT = 8788
    private const val QUESTION = "TABLETRACK_POS_HUB?"

    fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun deviceId(context: Context): String {
        val prefs = prefs(context)
        return prefs.getString("device_id", null) ?: UUID.randomUUID().toString().also {
            prefs.edit().putString("device_id", it).apply()
        }
    }

    // Each answer is "address|name", address like http://192.168.1.5:8787.
    fun find(waitMillis: Int = 2000): List<String> {
        val found = linkedMapOf<String, String>()
        DatagramSocket().use { socket ->
            socket.broadcast = true
            socket.soTimeout = waitMillis
            val question = QUESTION.toByteArray()
            socket.send(DatagramPacket(question, question.size, InetAddress.getByName("255.255.255.255"), DISCOVERY_PORT))
            val buffer = ByteArray(1024)
            val until = System.currentTimeMillis() + waitMillis
            while (System.currentTimeMillis() < until) {
                val packet = DatagramPacket(buffer, buffer.size)
                try {
                    socket.receive(packet)
                } catch (timeout: java.net.SocketTimeoutException) {
                    break
                }
                try {
                    val reply = JSONObject(String(packet.data, 0, packet.length))
                    val host = packet.address.hostAddress ?: continue
                    found["http://$host:${reply.optInt("port", 8787)}"] = reply.optString("name", host)
                } catch (notOurs: Exception) {
                    // Another program on the port.
                }
            }
        }
        return found.map { "${it.key}|${it.value}" }
    }

    fun request(method: String, url: String, token: String?, body: JSONObject? = null): JSONObject {
        val connection = URL(url).openConnection() as HttpURLConnection
        connection.requestMethod = method
        connection.connectTimeout = 4000
        connection.readTimeout = 6000
        connection.setRequestProperty("accept", "application/json")
        if (token != null) connection.setRequestProperty("x-hub-token", token)
        if (body != null) {
            connection.doOutput = true
            connection.setRequestProperty("content-type", "application/json")
            connection.outputStream.use { it.write(body.toString().toByteArray()) }
        }
        val stream = if (connection.responseCode < 400) connection.inputStream else connection.errorStream
        val text = stream?.bufferedReader()?.use { it.readText() } ?: "{}"
        connection.disconnect()
        return try { JSONObject(text) } catch (notJson: Exception) { JSONObject() }
    }
}

// SUMMARY
// The phone's link to the main till: keeps this phone's id and pairing in private storage,
// finds main tills by the same broadcast the tills use, and sends JSON requests to one.
