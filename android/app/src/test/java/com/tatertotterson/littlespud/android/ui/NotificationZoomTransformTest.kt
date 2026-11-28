package com.tatertotterson.littlespud.android.ui

import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import org.junit.Assert.assertEquals
import org.junit.Test

class NotificationZoomTransformTest {
    @Test fun zoomKeepsThePinchPointAnchored() {
        val zoomed = NotificationZoomTransform().apply(
            Size(400f, 400f), 1f, Offset(250f, 180f), Offset(5f, -10f), 2f,
        )

        assertEquals(NotificationZoomTransform(2f, Offset(-45f, 10f)), zoomed)
    }

    @Test fun panningStopsAtTheFittedMediaEdges() {
        val panned = NotificationZoomTransform(scale = 2f).apply(
            Size(400f, 800f), 2f, Offset(200f, 400f), Offset(600f, -700f), 1f,
        )

        assertEquals(NotificationZoomTransform(2f, Offset(200f, -100f)), panned)
    }

    @Test fun aSingleFingerDragMovesALetterboxedClipAfterPinching() {
        val viewport = Size(400f, 800f)
        val anchor = Offset(200f, 400f)
        val zoomed = NotificationZoomTransform().apply(viewport, 2f, anchor, Offset.Zero, 1.5f)
        val dragged = zoomed.apply(viewport, 2f, anchor, Offset(40f, -30f), 1f)

        assertEquals(NotificationZoomTransform(1.5f, Offset(40f, -30f)), dragged)
    }

    @Test fun zoomIsCappedAndReturningToFitClearsTheOffset() {
        val viewport = Size(400f, 400f)
        val anchor = Offset(200f, 200f)
        val zoomed = NotificationZoomTransform().apply(viewport, 1f, anchor, Offset(500f, 0f), 8f)

        assertEquals(NotificationZoomTransform(4f, Offset(500f, 0f)), zoomed)
        assertEquals(NotificationZoomTransform(), zoomed.apply(viewport, 1f, anchor, Offset.Zero, 0.2f))
    }
}
