package com.tatertotterson.littlespud.android.data

import com.tatertotterson.littlespud.android.model.LittleSpudMessage
import com.tatertotterson.littlespud.android.model.LittleSpudRole
import com.tatertotterson.littlespud.android.ui.LittleSpudUiState
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class NotificationInboxTest {
    @Test fun evictedDeliveryDoesNotChangeAnInboxWithNoUnreadAlerts() {
        val inbox = (1..80).map { notice(it, unread = false) }

        assertNull(NotificationInbox.admitting(notice(0), inbox))
        assertNull(NotificationInbox.admitting(notice(0), inbox))
        assertEquals(0, LittleSpudUiState(notifications = inbox).notificationUnreadCount)
    }

    @Test fun aReadAlertDoesNotBecomeUnreadOnReplay() {
        val notice = notice(1).copy(notificationSource = "awareness_core", notificationSourceEventId = "event-1")
        val inbox = NotificationInbox.markingRead(listOf(notice))

        assertFalse(inbox.single().notificationUnread)
        assertNull(NotificationInbox.admitting(notice, inbox))
        assertNull(NotificationInbox.admitting(notice.copy(id = "retried-delivery"), inbox))
    }

    @Test fun badgeOnlyCountsRetainedUnreadRows() {
        val inbox = listOf(notice(1)) + (2..80).map { notice(it, unread = false) }
        val retained = requireNotNull(NotificationInbox.admitting(notice(81), inbox))

        assertEquals(80, retained.size)
        assertEquals(listOf("81"), retained.filter { it.notificationUnread }.map { it.id })
        assertEquals(1, LittleSpudUiState(notifications = retained).notificationUnreadCount)
        assertEquals(0, LittleSpudUiState(notifications = retained.dropLast(1)).notificationUnreadCount)
    }

    @Test fun readStateSurvivesSerializationAndOldRowsDefaultToRead() {
        val unread = notice(1)
        val encoded = unread.toJson()

        assertTrue(requireNotNull(LittleSpudMessage.fromJson(encoded)).notificationUnread)
        encoded.remove("notificationUnread")
        assertFalse(requireNotNull(LittleSpudMessage.fromJson(encoded)).notificationUnread)
        val read = NotificationInbox.markingRead(listOf(unread)).single()
        assertFalse(requireNotNull(LittleSpudMessage.fromJson(read.toJson())).notificationUnread)
    }

    private fun notice(index: Int, unread: Boolean = true) = LittleSpudMessage(
        id = index.toString(),
        role = LittleSpudRole.ASSISTANT,
        content = "Alert $index",
        createdAt = 1_700_000_000_000L + index,
        kind = "notification",
        notificationUnread = unread,
    )
}
