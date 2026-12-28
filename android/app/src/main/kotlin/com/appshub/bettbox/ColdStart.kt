package com.appshub.bettbox

import android.content.Context
import android.net.VpnService
import android.os.Handler
import android.os.Looper
import android.widget.Toast
import com.appshub.bettbox.core.Core
import com.appshub.bettbox.models.VpnOptions
import com.appshub.bettbox.modules.SmartAutoStop
import com.appshub.bettbox.plugins.AppPlugin
import com.appshub.bettbox.plugins.ServicePlugin
import com.appshub.bettbox.plugins.VpnPlugin
import com.google.gson.Gson
import com.google.gson.JsonObject
import com.google.gson.JsonParser
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineGroup
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugins.GeneratedPluginRegistrant
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.io.File

object ColdStart {
    private const val TAG = "ColdStart"
    private const val PREFS_NAME = "cold_start"
    private const val KEY_PARAMS = "params"
    private const val KEY_STAMP = "stamp"
    private const val KEY_SCRIPT_PROFILE = "script_profile"
    private const val KEY_SCRIPT_PATH = "script_path"
    private const val FLUTTER_PREFS = "FlutterSharedPreferences"
    private const val KEY_VPN_RUNNING = "flutter.is_vpn_running"
    private const val BUILD_TIMEOUT_MS = 30_000L
    private const val SMART_CHECK_DELAY_MS = 2_000L
    private const val GC_DELAY_MS = 30_000L
    private const val CLEANUP_DELAY_MS = 180_000L
    private const val RECEIVER_WAIT_MS = 9_000L

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val mainHandler = Handler(Looper.getMainLooper())
    private val lock = Mutex()
    private val gson = Gson()

    private val prefs by lazy {
        BettboxApplication.getAppContext().getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }

    @Volatile
    private var cached: Snapshot? = null

    @Volatile
    private var buildSignal: CompletableDeferred<Unit>? = null

    private var builder: FlutterEngine? = null

    private var cleanupJob: Job? = null

    @Volatile
    private var launchJob: Job? = null

    class Snapshot(private val json: JsonObject) {
        val init: String get() = json.objectText("init")
        val state: String get() = json.objectText("state")
        val profileId: String get() = json.text("profile-id")
        val profileName: String get() = json.text("profile-name")
        val script: Boolean get() = json.flag("script")
        val autoRun: Boolean get() = json.flag("auto-run")
        val speedNotification: Boolean get() = json.flag("speed-notification")
        val highPriorityNotification: Boolean get() = json.flag("high-priority-notification")
        val smartAutoStop: Boolean get() = json.flag("smart-auto-stop")
        val smartAutoStopNetworks: String get() = json.text("smart-auto-stop-networks")
        val startTip: String get() = json.text("start-tip")
        val stopTip: String get() = json.text("stop-tip")

        fun setup(scripted: String): String {
            val setup = json.get("setup")?.takeIf { it.isJsonObject }?.asJsonObject?.deepCopy() ?: JsonObject()
            setup.addProperty("scripted-config", scripted)
            return setup.toString()
        }
    }

    fun save(data: String, scriptProfile: String?, scriptPath: String?) {
        val snapshot = parse(data) ?: return
        prefs.edit().apply {
            putString(KEY_PARAMS, data)
            putLong(KEY_STAMP, packageStamp())
            if (scriptProfile != null && scriptPath != null) {
                putString(KEY_SCRIPT_PROFILE, scriptProfile)
                putString(KEY_SCRIPT_PATH, scriptPath)
            }
        }.apply()
        cached = snapshot
    }

    fun snapshot(): Snapshot? =
        cached ?: prefs.getString(KEY_PARAMS, null)?.let(::parse)?.also { cached = it }

    fun vpnOptions(): VpnOptions? = Core.readVpnOptions()
        .takeIf { it.isNotBlank() }
        ?.let { runCatching { gson.fromJson(it, VpnOptions::class.java) }.getOrNull() }

    fun start() {
        launchJob = scope.launch {
            if (!lock.tryLock()) return@launch
            try {
                launchCore()
            } catch (e: Exception) {
                fail("Cold start failed: ${e.message}")
            } finally {
                lock.unlock()
            }
        }
    }

    fun resume() {
        if (GlobalState.flutterEngine != null || VpnPlugin.isConnecting) return
        if (GlobalState.currentRunState != RunState.STOP) return
        if (GlobalState.isSmartStopped || GlobalState.isCurrentlyStopping()) return
        GlobalState.handleStart(skipDebounce = true)
    }

    fun boot(done: () -> Unit) {
        scope.launch {
            try {
                val autoRun = lock.withLock { prepare() }?.autoRun ?: false
                if (!autoRun) return@launch
                withContext(Dispatchers.Main) { GlobalState.handleStart(skipDebounce = true) }
                joinLaunch()
            } finally {
                done()
            }
        }
    }

    fun awaitLaunch(done: () -> Unit) {
        scope.launch {
            try {
                joinLaunch()
            } finally {
                done()
            }
        }
    }

    fun stop() {
        toast(snapshot()?.stopTip.orEmpty())
        BettboxApplication.getAppContext()
            .getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_VPN_RUNNING, false)
            .apply()
        scope.launch { Core.stopListeners() }
        VpnPlugin.handleStop(force = true)
    }

    fun onBuilt() {
        buildSignal?.complete(Unit)
    }

    private suspend fun launchCore() {
        val tip = snapshot()?.startTip.orEmpty()
        toast(tip)
        withContext(Dispatchers.Main) { VpnPlugin.attach() }
        val snapshot = prepare() ?: return fail("Cold start skipped, no params")
        if (tip.isEmpty()) toast(snapshot.startTip)
        if (snapshot.profileId.isEmpty()) return fail("Cold start skipped, no profile")
        val scripted = stageScript() ?: return fail("Stage script config failed")
        val result = Core.startCore(snapshot.init, snapshot.setup(scripted), snapshot.state)
        val message = setupMessage(result)
        if (message.isNotEmpty()) return fail("Quick start failed: $message")
        val options = vpnOptions() ?: return fail("Read VPN options failed")
        if (options.enable && !vpnPermitted()) return fail("VPN permission required")
        Core.startListeners()
        GlobalState.isNotificationHighPriority = snapshot.highPriorityNotification
        withContext(Dispatchers.Main) { VpnPlugin.handleStart(vpnOptions() ?: options) }
        SmartAutoStop.check(delayMs = SMART_CHECK_DELAY_MS)
        if (snapshot.speedNotification) {
            VpnPlugin.handleUpdateNotificationSpeed(snapshot.profileName, "↑0B/s ↓0B/s")
        }
        scheduleCleanup()
    }

    private fun scheduleCleanup() {
        cleanupJob?.cancel()
        cleanupJob = scope.launch {
            delay(GC_DELAY_MS)
            if (!headless()) return@launch
            Core.gc()
            delay(CLEANUP_DELAY_MS - GC_DELAY_MS)
            if (!headless()) return@launch
            Core.purge(all = true)
            Core.dropCodePages()
        }
    }

    private suspend fun joinLaunch() {
        withTimeoutOrNull(RECEIVER_WAIT_MS) { launchJob?.join() }
    }

    private fun vpnPermitted(): Boolean = runCatching {
        VpnService.prepare(BettboxApplication.getAppContext()) == null
    }.getOrDefault(true)

    private fun headless(): Boolean =
        GlobalState.flutterEngine == null && GlobalState.currentRunState == RunState.START

    private suspend fun prepare(): Snapshot? = ready() ?: build()

    private fun ready(): Snapshot? {
        val snapshot = snapshot() ?: return null
        if (prefs.getLong(KEY_STAMP, 0L) != packageStamp()) return null
        if (!snapshot.script) return snapshot
        if (prefs.getString(KEY_SCRIPT_PROFILE, null) != snapshot.profileId) return null
        val path = prefs.getString(KEY_SCRIPT_PATH, null).orEmpty()
        return snapshot.takeIf { path.isEmpty() || File(path).isFile }
    }

    private suspend fun build(): Snapshot? {
        val signal = CompletableDeferred<Unit>()
        buildSignal = signal
        try {
            withContext(Dispatchers.Main) { launchBuilder() }
            withTimeoutOrNull(BUILD_TIMEOUT_MS) { signal.await() }
        } finally {
            buildSignal = null
            withContext(Dispatchers.Main) { destroyBuilder() }
        }
        return ready()
    }

    private fun launchBuilder() {
        if (builder != null) return
        val app = BettboxApplication.getAppContext() as BettboxApplication
        val entrypoint = DartExecutor.DartEntrypoint(
            FlutterInjector.instance().flutterLoader().findAppBundlePath(),
            "_coldStart"
        )
        val options = FlutterEngineGroup.Options(app).apply { dartEntrypoint = entrypoint }
        builder = app.engineGroup.createAndRunEngine(options).apply {
            GeneratedPluginRegistrant.registerWith(this)
            listOf(AppPlugin(), ServicePlugin()).forEach { plugin ->
                if (plugins.get(plugin.javaClass) == null) {
                    plugins.add(plugin)
                }
            }
            plugins.remove(dev.steenbakker.mobile_scanner.MobileScannerPlugin::class.java)
            plugins.remove(io.flutter.plugins.imagepicker.ImagePickerPlugin::class.java)
            plugins.remove(com.mr.flutter.plugin.filepicker.FilePickerPlugin::class.java)
            plugins.remove(io.material.plugins.dynamic_color.DynamicColorPlugin::class.java)
        }
    }

    private fun destroyBuilder() {
        builder?.destroy()
        builder = null
    }

    private fun stageScript(): String? {
        val path = snapshot()?.takeIf { it.script }?.let { prefs.getString(KEY_SCRIPT_PATH, null) }.orEmpty()
        if (path.isEmpty()) return ""
        return runCatching {
            val source = File(path)
            val target = File(source.parentFile, "scripted-${System.currentTimeMillis() * 1000}.json")
            source.copyTo(target, overwrite = true).path
        }.getOrNull()
    }

    private fun setupMessage(result: String): String = runCatching {
        JsonParser.parseString(result).asJsonObject.text("message")
    }.getOrElse { result.ifEmpty { "empty result" } }

    private fun fail(message: String) {
        ServicePlugin.appError(TAG, message)
        mainHandler.post { VpnPlugin.handleStop(force = true) }
    }

    private fun toast(message: String) {
        if (message.isEmpty()) return
        mainHandler.post {
            if (GlobalState.flutterEngine == null) {
                Toast.makeText(BettboxApplication.getAppContext(), message, Toast.LENGTH_LONG).show()
            }
        }
    }

    private fun parse(data: String): Snapshot? = runCatching {
        Snapshot(JsonParser.parseString(data).asJsonObject)
    }.getOrNull()

    @Suppress("DEPRECATION")
    private fun packageStamp(): Long = runCatching {
        val context = BettboxApplication.getAppContext()
        context.packageManager.getPackageInfo(context.packageName, 0).lastUpdateTime
    }.getOrDefault(0L)
}

private fun JsonObject.text(key: String): String =
    get(key)?.takeIf { it.isJsonPrimitive }?.asString.orEmpty()

private fun JsonObject.flag(key: String): Boolean =
    get(key)?.takeIf { it.isJsonPrimitive }?.asBoolean ?: false

private fun JsonObject.objectText(key: String): String =
    get(key)?.takeIf { it.isJsonObject }?.toString() ?: "{}"
