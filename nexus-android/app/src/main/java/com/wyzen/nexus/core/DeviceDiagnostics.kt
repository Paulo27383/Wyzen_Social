package com.wyzen.nexus.core

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.StatFs

data class DeviceDiagnostics(
    val androidVersion: String,
    val totalRamMb: Long,
    val availableRamMb: Long,
    val appMemoryClassMb: Int,
    val freeStorageMb: Long
)

object DeviceDiagnosticsReader {
    fun read(context: Context): DeviceDiagnostics {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memoryInfo = ActivityManager.MemoryInfo().also(activityManager::getMemoryInfo)
        val storage = StatFs(context.filesDir.absolutePath)
        val mb = 1024L * 1024L

        return DeviceDiagnostics(
            androidVersion = Build.VERSION.RELEASE ?: "Desconhecida",
            totalRamMb = memoryInfo.totalMem / mb,
            availableRamMb = memoryInfo.availMem / mb,
            appMemoryClassMb = activityManager.memoryClass,
            freeStorageMb = (storage.availableBytes / mb)
        )
    }
}
