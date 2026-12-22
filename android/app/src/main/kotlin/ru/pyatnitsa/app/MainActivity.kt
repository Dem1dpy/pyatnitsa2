package ru.pyatnitsa.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * «Пятница» — точка входа Android.
 * Регистрирует MethodChannel 'ru.pyatnitsa.app/device', через который
 * Dart-код (NativeBridge) вызывает действия на устройстве.
 */
class MainActivity : FlutterActivity() {

    private val channelName = "ru.pyatnitsa.app/device"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val actions = DeviceActions(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "callContact" ->
                            result.success(actions.callContact(call.argument<String>("query") ?: ""))
                        "composeSms" ->
                            result.success(actions.composeSms(
                                call.argument<String>("query") ?: "",
                                call.argument<String>("body") ?: "",
                            ))
                        "setTimer" ->
                            result.success(actions.setTimer(call.argument<Int>("seconds") ?: 30))
                        "openApp" ->
                            result.success(actions.openApp(call.argument<String>("name") ?: ""))
                        "deviceStats" ->
                            result.success(actions.deviceStats())
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("DEVICE_ACTION_FAILED", e.message, null)
                }
            }
    }
}
