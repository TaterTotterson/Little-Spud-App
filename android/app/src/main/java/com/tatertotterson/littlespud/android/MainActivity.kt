package com.tatertotterson.littlespud.android

import android.Manifest
import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.core.view.WindowCompat
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.tatertotterson.littlespud.android.model.LittleSpudLane
import com.tatertotterson.littlespud.android.push.NotificationHelper
import com.tatertotterson.littlespud.android.ui.LittleSpudApp
import com.tatertotterson.littlespud.android.ui.LittleSpudViewModel
import com.tatertotterson.littlespud.android.ui.theme.LittleSpudTheme

class MainActivity : ComponentActivity() {
    private val model: LittleSpudViewModel by viewModels {
        val app = application as LittleSpudApplication
        LittleSpudViewModel.Factory(app, app.container)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            val state by model.state.collectAsStateWithLifecycle()
            val theme = state.taterTheme
            var localNetworkPromptInFlight by rememberSaveable { mutableStateOf(false) }
            val localNetworkPrompt = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
                localNetworkPromptInFlight = false
                model.completeLocalNetworkPermissionRequest(granted)
            }
            LaunchedEffect(state.pairingLocalNetworkPermissionPending, state.session?.token) {
                if (localNetworkPromptInFlight) return@LaunchedEffect
                val preferences = getPreferences(MODE_PRIVATE)
                val pendingPairing = state.pairingLocalNetworkPermissionPending
                val pairedSetup = !preferences.getBoolean("local_network_permission_requested", false) &&
                    model.needsLocalNetworkPermissionForPairedSession()
                if (!pendingPairing && !pairedSetup) return@LaunchedEffect
                if (!model.isLocalNetworkPermissionMissing()) {
                    model.completeLocalNetworkPermissionRequest(true)
                    return@LaunchedEffect
                }
                preferences.edit().putBoolean("local_network_permission_requested", true).apply()
                localNetworkPromptInFlight = true
                localNetworkPrompt.launch(Manifest.permission.ACCESS_LOCAL_NETWORK)
            }
            SideEffect {
                WindowCompat.getInsetsController(window, window.decorView).apply {
                    isAppearanceLightStatusBars = theme.isLight
                    isAppearanceLightNavigationBars = theme.isLight
                }
            }
            LittleSpudTheme(theme) { LittleSpudApp(state, model) }
        }
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntent(intent)
    }

    override fun onStart() {
        super.onStart()
        model.resume()
    }

    override fun onStop() {
        model.pauseForegroundWork()
        super.onStop()
    }

    private fun handleIntent(intent: Intent?) {
        intent?.dataString?.takeIf { it.startsWith("tater-spudlink://") }?.let { payload ->
            intent.data = null
            model.applyPairingPayload(payload)
        }
        if (intent?.getBooleanExtra(NotificationHelper.EXTRA_OPEN_NOTIFICATIONS, false) == true) {
            model.selectLane(LittleSpudLane.NOTIFICATIONS)
            intent.removeExtra(NotificationHelper.EXTRA_OPEN_NOTIFICATIONS)
        }
    }
}
