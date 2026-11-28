package com.tatertotterson.littlespud.android.ui

import android.view.TextureView
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectTransformGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Slider
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.CustomAccessibilityAction
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.customActions
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.unit.toSize
import androidx.compose.ui.viewinterop.AndroidView
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.media3.common.AudioAttributes
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.VideoSize
import androidx.media3.exoplayer.ExoPlayer
import com.tatertotterson.littlespud.android.ui.theme.SpudPanel
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import java.util.Locale

internal data class NotificationZoomTransform(val scale: Float = 1f, val offset: Offset = Offset.Zero) {
    fun apply(viewport: Size, aspectRatio: Float?, anchor: Offset, pan: Offset, magnification: Float): NotificationZoomTransform {
        if (viewport.width <= 0f || viewport.height <= 0f) return this
        val nextScale = (scale * magnification).coerceIn(1f, 4f)
        if (nextScale <= 1f) return NotificationZoomTransform()
        val aspect = aspectRatio?.takeIf { it.isFinite() && it > 0f } ?: (viewport.width / viewport.height)
        val width = minOf(viewport.width, viewport.height * aspect)
        val height = minOf(viewport.height, viewport.width / aspect)
        // Use the fitted media rect, not the screen, so the letterboxed axis can pan.
        val maxX = width * (nextScale - 1f) / 2f
        val maxY = height * (nextScale - 1f) / 2f
        val center = Offset(viewport.width / 2f, viewport.height / 2f)
        val focalPoint = anchor - center
        val nextOffset = focalPoint + (offset - focalPoint) * (nextScale / scale) + pan
        return NotificationZoomTransform(
            nextScale,
            Offset(
                if (maxX > 0f) nextOffset.x.coerceIn(-maxX, maxX) else 0f,
                if (maxY > 0f) nextOffset.y.coerceIn(-maxY, maxY) else 0f,
            ),
        )
    }
}

@Composable
internal fun NotificationZoomViewport(
    label: String,
    aspectRatio: Float?,
    content: @Composable (Modifier) -> Unit,
) {
    var transform by remember(aspectRatio) { mutableStateOf(NotificationZoomTransform()) }
    var viewport by remember { mutableStateOf(Size.Zero) }
    BoxWithConstraints(
        modifier = Modifier.fillMaxSize()
            .clipToBounds()
            .onSizeChanged { size ->
                if (viewport != size.toSize()) {
                    viewport = size.toSize()
                    transform = NotificationZoomTransform()
                }
            },
        contentAlignment = Alignment.Center,
    ) {
        val ratio = aspectRatio?.takeIf { it.isFinite() && it > 0f }
            ?: if (maxWidth.value > 0f && maxHeight.value > 0f) maxWidth.value / maxHeight.value else 1f
        val width = minOf(maxWidth, maxHeight * ratio)
        val height = minOf(maxHeight, maxWidth / ratio)
        Box(
            Modifier.size(width, height).graphicsLayer {
                scaleX = transform.scale
                scaleY = transform.scale
                translationX = transform.offset.x
                translationY = transform.offset.y
            },
        ) {
            content(Modifier.fillMaxSize())
        }

        // Receive gestures on a stationary layer above the transformed media
        // so the video TextureView cannot intercept touches.
        Box(
            Modifier.matchParentSize()
                .pointerInput(aspectRatio) {
                    detectTransformGestures { anchor, pan, magnification, _ ->
                        transform = transform.apply(size.toSize(), aspectRatio, anchor, pan, magnification)
                    }
                }
                .semantics {
                    contentDescription = label
                    customActions = listOf(
                        CustomAccessibilityAction("Zoom in") {
                            transform = transform.apply(
                                viewport, aspectRatio, Offset(viewport.width / 2, viewport.height / 2), Offset.Zero, 1.5f,
                            )
                            true
                        },
                        CustomAccessibilityAction("Reset zoom") {
                            transform = NotificationZoomTransform()
                            true
                        },
                    )
                },
        )

        if (transform.scale > 1f) {
            TextButton(
                onClick = { transform = NotificationZoomTransform() },
                modifier = Modifier.align(Alignment.TopEnd).padding(8.dp)
                    .background(Color.Black.copy(alpha = 0.75f), CircleShape),
            ) { Text("Reset zoom", color = Color.White) }
        }
    }
}

@Composable
internal fun ZoomableNotificationVideo(url: String, onFailure: () -> Unit) {
    val context = LocalContext.current.applicationContext
    val owner = LocalLifecycleOwner.current
    val failure by rememberUpdatedState(onFailure)
    val player = remember(context, url, owner) { ExoPlayer.Builder(context).build() }
    var ratio by remember(player) { mutableStateOf<Float?>(null) }
    var playing by remember(player) { mutableStateOf(true) }
    var durationMs by remember(player) { mutableStateOf(0L) }
    var elapsedMs by remember(player) { mutableStateOf(0L) }
    var seekFraction by remember(player) { mutableStateOf<Float?>(null) }

    DisposableEffect(player, owner) {
        val listener = object : Player.Listener {
            override fun onVideoSizeChanged(videoSize: VideoSize) {
                ratio = if (videoSize.width > 0 && videoSize.height > 0) {
                    videoSize.width * videoSize.pixelWidthHeightRatio / videoSize.height
                } else null
            }

            override fun onPlayerError(error: PlaybackException) { failure() }
        }
        val lifecycle = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_PAUSE) player.pause()
        }
        owner.lifecycle.addObserver(lifecycle)
        player.addListener(listener)
        player.setAudioAttributes(AudioAttributes.DEFAULT, /* handleAudioFocus = */ true)
        player.setMediaItem(MediaItem.fromUri(url))
        player.prepare()
        player.play()
        onDispose {
            owner.lifecycle.removeObserver(lifecycle)
            player.removeListener(listener)
            player.release()
        }
    }

    LaunchedEffect(player) {
        while (isActive) {
            val duration = player.duration.coerceAtLeast(0L)
            durationMs = duration
            if (seekFraction == null) elapsedMs = player.currentPosition.coerceIn(0L, duration)
            playing = player.playWhenReady && player.playbackState != Player.STATE_ENDED
            delay(200)
        }
    }

    Column(Modifier.fillMaxSize()) {
        Box(Modifier.weight(1f)) {
            NotificationZoomViewport(label = "Notification video", aspectRatio = ratio) { modifier ->
                // A TextureView transforms with Compose; a VideoView's SurfaceView may not.
                AndroidView(
                    factory = { viewContext -> TextureView(viewContext).also(player::setVideoTextureView) },
                    update = { it.keepScreenOn = playing },
                    modifier = modifier,
                )
            }
        }
        Row(
            Modifier.fillMaxWidth().background(SpudPanel).padding(horizontal = 12.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            IconButton(onClick = {
                if (playing) {
                    player.pause()
                    playing = false
                } else {
                    if (player.playbackState == Player.STATE_ENDED) player.seekToDefaultPosition()
                    player.play()
                    playing = true
                }
            }) {
                Icon(
                    if (playing) Icons.Default.Pause else Icons.Default.PlayArrow,
                    contentDescription = if (playing) "Pause" else "Play",
                    tint = Color.White,
                )
            }
            Slider(
                value = seekFraction ?: if (durationMs > 0) elapsedMs.toFloat() / durationMs else 0f,
                onValueChange = { seekFraction = it },
                onValueChangeFinished = {
                    seekFraction?.let {
                        elapsedMs = (it * durationMs).toLong()
                        player.seekTo(elapsedMs)
                    }
                    seekFraction = null
                },
                enabled = durationMs > 0 && player.isCommandAvailable(Player.COMMAND_SEEK_IN_CURRENT_MEDIA_ITEM),
                modifier = Modifier.weight(1f).semantics { contentDescription = "Video progress" },
            )
            val displayedMs = seekFraction?.let { (it * durationMs).toLong() } ?: elapsedMs
            Text("${notificationVideoTime(displayedMs)} / ${notificationVideoTime(durationMs)}", color = Color.White, fontSize = 11.sp)
        }
    }
}

private fun notificationVideoTime(milliseconds: Long): String {
    val seconds = milliseconds / 1000L
    return String.format(Locale.getDefault(), "%d:%02d", seconds / 60L, seconds % 60L)
}
