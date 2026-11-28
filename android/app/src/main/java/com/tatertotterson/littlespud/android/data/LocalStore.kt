package com.tatertotterson.littlespud.android.data

import android.content.Context
import android.os.Build
import android.provider.Settings
import android.util.AtomicFile
import com.tatertotterson.littlespud.android.model.LittleSpudMessage
import com.tatertotterson.littlespud.android.model.TemperatureUnitPreference
import com.tatertotterson.littlespud.android.model.objects
import com.tatertotterson.littlespud.android.model.toJsonArray
import org.json.JSONArray
import java.io.File

class MessageStore(context: Context) {
    private val messagesFile = AtomicFile(File(context.filesDir, "little-spud/messages.json"))
    private val notificationsFile = AtomicFile(File(context.filesDir, "little-spud/notifications.json"))

    @Synchronized
    fun loadMessages(): List<LittleSpudMessage> = read(messagesFile)

    @Synchronized
    fun saveMessages(messages: List<LittleSpudMessage>) = write(messagesFile, messages.takeLast(200))

    @Synchronized
    fun loadNotifications(markRead: Boolean = false): List<LittleSpudMessage> {
        val current = read(notificationsFile)
        if (!markRead || current.none { it.notificationUnread }) return current
        val read = NotificationInbox.markingRead(current)
        write(notificationsFile, read)
        return read
    }

    @Synchronized
    fun removeNotifications(ids: Set<String>) {
        val current = read(notificationsFile)
        val retained = current.filterNot { it.id in ids }
        if (retained.size != current.size) write(notificationsFile, retained)
    }

    @Synchronized
    fun appendNotification(notification: LittleSpudMessage, markUnread: Boolean = true): List<LittleSpudMessage>? {
        val current = read(notificationsFile)
        val retained = NotificationInbox.admitting(notification.copy(notificationUnread = markUnread), current) ?: return null
        write(notificationsFile, retained)
        return retained
    }

    @Synchronized
    fun clear() {
        messagesFile.baseFile.delete()
        notificationsFile.baseFile.delete()
    }

    private fun read(file: AtomicFile): List<LittleSpudMessage> {
        if (!file.baseFile.exists()) return emptyList()
        return runCatching {
            val text = file.openRead().bufferedReader().use { it.readText() }
            JSONArray(text).objects().mapNotNull(LittleSpudMessage::fromJson)
                .sortedBy { it.createdAt }
        }.getOrElse { emptyList() }
    }

    private fun write(file: AtomicFile, messages: List<LittleSpudMessage>) {
        file.baseFile.parentFile?.mkdirs()
        val stream = file.startWrite()
        try {
            stream.write(messages.toJsonArray { it.toJson() }.toString().toByteArray(Charsets.UTF_8))
            file.finishWrite(stream)
        } catch (error: Throwable) {
            file.failWrite(stream)
            throw error
        }
    }
}

internal object NotificationInbox {
    fun admitting(notification: LittleSpudMessage, inbox: List<LittleSpudMessage>): List<LittleSpudMessage>? {
        val origin = notificationOrigin(notification)
        if (inbox.any {
                it.id == notification.id ||
                    (origin != null && origin == notificationOrigin(it) && it.content == notification.content)
            }) return null
        val retained = (inbox + notification).sortedWith(compareBy({ it.createdAt }, { it.id })).takeLast(80)
        return retained.takeIf { it.any { row -> row.id == notification.id } }
    }

    fun markingRead(inbox: List<LittleSpudMessage>): List<LittleSpudMessage> =
        inbox.map { if (it.notificationUnread) it.copy(notificationUnread = false) else it }

    private fun notificationOrigin(message: LittleSpudMessage): Pair<String, String>? {
        val source = message.notificationSource.orEmpty().trim().lowercase()
        val eventId = message.notificationSourceEventId.orEmpty().trim()
        return if (source.isBlank() || eventId.isBlank()) null else source to eventId
    }
}

class SettingsStore(private val context: Context) {
    private val preferences = context.getSharedPreferences("little-spud-settings", Context.MODE_PRIVATE)

    var userName: String
        get() = preferences.getString("user-name", "").orEmpty()
        set(value) = preferences.edit().putString("user-name", value.trim()).apply()

    var notificationsEnabled: Boolean
        get() = preferences.getBoolean("notifications-enabled", false)
        set(value) = preferences.edit().putBoolean("notifications-enabled", value).apply()

    var ttsEnabled: Boolean
        get() = preferences.getBoolean("tts-enabled", false)
        set(value) = preferences.edit().putBoolean("tts-enabled", value).apply()

    var temperatureUnitPreference: TemperatureUnitPreference
        get() = TemperatureUnitPreference.fromStorage(
            preferences.getString("temperature-unit", "").orEmpty(),
        )
        set(value) = preferences.edit().putString("temperature-unit", value.storageValue).apply()

    fun defaultDeviceName(): String {
        val friendly = runCatching {
            Settings.Global.getString(context.contentResolver, Settings.Global.DEVICE_NAME)
        }.getOrNull().orEmpty().trim()
        if (friendly.isNotBlank()) return friendly
        return listOf(Build.MANUFACTURER, Build.MODEL)
            .filter { it.isNotBlank() }
            .joinToString(" ")
            .trim()
            .ifBlank { "Android device" }
    }
}
