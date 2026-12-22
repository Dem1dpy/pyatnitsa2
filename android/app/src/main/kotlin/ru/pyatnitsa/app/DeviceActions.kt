package ru.pyatnitsa.app

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.net.Uri
import android.os.BatteryManager
import android.os.Environment
import android.os.StatFs
import android.provider.ContactsContract
import android.provider.Settings

/**
 * «Пятница»: действия на устройстве.
 * Все опасные действия (звонок/SMS) открывают системные экраны с
 * обязательным подтверждением пользователем — ассистент никогда
 * не звонит/не отправляет молча.
 */
class DeviceActions(private val ctx: Context) {

    /** Найти контакт по имени и открыть dialer с его номером. */
    fun callContact(query: String): String {
        val name = query.replace(Regex("(?i)(позвони|звонок|набери)\\s*"), "").trim()
        if (name.isEmpty()) return "Не понял, кому звонить."

        // Если это явный номер телефона — сразу dialer.
        if (name.matches(Regex("[+0-9\\-() ]{5,}"))) {
            openDialer(Uri.fromParts("tel", name, null))
            return "Открываю набор номера $name"
        }

        // Иначе ищем в контактах.
        val cursor = ctx.contentResolver.query(
            ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
            arrayOf(
                ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
                ContactsContract.CommonDataKinds.Phone.NUMBER
            ),
            "${ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME} LIKE ?",
            arrayOf("%$name%"),
            null
        )
        cursor?.use {
            if (it.moveToFirst()) {
                val number = it.getString(it.getColumnIndexOrThrow(
                    ContactsContract.CommonDataKinds.Phone.NUMBER))
                val display = it.getString(it.getColumnIndexOrThrow(
                    ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME))
                openDialer(Uri.fromParts("tel", number, null))
                return "Звоним: $display ($number). Подтвердите вызов."
            }
        }
        return "Контакт «$name» не найден."
    }

    private fun openDialer(number: Uri) {
        val intent = Intent(Intent.ACTION_DIAL, number)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        ctx.startActivity(intent)
    }

    /** Открыть SMS-редактор с предзаполненным текстом (ACTION_SENDTO — без автоотправки). */
    fun composeSms(query: String, body: String): String {
        val intent = Intent(Intent.ACTION_SENDTO).apply {
            data = Uri.parse("smsto:")
            putExtra("sms_body", body.ifEmpty { query })
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        ctx.startActivity(intent)
        return "Открыл окно SMS — проверьте и нажмите «Отправить»."
    }

    /** Системный таймер Clock app (без разрешений). */
    fun setTimer(seconds: Int): String {
        val intent = Intent(android.provider.AlarmClock.ACTION_SET_TIMER)
            .putExtra(android.provider.AlarmClock.EXTRA_MESSAGE, "Пятница")
            .putExtra(android.provider.AlarmClock.EXTRA_LENGTH, seconds)
            .putExtra(android.provider.AlarmClock.EXTRA_SKIP_UI, false)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            ctx.startActivity(intent)
            "Таймер на $seconds сек установлен."
        } catch (e: ActivityNotFoundException) {
            "На телефоне нет приложения Часы с таймером."
        }
    }

    /** Открыть приложение по названию (через МЕНЕДЖЕР приложений как fallback). */
    fun openApp(name: String): String {
        val pm = ctx.packageManager
        val launcher = pm.getInstalledApplications(0)
            .firstOrNull { app ->
                val label = pm.getApplicationLabel(app).toString().lowercase()
                label.contains(name.lowercase()) &&
                    pm.getLaunchIntentForPackage(app.packageName) != null
            }
        val intent = launcher?.let { pm.getLaunchIntentForPackage(it.packageName) }
            ?: Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        ctx.startActivity(intent)
        return if (launcher != null) "Открываю ${pm.getApplicationLabel(launcher)}"
        else "Приложение «$name» не найдено."
    }

    /** Статистика для адаптивного выбора режима LLM (локально/облако). */
    fun deviceStats(): Map<String, Any> {
        val bm = ctx.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val stat = StatFs(Environment.getDataDirectory().path)
        val freeRamMb = try {
            val memInfo = android.app.ActivityManager.MemoryInfo()
            (ctx.getSystemService(Context.ACTIVITY_SERVICE) as android.app.ActivityManager)
                .getMemoryInfo(memInfo)
            memInfo.availMem / 1048576
        } catch (e: Exception) { -1L }

        return mapOf(
            "batteryPercent" to bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY),
            "storageFreeGb" to (stat.availableBytes / 1073741824),
            "ramFreeMb" to freeRamMb,
        )
    }
}
