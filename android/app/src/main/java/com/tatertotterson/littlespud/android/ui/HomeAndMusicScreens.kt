@file:OptIn(
    androidx.compose.material3.ExperimentalMaterial3Api::class,
    androidx.compose.foundation.layout.ExperimentalLayoutApi::class,
)

package com.tatertotterson.littlespud.android.ui

import android.graphics.BitmapFactory
import android.net.Uri
import android.os.SystemClock
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.automirrored.filled.DirectionsWalk
import androidx.compose.material.icons.automirrored.filled.Subject
import androidx.compose.material.icons.automirrored.filled.VolumeUp
import androidx.compose.material.icons.filled.AcUnit
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Bathtub
import androidx.compose.material.icons.filled.Bed
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.ChevronLeft
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.Computer
import androidx.compose.material.icons.filled.ElectricBolt
import androidx.compose.material.icons.filled.FastForward
import androidx.compose.material.icons.filled.Garage
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Lightbulb
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material.icons.filled.KeyboardArrowUp
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.Palette
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Restaurant
import androidx.compose.material.icons.filled.RadioButtonUnchecked
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.SkipNext
import androidx.compose.material.icons.filled.SkipPrevious
import androidx.compose.material.icons.filled.Speaker
import androidx.compose.material.icons.filled.Stop
import androidx.compose.material.icons.filled.Thermostat
import androidx.compose.material.icons.filled.ToggleOn
import androidx.compose.material.icons.filled.WbSunny
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material.icons.outlined.Warning
import androidx.compose.material.icons.filled.Weekend
import androidx.compose.material3.Button
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Slider
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.produceState
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalLocale
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.stateDescription
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.repeatOnLifecycle
import coil3.compose.AsyncImage
import coil3.request.ImageRequest
import com.tatertotterson.littlespud.android.model.HomeBrief
import com.tatertotterson.littlespud.android.model.HomeCategory
import com.tatertotterson.littlespud.android.model.HomeLightColor
import com.tatertotterson.littlespud.android.model.HomeRoom
import com.tatertotterson.littlespud.android.model.MusicRecommendation
import com.tatertotterson.littlespud.android.model.MusicTrack
import com.tatertotterson.littlespud.android.model.TemperatureUnitPreference
import com.tatertotterson.littlespud.android.ui.theme.SpudDanger
import com.tatertotterson.littlespud.android.ui.theme.LocalTaterTheme
import com.tatertotterson.littlespud.android.ui.theme.SpudGreen
import com.tatertotterson.littlespud.android.ui.theme.SpudMuted
import com.tatertotterson.littlespud.android.ui.theme.SpudOrange
import com.tatertotterson.littlespud.android.ui.theme.SpudOrangeLight
import com.tatertotterson.littlespud.android.ui.theme.SpudBackground
import com.tatertotterson.littlespud.android.ui.theme.SpudPanel
import com.tatertotterson.littlespud.android.ui.theme.SpudPanelRaised
import kotlinx.coroutines.delay
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.isActive
import kotlinx.coroutines.withContext
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import kotlin.math.roundToInt

@Composable
fun HomeScreen(state: LittleSpudUiState, model: LittleSpudViewModel) {
    var selectedRoomId by remember { mutableStateOf<String?>(null) }
    var selectedOverview by remember { mutableStateOf<HomeOverviewStat?>(null) }
    val lifecycle = LocalLifecycleOwner.current.lifecycle
    val isDemo = state.session?.isDemo == true
    LaunchedEffect(lifecycle, isDemo) {
        if (!isDemo) lifecycle.repeatOnLifecycle(Lifecycle.State.RESUMED) {
            while (isActive) {
                delay(30_000)
                model.refreshHomeWhileVisible()
            }
        }
    }
    val selectedRoom = state.home.rooms.firstOrNull { it.id == selectedRoomId }
    if (selectedRoom != null) {
        ModalBottomSheet(
            onDismissRequest = { selectedRoomId = null },
            containerColor = SpudBackground,
        ) {
            RoomDetailScreen(selectedRoom, state, model, onBack = { selectedRoomId = null })
        }
    }
    selectedOverview?.let { stat ->
        HomeOverviewDetailsSheet(
            stat = stat,
            rooms = state.home.rooms,
            state = state,
            model = model,
            onDismiss = { selectedOverview = null },
        )
    }
    val overviewStats = homeOverviewStats(state.home.rooms, state.temperatureUnitPreference)
        .sortedBy(::homeOverviewPriority)
    val alert = overviewStats.firstOrNull { it.id in setOf("leak", "doors", "locks") }
    val metrics = overviewStats.filterNot { it.id == alert?.id }
    LazyColumn(
        Modifier.fillMaxSize(),
        contentPadding = PaddingValues(start = 14.dp, end = 14.dp, bottom = 14.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        item {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                val locale = LocalLocale.current.platformLocale
                val format = android.text.format.DateFormat.getBestDateTimePattern(locale, "EEEEMMMMd")
                Text(
                    SimpleDateFormat(format, locale).format(Date()),
                    Modifier.weight(1f),
                    color = SpudMuted,
                    style = MaterialTheme.typography.bodySmall,
                )
                if (isDemo) Text("Sample data", color = SpudMuted, style = MaterialTheme.typography.bodySmall)
                IconButton(onClick = { model.refreshHome(force = true) }) {
                    if (state.homeLoading) CircularProgressIndicator(Modifier.size(22.dp), strokeWidth = 2.dp)
                    else Icon(Icons.Default.Refresh, "Refresh home", tint = SpudMuted, modifier = Modifier.size(19.dp))
                }
            }
        }
        if (state.homeError.isNotBlank()) item { FeatureError(state.homeError) }
        if (alert != null) item(key = "attention") {
            HomeAttentionBanner(alert) {
                val roomId = alert.contributors.map { it.roomId }.distinct().singleOrNull()
                if (roomId == null) selectedOverview = alert else selectedRoomId = roomId
            }
        }
        state.home.brief?.let { brief -> item(key = "brief") { HomeBriefCard(brief) } }
        if (state.home.rooms.isEmpty() && !state.homeLoading) item {
            EmptyFeature("No rooms available", "Pair with a Tater that has Home controls configured.")
        }
        if (metrics.isNotEmpty()) item(key = "live") {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Text("LIVE FROM YOUR TATER", style = MaterialTheme.typography.labelSmall, color = SpudOrangeLight, fontWeight = FontWeight.SemiBold, letterSpacing = 0.9.sp)
                    Spacer(Modifier.weight(1f))
                    Text(homeUpdateAge(state.home.readingsUpdatedAt), style = MaterialTheme.typography.labelSmall, color = SpudMuted)
                }
                HomeOverviewCard(metrics, onSelect = { selectedOverview = it })
            }
        }
        if (state.home.rooms.isNotEmpty()) item {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text("Rooms", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Medium)
                Spacer(Modifier.weight(1f))
                Text("${state.home.rooms.size} room${if (state.home.rooms.size == 1) "" else "s"}", color = SpudMuted, style = MaterialTheme.typography.bodySmall)
            }
        }
        if (state.home.rooms.isNotEmpty()) item {
            Card(
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(14.dp),
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
                colors = CardDefaults.cardColors(containerColor = SpudPanel),
            ) {
                Column {
                    state.home.rooms.forEachIndexed { index, room ->
                        HomeRoomLedgerRow(room, state.temperatureUnitPreference) { selectedRoomId = room.id }
                        if (index < state.home.rooms.lastIndex) HorizontalDivider(color = MaterialTheme.colorScheme.outline)
                    }
                }
            }
        }
    }
}

@Composable
private fun HomeRoomLedgerRow(
    room: HomeRoom,
    temperaturePreference: TemperatureUnitPreference,
    onClick: () -> Unit,
) {
    val displaySummary = homeRoomDisplaySummary(room, temperaturePreference)
    val temperatureCategory = room.categories.firstOrNull {
        it.id in setOf("temperature", "climate") && it.currentTemperature != null
    }
    val temperature = temperatureCategory?.currentTemperature?.let { current ->
        val targetUnit = temperaturePreference.resolvedUnit(temperatureCategory.temperatureUnit)
        "${formatTemperature(homeConvertTemperature(current, temperatureCategory.temperatureUnit, targetUnit))}°$targetUnit"
    }
    Row(
        Modifier.fillMaxWidth().heightIn(min = 67.dp).clickable(onClick = onClick).padding(horizontal = 12.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        Box(Modifier.size(38.dp).background(SpudPanelRaised, RoundedCornerShape(10.dp)), contentAlignment = Alignment.Center) {
            Icon(roomIcon(room), null, tint = SpudOrange, modifier = Modifier.size(17.dp))
        }
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
            Text(room.name, style = MaterialTheme.typography.bodyMedium, fontWeight = FontWeight.Medium, maxLines = 1)
            Text(displaySummary.take(2).joinToString(" · ").ifBlank { "Connected devices ready" }, color = SpudMuted, style = MaterialTheme.typography.labelSmall, maxLines = 1, overflow = TextOverflow.Ellipsis)
        }
        Column(horizontalAlignment = Alignment.End, verticalArrangement = Arrangement.spacedBy(2.dp)) {
            temperature?.let { Text(it, color = SpudOrange, style = MaterialTheme.typography.bodyMedium, fontWeight = FontWeight.Medium) }
            Text("${room.deviceCount} device${if (room.deviceCount == 1) "" else "s"}", color = SpudMuted, style = MaterialTheme.typography.labelSmall)
        }
        Icon(Icons.Default.ChevronRight, "Open ${room.name}", tint = SpudMuted, modifier = Modifier.size(17.dp))
    }
}

private data class HomeOverviewContributor(
    val id: String,
    val roomId: String,
    val roomName: String,
    val sourceName: String,
    val value: String,
    val categoryId: String? = null,
)

private data class HomeOverviewStat(
    val id: String,
    val value: String,
    val label: String,
    val icon: ImageVector,
    val color: Color,
    val contributors: List<HomeOverviewContributor>,
)

@Composable
private fun HomeAttentionBanner(alert: HomeOverviewStat, onClick: () -> Unit) {
    val singularGarage = alert.id == "doors" && alert.value == "1" &&
        alert.contributors.firstOrNull()?.categoryId == "garage_door"
    val title = when {
        alert.id == "leak" -> "Leak detected"
        singularGarage -> "Garage door is open"
        else -> "${alert.value} ${alert.label}"
    }
    val description = when (alert.contributors.size) {
        0 -> "View details"
        1 -> alert.contributors.first().roomName
        else -> "${alert.contributors.size} groups · See details"
    }
    Card(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(11.dp),
        border = BorderStroke(1.dp, SpudDanger.copy(alpha = 0.32f)),
        colors = CardDefaults.cardColors(containerColor = SpudDanger.copy(alpha = 0.08f)),
    ) {
        Row(
            Modifier.fillMaxWidth().heightIn(min = 50.dp).padding(horizontal = 11.dp, vertical = 7.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Icon(Icons.Outlined.Warning, null, tint = SpudDanger, modifier = Modifier.size(18.dp))
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                Text(title, style = MaterialTheme.typography.bodyMedium, fontWeight = FontWeight.SemiBold)
                Text(description, color = SpudMuted, style = MaterialTheme.typography.labelSmall)
            }
            Icon(Icons.Default.ChevronRight, null, tint = SpudMuted, modifier = Modifier.size(17.dp))
        }
    }
}

private fun homeUpdateAge(timestamp: Long): String {
    val minutes = (System.currentTimeMillis() - timestamp).coerceAtLeast(0L) / 60_000
    return when {
        timestamp <= 0 -> "Update time unavailable"
        minutes < 1 -> "Just now"
        minutes < 60 -> "$minutes min ago"
        minutes < 1_440 -> "${minutes / 60} hr ago"
        minutes < 2_880 -> "1 day ago"
        else -> "${minutes / 1_440} days ago"
    }
}

@Composable
private fun HomeBriefCard(brief: HomeBrief) {
    var expanded by rememberSaveable { mutableStateOf(false) }
    val greeting = when (Calendar.getInstance().get(Calendar.HOUR_OF_DAY)) {
        in 0..11 -> "Good morning."
        in 12..17 -> "Good afternoon."
        else -> "Good evening."
    }
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(14.dp),
        border = BorderStroke(1.dp, SpudOrange.copy(alpha = 0.25f)),
        colors = CardDefaults.cardColors(containerColor = SpudOrange.copy(alpha = 0.075f)),
    ) {
        Column(
            Modifier.padding(start = 13.dp, end = 13.dp, top = 13.dp, bottom = if (brief.sections.isEmpty() || expanded) 13.dp else 2.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Default.AutoAwesome, null, tint = SpudOrangeLight, modifier = Modifier.size(14.dp))
                Spacer(Modifier.width(6.dp))
                Text("HOME BRIEF", style = MaterialTheme.typography.labelSmall, color = SpudOrangeLight, fontWeight = FontWeight.SemiBold, letterSpacing = 0.9.sp)
                Spacer(Modifier.weight(1f))
                brief.updatedAt?.takeIf { it > 0 }?.let {
                    val age = homeUpdateAge(it)
                    Text("Generated ${if (age == "Just now") "just now" else age}", color = SpudMuted, style = MaterialTheme.typography.labelSmall)
                }
            }
            Text(greeting, style = MaterialTheme.typography.headlineSmall, fontSize = 29.sp)
            Text(brief.text, style = MaterialTheme.typography.bodyMedium)
            if (brief.sections.isNotEmpty()) {
                HorizontalDivider(color = MaterialTheme.colorScheme.outline)
                Row(
                    Modifier.fillMaxWidth().heightIn(min = 44.dp).clip(RoundedCornerShape(6.dp))
                        .clickable { expanded = !expanded }
                        .semantics { stateDescription = if (expanded) "Expanded" else "Collapsed" },
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    Icon(Icons.AutoMirrored.Filled.Subject, null, tint = SpudOrangeLight, modifier = Modifier.size(16.dp))
                    Text(brief.sections.joinToString(" & ") { it.title }, Modifier.weight(1f), style = MaterialTheme.typography.bodySmall)
                    Icon(if (expanded) Icons.Default.KeyboardArrowUp else Icons.Default.KeyboardArrowDown, null, tint = SpudMuted, modifier = Modifier.size(18.dp))
                }
                if (expanded) brief.sections.forEach { section ->
                    Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        Text(section.title, style = MaterialTheme.typography.bodySmall, fontWeight = FontWeight.SemiBold)
                        Text(section.text, style = MaterialTheme.typography.bodySmall, color = SpudMuted)
                    }
                }
            }
        }
    }
}

@Composable
private fun HomeOverviewCard(stats: List<HomeOverviewStat>, onSelect: (HomeOverviewStat) -> Unit) {
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        stats.chunked(2).forEach { rowStats ->
            Row(Modifier.fillMaxWidth().height(IntrinsicSize.Min), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                rowStats.forEach { stat ->
                    HomeOverviewMetric(stat = stat, onSelect = { onSelect(stat) }, modifier = Modifier.weight(1f).fillMaxHeight())
                }
                if (rowStats.size == 1) Spacer(Modifier.weight(1f))
            }
        }
    }
}

@Composable
private fun HomeOverviewMetric(
    stat: HomeOverviewStat,
    onSelect: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val label = when (stat.id) {
        "temperature" -> "Avg. temperature"
        "humidity" -> "Avg. humidity"
        "lights" -> "Lights"
        "fans" -> stat.contributors.singleOrNull()?.let { "Fans · ${it.roomName}" } ?: "Fans"
        else -> stat.label
    }
    val value = if (stat.id == "lights" || stat.id == "fans") "${stat.value} on" else stat.value
    Card(
        onClick = onSelect,
        modifier = modifier,
        shape = RoundedCornerShape(12.dp),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
        colors = CardDefaults.cardColors(containerColor = SpudPanel),
    ) {
        Row(
            Modifier.fillMaxWidth().heightIn(min = 53.dp).padding(horizontal = 9.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            Icon(stat.icon, null, tint = SpudOrangeLight, modifier = Modifier.size(19.dp))
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(1.dp)) {
                Text(value, style = MaterialTheme.typography.bodyLarge, fontWeight = FontWeight.SemiBold, maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text(label, style = MaterialTheme.typography.labelSmall, color = SpudMuted, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
        }
    }
}

private fun homeOverviewPriority(stat: HomeOverviewStat): Int = when {
    stat.id == "leak" -> 0
    stat.id == "doors" -> 1
    stat.id == "locks" -> 2
    stat.id.startsWith("temperature") -> 3
    stat.id == "humidity" -> 4
    stat.id == "lights" -> 5
    stat.id == "fans" -> 6
    stat.id == "motion" -> 7
    else -> 8
}

@Composable
private fun HomeOverviewDetailsSheet(
    stat: HomeOverviewStat,
    rooms: List<HomeRoom>,
    state: LittleSpudUiState,
    model: LittleSpudViewModel,
    onDismiss: () -> Unit,
) {
    val liveLightsOn = if (stat.id == "lights") {
        stat.contributors.sumOf { contributor ->
            rooms.firstOrNull { it.id == contributor.roomId }
                ?.categories
                ?.firstOrNull { it.id == contributor.categoryId }
                ?.let(::homePoweredOnCount)
                ?: 0
        }
    } else 0
    val displayValue = if (stat.id == "lights") liveLightsOn.toString() else stat.value
    val displayLabel = if (stat.id == "lights") {
        if (liveLightsOn == 1) "light on" else "lights on"
    } else stat.label
    val thermostats = if (stat.id == "temperature") {
        rooms.flatMap { room ->
            room.categories
                .filter { it.id == "climate" && it.controlType == "thermostat" && !it.readOnly }
                .map { room to it }
        }
    } else emptyList()

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        containerColor = SpudPanel,
        dragHandle = null,
    ) {
        LazyColumn(
            Modifier
                .fillMaxWidth()
                .navigationBarsPadding(),
            contentPadding = PaddingValues(start = 15.dp, top = 15.dp, end = 15.dp, bottom = 26.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            item {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Text(displayLabel.replaceFirstChar { it.uppercase() }, fontSize = 15.sp, modifier = Modifier.weight(1f))
                    IconButton(onClick = onDismiss, modifier = Modifier.size(38.dp).background(SpudPanelRaised, RoundedCornerShape(10.dp))) { Icon(Icons.Default.Close, "Close home details", Modifier.size(18.dp), tint = SpudMuted) }
                }
            }
            item {
                Row(
                    Modifier.fillMaxWidth().background(SpudPanelRaised, RoundedCornerShape(12.dp)).padding(12.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(13.dp),
                ) {
                    Box(
                        Modifier
                            .size(46.dp)
                            .background(stat.color.copy(alpha = 0.14f), RoundedCornerShape(13.dp)),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(stat.icon, null, tint = SpudOrangeLight, modifier = Modifier.size(20.dp))
                    }
                    Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        Text(displayValue, fontSize = 16.sp, fontWeight = FontWeight.Medium)
                        Text(displayLabel.replaceFirstChar { it.uppercase() }, color = SpudMuted, fontSize = 10.sp)
                    }
                }
            }
            if (thermostats.isNotEmpty()) {
                item {
                    Text(
                        if (thermostats.size == 1) "THERMOSTAT" else "THERMOSTATS",
                        style = MaterialTheme.typography.labelSmall,
                        color = SpudMuted,
                        fontWeight = FontWeight.Bold,
                    )
                }
                thermostats.forEach { (room, category) ->
                    if (thermostats.size > 1) {
                        item(key = "thermostat-room-${room.id}") {
                            Text(room.name, style = MaterialTheme.typography.labelMedium, color = SpudMuted, fontWeight = FontWeight.SemiBold)
                        }
                    }
                    item(key = "thermostat-${room.id}-${category.id}") {
                        HomeControlCard(
                            roomId = room.id,
                            category = category,
                            busy = "${room.id}|${category.id}" in state.homeControlsInFlight,
                            temperaturePreference = state.temperatureUnitPreference,
                            model = model,
                        )
                    }
                }
            }
            item {
                Text(
                    "${stat.contributors.size} CONTRIBUTING ROOM${if (stat.contributors.size == 1) "" else "S"}",
                    style = MaterialTheme.typography.labelSmall,
                    color = SpudMuted,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.padding(top = if (thermostats.isEmpty()) 2.dp else 8.dp),
                )
            }
            items(stat.contributors, key = { it.id }) { contributor ->
                if (stat.id == "lights") {
                    HomeOverviewLightRow(contributor, rooms, state, model)
                } else {
                    HomeOverviewContributorRow(contributor, stat.color)
                }
            }
            item {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    TextButton(onClick = onDismiss) { Text("Done") }
                }
            }
        }
    }
}

@Composable
private fun HomeOverviewLightRow(
    contributor: HomeOverviewContributor,
    rooms: List<HomeRoom>,
    state: LittleSpudUiState,
    model: LittleSpudViewModel,
) {
    val category = rooms.firstOrNull { it.id == contributor.roomId }
        ?.categories
        ?.firstOrNull { it.id == contributor.categoryId }
    if (category == null) {
        HomeOverviewContributorRow(contributor, SpudOrange)
        return
    }
    val onCount = homePoweredOnCount(category)
    val anyOn = onCount > 0
    val action = if (anyOn) "turn_off" else "turn_on"
    val busy = "${contributor.roomId}|${category.id}" in state.homeControlsInFlight
    val supportsBrightness = category.supportsBrightness && category.supports("set_brightness")
    var brightness by remember(category.brightness) {
        mutableFloatStateOf((category.brightness ?: 50.0).toFloat().coerceIn(1f, 100f))
    }

    Card(
        colors = CardDefaults.cardColors(containerColor = SpudPanelRaised),
        shape = RoundedCornerShape(14.dp),
        border = BorderStroke(
            1.dp,
            if (anyOn) SpudOrange.copy(alpha = 0.35f) else MaterialTheme.colorScheme.outline,
        ),
        modifier = Modifier.fillMaxWidth(),
    ) {
        Column(Modifier.padding(13.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(
                Modifier
                    .fillMaxWidth()
                    .clickable(enabled = !busy && category.supports(action)) {
                        model.toggleHomePower(contributor.roomId, category)
                    },
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                    Text(contributor.roomName, fontWeight = FontWeight.SemiBold)
                    Text(contributor.sourceName, style = MaterialTheme.typography.bodySmall, color = SpudMuted)
                }
                Column(horizontalAlignment = Alignment.End, verticalArrangement = Arrangement.spacedBy(3.dp)) {
                    Text(
                        if (onCount == 0) "All off" else "$onCount of ${maxOf(onCount, category.count)} on",
                        color = if (anyOn) SpudOrange else SpudMuted,
                        fontWeight = FontWeight.SemiBold,
                    )
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                        if (busy) CircularProgressIndicator(Modifier.size(13.dp), strokeWidth = 2.dp)
                        else Icon(Icons.Default.ElectricBolt, null, modifier = Modifier.size(13.dp))
                        Text(if (anyOn) "Tap off" else "Tap on", style = MaterialTheme.typography.labelSmall)
                    }
                }
            }
            if (supportsBrightness) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Icon(Icons.Default.Lightbulb, null, tint = SpudMuted, modifier = Modifier.size(15.dp))
                    Slider(
                        value = brightness,
                        onValueChange = { brightness = it },
                        onValueChangeFinished = {
                            model.performHomeAction(
                                contributor.roomId,
                                category,
                                "set_brightness",
                                value = brightness.toDouble(),
                            )
                        },
                        valueRange = 1f..100f,
                        enabled = !busy,
                        modifier = Modifier.weight(1f),
                    )
                    Text("${brightness.toInt()}%", style = MaterialTheme.typography.labelSmall, color = SpudMuted)
                }
            }
            HomeLightAppearanceControls(contributor.roomId, category, busy, model)
        }
    }
}

@Composable
private fun HomeOverviewContributorRow(contributor: HomeOverviewContributor, color: Color) {
    Card(
        colors = CardDefaults.cardColors(containerColor = SpudPanelRaised),
        shape = RoundedCornerShape(14.dp),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
        modifier = Modifier.fillMaxWidth(),
    ) {
        Row(Modifier.padding(13.dp), verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                Text(contributor.roomName, fontWeight = FontWeight.SemiBold)
                Text(contributor.sourceName, style = MaterialTheme.typography.bodySmall, color = SpudMuted)
            }
            Text(contributor.value, color = color, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
private fun homeOverviewStats(
    rooms: List<HomeRoom>,
    temperaturePreference: TemperatureUnitPreference,
): List<HomeOverviewStat> {
    val stats = mutableListOf<HomeOverviewStat>()
    val lightContributors = mutableListOf<HomeOverviewContributor>()
    val fanContributors = mutableListOf<HomeOverviewContributor>()
    val doorContributors = mutableListOf<HomeOverviewContributor>()
    val lockContributors = mutableListOf<HomeOverviewContributor>()
    val leakContributors = mutableListOf<HomeOverviewContributor>()
    val motionContributors = mutableListOf<HomeOverviewContributor>()
    val temperatureContributors = mutableListOf<HomeOverviewContributor>()
    val humidityContributors = mutableListOf<HomeOverviewContributor>()
    val temperatures = mutableListOf<Pair<Double, String>>()
    val humidities = mutableListOf<Double>()
    var lightsOn = 0
    var fansOn = 0
    var doorsOpen = 0
    var unlocked = 0

    rooms.forEach { room ->
        room.categories.forEach { category ->
            when (category.id) {
                "light" -> {
                    val count = homePoweredOnCount(category)
                    lightsOn += count
                    val value = if (count == 0) "All off" else "$count of ${maxOf(count, category.count)} on"
                    lightContributors += HomeOverviewContributor(
                        "lights-${room.id}", room.id, room.name,
                        homeCategorySourceName(category, "light"), value, category.id,
                    )
                }
                "fan" -> {
                    val count = homePoweredOnCount(category)
                    fansOn += count
                    if (count > 0) fanContributors += HomeOverviewContributor(
                        "fans-${room.id}", room.id, room.name,
                        homeCategorySourceName(category, "fan"), "$count of ${maxOf(count, category.count)} on",
                    )
                }
                "garage_door", "entry_sensor" -> {
                    val count = homeOpenCount(category)
                    doorsOpen += count
                    if (count > 0) doorContributors += HomeOverviewContributor(
                        "doors-${room.id}-${category.id}", room.id, room.name,
                        homeCategorySourceName(category, if (category.id == "garage_door") "garage door" else "door/window sensor"),
                        "$count open",
                        categoryId = category.id,
                    )
                }
                "lock" -> {
                    val count = when (category.state) {
                        "unlocked" -> maxOf(1, category.count)
                        "mixed" -> maxOf(1, homeFirstNumber(category.summary)?.toInt() ?: 1)
                        else -> 0
                    }
                    unlocked += count
                    if (count > 0) lockContributors += HomeOverviewContributor(
                        "locks-${room.id}", room.id, room.name,
                        homeCategorySourceName(category, "lock"), "$count unlocked",
                    )
                }
                "leak" -> {
                    val active = category.summary.contains("leak detected", ignoreCase = true) || category.state in setOf("wet", "active")
                    if (active) leakContributors += HomeOverviewContributor(
                        "leak-${room.id}", room.id, room.name,
                        homeCategorySourceName(category, "leak sensor"), "Alert",
                    )
                }
                "motion" -> if (category.summary.contains("motion detected", ignoreCase = true)) {
                    motionContributors += HomeOverviewContributor(
                        "motion-${room.id}", room.id, room.name,
                        homeCategorySourceName(category, "motion sensor"), "Active",
                    )
                }
            }
        }

        val temperature = room.categories.firstOrNull { it.id == "temperature" && it.currentTemperature != null }
            ?: room.categories.firstOrNull { it.id == "climate" && it.currentTemperature != null }
        temperature?.currentTemperature?.let { value ->
            val unit = temperature.temperatureUnit.uppercase().takeIf { it == "C" } ?: "F"
            temperatures += value to unit
            temperatureContributors += HomeOverviewContributor(
                "temperature-${room.id}", room.id, room.name,
                if (temperature.id == "climate") "Thermostat" else homeMeasurementSourceName(temperature, "temperature"),
                "${formatTemperature(value)}°$unit", temperature.id,
            )
        }

        room.categories.firstOrNull { it.id == "humidity" }?.let { humidity ->
            homeFirstNumber(humidity.summary)?.let { value ->
                humidities += value
                humidityContributors += HomeOverviewContributor(
                    "humidity-${room.id}", room.id, room.name,
                    homeMeasurementSourceName(humidity, "humidity"), "${value.roundToInt()}%", humidity.id,
                )
            }
        }
    }

    if (leakContributors.isNotEmpty()) stats += HomeOverviewStat("leak", "Alert", "leak detected", Icons.Default.WaterDrop, SpudDanger, leakContributors)
    if (doorsOpen > 0) stats += HomeOverviewStat("doors", doorsOpen.toString(), if (doorsOpen == 1) "door open" else "doors open", Icons.Default.Garage, SpudDanger, doorContributors)
    if (unlocked > 0) stats += HomeOverviewStat("locks", unlocked.toString(), if (unlocked == 1) "door unlocked" else "doors unlocked", Icons.Default.Lock, SpudDanger, lockContributors)
    if (lightsOn > 0) stats += HomeOverviewStat("lights", lightsOn.toString(), if (lightsOn == 1) "light on" else "lights on", Icons.Default.Lightbulb, SpudOrange, lightContributors)
    if (fansOn > 0) stats += HomeOverviewStat("fans", fansOn.toString(), if (fansOn == 1) "fan on" else "fans on", Icons.Default.AcUnit, SpudOrange, fanContributors)
    if (motionContributors.isNotEmpty()) stats += HomeOverviewStat("motion", "Active", "motion detected", Icons.AutoMirrored.Filled.DirectionsWalk, SpudOrange, motionContributors)
    if (temperatures.isNotEmpty()) {
        val automaticUnit = rooms.asSequence()
            .flatMap { it.categories.asSequence() }
            .firstOrNull { it.id == "climate" && it.currentTemperature != null }
            ?.temperatureUnit
            ?: temperatures.first().second
        val targetUnit = temperaturePreference.resolvedUnit(automaticUnit)
        val converted = temperatures.map { (value, unit) -> homeConvertTemperature(value, unit, targetUnit) }
        val average = converted.average()
        val convertedContributors = temperatureContributors.mapIndexed { index, contributor ->
            contributor.copy(value = "${formatTemperature(converted[index])}°$targetUnit")
        }
        stats += HomeOverviewStat(
            "temperature", "${formatTemperature(average)}°$targetUnit", "average temperature",
            Icons.Default.Thermostat, SpudGreen, convertedContributors,
        )
    }
    if (humidities.isNotEmpty()) {
        stats += HomeOverviewStat(
            "humidity", "${humidities.average().roundToInt()}%", "average humidity",
            Icons.Default.WaterDrop, SpudGreen, humidityContributors,
        )
    }
    return stats
}

private fun homeRoomDisplaySummary(
    room: HomeRoom,
    temperaturePreference: TemperatureUnitPreference,
): List<String> {
    val temperatureCategories = room.categories.filter {
        it.id in setOf("temperature", "climate") && it.currentTemperature != null
    }
    return room.summary.map { line ->
        val category = temperatureCategories.firstOrNull { candidate ->
            line.startsWith("${candidate.name}:", ignoreCase = true) ||
                line.trim().equals(candidate.summary.trim(), ignoreCase = true) ||
                (temperatureCategories.size == 1 && Regex("°\\s*[FC]", RegexOption.IGNORE_CASE).containsMatchIn(line))
        } ?: return@map line
        val current = category.currentTemperature ?: return@map line
        val targetUnit = temperaturePreference.resolvedUnit(category.temperatureUnit)
        val converted = homeConvertTemperature(current, category.temperatureUnit, targetUnit)
        val mode = category.hvacMode
            .replace('_', ' ')
            .replaceFirstChar { it.uppercase() }
            .takeIf { category.id == "climate" && it.isNotBlank() }
        val value = listOfNotNull("${formatTemperature(converted)}°$targetUnit", mode).joinToString(" · ")
        if (line.startsWith("${category.name}:", ignoreCase = true)) "${category.name}: $value" else value
    }
}

private fun homeCategoryDisplaySummary(
    category: HomeCategory,
    temperaturePreference: TemperatureUnitPreference,
): String {
    val current = category.currentTemperature
    if (current == null || (category.id !in setOf("temperature", "climate") && category.controlType != "thermostat")) {
        return category.summary
    }
    val targetUnit = temperaturePreference.resolvedUnit(category.temperatureUnit)
    val converted = homeConvertTemperature(current, category.temperatureUnit, targetUnit)
    val mode = category.hvacMode
        .replace('_', ' ')
        .replaceFirstChar { it.uppercase() }
        .takeIf { category.controlType == "thermostat" && it.isNotBlank() }
    return listOfNotNull("${formatTemperature(converted)}°$targetUnit", mode).joinToString(" · ")
}

private fun homeFirstNumber(text: String): Double? =
    Regex("-?\\d+(?:\\.\\d+)?").find(text)?.value?.toDoubleOrNull()

private fun homePoweredOnCount(category: HomeCategory): Int = when {
    category.onCount != null -> maxOf(0, category.onCount)
    category.state == "on" -> maxOf(1, category.count)
    category.state == "mixed" -> maxOf(1, homeFirstNumber(category.summary)?.toInt() ?: 1)
    else -> 0
}

private fun homeOpenCount(category: HomeCategory): Int = when {
    category.openCount != null -> maxOf(0, category.openCount)
    category.state in setOf("open", "opening") -> maxOf(1, category.count)
    category.summary.contains("open", ignoreCase = true) && !category.summary.contains("closed", ignoreCase = true) ->
        maxOf(1, homeFirstNumber(category.summary)?.toInt() ?: 1)
    else -> 0
}

private fun homeCategorySourceName(category: HomeCategory, singular: String): String {
    val count = maxOf(1, category.count)
    return "$count $singular${if (count == 1) "" else "s"}"
}

private fun homeMeasurementSourceName(category: HomeCategory, measurement: String): String {
    val count = maxOf(1, category.count)
    return "$count $measurement sensor${if (count == 1) "" else "s"}${if (count > 1) " · room average" else ""}"
}

private fun homeConvertTemperature(value: Double, sourceUnit: String, targetUnit: String): Double {
    if (sourceUnit.uppercase() == targetUnit.uppercase()) return value
    return if (targetUnit.uppercase() == "C") (value - 32) * 5 / 9 else value * 9 / 5 + 32
}

@Composable
private fun RoomDetailScreen(room: HomeRoom, state: LittleSpudUiState, model: LittleSpudViewModel, onBack: () -> Unit) {
    LazyColumn(
        Modifier.fillMaxSize(),
        contentPadding = PaddingValues(14.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        item {
            Row(verticalAlignment = Alignment.CenterVertically) {
                IconButton(onClick = onBack) { Icon(Icons.Default.ChevronLeft, "Back") }
                Column(verticalArrangement = Arrangement.spacedBy(3.dp)) {
                    Text("ROOM CONTROLS", color = SpudOrange, style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.Bold, letterSpacing = 1.1.sp)
                    Text(room.name, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Medium)
                    Text("${room.controls.size} controls · ${room.sensors.size} sensors", color = SpudMuted)
                }
            }
        }
        if (state.homeError.isNotBlank()) item { FeatureError(state.homeError) }
        room.controls.forEach { category ->
            item(key = "control-${category.id}") {
                HomeControlCard(
                    room.id,
                    category,
                    "${room.id}|${category.id}" in state.homeControlsInFlight,
                    state.temperatureUnitPreference,
                    model,
                )
            }
        }
        room.cameras?.cameraPreviews.orEmpty().forEach { camera ->
            item(key = "camera-${camera.id}") {
                CameraCard(room.id, camera.id, camera.label, state, model)
            }
        }
        if (room.sensors.isNotEmpty()) item {
            Text("Sensors", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 8.dp))
        }
        items(room.sensors, key = { "sensor-${it.id}" }) { sensor ->
            Card(
                colors = CardDefaults.cardColors(containerColor = SpudPanel),
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
                shape = RoundedCornerShape(14.dp),
                modifier = Modifier.fillMaxWidth(),
            ) {
                Row(Modifier.padding(15.dp), verticalAlignment = Alignment.CenterVertically) {
                    Icon(categoryIcon(sensor.id), null, tint = SpudGreen)
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Text(sensor.name, fontWeight = FontWeight.SemiBold)
                        Text(homeCategoryDisplaySummary(sensor, state.temperatureUnitPreference), color = SpudMuted)
                    }
                }
            }
        }
        item { Spacer(Modifier.height(12.dp)) }
    }
}

@Composable
private fun HomeControlCard(
    roomId: String,
    category: HomeCategory,
    busy: Boolean,
    temperaturePreference: TemperatureUnitPreference,
    model: LittleSpudViewModel,
) {
    var brightness by remember(category.brightness) { mutableFloatStateOf((category.brightness ?: 50.0).toFloat()) }
    Card(
        colors = CardDefaults.cardColors(containerColor = SpudPanel),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
        shape = RoundedCornerShape(14.dp),
        modifier = Modifier.fillMaxWidth(),
    ) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(11.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(categoryIcon(category.id), null, tint = if (category.state == "on" || category.state == "mixed") SpudOrange else SpudMuted)
                Spacer(Modifier.width(12.dp))
                Column(Modifier.weight(1f)) {
                    Text(category.name, fontWeight = FontWeight.Bold)
                    Text(homeCategoryDisplaySummary(category, temperaturePreference), color = SpudMuted)
                }
                if (busy) CircularProgressIndicator(Modifier.size(22.dp), strokeWidth = 2.dp)
                else if (category.supports("turn_on") || category.supports("turn_off")) {
                    Button(onClick = { model.toggleHomePower(roomId, category) }) {
                        Text(if (category.state == "on" || category.state == "mixed") "Off" else "On")
                    }
                }
            }
            if (category.supportsBrightness && category.supports("set_brightness")) {
                Text("Brightness ${brightness.toInt()}%", style = MaterialTheme.typography.labelMedium, color = SpudMuted)
                Slider(
                    value = brightness,
                    onValueChange = { brightness = it },
                    onValueChangeFinished = { model.performHomeAction(roomId, category, "set_brightness", value = brightness.toDouble()) },
                    valueRange = 1f..100f,
                    enabled = !busy,
                )
            }
            HomeLightAppearanceControls(roomId, category, busy, model)
            if (category.controlType.contains("thermostat") || category.id.contains("thermostat")) {
                ThermostatControl(roomId, category, busy, temperaturePreference, model)
            }
            if (category.availableActions.any { it in setOf("open", "close", "lock", "unlock") }) {
                FlowRow(
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    category.availableActions.filter { it in setOf("open", "close", "lock", "unlock") }.forEach { action ->
                        OutlinedButton(onClick = { model.performHomeAction(roomId, category, action) }, enabled = !busy) {
                            Text(action.replaceFirstChar { it.titlecase() })
                        }
                    }
                }
            }
        }
    }
}

private enum class LightAppearanceEditor(val title: String, val action: String, val icon: ImageVector) {
    Color("Color", "set_color", Icons.Default.Palette),
    White("White tone", "set_color_temperature", Icons.Default.WbSunny),
}

@Composable
private fun HomeLightAppearanceControls(
    roomId: String,
    category: HomeCategory,
    busy: Boolean,
    model: LittleSpudViewModel,
) {
    val choices = LightAppearanceEditor.entries.filter { category.supports(it.action) }
    if (choices.isEmpty()) return
    var editor by remember { mutableStateOf<LightAppearanceEditor?>(null) }
    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        choices.forEach { choice ->
            OutlinedButton(
                onClick = { editor = choice },
                enabled = !busy,
                modifier = Modifier.weight(1f),
                contentPadding = PaddingValues(horizontal = 10.dp, vertical = 9.dp),
            ) {
                Icon(choice.icon, null, modifier = Modifier.size(16.dp))
                Spacer(Modifier.width(6.dp))
                Text(choice.title)
            }
        }
    }
    editor?.let { choice ->
        LightAppearanceDialog(
            choice = choice,
            category = category,
            busy = busy,
            onDismiss = { editor = null },
            onApply = { channels, kelvin ->
                model.performHomeAction(roomId, category, choice.action, value = kelvin?.toDouble(), rgbColor = channels)
                editor = null
            },
        )
    }
}

@Composable
private fun LightAppearanceDialog(
    choice: LightAppearanceEditor,
    category: HomeCategory,
    busy: Boolean,
    onDismiss: () -> Unit,
    onApply: (HomeLightColor?, Int?) -> Unit,
) {
    val usesColor = choice == LightAppearanceEditor.Color
    val count = if (usesColor) category.colorLightCount else category.whiteLightCount
    val initialHsv = remember {
        val color = category.rgbColor ?: HomeLightColor(255, 136, 72)
        FloatArray(3).also { android.graphics.Color.RGBToHSV(color.red, color.green, color.blue, it) }
    }
    var hue by remember { mutableFloatStateOf(initialHsv[0]) }
    var saturation by remember { mutableFloatStateOf(initialHsv[1]) }
    val rgb = Color.hsv(hue, saturation, 1f)
    val low = category.minColorTempKelvin
    val high = category.maxColorTempKelvin
    val range = if (low < high) low.toFloat()..high.toFloat() else 2700f..6500f
    var kelvin by remember { mutableFloatStateOf((category.colorTempKelvin ?: 3500).toFloat().coerceIn(range)) }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(choice.title) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(5.dp)) {
                if (count in 1 until category.count) {
                    Text("Applies to $count of ${category.count} lights in this room.", color = SpudMuted)
                }
                if (usesColor) {
                    Box(
                        Modifier.fillMaxWidth().height(28.dp).background(rgb, RoundedCornerShape(8.dp)),
                    )
                    Text("Hue", style = MaterialTheme.typography.labelMedium)
                    Slider(
                        value = hue,
                        onValueChange = {
                            hue = it
                            if (saturation == 0f) saturation = 1f
                        },
                        valueRange = 0f..360f,
                        modifier = Modifier.semantics { contentDescription = "Hue" },
                    )
                    Text("Saturation", style = MaterialTheme.typography.labelMedium)
                    Slider(
                        value = saturation,
                        onValueChange = { saturation = it },
                        modifier = Modifier.semantics { contentDescription = "Saturation" },
                    )
                } else {
                    Text("${kelvin.roundToInt()} K", style = MaterialTheme.typography.titleMedium)
                    Slider(
                        value = kelvin.coerceIn(range),
                        onValueChange = { kelvin = it },
                        valueRange = range,
                        modifier = Modifier.semantics { contentDescription = "White tone, ${kelvin.roundToInt()} Kelvin" },
                    )
                    Row(Modifier.fillMaxWidth()) {
                        Text("Warm", color = SpudOrangeLight)
                        Spacer(Modifier.weight(1f))
                        Text("Cool", color = if (LocalTaterTheme.current.isLight) Color(0xFF29599E) else Color(0xFFA1CAFF))
                    }
                }
            }
        },
        confirmButton = {
            TextButton(onClick = {
                if (usesColor) {
                    onApply(HomeLightColor((rgb.red * 255).roundToInt(), (rgb.green * 255).roundToInt(), (rgb.blue * 255).roundToInt()), null)
                } else {
                    onApply(null, kelvin.coerceIn(range).roundToInt())
                }
            }, enabled = !busy) { Text("Apply") }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } },
    )
}

@Composable
private fun ThermostatControl(
    roomId: String,
    category: HomeCategory,
    busy: Boolean,
    temperaturePreference: TemperatureUnitPreference,
    model: LittleSpudViewModel,
) {
    val reportedUnit = if (category.temperatureUnit.equals("C", ignoreCase = true)) "C" else "F"
    val displayUnit = temperaturePreference.resolvedUnit(reportedUnit)
    var target by remember(category.targetTemperature, category.currentTemperature, reportedUnit, displayUnit) {
        mutableStateOf(
            homeConvertTemperature(
                category.targetTemperature ?: category.currentTemperature ?: if (reportedUnit == "C") 21.0 else 70.0,
                reportedUnit,
                displayUnit,
            ),
        )
    }
    val step = if (reportedUnit != displayUnit) {
        if (displayUnit == "C") 0.5 else 1.0
    } else {
        maxOf(0.5, category.temperatureStep ?: if (displayUnit == "C") 0.5 else 1.0)
    }
    val minimum = category.minimumTemperature?.let {
        homeConvertTemperature(it, reportedUnit, displayUnit)
    } ?: if (displayUnit == "C") 7.0 else 45.0
    val maximum = category.maximumTemperature?.let {
        homeConvertTemperature(it, reportedUnit, displayUnit)
    } ?: if (displayUnit == "C") 32.0 else 90.0
    val current = category.currentTemperature?.let {
        homeConvertTemperature(it, reportedUnit, displayUnit)
    }

    fun setTarget(value: Double) {
        val next = value.coerceIn(minimum, maximum)
        target = next
        model.performHomeAction(
            roomId,
            category,
            "set_temperature",
            value = next,
            temperatureUnit = displayUnit,
        )
    }

    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween) {
        OutlinedButton(
            onClick = { setTarget(target - step) },
            enabled = !busy,
        ) { Text("−") }
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Text("${formatTemperature(target)}°$displayUnit", style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
            current?.let { Text("Current ${formatTemperature(it)}°$displayUnit", color = SpudMuted, style = MaterialTheme.typography.bodySmall) }
        }
        OutlinedButton(
            onClick = { setTarget(target + step) },
            enabled = !busy,
        ) { Text("+") }
    }
    if (category.availableHvacModes.isNotEmpty() && category.supports("set_hvac_mode")) {
        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(7.dp),
            verticalArrangement = Arrangement.spacedBy(7.dp),
        ) {
            category.availableHvacModes.forEach { mode ->
                FilterChip(
                    selected = mode.equals(category.hvacMode, true),
                    onClick = { model.performHomeAction(roomId, category, "set_hvac_mode", mode = mode) },
                    label = { Text(mode.uppercase()) },
                    enabled = !busy,
                )
            }
        }
    }
}

private data class CameraFeed(
    val roomId: String,
    val roomName: String,
    val cameraId: String,
    val cameraName: String,
) {
    val key: String get() = "$roomId|$cameraId"
}

@Composable
fun CamerasScreen(state: LittleSpudUiState, model: LittleSpudViewModel) {
    val feeds = remember(state.home.rooms) {
        state.home.rooms.flatMap { room ->
            room.cameras?.cameraPreviews.orEmpty().map { camera ->
                CameraFeed(room.id, room.name, camera.id, camera.label)
            }
        }.sortedWith(compareBy({ it.roomName.lowercase() }, { it.cameraName.lowercase() }))
    }
    var selectedKey by rememberSaveable { mutableStateOf<String?>(null) }
    val selected = feeds.firstOrNull { it.key == selectedKey }

    LaunchedEffect(Unit) {
        model.refreshHome()
    }
    LaunchedEffect(feeds.map { it.key }) {
        if (selectedKey != null && feeds.none { it.key == selectedKey }) selectedKey = null
    }
    LaunchedEffect(feeds.map { it.key }) {
        feeds.forEachIndexed { index, feed ->
            if (!isActive) return@LaunchedEffect
            model.refreshCameraFrame(feed.roomId, feed.cameraId)
            if (index < feeds.lastIndex) delay(100L)
        }
    }

    if (selected != null) {
        CameraLiveScreen(
            feed = selected,
            state = state,
            model = model,
            onClose = { selectedKey = null },
        )
        return
    }

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(horizontal = 14.dp, vertical = 18.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        item {
            Column(verticalArrangement = Arrangement.spacedBy(5.dp)) {
                Text("LIVE VIDEO", color = SpudOrange, style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.Bold, letterSpacing = 1.1.sp)
                Text("Cameras at a glance", style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Medium)
                Text("Choose a camera or doorbell to open its live view.", color = SpudMuted, style = MaterialTheme.typography.bodyMedium)
            }
        }
        when {
            state.homeLoading && feeds.isEmpty() -> item {
                Row(
                    Modifier.fillMaxWidth().height(140.dp),
                    horizontalArrangement = Arrangement.Center,
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    CircularProgressIndicator(Modifier.size(24.dp), strokeWidth = 2.dp)
                    Spacer(Modifier.width(10.dp))
                    Text("Loading cameras…", color = SpudMuted)
                }
            }
            feeds.isEmpty() -> item {
                Card(colors = CardDefaults.cardColors(containerColor = SpudPanel), modifier = Modifier.fillMaxWidth()) {
                    Column(
                        Modifier.fillMaxWidth().padding(28.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(12.dp),
                    ) {
                        Icon(Icons.Default.CameraAlt, null, tint = SpudMuted, modifier = Modifier.size(46.dp))
                        Text("No camera feeds available", fontWeight = FontWeight.Bold)
                        Text(
                            state.homeError.ifBlank { "Add a camera integration in Tater to see it here." },
                            color = if (state.homeError.isBlank()) SpudMuted else SpudDanger,
                        )
                    }
                }
            }
            else -> items(feeds, key = { it.key }) { feed ->
                val bytes = state.cameraSnapshots[feed.key]
                val preview = rememberCameraBitmap(bytes, requestedWidth = 336, requestedHeight = 232)
                Card(
                    modifier = Modifier.fillMaxWidth().clickable { selectedKey = feed.key },
                    colors = CardDefaults.cardColors(containerColor = SpudPanel),
                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
                    shape = RoundedCornerShape(14.dp),
                ) {
                    Row(
                        Modifier.fillMaxWidth().padding(12.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(14.dp),
                    ) {
                        Box(
                            Modifier.size(width = 84.dp, height = 58.dp)
                                .clip(RoundedCornerShape(14.dp))
                                .background(SpudPanelRaised),
                            contentAlignment = Alignment.Center,
                        ) {
                            if (preview != null) {
                                Image(preview, feed.cameraName, Modifier.fillMaxSize(), contentScale = ContentScale.Crop)
                            } else {
                                Icon(Icons.Default.CameraAlt, null, tint = SpudOrange, modifier = Modifier.size(28.dp))
                            }
                            if (feed.key in state.cameraLoading) {
                                Box(
                                    Modifier.align(Alignment.BottomEnd).padding(5.dp).size(23.dp)
                                        .clip(CircleShape).background(Color.Black.copy(alpha = 0.58f)),
                                    contentAlignment = Alignment.Center,
                                ) {
                                    CircularProgressIndicator(Modifier.size(13.dp), color = Color.White, strokeWidth = 1.5.dp)
                                }
                            }
                        }
                        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                            Text(feed.cameraName, fontWeight = FontWeight.SemiBold, maxLines = 1, overflow = TextOverflow.Ellipsis)
                            Text(feed.roomName, style = MaterialTheme.typography.labelMedium, color = SpudMuted, maxLines = 1)
                        }
                        Box(Modifier.size(8.dp).clip(CircleShape).background(SpudGreen))
                        Icon(Icons.Default.ChevronRight, null, tint = SpudMuted)
                    }
                }
            }
        }
    }
}

@Composable
private fun CameraLiveScreen(
    feed: CameraFeed,
    state: LittleSpudUiState,
    model: LittleSpudViewModel,
    onClose: () -> Unit,
) {
    val bytes = state.cameraSnapshots[feed.key]
    val image = rememberCameraBitmap(bytes, requestedWidth = 1920, requestedHeight = 1080)
    val error = state.cameraErrors[feed.key].orEmpty()
    val loading = feed.key in state.cameraLoading

    LaunchedEffect(feed.key) {
        while (isActive) {
            val started = SystemClock.elapsedRealtime()
            model.refreshCameraFrame(feed.roomId, feed.cameraId)
            val remaining = (350L - (SystemClock.elapsedRealtime() - started)).coerceAtLeast(50L)
            delay(remaining)
        }
    }

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        item {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                IconButton(onClick = onClose) { Icon(Icons.Default.ChevronLeft, "Back to cameras") }
                Column(Modifier.weight(1f)) {
                    Text(feed.cameraName, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold, maxLines = 1)
                    Text(feed.roomName, style = MaterialTheme.typography.labelMedium, color = SpudMuted)
                }
                Row(
                    Modifier.clip(CircleShape).background(Color.Black.copy(alpha = 0.46f)).padding(horizontal = 10.dp, vertical = 7.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp),
                ) {
                    Box(Modifier.size(8.dp).clip(CircleShape).background(SpudGreen))
                    Text("LIVE", style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.Bold, color = SpudGreen)
                }
            }
        }
        item {
            Box(
                Modifier.fillMaxWidth().aspectRatio(16f / 9f).clip(RoundedCornerShape(20.dp)).background(Color.Black),
                contentAlignment = Alignment.Center,
            ) {
                when {
                    image != null -> Image(image, feed.cameraName, Modifier.fillMaxSize(), contentScale = ContentScale.Fit)
                    loading -> Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        CircularProgressIndicator(Modifier.size(28.dp), strokeWidth = 2.dp)
                        Text("Connecting to camera…", color = SpudMuted, fontWeight = FontWeight.SemiBold)
                    }
                    else -> Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        Icon(Icons.Default.CameraAlt, null, tint = if (error.isBlank()) SpudMuted else SpudDanger, modifier = Modifier.size(44.dp))
                        Text(if (error.isBlank()) "Waiting for camera" else "Camera unavailable", color = SpudMuted, fontWeight = FontWeight.Bold)
                    }
                }
            }
        }
        if (error.isNotBlank()) item {
            Card(colors = CardDefaults.cardColors(containerColor = SpudDanger.copy(alpha = 0.14f))) {
                Text(error, color = SpudDanger, modifier = Modifier.fillMaxWidth().padding(12.dp))
            }
        }
        item {
            Text("Live view updates continuously while this screen is open.", style = MaterialTheme.typography.labelMedium, color = SpudMuted)
        }
    }
}

@Composable
private fun CameraCard(roomId: String, cameraId: String, label: String, state: LittleSpudUiState, model: LittleSpudViewModel) {
    val key = "$roomId|$cameraId"
    val image = rememberCameraBitmap(state.cameraSnapshots[key], requestedWidth = 1024, requestedHeight = 576)
    Card(colors = CardDefaults.cardColors(containerColor = SpudPanel), modifier = Modifier.fillMaxWidth()) {
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Box(Modifier.fillMaxWidth().height(210.dp), contentAlignment = Alignment.Center) {
                if (image != null) Image(image, label, Modifier.fillMaxSize(), contentScale = ContentScale.Crop)
                else Icon(Icons.Default.CameraAlt, null, Modifier.size(48.dp), tint = SpudMuted)
                if (key in state.cameraLoading) CircularProgressIndicator()
            }
            Row(Modifier.fillMaxWidth().padding(horizontal = 14.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
                Text(label, fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
                IconButton(onClick = { model.refreshCamera(roomId, cameraId) }) { Icon(Icons.Default.Refresh, "Refresh camera") }
            }
            state.cameraErrors[key]?.let { Text(it, color = SpudDanger, modifier = Modifier.padding(horizontal = 14.dp, vertical = 6.dp)) }
        }
    }
}

@Composable
private fun rememberCameraBitmap(bytes: ByteArray?, requestedWidth: Int, requestedHeight: Int): ImageBitmap? {
    return produceState<ImageBitmap?>(initialValue = null, bytes, requestedWidth, requestedHeight) {
        value = bytes?.let { data ->
            withContext(Dispatchers.Default) {
                decodeCameraBitmap(data, requestedWidth, requestedHeight)?.asImageBitmap()
            }
        }
    }.value
}

private fun decodeCameraBitmap(bytes: ByteArray, requestedWidth: Int, requestedHeight: Int): android.graphics.Bitmap? {
    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
    if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

    var sampleSize = 1
    while (
        bounds.outWidth / (sampleSize * 2) >= requestedWidth &&
        bounds.outHeight / (sampleSize * 2) >= requestedHeight
    ) {
        sampleSize *= 2
    }
    val options = BitmapFactory.Options().apply { inSampleSize = sampleSize }
    return BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
}

private enum class MusicLibrarySection(val label: String) {
    SEARCH("Search"),
    GENRES("Genres"),
    ARTISTS("Artists"),
    ALBUMS("Albums"),
    RECOMMENDATIONS("Tater Picks"),
}

private enum class MusicHubSection(val label: String) {
    LISTEN("Listen"),
    LIBRARY("Library"),
    QUEUE("Queue"),
}

private data class MusicBrowseSelection(
    val section: MusicLibrarySection,
    val value: String,
)

@Composable
fun MusicScreen(state: LittleSpudUiState, model: LittleSpudViewModel) {
    var hubSection by remember { mutableStateOf(MusicHubSection.LISTEN) }
    var section by remember { mutableStateOf(MusicLibrarySection.RECOMMENDATIONS) }
    var browseSelection by remember { mutableStateOf<MusicBrowseSelection?>(null) }
    var showsAllPicks by remember { mutableStateOf(false) }
    val queue = if (state.localMusicTrack != null) state.localMusicQueue else state.music.player.queue
    val queueIndex = if (state.localMusicTrack != null) state.localMusicQueueIndex else state.music.player.queueIndex
    val displayedTracks = remember(state.music.tracks, browseSelection) {
        if (browseSelection?.section != MusicLibrarySection.ALBUMS) {
            state.music.tracks
        } else {
            state.music.tracks.filter { it.album.equals(browseSelection?.value, ignoreCase = true) }
        }
    }
    LazyColumn(
            Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                start = 16.dp,
                top = 16.dp,
                end = 16.dp,
                bottom = 18.dp,
            ),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
        if (state.musicError.isNotBlank()) item { FeatureError(state.musicError) }
        item {
            Column {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(18.dp)) {
                MusicHubSection.entries.forEach { entry ->
                    val selected = hubSection == entry
                    Column(
                        Modifier
                            .width(IntrinsicSize.Min)
                            .clickable {
                                hubSection = entry
                                when (entry) {
                                    MusicHubSection.LISTEN -> section = MusicLibrarySection.RECOMMENDATIONS
                                    MusicHubSection.LIBRARY -> if (section == MusicLibrarySection.RECOMMENDATIONS) section = MusicLibrarySection.SEARCH
                                    MusicHubSection.QUEUE -> Unit
                                }
                            },
                        horizontalAlignment = Alignment.CenterHorizontally,
                    ) {
                        Text(entry.label, color = if (selected) SpudOrangeLight else SpudMuted, fontSize = 11.sp, modifier = Modifier.padding(top = 8.dp, bottom = 10.dp))
                        Box(Modifier.fillMaxWidth().height(2.dp).background(if (selected) SpudOrangeLight else Color.Transparent))
                    }
                }
            }
            HorizontalDivider(color = MaterialTheme.colorScheme.outline)
            }
        }
        if (hubSection == MusicHubSection.LIBRARY && browseSelection == null) {
            item {
                LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    items(MusicLibrarySection.entries.filterNot { it == MusicLibrarySection.RECOMMENDATIONS }) { entry ->
                        val selected = section == entry
                        Column(
                            Modifier
                                .clip(RoundedCornerShape(9.dp))
                                .background(if (selected) SpudPanelRaised else Color.Transparent)
                                .clickable { section = entry }
                                .padding(horizontal = 12.dp, vertical = 9.dp),
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.spacedBy(6.dp),
                        ) {
                            Text(
                                entry.label,
                                color = if (selected) MaterialTheme.colorScheme.onBackground else SpudMuted,
                                style = MaterialTheme.typography.labelLarge,
                                fontWeight = if (selected) FontWeight.SemiBold else FontWeight.Medium,
                            )
                            Box(
                                Modifier
                                    .width(24.dp)
                                    .height(2.dp)
                                    .background(if (selected) SpudOrange else Color.Transparent, CircleShape),
                            )
                        }
                    }
                }
            }
        } else if (hubSection == MusicHubSection.LIBRARY) {
            item {
                val selection = browseSelection ?: return@item
                Card(
                    colors = CardDefaults.cardColors(containerColor = SpudPanelRaised),
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        TextButton(
                            onClick = {
                                browseSelection = null
                                section = selection.section
                                model.clearMusicBrowse()
                            },
                        ) {
                            Icon(Icons.Default.ChevronLeft, null)
                            Spacer(Modifier.width(4.dp))
                            Text(selection.section.label)
                        }
                        Text(selection.value, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
                        if (selection.section == MusicLibrarySection.ALBUMS) {
                            Button(
                                onClick = { model.playAlbum(displayedTracks) },
                                enabled = displayedTracks.isNotEmpty()
                                    && !state.musicLoading
                                    && state.selectedMusicTargetIds.isNotEmpty(),
                                modifier = Modifier.fillMaxWidth(),
                            ) {
                                Icon(Icons.Default.PlayArrow, null)
                                Spacer(Modifier.width(6.dp))
                                Text("Play Album")
                            }
                        }
                    }
                }
            }
        }

        if (hubSection == MusicHubSection.QUEUE) {
            item {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Bottom) {
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        Text("UP NEXT", color = SpudOrange, style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.Bold)
                        Text(state.music.player.radioName.ifBlank { "Queue" }, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
                    }
                    Text("${queue.size} tracks", color = SpudMuted, style = MaterialTheme.typography.labelMedium)
                }
            }
            if (queue.isEmpty()) {
                item { EmptyFeature("Your queue is empty", "Choose something from your library to start listening.") }
            } else {
                items(queue.size, key = { index -> "main-queue-$index-${queue[index].id}" }) { index ->
                    val queuedTrack = queue[index]
                    MusicQueueRow(queuedTrack, state, index == queueIndex) { model.playMusicQueueTrack(index) }
                }
            }
        } else when (section) {
            MusicLibrarySection.SEARCH -> {
                if (browseSelection == null) {
                    item {
                        Row(
                            Modifier.fillMaxWidth(),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(8.dp),
                        ) {
                            OutlinedTextField(
                                value = state.musicQuery,
                                onValueChange = model::updateMusicQuery,
                                placeholder = { Text("Song, artist, album, or genre") },
                                leadingIcon = { Icon(Icons.Default.Search, null) },
                                singleLine = true,
                                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
                                keyboardActions = KeyboardActions(onSearch = { model.searchMusic() }),
                                modifier = Modifier.weight(1f),
                            )
                            IconButton(onClick = { model.refreshMusic(force = true) }) {
                                if (state.musicLoading) CircularProgressIndicator(Modifier.size(22.dp), strokeWidth = 2.dp)
                                else Icon(Icons.Default.Refresh, "Refresh music")
                            }
                        }
                    }
                }
                item {
                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Bottom) {
                        Column(Modifier.weight(1f)) {
                            Text(
                                browseSelection?.value ?: state.music.trackFeedTitle,
                                style = MaterialTheme.typography.titleLarge,
                                fontWeight = FontWeight.Bold,
                            )
                            if (browseSelection == null && state.music.trackFeedSummary.isNotBlank()) {
                                Text(state.music.trackFeedSummary, color = SpudMuted)
                            }
                        }
                        Text("${displayedTracks.size} tracks", color = SpudMuted, style = MaterialTheme.typography.labelMedium)
                    }
                }
                if (state.musicLoading) {
                    item { Box(Modifier.fillMaxWidth().padding(vertical = 44.dp), contentAlignment = Alignment.Center) { CircularProgressIndicator() } }
                } else if (displayedTracks.isEmpty()) {
                    item { EmptyFeature("No music found", "Connect Music Core or try another search.") }
                } else {
                    items(displayedTracks, key = { "track-${it.id}" }) { track ->
                        TrackRow(track, state, model)
                    }
                }
            }

            MusicLibrarySection.RECOMMENDATIONS -> {
                item {
                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Bottom) {
                        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text("FOR YOU", color = SpudOrangeLight, fontSize = 10.sp, letterSpacing = 1.15.sp)
                            Text("Start listening", fontSize = 20.sp, fontWeight = FontWeight.Medium)
                        }
                        TextButton(onClick = { showsAllPicks = !showsAllPicks }, contentPadding = PaddingValues(0.dp)) {
                            Text(if (showsAllPicks) "Show less" else "See all", fontSize = 11.sp, color = SpudOrangeLight)
                        }
                    }
                }
                if (state.music.recommendations.isEmpty()) {
                    item { EmptyFeature("No Tater Picks yet", "Play some music to help Tater prepare recommendations.") }
                } else {
                    val recommendations = if (showsAllPicks) state.music.recommendations else state.music.recommendations.take(3)
                    items(recommendations.chunked(3), key = { row -> "picks-${row.joinToString { it.id }}" }) { row ->
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                            row.forEach { recommendation ->
                                RecommendationTile(recommendation, state, model, Modifier.weight(1f))
                            }
                            repeat(3 - row.size) { Spacer(Modifier.weight(1f)) }
                        }
                    }
                }
                item {
                    Row(Modifier.fillMaxWidth().padding(top = 17.dp), verticalAlignment = Alignment.Bottom) {
                        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text("UP NEXT", color = SpudOrangeLight, fontSize = 10.sp, letterSpacing = 1.15.sp)
                            Text("Queue", fontSize = 20.sp, fontWeight = FontWeight.Medium)
                        }
                        TextButton(onClick = { hubSection = MusicHubSection.QUEUE }, contentPadding = PaddingValues(0.dp)) {
                            Text("Open", fontSize = 11.sp, color = SpudOrangeLight)
                        }
                    }
                }
                if (queue.isEmpty()) {
                    item { EmptyFeature("Your queue is empty", "Choose something from your library to start listening.") }
                } else {
                    items(queue.take(2), key = { "queue-preview-${it.id}" }) { track ->
                        val index = queue.indexOf(track)
                        MusicQueueRow(track, state, index == queueIndex) { model.playMusicQueueTrack(index) }
                    }
                }
            }

            else -> {
                val values = when (section) {
                    MusicLibrarySection.GENRES -> state.music.genres
                    MusicLibrarySection.ARTISTS -> state.music.artists
                    MusicLibrarySection.ALBUMS -> state.music.albums
                    else -> emptyList()
                }
                item {
                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                        Text(section.label, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                        Text(values.size.toString(), color = SpudMuted, style = MaterialTheme.typography.labelMedium)
                    }
                }
                if (values.isEmpty()) {
                    item { EmptyFeature("No ${section.label.lowercase()}", "Sync your Music Core catalog and try again.") }
                } else {
                    items(values.chunked(2), key = { row -> "${section.name}-${row.joinToString("|")}" }) { row ->
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                            row.forEach { value ->
                                Card(
                                    onClick = {
                                        browseSelection = MusicBrowseSelection(section, value)
                                        model.browseMusic(value)
                                        section = MusicLibrarySection.SEARCH
                                    },
                                    colors = CardDefaults.cardColors(containerColor = SpudPanel),
                                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
                                    shape = RoundedCornerShape(14.dp),
                                    modifier = Modifier.weight(1f).heightIn(min = 92.dp),
                                ) {
                                    Column(
                                        Modifier.fillMaxWidth().padding(14.dp),
                                        verticalArrangement = Arrangement.spacedBy(10.dp),
                                    ) {
                                        Icon(Icons.Default.MusicNote, null, tint = SpudOrange, modifier = Modifier.size(20.dp))
                                        Text(value, fontWeight = FontWeight.SemiBold, maxLines = 2, overflow = TextOverflow.Ellipsis)
                                    }
                                }
                            }
                            if (row.size == 1) Spacer(Modifier.weight(1f))
                        }
                    }
                }
            }
        }
            item { Spacer(Modifier.height(8.dp)) }
        }

}

@Composable
fun MusicSectionPlayer(state: LittleSpudUiState, model: LittleSpudViewModel) {
    var showPlayer by rememberSaveable { mutableStateOf(false) }
    var showTargets by rememberSaveable { mutableStateOf(false) }
    val track = state.localMusicTrack ?: state.music.player.current
    val isPlaying = if (state.localMusicTrack != null) state.localMusicPlaying else state.music.player.status == "playing"
    val targetSummary = state.music.targets.filter { it.id in state.selectedMusicTargetIds }
        .joinToString { it.label }.ifBlank { "Choose player" }

    Row(
        Modifier
            .padding(start = 12.dp, end = 12.dp, top = 8.dp, bottom = 8.dp)
            .fillMaxWidth()
            .background(SpudPanel, RoundedCornerShape(16.dp))
            .border(1.dp, SpudOrange.copy(alpha = 0.24f), RoundedCornerShape(16.dp))
            .padding(8.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(7.dp),
    ) {
        Box(Modifier.clickable { showPlayer = true }) { PlayerArtwork(track, state, 44) }
        Column(
            Modifier.weight(1f).heightIn(min = 44.dp).clickable { showPlayer = true },
            verticalArrangement = Arrangement.Center,
        ) {
            Text(track?.title ?: "Nothing playing", fontSize = 11.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(
                listOfNotNull(track?.displayArtist, targetSummary).filter { it.isNotBlank() }.joinToString(" · "),
                fontSize = 9.sp, color = SpudMuted, maxLines = 1, overflow = TextOverflow.Ellipsis,
            )
        }
        IconButton(
            onClick = model::toggleMusicPlayback,
            enabled = track != null && !state.musicTransportLoading,
            modifier = Modifier.size(40.dp).background(SpudOrangeLight, RoundedCornerShape(10.dp)),
        ) {
            if (state.musicTransportLoading) CircularProgressIndicator(Modifier.size(18.dp), color = SpudBackground, strokeWidth = 2.dp)
            else Icon(if (isPlaying) Icons.Default.Pause else Icons.Default.PlayArrow, if (isPlaying) "Pause" else "Play", tint = SpudBackground, modifier = Modifier.size(20.dp))
        }
        IconButton(
            onClick = { model.skipMusic(1) },
            enabled = track != null && !state.musicTransportLoading,
            modifier = Modifier.size(40.dp).background(SpudPanelRaised, RoundedCornerShape(10.dp)),
        ) { Icon(Icons.Default.SkipNext, "Next", Modifier.size(20.dp)) }
    }
    if (showPlayer) {
        ModalBottomSheet(onDismissRequest = { showPlayer = false }, containerColor = SpudPanel, dragHandle = null) {
            var volume by remember(state.music.player.volumePercent) { mutableFloatStateOf(state.music.player.volumePercent.toFloat()) }
            Column(
                Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).navigationBarsPadding().padding(15.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Row(Modifier.fillMaxWidth().padding(bottom = 15.dp), verticalAlignment = Alignment.CenterVertically) {
                    Text("Now playing", fontSize = 10.sp, color = SpudMuted, modifier = Modifier.weight(1f))
                    IconButton(
                        onClick = { showPlayer = false },
                        modifier = Modifier.size(38.dp).background(SpudPanelRaised, RoundedCornerShape(10.dp)),
                    ) { Icon(Icons.Default.KeyboardArrowDown, "Close player", Modifier.size(18.dp), tint = SpudMuted) }
                }
                PlayerArtwork(track, state, 230)
                Spacer(Modifier.height(17.dp))
                Text(track?.title ?: "Nothing playing", fontSize = 18.sp, fontWeight = FontWeight.Medium, textAlign = TextAlign.Center)
                Text(track?.subtitle ?: "Choose something from your library", fontSize = 11.sp, color = SpudMuted, textAlign = TextAlign.Center, modifier = Modifier.padding(top = 4.dp))
                OutlinedButton(
                    onClick = { showPlayer = false; showTargets = true },
                    shape = RoundedCornerShape(7.dp),
                    contentPadding = PaddingValues(horizontal = 9.dp, vertical = 6.dp),
                    modifier = Modifier.padding(top = 12.dp),
                ) {
                    Icon(Icons.Default.Speaker, null, Modifier.size(13.dp), tint = SpudOrangeLight)
                    Spacer(Modifier.width(5.dp))
                    Text(targetSummary, fontSize = 10.sp, color = SpudOrangeLight, maxLines = 1)
                    Icon(Icons.Default.KeyboardArrowDown, null, Modifier.size(14.dp), tint = SpudOrangeLight)
                }
                Row(
                    Modifier.padding(top = 26.dp, bottom = 11.dp),
                    horizontalArrangement = Arrangement.spacedBy(19.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    IconButton(onClick = { model.skipMusic(-1) }, enabled = track != null && !state.musicTransportLoading, modifier = Modifier.size(34.dp)) {
                        Icon(Icons.Default.SkipPrevious, "Previous", Modifier.size(19.dp), tint = SpudMuted)
                    }
                    IconButton(
                        onClick = model::toggleMusicPlayback,
                        enabled = track != null && !state.musicTransportLoading,
                        modifier = Modifier.size(44.dp).background(SpudOrangeLight, CircleShape),
                    ) {
                        if (state.musicTransportLoading) CircularProgressIndicator(Modifier.size(20.dp), color = SpudBackground, strokeWidth = 2.dp)
                        else Icon(if (isPlaying) Icons.Default.Pause else Icons.Default.PlayArrow, if (isPlaying) "Pause" else "Play", Modifier.size(23.dp), tint = SpudBackground)
                    }
                    IconButton(onClick = { model.skipMusic(1) }, enabled = track != null && !state.musicTransportLoading, modifier = Modifier.size(34.dp)) {
                        Icon(Icons.Default.SkipNext, "Next", Modifier.size(19.dp), tint = SpudMuted)
                    }
                }
                Row(Modifier.fillMaxWidth().padding(horizontal = 8.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Icon(Icons.AutoMirrored.Filled.VolumeUp, null, Modifier.size(15.dp), tint = SpudMuted)
                    Slider(value = volume, onValueChange = { volume = it }, onValueChangeFinished = { model.setMusicVolume(volume.toInt()) }, valueRange = 0f..100f, modifier = Modifier.weight(1f))
                    Text("${volume.toInt()}%", fontSize = 10.sp, color = SpudMuted, modifier = Modifier.width(33.dp))
                }
            }
        }
    }
    if (showTargets) MusicTargetSheet(state, model, onDismiss = { showTargets = false })
}

@Composable
fun MusicTargetSheet(
    state: LittleSpudUiState,
    model: LittleSpudViewModel,
    onDismiss: () -> Unit,
) {
    ModalBottomSheet(onDismissRequest = onDismiss) {
        Column(
            Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .navigationBarsPadding()
                .padding(horizontal = 16.dp, vertical = 4.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text("Play on", style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
                    Text("Choose one or more playback devices.", color = SpudMuted, style = MaterialTheme.typography.bodySmall)
                }
                TextButton(onClick = onDismiss) { Text("Done") }
            }
            if (state.music.targets.isEmpty()) {
                Text("No playback devices are available.", color = SpudMuted, modifier = Modifier.padding(vertical = 28.dp))
            } else {
                state.music.targets.forEach { target ->
                    val selected = target.id in state.selectedMusicTargetIds
                    Card(
                        onClick = { model.toggleMusicTarget(target.id) },
                        colors = CardDefaults.cardColors(
                            containerColor = if (selected) SpudOrange.copy(alpha = 0.14f) else SpudPanel,
                        ),
                        shape = RoundedCornerShape(16.dp),
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Row(
                            Modifier.fillMaxWidth().padding(13.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(12.dp),
                        ) {
                            Icon(Icons.Default.Speaker, null, tint = SpudOrange, modifier = Modifier.size(24.dp))
                            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                                Text(target.label, fontWeight = FontWeight.SemiBold, maxLines = 2)
                                Text(
                                    target.description.ifBlank {
                                        if (target.isLocal) "This Android device" else "Music Core playback device"
                                    },
                                    color = SpudMuted,
                                    style = MaterialTheme.typography.bodySmall,
                                )
                            }
                            Icon(
                                if (selected) Icons.Default.CheckCircle else Icons.Default.RadioButtonUnchecked,
                                if (selected) "Selected" else "Not selected",
                                tint = if (selected) SpudOrange else SpudMuted,
                            )
                        }
                    }
                }
            }
            Spacer(Modifier.height(8.dp))
        }
    }
}

@Composable
private fun PlayerArtwork(track: MusicTrack?, state: LittleSpudUiState, size: Int) {
    if (track != null) {
        Artwork(track, state, size, cornerRadius = if (size > 100) 16 else 10)
    } else {
        Card(
            colors = CardDefaults.cardColors(containerColor = SpudPanelRaised),
            shape = RoundedCornerShape(if (size > 100) 16.dp else 10.dp),
            modifier = Modifier.size(size.dp),
        ) {
            Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                Icon(Icons.Default.MusicNote, null, tint = SpudOrange)
            }
        }
    }
}

@Composable
private fun RecommendationCard(recommendation: MusicRecommendation, state: LittleSpudUiState, model: LittleSpudViewModel) {
    Card(colors = CardDefaults.cardColors(containerColor = SpudPanel), modifier = Modifier.fillMaxWidth()) {
        Row(Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
            val first = recommendation.tracks.firstOrNull()
            if (first != null) Artwork(first, state, 58) else Icon(Icons.Default.MusicNote, null, Modifier.size(58.dp), tint = SpudOrange)
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text(recommendation.name, fontWeight = FontWeight.Bold)
                Text(recommendation.description.ifBlank { "${recommendation.tracks.size} tracks" }, color = SpudMuted, maxLines = 2)
            }
            IconButton(onClick = { model.playRecommendation(recommendation) }) { Icon(Icons.Default.PlayArrow, "Play mix") }
        }
    }
}

@Composable
private fun RecommendationTile(recommendation: MusicRecommendation, state: LittleSpudUiState, model: LittleSpudViewModel, modifier: Modifier = Modifier) {
    BoxWithConstraints(modifier) {
        val artworkSize = maxWidth.value.toInt()
        Column(Modifier.fillMaxWidth().clickable { model.playRecommendation(recommendation) }) {
            val first = recommendation.tracks.firstOrNull()
            if (first != null) Artwork(first, state, artworkSize, cornerRadius = 8) else Box(Modifier.fillMaxWidth().aspectRatio(1f).background(SpudPanelRaised, RoundedCornerShape(8.dp)), contentAlignment = Alignment.Center) {
                Icon(Icons.Default.MusicNote, null, tint = SpudOrangeLight, modifier = Modifier.size(21.dp))
            }
            Text(recommendation.name, fontSize = 11.sp, fontWeight = FontWeight.Medium, maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.padding(top = 7.dp))
            Text(recommendation.description.ifBlank { "${recommendation.tracks.size} tracks" }, color = SpudMuted, fontSize = 9.sp, maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.padding(top = 2.dp))
        }
    }
}

@Composable
private fun MusicQueueRow(track: MusicTrack, state: LittleSpudUiState, current: Boolean, onClick: () -> Unit) {
    Column {
        Row(Modifier.fillMaxWidth().heightIn(min = 44.dp).clickable(onClick = onClick), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(9.dp)) {
            Artwork(track, state, 30, cornerRadius = 6)
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                Text(track.title, fontSize = 11.sp, color = if (current) SpudOrangeLight else MaterialTheme.colorScheme.onBackground, maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text(track.displayArtist, fontSize = 9.sp, color = SpudMuted, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
            Text(track.durationDisplay, fontSize = 9.sp, color = SpudMuted)
        }
        HorizontalDivider(color = MaterialTheme.colorScheme.outline)
    }
}

@Composable
private fun TrackRow(track: MusicTrack, state: LittleSpudUiState, model: LittleSpudViewModel) {
    Card(onClick = { model.playMusic(track) }, colors = CardDefaults.cardColors(containerColor = SpudPanel), modifier = Modifier.fillMaxWidth()) {
        Row(Modifier.padding(10.dp), verticalAlignment = Alignment.CenterVertically) {
            Artwork(track, state, 52)
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text(track.title, fontWeight = FontWeight.SemiBold, maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text(track.subtitle, color = SpudMuted, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
            if (track.durationDisplay.isNotBlank()) Text(track.durationDisplay, color = SpudMuted, style = MaterialTheme.typography.labelMedium)
            Icon(Icons.Default.PlayArrow, null, tint = SpudOrange)
        }
    }
}

@Composable
private fun Artwork(track: MusicTrack, state: LittleSpudUiState, size: Int, cornerRadius: Int = size / 5) {
    val context = LocalContext.current
    val hubUrl = state.session?.hubUrl.orEmpty()
    val url = remember(track.artworkUrl, hubUrl) {
        resolveArtworkUrl(hubUrl, track.artworkUrl)
    }
    val albumCacheKey = remember(track.artworkCacheKey, hubUrl) {
        "music-artwork:v1:$hubUrl:${track.artworkCacheKey}"
    }
    if (url.isNotBlank()) {
        val request = remember(url, albumCacheKey, size) {
            ImageRequest.Builder(context)
                .data(url)
                .memoryCacheKey("$albumCacheKey:$size")
                .diskCacheKey(albumCacheKey)
                .build()
        }
        AsyncImage(
            model = request,
            contentDescription = track.title,
            modifier = Modifier.size(size.dp).clip(RoundedCornerShape(cornerRadius.dp)),
            contentScale = ContentScale.Crop,
        )
    } else {
        Card(
            colors = CardDefaults.cardColors(containerColor = SpudPanelRaised),
            shape = RoundedCornerShape(cornerRadius.dp),
            modifier = Modifier.size(size.dp),
        ) {
            Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { Icon(Icons.Default.MusicNote, null, tint = SpudOrange) }
        }
    }
}

private fun resolveArtworkUrl(base: String, value: String): String {
    val clean = value.trim()
    if (clean.isBlank() || clean.startsWith("data:")) return ""
    val parsed = Uri.parse(clean)
    if (!parsed.scheme.isNullOrBlank()) return clean
    return base.trimEnd('/') + "/" + clean.trimStart('/')
}

@Composable
private fun FeatureError(message: String) {
    Card(colors = CardDefaults.cardColors(containerColor = SpudDanger.copy(alpha = 0.14f)), modifier = Modifier.fillMaxWidth()) {
        Text(message, Modifier.padding(12.dp), color = SpudDanger)
    }
}

@Composable
private fun EmptyFeature(title: String, description: String) {
    Column(Modifier.fillMaxWidth().padding(vertical = 60.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Text(title, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        Spacer(Modifier.height(6.dp)); Text(description, color = SpudMuted)
    }
}

private fun roomIcon(room: HomeRoom) = when {
    room.name.contains("garage", ignoreCase = true) -> Icons.Default.Garage
    room.name.contains("bed", ignoreCase = true) -> Icons.Default.Bed
    room.name.contains("kitchen", ignoreCase = true) -> Icons.Default.Restaurant
    room.name.contains("office", ignoreCase = true) -> Icons.Default.Computer
    room.name.contains("living", ignoreCase = true) -> Icons.Default.Weekend
    room.name.contains("bath", ignoreCase = true) -> Icons.Default.Bathtub
    else -> Icons.Default.Home
}

private fun categoryIcon(id: String) = when {
    id.contains("light") -> Icons.Default.Lightbulb
    id.contains("temperature") || id.contains("thermostat") -> Icons.Default.Thermostat
    id.contains("lock") || id.contains("door") -> Icons.Default.Lock
    id.contains("leak") || id.contains("water") -> Icons.Default.WaterDrop
    id.contains("climate") || id.contains("fan") -> Icons.Default.AcUnit
    else -> Icons.Default.ToggleOn
}

private fun formatTemperature(value: Double): String = if (value % 1.0 == 0.0) value.toInt().toString() else "%.1f".format(value)
