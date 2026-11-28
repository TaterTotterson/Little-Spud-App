@file:OptIn(
    androidx.compose.material3.ExperimentalMaterial3Api::class,
    androidx.compose.foundation.ExperimentalFoundationApi::class,
)

package com.tatertotterson.littlespud.android.ui

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.MediaRecorder
import android.media.MediaPlayer
import android.media.MediaDataSource
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.AudioFile
import androidx.compose.material.icons.filled.DeleteOutline
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.Link
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.filled.Palette
import androidx.compose.material.icons.filled.Psychology
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Storage
import androidx.compose.material.icons.filled.Stop
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Slider
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalUriHandler
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import com.tatertotterson.littlespud.android.ui.theme.SpudBackground
import com.tatertotterson.littlespud.android.ui.theme.SpudDanger
import com.tatertotterson.littlespud.android.ui.theme.SpudGreen
import com.tatertotterson.littlespud.android.ui.theme.SpudMuted
import com.tatertotterson.littlespud.android.ui.theme.SpudOrangeLight
import com.tatertotterson.littlespud.android.ui.theme.SpudPanel
import com.tatertotterson.littlespud.android.ui.theme.TaterTheme
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.InputStream
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject

private const val VoiceSampleLimit = 10 * 1024 * 1024
private val sampleExtensions = setOf("wav", "mp3", "flac", "m4a", "ogg", "opus", "aac")

internal enum class ServerPanel(val key: String, val title: String, val detail: String, val icon: ImageVector) {
    Assistant("assistant", "Assistant", "Name and personality", Icons.Default.AutoAwesome),
    Models("models", "Models", "Browse, download and switch models", Icons.Default.Psychology),
    Voice("voice", "Voice & satellites", "Voice sample, shared settings and devices", Icons.Default.Mic),
    Connections("connections", "Connections", "See the devices paired with Tater", Icons.Default.Link),
    System("system", "System", "Shared theme, server status and storage", Icons.Default.Storage),
}

private fun JSONObject.rows(key: String): List<JSONObject> =
    optJSONArray(key)?.let { array -> (0 until array.length()).mapNotNull { array.optJSONObject(it) } }.orEmpty()

private fun json(vararg pairs: Pair<String, Any?>): JSONObject = JSONObject(mapOf(*pairs))

@Composable
internal fun ServerSettingsDirectory(
    state: LittleSpudUiState,
    model: LittleSpudViewModel,
    onSelect: (ServerPanel) -> Unit,
) {
    var canManage by remember(state.session) { mutableStateOf(false) }
    var error by remember(state.session) { mutableStateOf("") }
    var loading by remember { mutableStateOf(false) }
    var refresh by remember { mutableStateOf(0) }
    val open = LocalUriHandler.current
    LaunchedEffect(state.session?.token, refresh) {
        if (state.isDemo) return@LaunchedEffect
        loading = true
        try {
            canManage = model.serverSettings().optBoolean("can_manage")
            error = ""
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            canManage = false
            error = e.message.orEmpty()
        } finally {
            loading = false
        }
    }
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            SectionLabel("YOUR TATER", Modifier.weight(1f))
            if (canManage) Text("Manage Settings", color = SpudGreen, style = MaterialTheme.typography.labelSmall)
            if (!state.isDemo) IconButton(onClick = { refresh++ }, enabled = !loading) {
                Icon(Icons.Default.Refresh, "Refresh settings access")
            }
        }
        if (canManage) {
            Card(
                modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(13.dp),
                border = BorderStroke(1.dp, SpudOrangeLight.copy(alpha = 0.28f)),
                colors = CardDefaults.cardColors(containerColor = SpudPanel),
            ) {
                Column(Modifier.fillMaxWidth().background(
                    Brush.linearGradient(listOf(SpudOrangeLight.copy(alpha = 0.15f), Color.Transparent)),
                ).padding(13.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    SectionLabel("PAIRED SERVER")
                    Text(state.assistantName, style = MaterialTheme.typography.titleLarge)
                    Text("Manage your assistant from this phone.", color = SpudMuted, style = MaterialTheme.typography.bodySmall)
                }
            }
            ServerCard(padding = 0) {
                ServerPanel.entries.forEachIndexed { index, panel ->
                    if (index > 0) HorizontalDivider()
                    ServerRow(panel.title, panel.detail, icon = panel.icon) { onSelect(panel) }
                }
            }
        } else {
            ServerCard {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Icon(Icons.Default.Lock, null, tint = SpudOrangeLight)
                    Text(if (state.isDemo) "Connect to your Tater" else "Server settings locked")
                }
                Text(
                    if (state.isDemo) "Pair with a Tater to manage models, voice and satellites."
                    else "On Tater, open Settings → Connections → Spud Link and choose Allow Manage Settings for this phone.",
                    color = SpudMuted, style = MaterialTheme.typography.bodySmall,
                )
                if (error.isNotBlank()) Text(error, color = SpudDanger, style = MaterialTheme.typography.bodySmall)
            }
        }
        state.session?.hubUrl?.takeIf { !state.isDemo && (it.startsWith("https://") || it.startsWith("http://")) }?.let { url ->
            TextButton(onClick = { open.openUri(url) }) { Text("Open Tater web settings") }
        }
    }
}

@Composable
internal fun ServerSettingsPanelScreen(panel: ServerPanel, state: LittleSpudUiState, model: LittleSpudViewModel, onBack: () -> Unit) {
    val scope = rememberCoroutineScope()
    var payload by remember(panel) { mutableStateOf(JSONObject()) }
    val draft = remember(panel) { mutableStateMapOf<String, String>() }
    var busy by remember { mutableStateOf(false) }
    var loading by remember { mutableStateOf(true) }
    var error by remember { mutableStateOf("") }
    var notice by remember { mutableStateOf("") }
    var inner by remember { mutableStateOf("") }
    var roleId by remember { mutableStateOf("") }
    var device by remember { mutableStateOf<JSONObject?>(null) }
    var confirm by remember { mutableStateOf<String?>(null) }
    var running by remember { mutableStateOf(false) }

    fun jobs(response: JSONObject) {
        payload = JSONObject(payload.toString()).put("jobs", response.optJSONArray("jobs") ?: JSONArray())
        running = response.optBoolean("running")
    }
    suspend fun load() {
        loading = true
        if (panel == ServerPanel.System) model.refreshTaterAppearance()
        try {
            payload = model.serverSettings("/panel/${panel.key}")
            running = panel == ServerPanel.Models && payload.optBoolean("running")
            error = ""
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            error = e.message.orEmpty()
        } finally {
            loading = false
        }
    }
    fun apply(action: JSONObject) {
        if (busy) return
        busy = true
        scope.launch {
            try {
                val response = model.serverSettings("/action", action = action)
                if (panel == ServerPanel.Models) { jobs(response); load() }
                else {
                    val edited = JSONObject(payload.toString())
                    if (panel == ServerPanel.Assistant) draft.forEach { (key, value) -> edited.put(key, value) }
                    if (panel == ServerPanel.Voice) edited.replaceFields("fields", draft)
                    payload = edited
                    draft.clear()
                }
                notice = if (panel == ServerPanel.Models) "Model change requested." else "Saved to Tater."
                error = ""
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                error = e.message.orEmpty()
            } finally {
                busy = false
            }
        }
    }

    LaunchedEffect(panel) { load() }
    LaunchedEffect(running) {
        if (!running) return@LaunchedEffect
        try {
            while (true) {
                delay(1_500)
                val next = model.serverSettings("/panel/model-jobs")
                if (!next.optBoolean("running")) { load(); return@LaunchedEffect }
                jobs(next)
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            error = e.message.orEmpty()
            running = false
        }
    }
    if (inner == "catalog") {
        CatalogScreen(model, { inner = "" }) { jobs(it) }
        return
    }
    if (inner == "sample") {
        VoiceSampleScreen(model, payload, onBack = { inner = "" }) { sample ->
            payload = JSONObject(payload.toString())
                .put("sample_ready", sample.optBoolean("sample_ready"))
                .put("sample_name", sample.optString("sample_name"))
        }
        return
    }
    payload.rows("roles").firstOrNull { it.optString("id") == roleId }?.let { role ->
        val compatible = payload.rows("models").filter { row ->
            row.optJSONArray("roles")?.let { list -> (0 until list.length()).any { list.optString(it) == roleId } } == true
        }
        val drafts = if (roleId == "chat") payload.optJSONObject("base_drafts") else null
        ModelRoleScreen(role, compatible, drafts, enabled = !running && !busy, onBack = { roleId = "" },
            onUse = { target ->
                val chosenRole = roleId
                roleId = ""
                apply(json("action" to "use", "target" to target, "role" to chosenRole))
            },
            onUseDraft = { target, base ->
                roleId = ""
                apply(json("action" to "base-draft", "target" to target, "values" to json("base_model" to base)))
            },
        )
        return
    }
    PanelPage(panel.title, onBack, onRefresh = { if (!busy && !loading) scope.launch { load() } }) {
        if (loading) CircularProgressIndicator()
        if (error.isNotBlank()) Text(error, color = SpudDanger)
        if (notice.isNotBlank()) Text(notice, color = SpudGreen)
        if (!loading) when (panel) {
            ServerPanel.Assistant -> {
                ServerCard {
                    OutlinedTextField(
                        value = draft["name"] ?: payload.optString("name"),
                        onValueChange = { draft["name"] = it.take(40) },
                        label = { Text("Assistant name") }, singleLine = true, modifier = Modifier.fillMaxWidth(),
                    )
                    OutlinedTextField(
                        value = draft["personality"] ?: payload.optString("personality"),
                        onValueChange = { draft["personality"] = it.take(1000) },
                        label = { Text("Personality / style") }, minLines = 3, modifier = Modifier.fillMaxWidth(),
                    )
                }
                Button(enabled = draft.isNotEmpty() && !busy, onClick = { confirm = "assistant" }) { Text("Save assistant settings") }
            }
            ServerPanel.Models -> {
                SectionLabel("MODEL ROLES")
                if (payload.rows("roles").isEmpty()) Text("Update Tater to choose installed models by role.", color = SpudMuted)
                payload.rows("roles").forEach { role ->
                    ServerCard(padding = 0) {
                        ServerRow(role.optString("title"), "${roleSummary(role)} · ${role.optString("detail")}", !running && !busy) {
                            roleId = role.optString("id")
                        }
                    }
                }
                OutlinedButton(onClick = { inner = "catalog" }) { Text("Browse model catalog") }
                if (running || payload.rows("jobs").isNotEmpty()) {
                    ServerCard {
                        SectionLabel("MODEL ACTIVITY")
                        payload.rows("jobs").forEach { job ->
                            Text(job.optString("title"))
                            Text(job.optString("status").replaceFirstChar { it.titlecase() }, color = SpudMuted)
                            if (running) LinearProgressIndicator(
                                progress = { (job.optDouble("progress", 0.0) / 100).toFloat().coerceIn(0f, 1f) },
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                    }
                }
            }
            ServerPanel.Voice -> {
                val ready = payload.optBoolean("sample_ready")
                SectionLabel("TATER’S VOICE")
                ServerCard(padding = 0) {
                    ServerRow("Voice samples", if (ready) "In use: ${payload.optString("sample_name")}" else "Add, preview or switch recordings") { inner = "sample" }
                }
                ServerFields(payload.rows("fields"), draft, !busy) { key, value -> draft[key] = value }
                if (payload.rows("fields").isNotEmpty()) Button(enabled = draft.isNotEmpty() && !busy, onClick = { confirm = "shared-voice" }) {
                    Text("Save shared voice settings")
                }
                SectionLabel("SATELLITES")
                if (payload.rows("satellites").isEmpty()) Text("No satellites are available yet.", color = SpudMuted)
                payload.rows("satellites").forEach { row ->
                    ServerCard(padding = 0) {
                        val status = if (row.optBoolean("online")) "Online" else "Offline"
                        ServerRow(row.optString("title"), listOf(row.optString("detail"), status).filter { it.isNotBlank() }.joinToString(" · ")) { device = row }
                    }
                }
            }
            ServerPanel.Connections -> {
                ServerCard { Text("This phone: ${payload.optString("this_phone")}") }
                SectionLabel("PAIRED DEVICES")
                payload.rows("devices").forEach { row ->
                    ServerCard { Text(row.optString("title")); Text(row.optString("detail"), color = SpudMuted) }
                }
            }
            ServerPanel.System -> {
                if (error.isEmpty() && state.canChangeTaterTheme) ServerAppearanceSettings(state, model)
                SectionLabel("STATUS")
                ServerCard {
                    Text(if (payload.optBoolean("online")) "Tater is online" else "Status unavailable")
                    if (payload.has("free_bytes")) {
                        Text(android.text.format.Formatter.formatFileSize(LocalContext.current, payload.optLong("free_bytes")) + " available", color = SpudMuted)
                    }
                }
            }
        }
    }

    confirm?.let { action ->
        ConfirmSettings(
            title = if (action == "assistant") "Change this Tater’s assistant?" else "Apply to shared voice settings?",
            note = "This changes settings on Tater, not just on this phone.",
            label = "Save to Tater",
            onDismiss = { confirm = null },
        ) {
            confirm = null
            apply(json("action" to action, "values" to JSONObject(draft.toMap())))
        }
    }
    device?.let { row -> SatelliteSettingsSheet(model, row, onClose = { device = null }) }
}

@Composable
private fun ServerAppearanceSettings(state: LittleSpudUiState, model: LittleSpudViewModel) {
    var expanded by remember { mutableStateOf(false) }
    SectionLabel("APPEARANCE")
    ServerCard {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp), verticalAlignment = Alignment.CenterVertically) {
            Icon(Icons.Default.Palette, contentDescription = null, tint = SpudOrangeLight)
            Column(Modifier.weight(1f)) {
                Text("Theme")
                Text("Shared with all paired devices", color = SpudMuted, style = MaterialTheme.typography.bodySmall)
            }
            if (state.taterThemeSaving) {
                CircularProgressIndicator(Modifier.size(20.dp), strokeWidth = 2.dp)
            } else {
                Box {
                    TextButton(onClick = { expanded = true }) {
                        Text(state.taterTheme.label)
                        Icon(Icons.Default.ExpandMore, contentDescription = null, modifier = Modifier.size(16.dp))
                    }
                    DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
                        TaterTheme.entries.forEach { theme ->
                            DropdownMenuItem(
                                text = { Text(if (theme == state.taterTheme) "✓  ${theme.label}" else theme.label) },
                                onClick = {
                                    expanded = false
                                    model.changeTaterTheme(theme)
                                },
                            )
                        }
                    }
                }
            }
        }
    }
    if (state.taterThemeError.isNotBlank()) {
        Text(state.taterThemeError, color = SpudDanger, style = MaterialTheme.typography.bodySmall)
    }
}

private fun shortModel(value: String) = value.substringBefore("::").substringAfterLast('/').ifBlank { "Not set" }

private fun roleSummary(role: JSONObject) = when (val mode = role.optString("mode")) {
    "auto" -> "Auto"
    "base" -> "Same as Base"
    "api" -> "API"
    "off" -> "Off"
    "observe", "active" -> "${mode.replaceFirstChar { it.titlecase() }} · ${shortModel(role.optString("model"))}"
    else -> shortModel(role.optString("model"))
}

@Composable
private fun CatalogScreen(model: LittleSpudViewModel, onBack: () -> Unit, onDownload: (JSONObject) -> Unit) {
    var text by remember { mutableStateOf("") }
    var query by remember { mutableStateOf("") }
    var view by remember { mutableStateOf("picks") }
    var task by remember { mutableStateOf("text-generation") }
    var cursor by remember { mutableStateOf("") }
    var rows by remember { mutableStateOf(emptyList<JSONObject>()) }
    var loading by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var selected by remember { mutableStateOf<JSONObject?>(null) }
    var generation by remember { mutableStateOf(0) }
    val scope = rememberCoroutineScope()
    val views = listOf("picks" to "Tater Picks", "trending" to "Trending", "downloads" to "Most downloaded", "new" to "New")
    val tasks = listOf("text-generation" to "Chat", "image-text-to-text" to "Vision", "audio-text-to-text" to "Audio",
        "video-text-to-text" to "Video", "decision" to "Decision")
    suspend fun load(more: Boolean) {
        val signature = listOf(query, view, task)
        loading = true
        if (!more) { rows = emptyList(); cursor = "" }
        try {
            val response = model.serverSettings("/catalog", mapOf("query" to query, "view" to view, "task" to task,
                "cursor" to if (more) cursor else ""))
            if (signature == listOf(query, view, task)) {
                rows = (rows + response.rows("models")).distinctBy { it.optString("id") }
                cursor = response.optString("next_cursor")
                error = ""
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            if (signature == listOf(query, view, task)) error = e.message.orEmpty()
        } finally {
            if (signature == listOf(query, view, task)) loading = false
        }
    }
    LaunchedEffect(query, view, task, generation) { load(false) }
    selected?.let { row ->
        ModelFilesScreen(model, row, task, { selected = null }, onDownload)
        return
    }
    PanelPage("Model catalog", onBack) {
        OutlinedTextField(
            value = text, onValueChange = { text = it.take(120) }, label = { Text("Search models") },
            modifier = Modifier.fillMaxWidth(), singleLine = true,
        )
        Button(onClick = {
            query = text.trim()
            if (query.isNotBlank() && view == "picks") view = "trending"
            generation++
        }) { Text("Search") }
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Choices("Category", task, tasks, Modifier.weight(1f)) { task = it }
            Choices("Sort", view, views, Modifier.weight(1f)) { view = it }
        }
        if (loading) CircularProgressIndicator()
        if (error.isNotBlank()) Text(error, color = SpudDanger)
        if (!loading && error.isBlank() && rows.isEmpty()) Text("No models found. Try another category or search.")
        rows.forEach { row ->
            ServerCard(padding = 0) { ServerRow(row.optString("title"), row.optString("detail")) { selected = row } }
        }
        if (cursor.isNotBlank()) OutlinedButton(enabled = !loading, onClick = { scope.launch { load(true) } }) { Text("Load more") }
    }
}

@Composable
private fun ModelFilesScreen(model: LittleSpudViewModel, row: JSONObject, task: String, onBack: () -> Unit, onDownload: (JSONObject) -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var data by remember { mutableStateOf(JSONObject()) }
    var error by remember { mutableStateOf("") }
    var busy by remember { mutableStateOf(false) }
    var loading by remember { mutableStateOf(true) }
    var selected by remember { mutableStateOf<JSONObject?>(null) }
    val repo = row.optString("id")
    LaunchedEffect(repo) {
        try { data = model.serverSettings("/model-files", mapOf("repo" to repo)) }
        catch (e: CancellationException) { throw e }
        catch (e: Exception) { error = e.message.orEmpty() }
        finally { loading = false }
    }
    PanelPage("Download files", onBack) {
        Text(row.optString("title"), style = MaterialTheme.typography.titleMedium)
        Text("Downloads go to Tater, not this phone. They don’t change the active model.", color = SpudMuted)
        if (loading || busy) CircularProgressIndicator()
        if (error.isNotBlank()) Text(error, color = SpudDanger)
        if (!loading && error.isBlank() && data.rows("files").isEmpty()) Text("No compatible GGUF files found.")
        data.rows("files").forEach { file ->
            val detail = listOf(
                if (file.optString("id") == data.optString("preferred")) "Recommended" else "",
                file.optString("detail"),
                file.optLong("bytes").takeIf { it > 0 }?.let { android.text.format.Formatter.formatFileSize(context, it) }.orEmpty(),
            ).filter { it.isNotBlank() }.joinToString(" · ")
            ServerCard(padding = 0) { ServerRow(file.optString("title"), detail, !busy) { selected = file } }
        }
    }
    selected?.let { file ->
        ConfirmSettings("Download to Tater?", file.optString("title"), "Download", { selected = null }) {
            selected = null
            busy = true
            scope.launch {
                try {
                    onDownload(model.serverSettings("/action", action = json(
                        "action" to "download", "target" to repo, "filename" to file.optString("id"), "task" to task,
                    )))
                    onBack()
                } catch (e: CancellationException) { throw e }
                catch (e: Exception) { error = e.message.orEmpty() }
                finally { busy = false }
            }
        }
    }
}

@Composable
private fun ModelRoleScreen(
    role: JSONObject, models: List<JSONObject>, drafts: JSONObject?, enabled: Boolean,
    onBack: () -> Unit, onUse: (String) -> Unit, onUseDraft: (String, String) -> Unit,
) {
    var selection by remember { mutableStateOf<Pair<String, String>?>(null) }
    var draftChoice by remember { mutableStateOf<Pair<String, String>?>(null) }
    val title = role.optString("title")
    val mode = role.optString("mode")
    PanelPage(title, onBack) {
        Text(role.optString("detail"), color = SpudMuted)
        ServerCard {
            SectionLabel("CURRENT ON TATER")
            Text(roleSummary(role))
            if (role.optBoolean("automatic")) {
                Text("Auto lets Tater choose a route that supports this media.", color = SpudMuted)
                if (mode != "auto") OutlinedButton(enabled = enabled, onClick = { selection = "auto" to "Automatic routing" }) {
                    Text("Use automatic routing")
                }
            }
            if (role.optString("id") == "decision" && mode == "off") {
                Text("Choosing a model starts the router in Observe mode, without taking over decisions.", color = SpudMuted)
            }
        }
        if (drafts != null && (drafts.rows("options").isNotEmpty() || drafts.optBoolean("enabled"))) {
            ServerCard {
                SectionLabel("SPECULATIVE DECODING")
                Text("Optional speed-up for the current Base model. Only matching installed drafts are shown.", color = SpudMuted)
                val active = drafts.optBoolean("enabled")
                val selected = drafts.optString("selected")
                if (active && selected.isBlank()) {
                    Text(if (drafts.optBoolean("embedded")) "Using embedded MTP" else "Configured in Tater", color = SpudMuted)
                }
                drafts.rows("options").forEach { draft ->
                    val id = draft.optString("id")
                    val name = draft.optString("title")
                    val inUse = active && selected == id
                    ServerRow(name, draft.optString("detail") + if (inUse) " · In use" else "", enabled && !inUse) {
                        draftChoice = id to name
                    }
                }
                if (active) OutlinedButton(enabled = enabled, onClick = { draftChoice = "" to "Turn off speculative decoding?" }) {
                    Text("Turn off speculative decoding")
                }
            }
        }
        SectionLabel("COMPATIBLE MODELS INSTALLED ON TATER")
        Text(if (models.isEmpty()) "No compatible local models are installed." else "Hold to load, or tap to confirm.", color = SpudMuted)
        models.forEach { row ->
            val id = row.optString("id")
            val name = row.optString("title")
            val active = id == role.optString("model") && mode !in setOf("auto", "base", "api", "off")
            Card(modifier = Modifier.fillMaxWidth().combinedClickable(
                enabled = enabled && !active,
                onClick = { selection = id to name },
                onLongClick = { onUse(id) }, onLongClickLabel = "Load $title model",
            ), colors = CardDefaults.cardColors(containerColor = SpudPanel)) {
                Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text(name, fontWeight = FontWeight.SemiBold)
                    Text(row.optString("detail"), color = SpudMuted)
                    if (active) Text("In use", color = SpudGreen)
                }
            }
        }
    }
    selection?.let { (target, name) ->
        ConfirmSettings(name, "This changes $title on Tater, not just on this phone.",
            if (target == "auto") "Use Auto" else "Load for $title", { selection = null }) {
            selection = null
            onUse(target)
        }
    }
    draftChoice?.let { (target, name) ->
        ConfirmSettings(name, "This will reload the current Base model on Tater.",
            if (target.isBlank()) "Turn off" else "Use draft", { draftChoice = null }) {
            draftChoice = null
            onUseDraft(target, drafts?.optString("base_model").orEmpty())
        }
    }
}

@Composable
private fun SatelliteSettingsSheet(model: LittleSpudViewModel, row: JSONObject, onClose: () -> Unit) {
    val id = row.optString("id")
    val scope = rememberCoroutineScope()
    var data by remember { mutableStateOf(JSONObject()) }
    var tab by remember { mutableStateOf("room_fields") }
    val draft = remember { mutableStateMapOf<String, String>() }
    var loading by remember { mutableStateOf(true) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var notice by remember { mutableStateOf("") }
    LaunchedEffect(id) {
        try { data = model.serverSettings("/satellite", mapOf("selector" to id)) }
        catch (e: CancellationException) { throw e }
        catch (e: Exception) { error = e.message.orEmpty() }
        finally { loading = false }
    }
    ModalBottomSheet(onDismissRequest = onClose, containerColor = SpudBackground) {
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Text(row.optString("title"), style = MaterialTheme.typography.titleLarge)
            if (loading) CircularProgressIndicator()
            if (error.isNotBlank()) Text(error, color = SpudDanger)
            if (notice.isNotBlank()) Text(notice, color = SpudGreen)
            if (!loading) {
                val online = data.optBoolean("online")
                val rows = data.rows(tab)
                Text(if (online) "Online · changes apply to this satellite" else "Offline · last known settings", color = if (online) SpudGreen else SpudMuted)
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    listOf("room_fields" to "Room & playback", "fields" to "Device settings").forEach { (key, label) ->
                        if (tab == key) Button(onClick = { tab = key }, enabled = !busy) { Text(label) }
                        else OutlinedButton(onClick = { tab = key }, enabled = !busy) { Text(label) }
                    }
                }
                if (rows.isEmpty()) Text("No additional controls are available for this device.")
                ServerFields(rows, draft, online && !busy) { key, value ->
                    draft[key] = value
                    if (key == "eq_preset" && value != "manual") {
                        rows.firstOrNull { it.optString("key") == key }?.optJSONObject("presets")?.optString(value)
                            ?.takeIf { it.isNotBlank() }?.let { if (rows.any { row -> row.optString("key") == "eq_bands" }) draft["eq_bands"] = it }
                        if (rows.any { it.optString("key") == "eq_loudness" }) draft["eq_loudness"] = "false"
                    }
                    if (key in setOf("eq_bands", "eq_loudness") && rows.any { it.optString("key") == "eq_preset" }) {
                        draft["eq_preset"] = "manual"
                    }
                }
                val values = draft.filterKeys { key -> rows.any { it.optString("key") == key } }
                Button(enabled = online && !busy && values.isNotEmpty(), onClick = {
                    val fields = tab
                    busy = true
                    scope.launch {
                        try {
                            model.serverSettings("/action", action = json(
                                "action" to if (fields == "fields") "satellite" else "satellite-room",
                                "target" to id, "values" to JSONObject(values),
                            ))
                            data = JSONObject(data.toString()).replaceFields(fields, values)
                            values.keys.forEach { draft.remove(it) }
                            notice = "Saved to ${row.optString("title")}."
                            error = ""
                        } catch (e: CancellationException) { throw e }
                        catch (e: Exception) { error = e.message.orEmpty() }
                        finally { busy = false }
                    }
                }) { Text("Save this satellite") }
            }
            TextButton(onClick = onClose) { Text("Done") }
        }
    }
}

private fun JSONObject.replaceFields(key: String, changes: Map<String, String>): JSONObject =
    put(key, JSONArray(rows(key).map { row -> changes[row.optString("key")]?.let { row.put("value", it) } ?: row }))

@Composable
private fun ServerFields(
    fields: List<JSONObject>,
    draft: Map<String, String>,
    enabled: Boolean,
    onChange: (String, String) -> Unit,
) {
    fields.groupBy { it.optString("section") }.forEach { (section, rows) ->
        ServerCard {
            SectionLabel(section.uppercase())
            rows.forEach { row ->
                val key = row.optString("key")
                val label = row.optString("label")
                val value = draft[key] ?: row.optString("value")
                val update: (String) -> Unit = { onChange(key, it) }
                when (row.optString("kind")) {
                    "checkbox" -> Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                        Text(label, Modifier.weight(1f))
                        Switch(checked = value == "true", enabled = enabled, onCheckedChange = { update(it.toString()) })
                    }
                    "select" -> Choices(label, value, row.rows("options").map { it.optString("value") to it.optString("label") },
                        enabled = enabled, onSelect = update)
                    "number", "range" -> {
                        val low = row.optDouble("min", 0.0).toFloat()
                        val high = row.optDouble("max", low.toDouble()).toFloat()
                        if (low < high) {
                            Text("$label · $value")
                            Slider(value = (value.toFloatOrNull() ?: low).coerceIn(low, high), enabled = enabled,
                                onValueChange = { changed ->
                                    val step = row.optDouble("step", 1.0).coerceAtLeast(0.01)
                                    val rounded = (kotlin.math.round((changed - low) / step) * step + low).coerceIn(low.toDouble(), high.toDouble())
                                    update(rounded.toString())
                                }, valueRange = low..high)
                        } else OutlinedTextField(value, update, Modifier.fillMaxWidth(), enabled = enabled, label = { Text(label) })
                    }
                    "equalizer" -> {
                        val bands = value.split(",").mapNotNull { it.toFloatOrNull() }.takeIf { it.size == 8 } ?: List(8) { 0f }
                        val labels = row.optJSONArray("bands")?.takeIf { it.length() == 8 }
                            ?.let { array -> List(8) { array.optString(it) } }
                            ?: listOf("125 Hz", "250 Hz", "500 Hz", "1 kHz", "2 kHz", "3.5 kHz", "5.5 kHz", "8 kHz")
                        Text(label)
                        labels.forEachIndexed { index, band ->
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                Text(band, Modifier.weight(0.24f), style = MaterialTheme.typography.labelSmall)
                                Slider(value = bands[index].coerceIn(-12f, 12f), enabled = enabled,
                                    modifier = Modifier.weight(0.76f), valueRange = -12f..12f, steps = 47,
                                    onValueChange = { change ->
                                        update(bands.toMutableList().apply { this[index] = change }.joinToString(","))
                                    })
                            }
                        }
                    }
                    "color" -> Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(9.dp)) {
                        val rgb = value.removePrefix("#").toIntOrNull(16)?.let { Color(0xFF000000.toInt() or (it and 0xFFFFFF)) }
                            ?: SpudOrangeLight
                        androidx.compose.foundation.layout.Box(Modifier.size(28.dp).background(rgb, RoundedCornerShape(8.dp)))
                        OutlinedTextField(value, { update(it.take(7)) }, Modifier.weight(1f), enabled = enabled,
                            label = { Text(label) }, singleLine = true)
                    }
                    else -> OutlinedTextField(value, update, Modifier.fillMaxWidth(), enabled = enabled, label = { Text(label) })
                }
            }
        }
    }
}

@Composable
private fun VoiceSampleScreen(model: LittleSpudViewModel, initial: JSONObject, onBack: () -> Unit, onUpload: (JSONObject) -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val lifecycle = LocalLifecycleOwner.current.lifecycle
    var sample by remember { mutableStateOf<Pair<ByteArray, String>?>(null) }
    var record by remember { mutableStateOf<SampleRecorder?>(null) }
    var reading by remember { mutableStateOf(false) }
    var recordingConsent by remember { mutableStateOf(false) }
    var uploadConsent by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var ready by remember { mutableStateOf(initial.optBoolean("sample_ready")) }
    var name by remember { mutableStateOf(initial.optString("sample_name")) }
    var loading by remember { mutableStateOf(true) }
    var library by remember { mutableStateOf(emptyList<JSONObject>()) }
    var selected by remember { mutableStateOf<JSONObject?>(null) }
    var previewId by remember { mutableStateOf<String?>(null) }
    var pendingRemoval by remember { mutableStateOf<JSONObject?>(null) }
    var playing by remember { mutableStateOf(false) }
    fun update(result: JSONObject) {
        ready = result.optBoolean("sample_ready")
        name = result.optString("sample_name")
        if (result.has("samples")) library = result.rows("samples")
        onUpload(result)
    }
    suspend fun refreshLibrary() {
        loading = true
        try { update(model.serverSettings("/voice-samples")); error = "" }
        catch (e: CancellationException) { throw e }
        catch (e: Exception) { error = e.message ?: "Could not load saved recordings." }
        finally { loading = false }
    }
    fun start() {
        if (record != null || !lifecycle.currentState.isAtLeast(Lifecycle.State.STARTED)) return
        previewId = null
        try {
            record = SampleRecorder.start(context)
            error = ""
        } catch (e: Exception) { error = "Could not start microphone recording." }
    }
    fun stop() {
        val active = record ?: return
        try { sample = active.finish() to "voice-recording.m4a"; error = "" }
        catch (e: Exception) { error = "Could not save the recording. Try a longer sample." }
        finally { record = null }
    }
    val permission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { allowed ->
        if (allowed && recordingConsent) start() else if (!allowed) error = "Microphone access is needed to record a voice sample."
        recordingConsent = false
    }
    val choose = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
        if (uri != null) {
            reading = true
            scope.launch {
                try { sample = withContext(Dispatchers.IO) { readVoiceDocument(context, uri) }; error = "" }
                catch (e: CancellationException) { throw e }
                catch (e: Exception) { error = e.message ?: "Could not read the audio file." }
                finally { reading = false }
            }
        }
    }
    LaunchedEffect(record) {
        if (record != null) { delay(30_000); stop() }
    }
    DisposableEffect(record) {
        val active = record
        onDispose { active?.discard() }
    }
    DisposableEffect(lifecycle) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_STOP) {
                recordingConsent = false
                record?.discard()
                record = null
                previewId = null
            }
        }
        lifecycle.addObserver(observer)
        onDispose { lifecycle.removeObserver(observer) }
    }
    LaunchedEffect(Unit) { refreshLibrary() }
    LaunchedEffect(previewId) {
        val id = previewId ?: return@LaunchedEffect
        var player: MediaPlayer? = null
        playing = false
        try {
            val audio = model.serverVoicePreview(id)
            if (previewId != id || record != null) return@LaunchedEffect
            val next = MediaPlayer()
            player = next
            with(next) {
                setDataSource(VoicePreviewData(audio))
                setOnPreparedListener { if (previewId == id) { it.start(); playing = true } }
                setOnCompletionListener { if (previewId == id) previewId = null }
                setOnErrorListener { _, _, _ ->
                    if (previewId == id) { error = "Could not play this recording."; previewId = null }
                    true
                }
            }
            next.prepareAsync()
            kotlinx.coroutines.awaitCancellation()
        } catch (e: CancellationException) { throw e }
        catch (e: Exception) {
            if (previewId == id) { error = e.message ?: "Could not play this recording."; previewId = null }
        } finally { player?.release() }
    }
    PanelPage("Voice samples", onBack, onRefresh = { if (!busy && !loading) scope.launch { refreshLibrary() } }) {
        ServerCard {
            SectionLabel("TATER’S SPEAKING VOICE")
            Text(if (ready) "Voice sample in use" else "No voice sample in use", style = MaterialTheme.typography.titleMedium,
                color = if (ready) SpudGreen else SpudMuted)
            if (ready && name.isNotBlank()) Text(name, fontWeight = FontWeight.SemiBold)
            Text("Tater’s voice-cloning engines use this recording as a reference for how replies should sound.", color = SpudMuted)
        }
        if (error.isNotBlank()) Text(error, color = SpudDanger)
        ServerCard {
            SectionLabel("ADD A RECORDING")
            Text("Use a short, clear clip of someone speaking. Phone uploads use up to 30 seconds.", color = SpudMuted)
            OutlinedButton(modifier = Modifier.fillMaxWidth(), enabled = !busy && !reading && record == null, onClick = {
                previewId = null
                choose.launch(arrayOf("audio/*"))
            }) { VoiceActionLabel("Choose audio file", Icons.Default.AudioFile) }
            OutlinedButton(modifier = Modifier.fillMaxWidth(), enabled = !busy && !reading, onClick = {
                if (record != null) stop()
                else if (ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) start()
                else { recordingConsent = true; permission.launch(Manifest.permission.RECORD_AUDIO) }
            }) { VoiceActionLabel(if (record != null) "Stop recording" else "Record a clip", if (record != null) Icons.Default.Stop else Icons.Default.Mic) }
        }
        sample?.let { (_, filename) ->
            ServerCard {
                SectionLabel("READY TO UPLOAD · NOT SAVED YET")
                Text(filename)
                Button(onClick = { uploadConsent = true }, enabled = !busy && record == null) { Text("Save and use on Tater") }
                OutlinedButton(onClick = { sample = null }, enabled = !busy && record == null) {
                    VoiceActionLabel("Discard this clip", Icons.Default.DeleteOutline)
                }
            }
        }
        if (busy || reading) CircularProgressIndicator()
        SectionLabel("SAVED ON TATER")
        Text("Listen to a saved clip or switch back to it. Adding a recording keeps the previous ones.", color = SpudMuted)
        if (loading) CircularProgressIndicator()
        else if (library.isEmpty()) ServerCard { Text("No saved recordings to show.", color = SpudMuted) }
        library.forEach { row ->
            val id = row.optString("id")
            val active = row.optBoolean("active")
            val previewing = previewId == id
            ServerCard {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                        Text(row.optString("name"), fontWeight = FontWeight.SemiBold)
                        val stamp = row.optLong("created_at")
                        if (stamp > 0) Text(java.text.DateFormat.getDateTimeInstance(java.text.DateFormat.MEDIUM, java.text.DateFormat.SHORT)
                            .format(java.util.Date(stamp * 1000)), color = SpudMuted, style = MaterialTheme.typography.labelSmall)
                    }
                    if (active) Text("In use", color = SpudGreen, modifier = Modifier.padding(start = 6.dp))
                    IconButton(enabled = !busy && !loading && record == null, onClick = { pendingRemoval = row }) {
                        Icon(Icons.Default.DeleteOutline, "Delete ${row.optString("name")}", tint = SpudDanger)
                    }
                }
                Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    OutlinedButton(enabled = record == null, onClick = {
                        playing = false
                        previewId = if (previewing) null else id
                    }) {
                        VoiceActionLabel(if (!previewing) "Play sample" else if (playing) "Stop" else "Cancel preview",
                            if (previewing) Icons.Default.Stop else Icons.Default.PlayArrow)
                    }
                    if (!active) TextButton(enabled = !busy && record == null, onClick = { selected = row }) { Text("Use sample") }
                }
            }
        }
    }
    selected?.let { row ->
        ConfirmSettings("Use this saved recording?", "${row.optString("name")} becomes Tater’s active voice sample.",
            "Use sample", { selected = null }) {
            selected = null
            if (!busy) {
                busy = true
                scope.launch {
                    try { update(model.serverSettings("/voice-samples/${row.optString("id")}/activate", action = JSONObject())); error = "" }
                    catch (e: CancellationException) { throw e }
                    catch (e: Exception) { error = e.message.orEmpty() }
                    finally { busy = false }
                }
            }
        }
    }
    pendingRemoval?.let { row ->
        AlertDialog(
            onDismissRequest = { pendingRemoval = null },
            title = { Text("Delete this recording?") },
            text = { Text("“${row.optString("name")}” will be permanently deleted from Tater. If it’s in use, you’ll need to select another recording to keep using that voice.") },
            dismissButton = { TextButton(onClick = { pendingRemoval = null }) { Text("Cancel") } },
            confirmButton = {
                TextButton(onClick = {
                    pendingRemoval = null
                    if (!busy && !loading && record == null) {
                        val id = row.optString("id")
                        if (previewId == id) previewId = null
                        busy = true
                        scope.launch {
                            try {
                                update(model.serverSettings("/voice-samples/$id/remove", action = JSONObject()))
                                error = ""
                            } catch (e: CancellationException) { throw e }
                            catch (e: Exception) { error = e.message.orEmpty() }
                            finally { busy = false }
                        }
                    }
                }) { Text("Delete recording", color = SpudDanger) }
            },
        )
    }
    if (uploadConsent) ConfirmSettings(
        "Use this voice on Tater?", "Only use a voice you have permission to use. This clip becomes the active voice; your previous clips stay saved.",
        "I have permission · Upload", { uploadConsent = false },
    ) {
        uploadConsent = false
        val chosen = sample
        if (chosen != null && !busy) {
            busy = true
            scope.launch {
                try {
                    val result = model.serverSettings("/voice-sample", sample = chosen)
                    update(result)
                    sample = null
                    error = ""
                    refreshLibrary()
                } catch (e: CancellationException) { throw e }
                catch (e: Exception) { error = e.message.orEmpty() }
                finally { busy = false }
            }
        }
    }
}

@Composable
private fun VoiceActionLabel(title: String, icon: ImageVector) {
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        Icon(icon, contentDescription = null, modifier = Modifier.size(17.dp))
        Text(title)
    }
}

private class VoicePreviewData(private val bytes: ByteArray) : MediaDataSource() {
    override fun getSize() = bytes.size.toLong()
    override fun close() = Unit
    override fun readAt(position: Long, buffer: ByteArray, offset: Int, size: Int): Int {
        if (position < 0 || position >= bytes.size) return -1
        val start = position.toInt()
        val count = minOf(size, bytes.size - start)
        bytes.copyInto(buffer, offset, start, start + count)
        return count
    }
}

private class SampleRecorder(private val device: MediaRecorder, private val file: File) {
    private var released = false
    fun finish(): ByteArray = try {
        device.stop()
        file.inputStream().use(::readLimitedSample)
    } finally { discard() }

    fun discard() {
        if (released) return
        released = true
        runCatching { device.release() }
        file.delete()
    }

    companion object {
        @Suppress("DEPRECATION")
        fun start(context: Context): SampleRecorder {
            val file = File.createTempFile("tater-voice-", ".m4a", context.cacheDir)
            val recorder = if (Build.VERSION.SDK_INT >= 31) MediaRecorder(context) else MediaRecorder()
            val sample = SampleRecorder(recorder, file)
            return try {
                recorder.setAudioSource(MediaRecorder.AudioSource.MIC)
                recorder.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                recorder.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                recorder.setAudioChannels(1)
                recorder.setOutputFile(file.absolutePath)
                recorder.prepare()
                recorder.start()
                sample
            } catch (e: Exception) { sample.discard(); throw e }
        }
    }
}

private fun readVoiceDocument(context: Context, uri: Uri): Pair<ByteArray, String> {
    val name = context.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
        if (it.moveToFirst()) it.getString(0) else null
    } ?: "voice-sample.m4a"
    val extension = name.substringAfterLast('.', "").lowercase()
    require(extension in sampleExtensions) { "Choose a WAV, MP3, FLAC, M4A, OGG, Opus, or AAC file." }
    val bytes = context.contentResolver.openInputStream(uri)?.use(::readLimitedSample)
        ?: error("Could not read the audio file.")
    return bytes to (name.substringBeforeLast('.').take(70).replace(Regex("[^A-Za-z0-9._-]"), "_") + "." + extension)
}

private fun readLimitedSample(stream: InputStream): ByteArray {
    val output = ByteArrayOutputStream()
    val buffer = ByteArray(8192)
    while (true) {
        val count = stream.read(buffer)
        if (count < 0) break
        require(output.size() + count <= VoiceSampleLimit) { "Choose a voice sample smaller than 10 MB." }
        output.write(buffer, 0, count)
    }
    require(output.size() > 0) { "This sample is empty." }
    return output.toByteArray()
}

@Composable
private fun Choices(
    label: String, value: String, options: List<Pair<String, String>>, modifier: Modifier = Modifier,
    enabled: Boolean = true, onSelect: (String) -> Unit,
) {
    var open by remember { mutableStateOf(false) }
    Column(modifier) {
        Text(label, style = MaterialTheme.typography.labelMedium, color = SpudMuted)
        OutlinedButton(enabled = enabled && options.isNotEmpty(), onClick = { open = true }) {
            Text(options.firstOrNull { it.first == value }?.second ?: "Current setting")
        }
    }
    if (open) AlertDialog(
        onDismissRequest = { open = false },
        title = { Text(label) },
        text = { Column(Modifier.heightIn(max = 350.dp).verticalScroll(rememberScrollState())) {
            options.forEach { (id, title) ->
                TextButton(onClick = { open = false; onSelect(id) }) { Text(title) }
            }
        } },
        confirmButton = { TextButton(onClick = { open = false }) { Text("Cancel") } },
    )
}

@Composable
private fun ConfirmSettings(title: String, note: String, label: String, onDismiss: () -> Unit, onConfirm: () -> Unit) {
    AlertDialog(onDismissRequest = onDismiss, title = { Text(title) }, text = { Text(note) },
        confirmButton = { TextButton(onClick = onConfirm) { Text(label) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } })
}

@Composable
internal fun PanelPage(title: String, onBack: () -> Unit, onRefresh: (() -> Unit)? = null, content: @Composable () -> Unit) {
    BackHandler(onBack = onBack)
    Column(Modifier.fillMaxSize()) {
        Row(Modifier.fillMaxWidth().padding(horizontal = 8.dp), verticalAlignment = Alignment.CenterVertically) {
            IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, "Back") }
            Text(title, Modifier.weight(1f), style = MaterialTheme.typography.titleLarge)
            if (onRefresh != null) IconButton(onClick = onRefresh) { Icon(Icons.Default.Refresh, "Refresh") }
        }
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)) { content() }
    }
}

@Composable
private fun ServerCard(padding: Int = 12, content: @Composable () -> Unit) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(13.dp),
        colors = CardDefaults.cardColors(containerColor = SpudPanel),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
    ) {
        Column(Modifier.fillMaxWidth().padding(padding.dp), verticalArrangement = Arrangement.spacedBy(if (padding == 0) 0.dp else 8.dp)) { content() }
    }
}

@Composable
private fun ServerRow(title: String, detail: String, enabled: Boolean = true, icon: ImageVector? = null, onClick: () -> Unit) {
    Row(Modifier.fillMaxWidth().heightIn(min = 50.dp).clickable(enabled = enabled, onClick = onClick).padding(10.dp),
        verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        if (icon != null) Icon(icon, null, tint = SpudOrangeLight, modifier = Modifier.size(20.dp))
        Column(Modifier.weight(1f)) {
            Text(title, fontWeight = FontWeight.Medium)
            if (detail.isNotBlank()) Text(detail, color = SpudMuted, style = MaterialTheme.typography.bodySmall)
        }
        Icon(Icons.Default.ChevronRight, null, tint = SpudMuted)
    }
}

@Composable
private fun SectionLabel(title: String, modifier: Modifier = Modifier) {
    Text(title, modifier, color = SpudOrangeLight, style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.SemiBold)
}
