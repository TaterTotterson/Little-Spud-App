@file:OptIn(androidx.compose.material3.ExperimentalMaterial3Api::class)

package com.tatertotterson.littlespud.android.ui

import android.Manifest
import android.content.pm.PackageManager
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.util.Base64
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.selection.toggleable
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.filled.AttachFile
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.ChatBubble
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Face
import androidx.compose.material.icons.filled.GraphicEq
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Menu
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.PhoneAndroid
import androidx.compose.material.icons.filled.OpenInFull
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material.icons.filled.QrCodeScanner
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.SmartToy
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Button
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.CenterAlignedTopAppBar
import androidx.compose.material3.DrawerValue
import androidx.compose.material3.FilledIconButton
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.ModalDrawerSheet
import androidx.compose.material3.ModalNavigationDrawer
import androidx.compose.material3.NavigationDrawerItem
import androidx.compose.material3.NavigationDrawerItemDefaults
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.material3.rememberDrawerState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.semantics.Role
import androidx.compose.foundation.layout.heightIn
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.core.content.ContextCompat
import coil3.compose.AsyncImage
import coil3.request.ImageRequest
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.codescanner.GmsBarcodeScannerOptions
import com.google.mlkit.vision.codescanner.GmsBarcodeScanning
import com.tatertotterson.littlespud.android.BuildConfig
import com.tatertotterson.littlespud.android.R
import com.tatertotterson.littlespud.android.model.LittleSpudAttachment
import com.tatertotterson.littlespud.android.model.LittleSpudLane
import com.tatertotterson.littlespud.android.model.LittleSpudMessage
import com.tatertotterson.littlespud.android.model.LittleSpudRole
import com.tatertotterson.littlespud.android.model.LittleSpudSession
import com.tatertotterson.littlespud.android.model.TemperatureUnitPreference
import com.tatertotterson.littlespud.android.ui.theme.SpudDanger
import com.tatertotterson.littlespud.android.ui.theme.SpudBackgroundSoft
import com.tatertotterson.littlespud.android.ui.theme.SpudGreen
import com.tatertotterson.littlespud.android.ui.theme.SpudMuted
import com.tatertotterson.littlespud.android.ui.theme.SpudOrange
import com.tatertotterson.littlespud.android.ui.theme.SpudOrangeLight
import com.tatertotterson.littlespud.android.ui.theme.SpudPanel
import com.tatertotterson.littlespud.android.ui.theme.SpudPanelRaised
import com.tatertotterson.littlespud.android.ui.theme.SpudOnAccent
import com.tatertotterson.littlespud.android.ui.theme.LocalTaterTheme
import kotlinx.coroutines.launch
import java.text.DateFormat
import java.util.Date

@Composable
fun LittleSpudApp(state: LittleSpudUiState, model: LittleSpudViewModel) {
    Box(Modifier.fillMaxSize().background(MaterialTheme.colorScheme.background)) {
        if (state.session == null) PairingScreen(state, model) else MainShell(state, model)
    }
}

@Composable
private fun PairingScreen(state: LittleSpudUiState, model: LittleSpudViewModel) {
    val context = LocalContext.current
    val pairingLogo = if (LocalTaterTheme.current.isLight) R.drawable.tater_logo_light else R.drawable.tater_logo_primary
    val hasScannedCode = state.syncCode.isNotBlank()
    BackHandler(enabled = hasScannedCode && !state.isPairing, onBack = model::cancelPairingSetup)
    val scannerOptions = remember {
        GmsBarcodeScannerOptions.Builder()
            .setBarcodeFormats(Barcode.FORMAT_QR_CODE)
            .enableAutoZoom()
            .build()
    }
    val scanner = remember(context) { GmsBarcodeScanning.getClient(context, scannerOptions) }

    LazyColumn(
        modifier = Modifier.fillMaxSize().statusBarsPadding().navigationBarsPadding().imePadding(),
        contentPadding = PaddingValues(start = 20.dp, end = 20.dp, top = 20.dp, bottom = 28.dp),
        verticalArrangement = Arrangement.spacedBy(18.dp),
    ) {
        item {
            Column(Modifier.fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(5.dp)) {
                Image(
                    painter = painterResource(pairingLogo),
                    contentDescription = "Tater",
                    modifier = Modifier.size(width = 152.dp, height = 88.dp),
                    contentScale = ContentScale.Fit,
                )
                Text("Your Tater, wherever you are.", color = SpudMuted, fontSize = 11.sp)
            }
        }
        item {
            Card(
                colors = CardDefaults.cardColors(containerColor = SpudPanel),
                shape = RoundedCornerShape(16.dp),
                modifier = Modifier.fillMaxWidth(),
            ) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(13.dp)) {
                    if (hasScannedCode) {
                        PairingProfileForm(state, model)
                    } else {
                        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text("Pair with your Tater", fontSize = 15.sp, fontWeight = FontWeight.Medium)
                            Text("Open Spud Link in Tater, then scan the Tater App pairing code.", color = SpudMuted, style = MaterialTheme.typography.bodySmall)
                        }
                        Button(
                            onClick = {
                                scanner.startScan()
                                    .addOnSuccessListener { barcode -> model.applyPairingPayload(barcode.rawValue.orEmpty()) }
                                    .addOnFailureListener { error -> model.reportStatus(error.localizedMessage ?: "QR scanning is unavailable.", true) }
                            },
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Icon(Icons.Default.QrCodeScanner, null)
                            Spacer(Modifier.width(8.dp))
                            Text("Scan pairing code")
                        }
                        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(9.dp)) {
                            HorizontalDivider(Modifier.weight(1f), color = MaterialTheme.colorScheme.outline)
                            Text("or", color = SpudMuted, style = MaterialTheme.typography.labelSmall)
                            HorizontalDivider(Modifier.weight(1f), color = MaterialTheme.colorScheme.outline)
                        }
                        OutlinedButton(onClick = model::startDemoMode, shape = RoundedCornerShape(9.dp), modifier = Modifier.fillMaxWidth()) {
                            Text("Try Demo")
                        }
                    }
                }
            }
        }
        item {
            Row(horizontalArrangement = Arrangement.spacedBy(9.dp), verticalAlignment = Alignment.Top) {
                Icon(Icons.Default.SmartToy, null, tint = SpudOrange, modifier = Modifier.size(18.dp))
                Text(
                    "Your pairing token stays in secure device storage. The app connects directly to your Tater.",
                    color = SpudMuted,
                    style = MaterialTheme.typography.bodySmall,
                )
            }
        }
        if (state.statusText.isNotBlank()) item { StatusBanner(state.statusText, state.statusIsError) }
    }
}

@Composable
private fun PairingProfileForm(state: LittleSpudUiState, model: LittleSpudViewModel) {
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text("Finish pairing", style = MaterialTheme.typography.titleMedium)
        Text("Add your name so Tater knows who’s chatting.", color = SpudMuted, style = MaterialTheme.typography.bodySmall)
    }
    OutlinedTextField(
        value = state.userName,
        onValueChange = model::updateUserName,
        label = { Text("Your name") },
        enabled = !state.isPairing,
        singleLine = true,
        modifier = Modifier.fillMaxWidth(),
    )
    Column(verticalArrangement = Arrangement.spacedBy(5.dp)) {
        Text("Link to a person (optional)", style = MaterialTheme.typography.labelLarge)
        when {
            state.pairingPeopleLoading -> Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                CircularProgressIndicator(Modifier.size(14.dp), strokeWidth = 2.dp)
                Text("Loading Tater People…", color = SpudMuted, style = MaterialTheme.typography.bodySmall)
            }
            state.pairingPeopleUnavailable -> Text(
                if (state.pairingLocalNetworkPermissionDenied)
                    "Allow Local Network access in Android’s app settings to connect over Wi-Fi, then scan again."
                else "People couldn’t be loaded. You can link a person later in Settings.",
                color = SpudMuted, style = MaterialTheme.typography.bodySmall,
            )
            state.pairingPeople.isEmpty() -> Text(
                "No people are set up on this Tater yet.",
                color = SpudMuted, style = MaterialTheme.typography.bodySmall,
            )
            else -> {
                Text("Select a name below, or leave it unselected to skip.", color = SpudMuted, style = MaterialTheme.typography.bodySmall)
                val shape = RoundedCornerShape(10.dp)
                LazyColumn(
                    Modifier.fillMaxWidth().heightIn(max = 192.dp).clip(shape)
                        .background(SpudPanelRaised).border(1.dp, MaterialTheme.colorScheme.outline, shape)
                        .selectableGroup(),
                ) {
                    items(state.pairingPeople, key = { it.id }) { person ->
                        val selected = person.id == state.pairingPersonId
                        Row(
                            Modifier.fillMaxWidth().heightIn(min = 48.dp)
                                .selectable(selected = selected, enabled = !state.isPairing, role = Role.RadioButton) {
                                    model.selectPairingPerson(person.id)
                                }.padding(horizontal = 12.dp, vertical = 8.dp),
                            horizontalArrangement = Arrangement.spacedBy(12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            RadioButton(selected = selected, onClick = null, enabled = !state.isPairing)
                            Text(person.name, style = MaterialTheme.typography.bodyMedium)
                        }
                    }
                }
                if (state.pairingPersonId.isNotEmpty()) {
                    TextButton(onClick = { model.selectPairingPerson("") }, enabled = !state.isPairing) {
                        Text("Clear selection")
                    }
                }
            }
        }
    }
    Button(onClick = model::pair, enabled = state.userName.isNotBlank() && !state.isPairing && !state.pairingLocalNetworkPermissionPending, modifier = Modifier.fillMaxWidth()) {
        if (state.isPairing) {
            CircularProgressIndicator(Modifier.size(16.dp), strokeWidth = 2.dp, color = MaterialTheme.colorScheme.onPrimary)
            Spacer(Modifier.width(8.dp))
        }
        Text(if (state.isPairing) "Connecting…" else "Connect")
    }
    OutlinedButton(onClick = model::cancelPairingSetup, enabled = !state.isPairing, modifier = Modifier.fillMaxWidth()) {
        Text("Use a different QR code")
    }
}

@Composable
private fun MainShell(state: LittleSpudUiState, model: LittleSpudViewModel) {
    val focusManager = LocalFocusManager.current
    val drawerState = rememberDrawerState(initialValue = DrawerValue.Closed)
    val scope = rememberCoroutineScope()
    val lanes = remember {
        listOf(
            LittleSpudLane.HOME,
            LittleSpudLane.CHAT,
            LittleSpudLane.MUSIC,
            LittleSpudLane.SAT_CHAT,
            LittleSpudLane.CAMERAS,
            LittleSpudLane.NOTIFICATIONS,
        )
    }
    val selectDrawerLane: (LittleSpudLane) -> Unit = { lane ->
        if (lane != LittleSpudLane.CHAT) focusManager.clearFocus()
        model.selectLane(lane)
        scope.launch { drawerState.close() }
    }

    ModalNavigationDrawer(
        drawerState = drawerState,
        drawerContent = {
            ModalDrawerSheet(
                modifier = Modifier.width(264.dp).fillMaxHeight(),
                drawerContainerColor = Color.Transparent,
                drawerContentColor = MaterialTheme.colorScheme.onBackground,
            ) {
                Column(
                    Modifier
                        .fillMaxSize()
                        .background(SpudBackgroundSoft)
                        .background(
                            Brush.radialGradient(
                                colors = listOf(SpudOrange.copy(alpha = 0.14f), Color.Transparent),
                                radius = 520f,
                            ),
                        )
                        .statusBarsPadding()
                        .navigationBarsPadding()
                        .padding(start = 14.dp, top = 18.dp, end = 14.dp, bottom = 18.dp),
                ) {
                    Column(Modifier.padding(horizontal = 8.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(
                            state.assistantName,
                            fontFamily = FontFamily.Cursive,
                                fontSize = 21.sp,
                            fontWeight = FontWeight.Medium,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                        )
                        Text("Your assistant", color = SpudMuted, style = MaterialTheme.typography.bodySmall)
                    }
                    Spacer(Modifier.height(22.dp))
                    Row(
                        Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 6.dp)
                            .height(48.dp)
                            .background(SpudPanel, RoundedCornerShape(12.dp))
                            .border(1.dp, MaterialTheme.colorScheme.outline, RoundedCornerShape(12.dp))
                            .padding(horizontal = 12.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(9.dp),
                    ) {
                        Box(Modifier.size(7.dp).clip(CircleShape).background(if (state.hubConnected) SpudGreen else SpudMuted))
                        Text(
                            when {
                                state.isDemo -> "Demo mode"
                                !state.hubConnected -> "Not connected"
                                state.session?.displayRoute?.name == "HOME" -> "Connected to Home"
                                state.session?.displayRoute?.name == "AWAY" -> "Connected through Tater Tunnel"
                                else -> "Connected to Tater"
                            },
                            style = MaterialTheme.typography.bodySmall,
                            color = SpudMuted,
                        )
                    }
                    Spacer(Modifier.height(16.dp))

                    Column(
                        modifier = Modifier.weight(1f).verticalScroll(rememberScrollState()),
                        verticalArrangement = Arrangement.spacedBy(5.dp),
                    ) {
                        lanes.forEach { lane ->
                            DrawerLaneRow(
                                lane = lane,
                                selected = lane == state.activeLane,
                                unreadCount = state.notificationUnreadCount,
                                onSelect = selectDrawerLane,
                            )
                        }
                    }

                    Spacer(Modifier.height(12.dp))
                    DrawerLaneRow(
                        lane = LittleSpudLane.SETTINGS,
                        selected = state.activeLane == LittleSpudLane.SETTINGS,
                        onSelect = selectDrawerLane,
                    )
                    Spacer(Modifier.height(6.dp))
                    HorizontalDivider(color = MaterialTheme.colorScheme.outline)
                    Text(
                        "Home connection is preferred automatically. Tater Tunnel takes over when you are away.",
                        color = SpudMuted,
                        style = MaterialTheme.typography.labelSmall,
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 14.dp),
                    )
                    NavigationBrandFooter()
                }
            }
        },
    ) {
        Scaffold(
            topBar = {
                Column(Modifier.background(MaterialTheme.colorScheme.background).statusBarsPadding()) {
                    Row(
                        Modifier.fillMaxWidth().padding(start = 14.dp, end = 14.dp, top = 8.dp, bottom = 10.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                    ) {
                        IconButton(
                            onClick = { scope.launch { drawerState.open() } },
                            modifier = Modifier.size(40.dp).background(SpudPanel, RoundedCornerShape(11.dp)).border(1.dp, MaterialTheme.colorScheme.outline, RoundedCornerShape(11.dp)),
                        ) { Icon(Icons.Default.Menu, "Open navigation menu", Modifier.size(18.dp), tint = SpudMuted) }
                        Column(Modifier.weight(1f), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(3.dp)) {
                            Text(
                                when (state.activeLane) {
                                    LittleSpudLane.NOTIFICATIONS -> "Notifications"
                                    LittleSpudLane.CHAT -> state.assistantName
                                    LittleSpudLane.HOME -> "Home"
                                    LittleSpudLane.MUSIC -> "Music"
                                    LittleSpudLane.SAT_CHAT -> "Sat Chat"
                                    LittleSpudLane.CAMERAS -> "Cameras"
                                    LittleSpudLane.SETTINGS -> "Settings"
                                },
                                fontSize = 17.sp, fontWeight = FontWeight.Medium, maxLines = 1,
                            )
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                                Box(Modifier.size(6.dp).clip(CircleShape).background(if (state.hubConnected) SpudGreen else SpudMuted))
                                Text("${state.connectionText} · ${state.assistantName}", fontSize = 10.sp, color = SpudMuted, maxLines = 1)
                            }
                        }
                        IconButton(
                            onClick = { model.selectLane(LittleSpudLane.SETTINGS) },
                            modifier = Modifier.size(40.dp).background(SpudPanel, RoundedCornerShape(11.dp)).border(1.dp, MaterialTheme.colorScheme.outline, RoundedCornerShape(11.dp)),
                        ) { Icon(Icons.Default.Settings, "Settings", Modifier.size(18.dp), tint = SpudMuted) }
                    }
                    HorizontalDivider(color = MaterialTheme.colorScheme.outline)
                }
            },
            containerColor = MaterialTheme.colorScheme.background,
        ) { padding ->
            Box(
                Modifier
                    .fillMaxSize()
                    .padding(padding)
                    .background(
                        Brush.radialGradient(
                            colors = listOf(SpudOrange.copy(alpha = 0.08f), Color.Transparent),
                            radius = 720f,
                        ),
                    ),
            ) {
                Column(Modifier.fillMaxSize()) {
                    Box(Modifier.weight(1f)) {
                        when (state.activeLane) {
                            LittleSpudLane.NOTIFICATIONS -> NotificationsScreen(state, model)
                            LittleSpudLane.CHAT -> ChatScreen(state, model)
                            LittleSpudLane.HOME -> HomeScreen(state, model)
                            LittleSpudLane.MUSIC -> MusicScreen(state, model)
                            LittleSpudLane.SAT_CHAT -> SatChatScreen(state, model)
                            LittleSpudLane.CAMERAS -> CamerasScreen(state, model)
                            LittleSpudLane.SETTINGS -> SettingsScreen(state, model)
                        }
                    }
                    if (state.activeLane == LittleSpudLane.MUSIC) {
                        MusicSectionPlayer(state, model)
                    }
                }
            }
        }
    }
}

@Composable
private fun DrawerLaneRow(
    lane: LittleSpudLane,
    selected: Boolean,
    unreadCount: Int = 0,
    onSelect: (LittleSpudLane) -> Unit,
) {
    val (title, icon) = when (lane) {
        LittleSpudLane.HOME -> "Home" to Icons.Default.Home
        LittleSpudLane.CHAT -> "Chat" to Icons.Default.ChatBubble
        LittleSpudLane.MUSIC -> "Music" to Icons.Default.MusicNote
        LittleSpudLane.SAT_CHAT -> "Sat Chat" to Icons.Default.Mic
        LittleSpudLane.CAMERAS -> "Cameras" to Icons.Default.CameraAlt
        LittleSpudLane.NOTIFICATIONS -> "Notifications" to Icons.Default.Notifications
        LittleSpudLane.SETTINGS -> "Settings" to Icons.Default.Settings
    }
    val shape = RoundedCornerShape(11.dp)
    Row(
        Modifier
            .fillMaxWidth()
            .height(52.dp)
            .background(if (selected) SpudOrange.copy(alpha = 0.10f) else Color.Transparent, shape)
            .border(1.dp, if (selected) SpudOrange.copy(alpha = 0.45f) else Color.Transparent, shape)
            .clickable { onSelect(lane) }
            .padding(horizontal = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Icon(icon, null, tint = if (selected) SpudOrange else SpudMuted, modifier = Modifier.size(20.dp))
        Text(title, color = if (selected) SpudOrangeLight else SpudMuted, modifier = Modifier.weight(1f), fontSize = 12.sp)
        if (lane == LittleSpudLane.NOTIFICATIONS && unreadCount > 0) {
            Box(
                Modifier.background(SpudOrange, RoundedCornerShape(6.dp)).padding(horizontal = 7.dp, vertical = 4.dp),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    unreadCount.coerceAtMost(99).toString(),
                    color = SpudOnAccent,
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.SemiBold,
                )
            }
        }
    }
}

@Composable
private fun NavigationBrandFooter() {
    Column(
        modifier = Modifier.fillMaxWidth().padding(top = 2.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(5.dp),
    ) {
        Image(
            painter = painterResource(if (LocalTaterTheme.current.isLight) R.drawable.tater_logo_light else R.drawable.tater_logo_primary),
            contentDescription = "Tater",
            modifier = Modifier.size(width = 120.dp, height = 60.dp),
            contentScale = ContentScale.Fit,
        )
        Text(
            "Tater v${BuildConfig.VERSION_NAME}",
            color = SpudMuted,
            fontSize = 10.sp,
            textAlign = TextAlign.Center,
        )
    }
}

@Composable
private fun SatChatScreen(state: LittleSpudUiState, model: LittleSpudViewModel) {
    val context = LocalContext.current
    var pendingParticipant by remember { mutableStateOf<com.tatertotterson.littlespud.android.model.SatChatParticipant?>(null) }
    val satChatPermissions = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { permissions ->
        val participant = pendingParticipant
        pendingParticipant = null
        val audioGranted = permissions[Manifest.permission.RECORD_AUDIO] == true || ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
        val cameraGranted = participant?.video != true || permissions[Manifest.permission.CAMERA] == true || ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED
        if (audioGranted && cameraGranted && participant != null) model.startSatChat(participant)
        else model.reportStatus(
            if (participant?.video == true) "Microphone and camera access are required for video Sat Chat." else "Microphone access is required for Sat Chat.",
            isError = true,
        )
    }
    fun connect(participant: com.tatertotterson.littlespud.android.model.SatChatParticipant) {
        val hasAudio = ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
        val hasCamera = !participant.video || ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED
        if (hasAudio && hasCamera) {
            model.startSatChat(participant)
        } else {
            pendingParticipant = participant
            satChatPermissions.launch(
                buildList {
                    if (!hasAudio) add(Manifest.permission.RECORD_AUDIO)
                    if (!hasCamera) add(Manifest.permission.CAMERA)
                }.toTypedArray()
            )
        }
    }
    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(horizontal = 14.dp, vertical = 18.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        val call = state.satChat.call
        item {
            Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text("SATELLITE NETWORK", color = SpudOrange, style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.Bold, letterSpacing = 1.1.sp)
                Text(if (call == null) "Connected displays" else "Live connection", style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Medium)
                Text(
                    if (call == null) "Choose a satellite for an immediate private connection." else "Audio and video stay on your Tater network.",
                    color = SpudMuted,
                    style = MaterialTheme.typography.bodyMedium,
                )
            }
        }
        if (call != null) {
            item {
                Card(
                    colors = CardDefaults.cardColors(containerColor = SpudPanel),
                    border = androidx.compose.foundation.BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
                    shape = RoundedCornerShape(14.dp),
                ) {
                    Column(
                        modifier = Modifier.fillMaxWidth().padding(14.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(12.dp),
                    ) {
                        if (call.mode.equals("video", true)) {
                            val frame = state.satChatRemoteVideoFrame
                            val bitmap = remember(frame) {
                                frame?.let { BitmapFactory.decodeByteArray(it, 0, it.size)?.asImageBitmap() }
                            }
                            if (bitmap != null) {
                                Image(
                                    bitmap = bitmap,
                                    contentDescription = "Sat Chat video",
                                    modifier = Modifier.fillMaxWidth().height(260.dp).clip(RoundedCornerShape(18.dp)),
                                    contentScale = ContentScale.Crop,
                                )
                            } else {
                                Icon(Icons.Default.GraphicEq, null, tint = SpudGreen, modifier = Modifier.size(56.dp))
                                Text("Waiting for camera", color = SpudMuted)
                            }
                        } else {
                            Icon(Icons.Default.GraphicEq, null, tint = SpudGreen, modifier = Modifier.size(56.dp))
                        }
                        Text(call.targetName.ifBlank { call.callerName }, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                        Text(if (call.mode.equals("video", true)) "Video + audio · connected immediately" else "Audio · connected immediately", style = MaterialTheme.typography.labelMedium, color = SpudMuted)
                        Button(onClick = model::endSatChat, enabled = !state.satChatLoading, modifier = Modifier.fillMaxWidth()) {
                            Icon(Icons.Default.Close, null)
                            Spacer(Modifier.width(8.dp))
                            Text("End Sat Chat")
                        }
                    }
                }
            }
        } else {
            if (state.satChat.participants.isEmpty() && !state.satChatLoading) {
                item { Text("No Sat Chat satellites are available.", color = SpudMuted, modifier = Modifier.fillMaxWidth().padding(vertical = 28.dp)) }
            }
            items(state.satChat.participants, key = { it.id }) { participant ->
                Card(
                    modifier = Modifier.fillMaxWidth().clickable(
                        enabled = !participant.busy && !state.satChatLoading,
                        onClick = { connect(participant) },
                    ),
                    colors = CardDefaults.cardColors(containerColor = SpudPanel),
                    border = androidx.compose.foundation.BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
                    shape = RoundedCornerShape(12.dp),
                ) {
                    Row(Modifier.fillMaxWidth().padding(12.dp), verticalAlignment = Alignment.CenterVertically) {
                        Box(Modifier.size(40.dp).background(SpudOrange.copy(alpha = 0.10f), RoundedCornerShape(11.dp)), contentAlignment = Alignment.Center) {
                            Icon(Icons.Default.GraphicEq, null, tint = if (participant.busy) SpudMuted else SpudOrange, modifier = Modifier.size(19.dp))
                        }
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text(participant.name, fontWeight = FontWeight.SemiBold, style = MaterialTheme.typography.bodyMedium)
                            Text(if (participant.busy) "Busy" else if (participant.video) "Video + audio available" else "Audio available", style = MaterialTheme.typography.labelMedium, color = SpudMuted)
                        }
                        Text("Connect", color = if (participant.busy) SpudMuted else SpudOrange, fontWeight = FontWeight.SemiBold)
                    }
                }
            }
        }
        if (state.satChatError.isNotBlank()) {
            item { StatusBanner(state.satChatError, true) }
        }
    }
}

@Composable
private fun ChatScreen(state: LittleSpudUiState, model: LittleSpudViewModel) {
    val context = LocalContext.current
    val density = LocalDensity.current
    val listState = rememberLazyListState()
    val keyboardVisible = WindowInsets.ime.getBottom(density) > 0
    val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri -> uri?.let(model::addAttachment) }
    val microphonePermission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        if (granted) model.toggleVoiceInput()
        else model.reportStatus("Microphone access is blocked in Android Settings.", isError = true)
    }
    LaunchedEffect(state.messages.size, state.messages.lastOrNull()?.content?.length) {
        if (state.messages.isNotEmpty()) listState.animateScrollToItem(state.messages.lastIndex)
    }
    LaunchedEffect(keyboardVisible) {
        if (keyboardVisible && state.messages.isNotEmpty()) {
            listState.scrollToItem(state.messages.lastIndex)
        }
    }
    Column(Modifier.fillMaxSize().imePadding()) {
        if (state.statusText.isNotBlank() && state.statusIsError) {
            StatusBanner(state.statusText, true, Modifier.padding(horizontal = 12.dp, vertical = 4.dp))
        }
        LazyColumn(
            state = listState,
            modifier = Modifier.weight(1f).fillMaxWidth(),
            contentPadding = PaddingValues(horizontal = 14.dp, vertical = 12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            if (state.messages.isEmpty()) item { EmptyChat(state.assistantName) }
            items(state.messages, key = { it.id }) { MessageBubble(it, state.assistantName) }
        }
        if (state.pendingAttachments.isNotEmpty()) {
            Row(Modifier.fillMaxWidth().padding(horizontal = 12.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                state.pendingAttachments.forEach { attachment ->
                    AssistChip(
                        onClick = { model.removeAttachment(attachment.id) },
                        label = { Text(attachment.displayName, maxLines = 1, overflow = TextOverflow.Ellipsis) },
                        trailingIcon = { Icon(Icons.Default.Close, "Remove", Modifier.size(16.dp)) },
                    )
                }
            }
        }
        if (state.speechStatus.isNotBlank()) {
            Row(
                Modifier.fillMaxWidth().background(SpudPanel).padding(horizontal = 14.dp, vertical = 6.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                Icon(Icons.Default.GraphicEq, null, Modifier.size(18.dp), tint = SpudOrange)
                Text(state.speechStatus, style = MaterialTheme.typography.labelMedium, color = SpudMuted)
            }
        }
        Row(
            Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 8.dp).background(SpudPanel, RoundedCornerShape(14.dp)).border(1.dp, MaterialTheme.colorScheme.outline, RoundedCornerShape(14.dp)).padding(8.dp),
            verticalAlignment = Alignment.Bottom,
            horizontalArrangement = Arrangement.spacedBy(7.dp),
        ) {
            IconButton(onClick = { picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }, modifier = Modifier.size(38.dp).background(SpudPanelRaised, RoundedCornerShape(9.dp))) {
                Icon(Icons.Default.Add, "Attach image", Modifier.size(17.dp), tint = SpudMuted)
            }
            BasicTextField(
                value = state.draft,
                onValueChange = model::updateDraft,
                textStyle = MaterialTheme.typography.bodyMedium.copy(color = MaterialTheme.colorScheme.onBackground, fontSize = 12.sp),
                cursorBrush = SolidColor(SpudOrangeLight),
                decorationBox = { field ->
                    Box {
                        if (state.draft.isEmpty()) Text("Message ${state.assistantName}", color = SpudMuted, fontSize = 12.sp)
                        field()
                    }
                },
                modifier = Modifier.weight(1f).heightIn(min = 38.dp).padding(horizontal = 3.dp, vertical = 7.dp),
                maxLines = 5,
                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Send),
                keyboardActions = KeyboardActions(onSend = { if (state.canSend) model.sendMessage() }),
            )
            FilledIconButton(
                onClick = {
                    if (state.canSend) {
                        model.sendMessage()
                    } else {
                        if (state.isVoiceRecording || state.isVoiceSubmitting || ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
                            model.toggleVoiceInput()
                        } else {
                            microphonePermission.launch(Manifest.permission.RECORD_AUDIO)
                        }
                    }
                },
                enabled = state.canSend || state.canUseVoiceInput || state.isVoiceRecording || state.isVoiceSubmitting,
                modifier = Modifier.size(38.dp),
                shape = RoundedCornerShape(9.dp),
            ) {
                Icon(
                    if (state.canSend) Icons.AutoMirrored.Filled.Send else if (state.isVoiceSubmitting) Icons.Default.GraphicEq else Icons.Default.Mic,
                    if (state.canSend) "Send" else when {
                        state.isVoiceRecording -> "Stop voice input"
                        state.isVoiceSubmitting -> "Cancel voice input"
                        else -> "Start voice input"
                    },
                )
            }
        }
    }
}

@Composable
private fun EmptyChat(assistantName: String) {
    Column(
        Modifier.fillMaxWidth().padding(vertical = 72.dp, horizontal = 32.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Icon(Icons.Default.SmartToy, null, Modifier.size(54.dp), tint = SpudOrange)
        Text("Talk with $assistantName", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        Text("Ask a question, use a Tater tool, or attach an image.", color = SpudMuted)
    }
}

@Composable
private fun MessageBubble(message: LittleSpudMessage, assistantName: String) {
    if (message.kind == "tool_notice") {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.Center) {
            AssistChip(onClick = {}, label = { Text(message.content) }, leadingIcon = { Icon(Icons.Default.SmartToy, null, Modifier.size(16.dp)) })
        }
        return
    }
    val isUser = message.role == LittleSpudRole.USER
    Row(Modifier.fillMaxWidth(), horizontalArrangement = if (isUser) Arrangement.End else Arrangement.Start) {
        Column(Modifier.fillMaxWidth(0.88f), horizontalAlignment = if (isUser) Alignment.End else Alignment.Start) {
            Card(
                colors = CardDefaults.cardColors(
                    containerColor = when {
                        message.kind == "error" -> SpudDanger.copy(alpha = 0.18f)
                        isUser -> SpudOrange
                        else -> SpudPanel
                    },
                ),
                shape = RoundedCornerShape(12.dp),
            ) {
                Column(Modifier.padding(horizontal = 12.dp, vertical = 11.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    if (message.content.isNotBlank()) Text(message.content, color = if (isUser) SpudOnAccent else MaterialTheme.colorScheme.onBackground, style = MaterialTheme.typography.bodySmall.copy(fontSize = 12.sp, lineHeight = 18.sp))
                    message.attachments.forEach { AttachmentView(it) }
                    if (message.kind == "streaming" && message.content.isBlank()) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            CircularProgressIndicator(Modifier.size(16.dp), strokeWidth = 2.dp)
                            Spacer(Modifier.width(8.dp)); Text("Thinking…", color = SpudMuted)
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun AttachmentView(attachment: LittleSpudAttachment) {
    val dataBitmap = remember(attachment.dataUrl) {
        attachment.dataUrl.takeIf { it.startsWith("data:image") }?.substringAfter("base64,", "")?.takeIf { it.isNotBlank() }?.let { encoded ->
            runCatching {
                val bytes = Base64.decode(encoded, Base64.DEFAULT)
                android.graphics.BitmapFactory.decodeByteArray(bytes, 0, bytes.size)?.asImageBitmap()
            }.getOrNull()
        }
    }
    when {
        dataBitmap != null -> Image(dataBitmap, attachment.displayName, Modifier.fillMaxWidth().height(210.dp).clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.Crop)
        attachment.previewUrl.isNotBlank() && attachment.type.startsWith("image/") -> AsyncImage(
            model = attachment.previewUrl,
            contentDescription = attachment.displayName,
            modifier = Modifier.fillMaxWidth().height(210.dp).clip(RoundedCornerShape(12.dp)),
            contentScale = ContentScale.Crop,
        )
        else -> AssistChip(onClick = {}, label = { Text(attachment.displayName) }, leadingIcon = { Icon(Icons.Default.AttachFile, null) })
    }
}

@Composable
private fun NotificationsScreen(state: LittleSpudUiState, model: LittleSpudViewModel) {
    val listState = rememberLazyListState()
    LaunchedEffect(state.notifications.size) {
        if (state.notifications.isNotEmpty()) {
            listState.scrollToItem(state.notifications.lastIndex)
        }
    }
    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        state = listState,
        contentPadding = PaddingValues(14.dp),
        verticalArrangement = Arrangement.spacedBy(9.dp),
    ) {
        item {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Bottom) {
                Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text("INBOX", color = SpudOrangeLight, fontSize = 10.sp, letterSpacing = 1.15.sp)
                    Text("Today", fontSize = 20.sp, fontWeight = FontWeight.Medium)
                }
                TextButton(onClick = model::markNotificationsRead, contentPadding = PaddingValues(0.dp)) { Text("Mark all read", fontSize = 11.sp, color = SpudOrangeLight) }
            }
        }
        if (state.notifications.isEmpty()) item {
            Column(Modifier.fillMaxWidth().padding(vertical = 80.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                Icon(Icons.Default.Notifications, null, Modifier.size(52.dp), tint = SpudMuted)
                Spacer(Modifier.height(12.dp))
                Text("No notifications yet", style = MaterialTheme.typography.titleLarge)
                Text("Tater alerts will appear here.", color = SpudMuted)
            }
        }
        items(state.notifications, key = { it.id }) { notification ->
            val urgent = notification.notificationPriority.equals("urgent", true) || notification.notificationPriority.equals("high", true)
            val title = notification.notificationTitle?.ifBlank { "Tater alert" } ?: "Tater alert"
            val detail = notification.notificationDisplayBody.takeUnless { it == title }.orEmpty()
            val faceIdSummary = notification.notificationFaceIdSummary
            val faceIdColor = if (faceIdSummary?.contains("recognized", ignoreCase = true) == true) SpudGreen else SpudOrange
            Card(
                colors = CardDefaults.cardColors(containerColor = if (urgent) SpudDanger.copy(alpha = 0.13f) else SpudPanel),
                border = androidx.compose.foundation.BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
                shape = RoundedCornerShape(14.dp),
                modifier = Modifier.fillMaxWidth(),
            ) {
                if (notification.attachments.isNotEmpty()) {
                    NotificationAttachmentPreview(notification.attachments, state.session, NotificationMediaCaption(title, detail))
                }
                Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(9.dp)) {
                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Top, horizontalArrangement = Arrangement.spacedBy(11.dp)) {
                        if (notification.attachments.isEmpty()) {
                        Box(
                            Modifier.size(38.dp).background((if (urgent) SpudDanger else SpudOrange).copy(alpha = 0.12f), RoundedCornerShape(10.dp)),
                            contentAlignment = Alignment.Center,
                        ) {
                            Icon(Icons.Default.Notifications, null, tint = if (urgent) SpudDanger else SpudOrange, modifier = Modifier.size(17.dp))
                        }
                        }
                        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                            Text(title, fontSize = 12.sp, fontWeight = FontWeight.Medium)
                            if (detail.isNotBlank()) {
                                Text(detail, color = SpudMuted, fontSize = 10.sp, maxLines = 3, overflow = TextOverflow.Ellipsis)
                            }
                        }
                        Text(DateFormat.getTimeInstance(DateFormat.SHORT).format(Date(notification.createdAt)), fontSize = 9.sp, color = if (urgent) SpudDanger else SpudMuted)
                    }
                    if (faceIdSummary != null) {
                        Row(
                            Modifier
                                .fillMaxWidth()
                                .clip(RoundedCornerShape(11.dp))
                                .background(faceIdColor.copy(alpha = 0.1f))
                                .padding(horizontal = 11.dp, vertical = 9.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(8.dp),
                        ) {
                            Icon(Icons.Default.Face, null, Modifier.size(18.dp), tint = faceIdColor)
                            Text(
                                faceIdSummary,
                                color = faceIdColor,
                                style = MaterialTheme.typography.labelMedium,
                                fontWeight = FontWeight.SemiBold,
                                modifier = Modifier.weight(1f),
                            )
                        }
                    }
                }
            }
        }
    }
}

private fun routedSpudLinkMediaUrls(storedValue: String, session: LittleSpudSession?): List<String> {
    val raw = storedValue.trim()
    if (raw.isBlank()) return emptyList()
    val stored = runCatching { Uri.parse(raw) }.getOrNull() ?: return listOf(raw)
    val path = stored.encodedPath.orEmpty()
    if (session == null || !path.contains("/api/spudlink/")) return listOf(raw)

    val bases = listOf(session.hubUrl, session.homeHubUrl, session.awayHubUrl)
    return bases.mapNotNull { baseValue ->
        val base = baseValue.trim().trimEnd('/')
        if (base.isBlank()) return@mapNotNull null
        runCatching {
            Uri.parse("$base/${path.trimStart('/')}").buildUpon().apply {
                stored.queryParameterNames.filter { it != "token" }.forEach { name ->
                    stored.getQueryParameters(name).forEach { value -> appendQueryParameter(name, value) }
                }
                appendQueryParameter("token", session.token)
            }.build().toString()
        }.getOrNull()
    }.distinct().ifEmpty { listOf(raw) }
}

private data class NotificationMediaCaption(val title: String, val detail: String)

@Composable
private fun NotificationAttachmentPreview(
    attachments: List<LittleSpudAttachment>,
    session: LittleSpudSession?,
    caption: NotificationMediaCaption,
) {
    var expanded by rememberSaveable(attachments.size) { mutableStateOf(false) }
    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
        attachments.take(if (expanded) attachments.size else 1).forEach { attachment ->
            key(attachment.id) { NotificationAttachment(attachment, session, caption) }
        }
        if (attachments.size > 1) {
            TextButton(onClick = { expanded = !expanded }, modifier = Modifier.padding(start = 4.dp)) {
                Text(if (expanded) "Show fewer attachments" else "View ${attachments.size - 1} more")
            }
        }
    }
}

@Composable
private fun NotificationAttachment(
    attachment: LittleSpudAttachment,
    session: LittleSpudSession?,
    caption: NotificationMediaCaption,
) {
    val routedUrls = remember(attachment.previewUrl, session) {
        routedSpudLinkMediaUrls(attachment.previewUrl, session)
    }
    val dataBitmap = remember(attachment.dataUrl) {
        attachment.dataUrl.takeIf { it.startsWith("data:image/", ignoreCase = true) }
            ?.substringAfter("base64,", "")
            ?.takeIf { it.isNotBlank() }
            ?.let { encoded ->
                runCatching {
                    val bytes = Base64.decode(encoded, Base64.DEFAULT)
                    android.graphics.BitmapFactory.decodeByteArray(bytes, 0, bytes.size)?.asImageBitmap()
                }.getOrNull()
            }
    }
    val mediaType = attachment.type.lowercase()
    val extensions = listOf(attachment.name, attachment.previewUrl).map {
        it.substringBefore('?').substringBefore('#').substringAfterLast('.', "").lowercase()
    }
    val isVideo = mediaType.startsWith("video/") ||
        (!mediaType.startsWith("image/") && extensions.any { it in setOf("mp4", "m4v", "webm", "mov") })
    val isImage = dataBitmap != null || mediaType.startsWith("image/") ||
        extensions.any { it in setOf("jpg", "jpeg", "png", "gif", "webp") }
    when {
        isVideo -> NotificationVideoPreview(routedUrls, dataBitmap, attachment.expiresAt, caption)
        isImage -> NotificationPhotoPreview(routedUrls, dataBitmap, caption)
        else -> AttachmentView(attachment)
    }
}

@Composable
private fun NotificationPhotoPreview(
    urls: List<String>,
    suppliedImage: ImageBitmap?,
    caption: NotificationMediaCaption,
) {
    var fullScreen by rememberSaveable { mutableStateOf(false) }
    val canOpen = suppliedImage != null || urls.isNotEmpty()

    Box(
        Modifier
            .fillMaxWidth()
            .height(138.dp)
            .clip(RoundedCornerShape(12.dp))
            .background(Color.Black)
            .clickable(enabled = canOpen, onClickLabel = "View full photo", role = Role.Button) { fullScreen = true },
    ) {
        NotificationPhotoContent(urls, suppliedImage, ContentScale.Crop)
        if (canOpen) {
            Icon(
                Icons.Default.OpenInFull,
                contentDescription = null,
                tint = Color.White,
                modifier = Modifier.align(Alignment.BottomEnd).padding(8.dp)
                    .background(Color.Black.copy(alpha = 0.7f), CircleShape).padding(8.dp).size(12.dp),
            )
        }
    }

    if (fullScreen) {
        FullScreenNotificationMedia(caption, closeLabel = "Close photo", onDismiss = { fullScreen = false }) {
            NotificationPhotoContent(urls, suppliedImage, ContentScale.Fit, zoomable = true)
        }
    }
}

@Composable
private fun NotificationPhotoContent(
    urls: List<String>,
    suppliedImage: ImageBitmap?,
    contentScale: ContentScale,
    zoomable: Boolean = false,
) {
    var routeIndex by remember(urls) { mutableStateOf(0) }
    var loaded by remember(urls) { mutableStateOf(false) }
    var aspectRatio by remember(urls, suppliedImage) { mutableStateOf<Float?>(null) }

    Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
        val url = urls.getOrNull(routeIndex)
        when {
            suppliedImage != null -> {
                if (zoomable) {
                    NotificationZoomViewport(
                        label = "Notification photo",
                        aspectRatio = suppliedImage.width.toFloat() / suppliedImage.height,
                    ) { modifier ->
                        Image(suppliedImage, null, modifier, contentScale = ContentScale.Fit)
                    }
                } else {
                    Image(suppliedImage, "Notification photo", Modifier.fillMaxSize(), contentScale = contentScale)
                }
            }
            url != null -> {
                key(url) {
                    val context = LocalContext.current
                    val model = remember(context, url, zoomable) {
                        // Keep more detail for inspection without loading a full-size thumbnail in the inbox.
                        if (zoomable) ImageRequest.Builder(context).data(url).size(3072, 3072).build() else url
                    }
                    val photo: @Composable (Modifier) -> Unit = { modifier ->
                        AsyncImage(
                            model = model,
                            contentDescription = if (zoomable) null else "Notification photo",
                            contentScale = contentScale,
                            modifier = modifier,
                            onSuccess = { success ->
                                loaded = true
                                val image = success.result.image
                                if (zoomable && image.width > 0 && image.height > 0) {
                                    aspectRatio = image.width.toFloat() / image.height
                                }
                            },
                            onError = { if (urls.getOrNull(routeIndex) == url) routeIndex += 1 },
                        )
                    }
                    if (zoomable) {
                        NotificationZoomViewport(label = "Notification photo", aspectRatio = aspectRatio, content = photo)
                    } else {
                        photo(Modifier.fillMaxSize())
                    }
                }
                if (!loaded) CircularProgressIndicator(Modifier.size(22.dp), strokeWidth = 2.dp)
            }
            else -> Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Text("Photo unavailable", color = Color.White, style = MaterialTheme.typography.bodySmall)
                if (urls.isNotEmpty()) TextButton(onClick = {
                    loaded = false
                    aspectRatio = null
                    routeIndex = 0
                }) { Text("Retry") }
            }
        }
    }
}

@Composable
private fun NotificationVideoPreview(
    urls: List<String>,
    suppliedSnapshot: ImageBitmap?,
    expiresAt: Long?,
    caption: NotificationMediaCaption,
) {
    var fullScreen by rememberSaveable(urls) { mutableStateOf(false) }
    val expired = expiresAt != null && expiresAt <= System.currentTimeMillis()
    val unavailable = expired || urls.isEmpty()

    Box(
        Modifier
            .fillMaxWidth()
            .height(138.dp)
            .clip(RoundedCornerShape(12.dp))
            .background(Color.Black)
            .clickable(enabled = !unavailable, onClickLabel = "Play video clip", role = Role.Button) { fullScreen = true },
        contentAlignment = Alignment.Center,
    ) {
        if (unavailable) {
            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(5.dp)) {
                Icon(Icons.Default.PlayCircle, null, Modifier.size(30.dp), tint = SpudMuted)
                Text("Video unavailable or expired", color = Color.White.copy(alpha = 0.82f), style = MaterialTheme.typography.labelMedium)
            }
        } else if (suppliedSnapshot != null) {
            Image(
                bitmap = suppliedSnapshot,
                contentDescription = "Video clip snapshot",
                modifier = Modifier.fillMaxSize(),
                contentScale = ContentScale.Crop,
            )
        } else {
            Text("Video clip", color = Color.White.copy(alpha = 0.82f), style = MaterialTheme.typography.labelMedium)
        }
        if (!unavailable) {
            Box(
                Modifier
                    .align(Alignment.Center)
                    .clip(CircleShape)
                    .background(Color.Black.copy(alpha = 0.72f))
                    .padding(10.dp),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    Icons.Default.PlayCircle,
                    contentDescription = null,
                    modifier = Modifier.size(30.dp),
                    tint = SpudOrange,
                )
            }
        }
    }

    if (fullScreen) {
        FullScreenNotificationVideo(
            urls = urls,
            caption = caption,
            expiresAt = expiresAt,
            onDismiss = { fullScreen = false },
        )
    }
}

@Composable
private fun FullScreenNotificationMedia(
    caption: NotificationMediaCaption,
    closeLabel: String,
    onDismiss: () -> Unit,
    content: @Composable BoxScope.() -> Unit,
) {
    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false),
    ) {
        Column(Modifier.fillMaxSize().background(Color.Black).safeDrawingPadding()) {
            Row(
                Modifier.fillMaxWidth().background(SpudPanel).padding(horizontal = 14.dp, vertical = 8.dp),
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                verticalAlignment = Alignment.Top,
            ) {
                Column(
                    Modifier.weight(1f).heightIn(max = 112.dp).verticalScroll(rememberScrollState()).padding(vertical = 6.dp),
                    verticalArrangement = Arrangement.spacedBy(4.dp),
                ) {
                    Text(caption.title, color = Color.White, fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
                    if (caption.detail.isNotBlank()) Text(caption.detail, color = SpudMuted, fontSize = 12.sp)
                }
                IconButton(onClick = onDismiss, modifier = Modifier.background(Color.White.copy(alpha = 0.12f), CircleShape)) {
                    Icon(Icons.Default.Close, closeLabel, tint = Color.White)
                }
            }
            Box(Modifier.fillMaxWidth().weight(1f), content = content)
        }
    }
}

@Composable
private fun FullScreenNotificationVideo(
    urls: List<String>,
    caption: NotificationMediaCaption,
    expiresAt: Long?,
    onDismiss: () -> Unit,
) {
    var currentIndex by rememberSaveable(urls) { mutableStateOf(0) }
    var unavailable by rememberSaveable(urls) { mutableStateOf(false) }
    val url = urls.getOrNull(currentIndex)
    val expired = expiresAt != null && expiresAt <= System.currentTimeMillis()

    FullScreenNotificationMedia(caption, closeLabel = "Close video", onDismiss = onDismiss) {
        if (!unavailable && !expired && url != null) {
            key(url) {
                ZoomableNotificationVideo(url) {
                    if (currentIndex < urls.lastIndex) currentIndex += 1
                    else unavailable = true
                }
            }
        } else {
            Column(
                Modifier.fillMaxSize(),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center,
            ) {
                Icon(Icons.Default.PlayCircle, null, Modifier.size(42.dp), tint = SpudMuted)
                Spacer(Modifier.height(10.dp))
                Text("Video unavailable or expired", color = Color.White, fontWeight = FontWeight.SemiBold)
                if (!expired && urls.isNotEmpty()) {
                    TextButton(onClick = {
                        currentIndex = 0
                        unavailable = false
                    }) { Text("Retry") }
                }
            }
        }
    }
}

@Composable
private fun SettingsScreen(state: LittleSpudUiState, model: LittleSpudViewModel) {
    var serverPanel by remember(state.session?.token) { mutableStateOf<ServerPanel?>(null) }
    var showPhonePreferences by remember(state.session?.token) { mutableStateOf(false) }
    serverPanel?.let { panel ->
        ServerSettingsPanelScreen(panel, state, model) { serverPanel = null }
        return
    }
    if (showPhonePreferences) {
        PhoneSettingsScreen(state, model) { showPhonePreferences = false }
        return
    }

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        item {
            Column(verticalArrangement = Arrangement.spacedBy(3.dp)) {
                Text("TATER", color = SpudOrange, style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.Bold)
                Text("Settings", fontSize = 20.sp, fontWeight = FontWeight.Medium)
            }
        }
        item { ServerSettingsDirectory(state, model) { serverPanel = it } }
        item {
            Column(verticalArrangement = Arrangement.spacedBy(9.dp)) {
                Text("THIS PHONE", color = SpudOrangeLight, style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.SemiBold)
                Card(
                    onClick = { showPhonePreferences = true },
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = SpudPanel),
                    shape = RoundedCornerShape(16.dp),
                ) {
                    SettingsRow(Icons.Default.PhoneAndroid, "Phone preferences", "Notifications, voice, units and pairing") {
                        Icon(Icons.Default.ChevronRight, null, tint = SpudMuted, modifier = Modifier.size(17.dp))
                    }
                }
            }
        }
    }
}

@Composable
private fun PhoneSettingsScreen(state: LittleSpudUiState, model: LittleSpudViewModel, onBack: () -> Unit) {
    var confirmDisconnect by rememberSaveable { mutableStateOf(false) }
    var personMenuExpanded by remember { mutableStateOf(false) }
    val permissionLauncher = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        model.setNotificationsEnabled(granted)
        if (!granted) model.reportStatus("Notification permission was not granted.", true)
    }
    LaunchedEffect(state.session?.token) { model.refreshPersonSettings() }
    PanelPage("This Phone", onBack) {
        Card(
            colors = CardDefaults.cardColors(containerColor = SpudPanel),
            shape = RoundedCornerShape(16.dp),
        ) {
            SettingsRow(Icons.Default.Home, "Paired Tater", state.session?.let { "${it.hubName} · ${it.displayNodeName}" } ?: "Not paired") {
                Text(
                    if (state.hubConnected) "Online" else "Offline",
                    color = if (state.hubConnected) SpudGreen else SpudMuted,
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.Bold,
                )
            }
            SettingsDivider()
            SettingsRow(Icons.Default.SmartToy, "Linked person", "Identity used by chat and personal features") {
                Box {
                    TextButton(onClick = { personMenuExpanded = true }, enabled = state.personSettings.people.isNotEmpty() && !state.personLinkLoading) {
                        Text(state.personSettings.linkedPersonName.ifBlank { "Choose" }, maxLines = 1)
                    }
                    DropdownMenu(expanded = personMenuExpanded, onDismissRequest = { personMenuExpanded = false }) {
                        state.personSettings.people.forEach { person ->
                            DropdownMenuItem(
                                text = { Text(person.name) },
                                onClick = {
                                    personMenuExpanded = false
                                    if (person.id != state.personSettings.linkedPersonId) model.saveLinkedPerson(person.id)
                                },
                            )
                        }
                    }
                }
            }
            SettingsDivider()
            SettingSwitch(
                icon = Icons.Default.Notifications,
                title = "Notifications",
                description = if (BuildConfig.FIREBASE_CONFIGURED) "Alerts, snapshots, and video clips" else "Firebase setup is required",
                checked = state.notificationsEnabled,
                onCheckedChange = { enabled ->
                    if (enabled && Build.VERSION.SDK_INT >= 33) permissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
                    else model.setNotificationsEnabled(enabled)
                },
            )
            SettingsDivider()
            SettingSwitch(
                icon = Icons.Default.GraphicEq,
                title = "Read replies aloud",
                description = "Tater voice responses",
                checked = state.ttsEnabled,
                onCheckedChange = { model.toggleTts() },
            )
            SettingsDivider()
            SettingsRow(Icons.Default.Settings, "Temperature", "Used throughout Home") {
                Row(Modifier.background(SpudPanelRaised, RoundedCornerShape(7.dp)).padding(2.dp), horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    TemperatureUnitPreference.entries.forEach { preference ->
                        val selected = state.temperatureUnitPreference == preference
                        Box(
                            Modifier.width(29.dp).height(27.dp)
                                .background(if (selected) SpudOrangeLight else Color.Transparent, RoundedCornerShape(5.dp))
                                .clickable { model.setTemperatureUnitPreference(preference) },
                            contentAlignment = Alignment.Center,
                        ) { Text(preference.label, fontSize = 10.sp, color = if (selected) SpudOnAccent else SpudMuted) }
                    }
                }
            }
        }
        if (state.personLinkError.isNotBlank()) {
            Text(state.personLinkError, style = MaterialTheme.typography.bodySmall, color = SpudDanger)
        }
        OutlinedButton(onClick = { confirmDisconnect = true }, modifier = Modifier.fillMaxWidth()) {
            Text("Forget pairing", color = SpudDanger)
        }
        Spacer(Modifier.height(12.dp))
    }
    if (confirmDisconnect) AlertDialog(
        onDismissRequest = { confirmDisconnect = false },
        title = { Text("Forget this Tater?") },
        text = { Text("This removes the pairing token, local chat history, notifications, and push registration from this Android device.") },
        confirmButton = { TextButton(onClick = { confirmDisconnect = false; model.disconnect() }) { Text("Forget", color = SpudDanger) } },
        dismissButton = { TextButton(onClick = { confirmDisconnect = false }) { Text("Cancel") } },
    )
}

@Composable
private fun SettingsRow(
    icon: ImageVector,
    title: String,
    description: String,
    trailing: @Composable () -> Unit,
) {
    Row(
        Modifier.fillMaxWidth().heightIn(min = 58.dp).padding(horizontal = 13.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Box(Modifier.size(34.dp), contentAlignment = Alignment.Center) {
            Icon(icon, null, tint = SpudOrangeLight, modifier = Modifier.size(17.dp))
        }
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(title, fontWeight = FontWeight.Medium, fontSize = 12.sp)
            Text(description, fontSize = 9.sp, color = SpudMuted, maxLines = 1, overflow = TextOverflow.Ellipsis)
        }
        trailing()
    }
}

@Composable
private fun SettingsDivider() {
    HorizontalDivider(Modifier.padding(start = 59.dp), color = SpudMuted.copy(alpha = 0.16f))
}

@Composable
private fun SettingSwitch(icon: ImageVector, title: String, description: String, checked: Boolean, onCheckedChange: (Boolean) -> Unit) {
    SettingsRow(icon, title, description) {
        Box(Modifier.size(44.dp).toggleable(value = checked, role = Role.Switch, onValueChange = onCheckedChange), contentAlignment = Alignment.Center) {
            Box(Modifier.size(width = 34.dp, height = 20.dp).background(if (checked) SpudOrangeLight else SpudPanelRaised, CircleShape)) {
                Box(Modifier.align(if (checked) Alignment.CenterEnd else Alignment.CenterStart).padding(2.dp).size(16.dp).background(MaterialTheme.colorScheme.onBackground, CircleShape))
            }
        }
    }
}

@Composable
private fun StatusBanner(message: String, isError: Boolean, modifier: Modifier = Modifier) {
    Card(
        modifier = modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = (if (isError) SpudDanger else SpudGreen).copy(alpha = 0.14f)),
    ) {
        Text(message, Modifier.padding(12.dp), color = if (isError) SpudDanger else SpudGreen)
    }
}
