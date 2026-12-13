package com.wyzen.mobileagent

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.os.IBinder
import android.os.SystemClock
import org.json.JSONObject
import java.io.BufferedReader
import java.io.File
import java.io.InputStreamReader
import java.net.InetAddress
import java.net.InetSocketAddress
import java.security.MessageDigest
import java.time.Instant
import javax.net.ssl.SSLServerSocket
import javax.net.ssl.SSLSocket
import kotlin.concurrent.thread

class MobileAgentService : Service() {
    companion object {
        const val ACTION_START = "com.wyzen.mobileagent.START"
        const val ACTION_STOP = "com.wyzen.mobileagent.STOP"
        const val EXTRA_BIND_IP = "bind_ip"
        private const val CHANNEL = "wyzen_mobile_agent"
        private const val NOTIFICATION_ID = 8766
    }
    @Volatile private var running = false
    @Volatile private var server: SSLServerSocket? = null
    private var worker: Thread? = null
    private var bindIp = ""

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopAgent()
            stopSelf()
            return START_NOT_STICKY
        }
        bindIp = intent?.getStringExtra(EXTRA_BIND_IP) ?: ""
        if (!MobileAgentConfig.isLocalAddress(bindIp)) {
            stopSelf(startId)
            return START_NOT_STICKY
        }
        createChannel()
        val notification = Notification.Builder(this, CHANNEL)
            .setContentTitle("WYZEN MOBILE AGENT ativo")
            .setContentText("Inventário remoto autorizado em " + bindIp + ":" + MobileAgentConfig.port())
            .setSmallIcon(android.R.drawable.stat_sys_upload_done)
            .setOngoing(true).build()
        if (Build.VERSION.SDK_INT >= 29) {
            startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE)
        } else startForeground(NOTIFICATION_ID, notification)
        if (!running) startServer()
        return START_STICKY
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= 26) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(CHANNEL, "WYZEN Mobile Remote Access", NotificationManager.IMPORTANCE_LOW))
        }
    }

    private fun startServer() {
        running = true
        worker = thread(name = "WyzenMobileAgent") {
            try {
                val tls = MobileAgentConfig.sslContext(this)
                val listener = tls.serverSocketFactory.createServerSocket() as SSLServerSocket
                listener.enabledProtocols = listener.supportedProtocols.filter {
                    it == "TLSv1.3" || it == "TLSv1.2"
                }.toTypedArray()
                listener.reuseAddress = false
                listener.bind(InetSocketAddress(InetAddress.getByName(bindIp), MobileAgentConfig.port()), 4)
                server = listener
                while (running) {
                    val accepted = listener.accept()
                    val client = accepted as? SSLSocket
                    if (client == null) { accepted.close(); continue }
                    thread(name = "WyzenMobileClient") { handleClient(client) }
                }
            } catch (error: Exception) {
                if (running) audit("server", "stopped_or_failed", error.javaClass.simpleName)
            } finally {
                running = false
                try { server?.close() } catch (_: Exception) { }
                server = null
                stopSelf()
            }
        }
    }

    private fun handleClient(socket: SSLSocket) {
        socket.use { client ->
            try {
                client.soTimeout = 5000
                val peer = client.inetAddress.hostAddress ?: ""
                if (!MobileAgentConfig.isPrivateOrVpn(peer)) {
                    audit("/v1/mobile/inventory", "peer_rejected", peer)
                    return
                }
                client.startHandshake()
                val reader = BufferedReader(InputStreamReader(client.inputStream, Charsets.UTF_8))
                val request = reader.readLine() ?: return
                val parts = request.split(" ")
                if (parts.size != 3) return
                val headers = mutableMapOf<String, String>()
                var total = request.length
                while (true) {
                    val line = reader.readLine() ?: break
                    total += line.length
                    if (total > 8192) return
                    if (line.isEmpty()) break
                    val split = line.indexOf(':')
                    if (split > 0) headers[line.substring(0, split).trim().lowercase()] = line.substring(split + 1).trim()
                }
                val supplied = headers["authorization"] ?: ""
                val expected = "Bearer " + MobileAgentConfig.ensureMaterial(this, bindIp).token
                if (!MessageDigest.isEqual(supplied.toByteArray(), expected.toByteArray())) {
                    audit("/v1/mobile/inventory", "authentication_denied", peer)
                    respond(client, 401, JSONObject().put("ok", false).put("error", "Unauthorized"))
                    return
                }
                if (parts[0] != "GET" || parts[1] != "/v1/mobile/inventory") {
                    respond(client, 404, JSONObject().put("ok", false).put("error", "Not found"))
                    return
                }
                audit(parts[1], "success", peer)
                val result = JSONObject()
                    .put("schema", "wyzen.cyberops.mobile.v1")
                    .put("operation", "mobile_read_only_inventory")
                    .put("timestamp_utc", Instant.now().toString())
                    .put("manufacturer", Build.MANUFACTURER)
                    .put("brand", Build.BRAND)
                    .put("model", Build.MODEL)
                    .put("android_release", Build.VERSION.RELEASE)
                    .put("android_sdk", Build.VERSION.SDK_INT)
                    .put("uptime_seconds", SystemClock.elapsedRealtime() / 1000)
                    .put("battery_percent", (getSystemService(BATTERY_SERVICE) as BatteryManager)
                        .getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY))
                    .put("internal_storage_free_bytes", Environment.getDataDirectory().usableSpace)
                    .put("app_id", packageName)
                    .put("scope", "Non-sensitive diagnostics only; no contacts, messages, installed-app list, location, microphone, camera or private app data.")
                respond(client, 200, JSONObject().put("ok", true).put("result", result))
            } catch (error: Exception) {
                audit("request", "failed", error.javaClass.simpleName)
            }
        }
    }

    private fun respond(socket: SSLSocket, status: Int, payload: JSONObject) {
        val body = payload.toString().toByteArray(Charsets.UTF_8)
        val reason = if (status == 200) "OK" else if (status == 401) "Unauthorized" else "Not Found"
        val header = "HTTP/1.1 " + status + " " + reason +
            "\r\nContent-Type: application/json; charset=utf-8\r\nContent-Length: " + body.size +
            "\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n"
        socket.outputStream.write(header.toByteArray(Charsets.US_ASCII))
        socket.outputStream.write(body)
        socket.outputStream.flush()
    }

    private fun audit(route: String, outcome: String, detail: String = "") {
        try {
            val record = JSONObject().put("time", Instant.now().toString())
                .put("route", route).put("outcome", outcome).put("detail", detail.take(120))
            File(filesDir, "mobile-agent-audit.jsonl").appendText(record.toString() + "\n")
        } catch (_: Exception) { }
    }

    private fun stopAgent() {
        running = false
        try { server?.close() } catch (_: Exception) { }
        worker?.interrupt()
        stopForeground(STOP_FOREGROUND_REMOVE)
    }

    override fun onDestroy() {
        stopAgent()
        super.onDestroy()
    }
}
