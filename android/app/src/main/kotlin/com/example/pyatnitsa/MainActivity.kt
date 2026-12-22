package com.example.piatnitsa2

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Bundle
import android.telephony.SmsManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "pyatnitsa/native"
    private val PERMISSION_REQUEST_CALL = 1001
    private val PERMISSION_REQUEST_SMS = 1002
    private var pendingCall: String? = null
    private var pendingSms: Map<String, String>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "call_contact" -> {
                        val query = call.argument<String>("query") ?: ""
                        handleCall(query, result)
                    }
                    "send_sms" -> {
                        val query = call.argument<String>("query") ?: ""
                        val number = call.argument<String>("number") ?: ""
                        handleSms(number, query, result)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleCall(query: String, result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE)
            != PackageManager.PERMISSION_GRANTED) {
            pendingCall = query
            ActivityCompat.requestPermissions(
                this, arrayOf(Manifest.permission.CALL_PHONE), PERMISSION_REQUEST_CALL
            )
            result.success("Запрашиваю разрешение на звонок")
            return
        }
        // Для демо — звоним на захардкоженный номер, т.к. парсинг контакта сложный
        // В реальном приложении здесь будет поиск контакта по query
        try {
            val intent = Intent(Intent.ACTION_CALL).apply {
                data = Uri.parse("tel:$query")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            result.success("Звоню: $query")
        } catch (e: Exception) {
            result.error("CALL_FAILED", e.message, null)
        }
    }

    private fun handleSms(number: String, text: String, result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.SEND_SMS)
            != PackageManager.PERMISSION_GRANTED) {
            pendingSms = mapOf("number" to number, "text" to text)
            ActivityCompat.requestPermissions(
                this, arrayOf(Manifest.permission.SEND_SMS), PERMISSION_REQUEST_SMS
            )
            result.success("Запрашиваю разрешение на SMS")
            return
        }
        try {
            val smsManager = SmsManager.getDefault()
            smsManager.sendTextMessage(number, null, text, null, null)
            result.success("SMS отправлено на $number")
        } catch (e: Exception) {
            result.error("SMS_FAILED", e.message, null)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        when (requestCode) {
            PERMISSION_REQUEST_CALL -> {
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                    pendingCall?.let { handleCall(it, object : MethodChannel.Result {
                        override fun success(r: Any?) {}
                        override fun error(c: String, m: String?, d: Any?) {}
                        override fun notImplemented() {}
                    }) }
                }
                pendingCall = null
            }
            PERMISSION_REQUEST_SMS -> {
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                    pendingSms?.let { handleSms(it["number"] ?: "", it["text"] ?: "", object : MethodChannel.Result {
                        override fun success(r: Any?) {}
                        override fun error(c: String, m: String?, d: Any?) {}
                        override fun notImplemented() {}
                    }) }
                }
                pendingSms = null
            }
        }
    }
}