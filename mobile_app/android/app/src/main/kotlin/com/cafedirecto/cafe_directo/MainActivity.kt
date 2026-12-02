package com.cafedirecto.cafe_directo

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // H-08 (M9): la app activa FLAG_SECURE en las pantallas con datos sensibles
        // (chat, acuerdos y contraseña): sin capturas, sin grabación y en negro en "recientes".
        MethodChannel(messenger, "cafedirecto/pantalla_segura")
            .setMethodCallHandler { call, result ->
                if (call.method == "setSecure") {
                    if (call.arguments == true) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }

        // Actualizaciones: versión instalada y abrir el enlace de descarga del APK nuevo.
        MethodChannel(messenger, "cafedirecto/app")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "version" -> {
                        try {
                            @Suppress("DEPRECATION")
                            val info = packageManager.getPackageInfo(packageName, 0)
                            val code = if (Build.VERSION.SDK_INT >= 28) {
                                info.longVersionCode
                            } else {
                                @Suppress("DEPRECATION")
                                info.versionCode.toLong()
                            }
                            result.success(mapOf("name" to (info.versionName ?: ""), "code" to code))
                        } catch (e: Exception) {
                            result.error("version", e.message, null)
                        }
                    }
                    "openUrl" -> {
                        val url = call.arguments as? String
                        if (url == null || !url.startsWith("https://")) {
                            result.error("url", "Solo se abren enlaces https", null)
                        } else {
                            try {
                                startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                                result.success(true)
                            } catch (e: ActivityNotFoundException) {
                                result.success(false)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
