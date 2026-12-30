package com.appshub.bettbox.plugins

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.TelephonyNetworkSpecifier
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import android.telephony.SubscriptionManager
import android.telephony.TelephonyManager
import android.widget.Toast
import androidx.core.content.getSystemService
import com.appshub.bettbox.BettboxApplication
import com.appshub.bettbox.GlobalState
import com.appshub.bettbox.RunState
import com.appshub.bettbox.core.Core
import com.appshub.bettbox.extensions.awaitResult
import com.appshub.bettbox.extensions.asSocketAddressText
import com.appshub.bettbox.extensions.resolveDns
import com.appshub.bettbox.extensions.trafficSpeedInfo
import com.appshub.bettbox.models.StartForegroundParams
import com.appshub.bettbox.models.VpnOptions
import com.appshub.bettbox.modules.SmartAutoStop
import com.appshub.bettbox.modules.SmartStopNetwork
import com.appshub.bettbox.modules.SuspendModule
import com.appshub.bettbox.services.BaseServiceInterface
import com.appshub.bettbox.services.BettboxService
import com.appshub.bettbox.services.BettboxVpnService
import com.appshub.bettbox.services.UnderlyingNetworkMode
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import java.util.Collections
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.net.Inet4Address
import java.net.InetSocketAddress
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.concurrent.withLock

data object VpnPlugin {
    @Volatile
    private var bettBoxService: BaseServiceInterface? = null
    @Volatile
    private var options: VpnOptions? = null

    @Volatile
    private var isBind = false
    private val isBinding = AtomicBoolean(false)
    @Volatile
    private var bindingForSmartResume = false

    val isConnecting: Boolean get() = isBinding.get() || bettBoxService != null

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private var lastStartForegroundParams: StartForegroundParams? = null
    private val uidPageNameMap = ConcurrentHashMap<Int, String>()
    private var suspendModule: SuspendModule? = null

    private const val OFFLINE_UNDERLYING_DEBOUNCE_MS = 3_000L

    private var speedTickerJob: Job? = null
    private val speedTickerLock = Any()

    @Volatile
    private var defaultNetwork: Network? = null
    private var defaultNetworkTracked = false
    @Volatile
    private var defaultNetworkChangedAt = 0L
    @Volatile
    private var tunStartedAt = 0L
    @Volatile
    private var quickResponseAt = 0L
    private var lastDns = ""
    private var lastNetworkKey = ""
    private val networkUpdateLock = Any()
    private val underlyingSyncLock = Any()
    private var offlineUnderlyingJob: Job? = null

    val networks: MutableSet<Network> = Collections.newSetFromMap(ConcurrentHashMap())

    private val connectivity by lazy {
        BettboxApplication.getAppContext().getSystemService<ConnectivityManager>()
    }

    private var bindTimeoutJob: Job? = null
    private val networkCallbackRegistered = AtomicBoolean(false)

    private val connection = object : ServiceConnection {
        override fun onServiceConnected(className: ComponentName, service: IBinder) {
            bindTimeoutJob?.cancel()
            bindTimeoutJob = null
            isBind = true
            isBinding.set(false)
            bettBoxService = when (service) {
                is BettboxVpnService.LocalBinder -> service.getService()
                is BettboxService.LocalBinder -> service.getService()
                else -> throw Exception("invalid binder")
            }
            if (bindingForSmartResume) {
                bindingForSmartResume = false
                requestSmartAutoStopCheck()
            } else {
                handleStartService()
            }
        }

        override fun onServiceDisconnected(arg: ComponentName) {
            isBind = false
            isBinding.set(false)
            bettBoxService = null
            if (GlobalState.currentRunState == RunState.START) {
                ServicePlugin.appWarn("VpnPlugin", "Service disconnected while running")
                GlobalState.updateRunState(RunState.STOP)
                ServicePlugin.notifyVpnStartFailed()
                ServicePlugin.notifyRunStateChanged(RunState.STOP)
            }
        }
    }

    fun attach() {
        registerNetworkCallback()
        scope.launch {
            var dns = when {
                lastDns.isNotBlank() -> lastDns
                else -> getCurrentDns()
            }
            if (dns.isBlank()) {
                delay(1000)
                dns = getCurrentDns()
                if (dns.isNotBlank()) lastDns = dns
            }
            Core.setDns(dns)
        }

        if (GlobalState.currentRunState == RunState.START && bettBoxService == null) {
            android.util.Log.d("VpnPlugin", "VPN is running but service connection lost, rebinding...")
            options?.let { bindService() }
        }
    }

    private fun getActivePhysicalNetworks(): Set<Network> {
        val current = networks
        if (current.isNotEmpty()) return current

        val cm = connectivity ?: return emptySet()
        val isPhysical: (Network) -> Boolean = { net ->
            cm.getNetworkCapabilities(net)?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == false
        }

        val available = cm.allNetworks.filter(isPhysical).toSet()
        if (available.isNotEmpty()) return available

        return cm.activeNetwork?.takeIf(isPhysical)?.let { setOf(it) } ?: emptySet()
    }

    private fun getLanNetworks(): List<Network> {
        val cm = connectivity ?: return emptyList()
        return getActivePhysicalNetworks().filter { network ->
            cm.getNetworkCapabilities(network)?.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) == false
        }
    }

    private fun LinkProperties.localIps() = linkAddresses
        .map { it.address }
        .filterIsInstance<Inet4Address>()
        .filterNot { it.isLoopbackAddress }
        .mapNotNull { it.hostAddress }

    private fun LinkProperties.localGateways() = routes
        .filter { it.isDefaultRoute() }
        .mapNotNull { it.gateway }
        .filterIsInstance<Inet4Address>()
        .filterNot { it.isLoopbackAddress || it.isAnyLocalAddress }
        .mapNotNull { it.hostAddress }

    fun getLocalIpAddresses(): List<String> = runCatching {
        getLanNetworks().flatMap { connectivity?.getLinkProperties(it)?.localIps().orEmpty() }
    }.getOrElse {
        android.util.Log.e("VpnPlugin", "getLocalIpAddresses error: ${it.message}")
        emptyList()
    }

    fun getLocalGateways(): List<String> = runCatching {
        getLanNetworks().flatMap { connectivity?.getLinkProperties(it)?.localGateways().orEmpty() }
    }.getOrElse {
        android.util.Log.e("VpnPlugin", "getLocalGateways error: ${it.message}")
        emptyList()
    }

    // A standby mobile network can coexist with Wi-Fi. Match only the VPN upstream.
    internal fun smartStopNetwork(): SmartStopNetwork? {
        val cm = connectivity ?: return null
        val network = getDefaultPhysicalUpstreamNetwork() ?: return null
        val caps = cm.getNetworkCapabilities(network) ?: return null
        if (caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)) {
            return SmartStopNetwork(network.networkHandle, cellular = true)
        }
        val link = cm.getLinkProperties(network) ?: return null
        val ips = link.localIps()
        return SmartStopNetwork(
            handle = network.networkHandle,
            cellular = false,
            ips = ips,
            gateways = link.localGateways(),
            hasDefaultRoute = link.routes.any {
                it.isDefaultRoute() && (ips.isEmpty() || it.destination.address is Inet4Address)
            },
        )
    }

    private val physicalTransports = listOf(
        NetworkCapabilities.TRANSPORT_ETHERNET to "Ethernet",
        NetworkCapabilities.TRANSPORT_WIFI to "Wi-Fi",
        NetworkCapabilities.TRANSPORT_CELLULAR to "Cellular",
    )

    private fun getDefaultPhysicalNetwork(): Network? {
        val cm = connectivity ?: return null
        val active = cm.activeNetwork
        val activeCaps = active?.let { cm.getNetworkCapabilities(it) }
        if (active != null && activeCaps?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == false) {
            return active
        }
        defaultNetwork?.takeIf {
            cm.getNetworkCapabilities(it)?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == false
        }?.let { return it }
        return getActivePhysicalNetworks().maxByOrNull { network ->
            val caps = cm.getNetworkCapabilities(network) ?: return@maxByOrNull -1
            val index = physicalTransports.indexOfFirst { caps.hasTransport(it.first) }
            var score = if (index < 0) 0 else physicalTransports.size - index
            if (caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)) score += 4
            if (index >= 0 && activeCaps?.hasTransport(physicalTransports[index].first) == true) score += 8
            score
        }
    }

    fun getNetworkInfo(): Map<String, Any> = runCatching {
        val cm = connectivity
        val network = getDefaultPhysicalNetwork()
        val caps = network?.let { cm?.getNetworkCapabilities(it) }
        val link = network?.let { cm?.getLinkProperties(it) }
        val addresses = link?.linkAddresses
            ?.map { it.address }
            ?.filter { !it.isLoopbackAddress && !it.isLinkLocalAddress }
            .orEmpty()
        val gateway = link?.routes
            ?.filter { it.isDefaultRoute() }
            ?.mapNotNull { it.gateway }
            ?.firstOrNull { it is Inet4Address && !it.isAnyLocalAddress }
        mapOf(
            "type" to (physicalTransports.firstOrNull { caps?.hasTransport(it.first) == true }?.second ?: ""),
            "interface" to (link?.interfaceName ?: ""),
            "ip" to ((addresses.firstOrNull { it is Inet4Address } ?: addresses.firstOrNull())?.hostAddress ?: ""),
            "gateway" to (gateway?.hostAddress ?: ""),
            "dns" to link?.dnsServers?.mapNotNull { it.hostAddress }.orEmpty(),
        )
    }.getOrElse {
        android.util.Log.e("VpnPlugin", "getNetworkInfo error: ${it.message}")
        emptyMap()
    }

    private fun isPhysicalInternetCapabilities(caps: NetworkCapabilities?): Boolean =
        caps != null &&
            !caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN) &&
            caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN) &&
            caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) &&
            caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_RESTRICTED)

    private fun getPhysicalUpstreamNetworks(exclude: Network? = null): Set<Network> {
        val cm = connectivity ?: return emptySet()
        val matches: (Network) -> Boolean = { net ->
            net != exclude && isPhysicalInternetCapabilities(cm.getNetworkCapabilities(net))
        }

        val tracked = networks.filterTo(LinkedHashSet(), matches)
        if (tracked.isNotEmpty()) return tracked

        @Suppress("DEPRECATION")
        val all = runCatching { cm.allNetworks }.getOrNull()
            ?.filterTo(LinkedHashSet(), matches)
            .orEmpty()
        if (all.isNotEmpty()) return all

        return cm.activeNetwork?.takeIf(matches)?.let(::setOf) ?: emptySet()
    }

    private fun getDefaultPhysicalUpstreamNetwork(exclude: Network? = null): Network? {
        val cm = connectivity ?: return null
        val active = cm.activeNetwork
        val activeCaps = active?.let { cm.getNetworkCapabilities(it) }
        if (active != null && active != exclude && isPhysicalInternetCapabilities(activeCaps)) {
            return active
        }
        defaultNetwork?.takeIf {
            it != exclude && isPhysicalInternetCapabilities(cm.getNetworkCapabilities(it))
        }?.let { return it }
        return getPhysicalUpstreamNetworks(exclude).maxByOrNull { network ->
            val caps = cm.getNetworkCapabilities(network) ?: return@maxByOrNull -1
            val index = physicalTransports.indexOfFirst { caps.hasTransport(it.first) }
            var score = if (index < 0) 0 else physicalTransports.size - index
            if (caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)) score += 4
            if (index >= 0 && activeCaps?.hasTransport(physicalTransports[index].first) == true) score += 8
            score
        }
    }

    private fun resolveOnlineUnderlyingMode(upstream: Network): UnderlyingNetworkMode =
        if (Build.VERSION.SDK_INT == Build.VERSION_CODES.P) {
            UnderlyingNetworkMode.Explicit(upstream)
        } else {
            UnderlyingNetworkMode.FollowSystemDefault
        }

    internal fun initialUnderlyingNetworkMode(): UnderlyingNetworkMode {
        if (Build.VERSION.SDK_INT != Build.VERSION_CODES.P) {
            return UnderlyingNetworkMode.FollowSystemDefault
        }
        val upstream = getDefaultPhysicalUpstreamNetwork()
        return if (upstream != null) {
            UnderlyingNetworkMode.Explicit(upstream)
        } else {
            UnderlyingNetworkMode.FollowSystemDefault
        }
    }

    private fun activeVpnService(): BettboxVpnService? {
        if (GlobalState.currentRunState != RunState.START || GlobalState.isSmartStopped) return null
        return bettBoxService as? BettboxVpnService
    }

    private fun cancelOfflineUnderlyingCheck() {
        synchronized(underlyingSyncLock) {
            offlineUnderlyingJob?.cancel()
            offlineUnderlyingJob = null
        }
    }

    private fun syncUnderlyingNetworks(
        availableNetwork: Network? = null,
        lostNetwork: Network? = null,
    ) {
        synchronized(underlyingSyncLock) {
            val vpnService = activeVpnService()
            if (vpnService == null) {
                offlineUnderlyingJob?.cancel()
                offlineUnderlyingJob = null
                return
            }

            val upstream = getDefaultPhysicalUpstreamNetwork(exclude = lostNetwork)
                ?: availableNetwork?.takeIf { it != lostNetwork }
            if (upstream != null) {
                offlineUnderlyingJob?.cancel()
                offlineUnderlyingJob = null
                vpnService.applyUnderlyingNetworkMode(resolveOnlineUnderlyingMode(upstream))
                return
            }

            if (offlineUnderlyingJob?.isActive == true) return
            offlineUnderlyingJob = scope.launch {
                delay(OFFLINE_UNDERLYING_DEBOUNCE_MS)
                synchronized(underlyingSyncLock) {
                    if (!isActive) return@launch
                    offlineUnderlyingJob = null
                    val activeService = activeVpnService() ?: return@launch
                    val currentUpstream = getDefaultPhysicalUpstreamNetwork()
                    val targetMode = if (currentUpstream != null) {
                        resolveOnlineUnderlyingMode(currentUpstream)
                    } else {
                        UnderlyingNetworkMode.Offline
                    }
                    activeService.applyUnderlyingNetworkMode(targetMode)
                }
            }
        }
    }

    fun handleStart(options: VpnOptions): Boolean {
        bindingForSmartResume = false
        registerNetworkCallback()
        onUpdateNetwork()
        if (options.enable != this.options?.enable) {
            this.bettBoxService = null
        }
        this.options = options
        handleStartService()
        return true
    }

    fun requestGc() {
        scope.launch { Core.gc() }
    }

    fun onUpdateNetwork() = synchronized(networkUpdateLock) {
        val dns = getCurrentDns()
        if (dns != lastDns) {
            lastDns = dns
            Core.setDns(dns)
        }
        val key = getNetworkKey()
        if (key != lastNetworkKey) {
            lastNetworkKey = key
            Core.setNetworkKey(key)
        }
    }

    private fun getNetworkKey(): String = runCatching {
        val cm = connectivity ?: return ""
        val network = getDefaultPhysicalNetwork() ?: return ""
        val caps = cm.getNetworkCapabilities(network)
        if (caps?.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) == true) {
            val operator = getCellularOperator(caps)
            return if (operator.isEmpty()) "" else "cell:$operator"
        }
        val link = cm.getLinkProperties(network) ?: return ""
        val gateway = link.routes
            .filter { it.isDefaultRoute() }
            .mapNotNull { it.gateway }
            .firstOrNull { it is Inet4Address && !it.isAnyLocalAddress && !it.isLoopbackAddress }
            ?.hostAddress
        if (!gateway.isNullOrEmpty()) return "gw:$gateway"
        val dns = link.dnsServers.mapNotNull { it.hostAddress }.sorted()
        if (dns.isEmpty()) "" else "dns:${dns.joinToString(",")}"
    }.getOrElse {
        android.util.Log.e("VpnPlugin", "getNetworkKey error: ${it.message}")
        ""
    }

    private fun getCellularOperator(caps: NetworkCapabilities): String {
        val telephony = BettboxApplication.getAppContext().getSystemService<TelephonyManager>() ?: return ""
        val specified = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            (caps.networkSpecifier as? TelephonyNetworkSpecifier)?.subscriptionId
                ?.takeIf { it != SubscriptionManager.INVALID_SUBSCRIPTION_ID }
        } else {
            null
        }
        val subscriptionId = specified ?: SubscriptionManager.getDefaultDataSubscriptionId()
        val manager = if (subscriptionId == SubscriptionManager.INVALID_SUBSCRIPTION_ID) {
            telephony
        } else {
            telephony.createForSubscriptionId(subscriptionId)
        }
        return manager.networkOperator.orEmpty().ifEmpty { manager.simOperator.orEmpty() }
    }

    fun notifyScreenStateChanged(isOn: Boolean) {
        Core.screenStateChanged(isOn)
        ServicePlugin.notifyScreenStateChanged(isOn)
    }

    fun updateSpeedTicker(isScreenOn: Boolean) {
        if (isScreenOn) {
            ensureSpeedTicker()
        } else {
            stopSpeedTicker()
        }
    }

    fun getCurrentDns(): String {
        val defaultDns = getDefaultPhysicalNetwork()?.let { connectivity?.resolveDns(it) }.orEmpty()
        val dnsSet = when {
            defaultDns.isNotEmpty() -> defaultDns
            networkDnsMap.isNotEmpty() -> networkDnsMap.values.flatMap { it }
            else -> emptyList()
        }.toSet()
        return when {
            dnsSet.isNotEmpty() -> dnsSet.joinToString(",")
            else -> getAllNetworksDns()
        }
    }

    private fun getAllNetworksDns(): String {
        return runCatching {
            getActivePhysicalNetworks().flatMap { network ->
                connectivity?.resolveDns(network) ?: emptyList()
            }.filter { it.isNotBlank() }.toSet().joinToString(",")
        }.getOrElse { "" }
    }

    private val networkDnsMap = ConcurrentHashMap<Network, List<String>>()

    private val callback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) {
            networks.add(network)
            syncUnderlyingNetworks(availableNetwork = network)
            SmartAutoStop.check()
        }

        override fun onLost(network: Network) {
            networks.remove(network)
            networkDnsMap.remove(network)
            onUpdateNetwork()
            syncUnderlyingNetworks(lostNetwork = network)
            SmartAutoStop.check()
        }

        override fun onLinkPropertiesChanged(network: Network, linkProperties: LinkProperties) {
            val dnsList = linkProperties.dnsServers.map { it.asSocketAddressText(53) }
            networkDnsMap[network] = dnsList
            onUpdateNetwork()
            SmartAutoStop.check()
        }
    }

    private val request = NetworkRequest.Builder().apply {
        addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
        addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
        addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_RESTRICTED)
    }.build()

    private val defaultNetworkCallback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) {
            handleDefaultNetworkChanged(network)
        }

        override fun onLost(network: Network) {
            if (network == defaultNetwork) defaultNetwork = null
            syncUnderlyingNetworks(lostNetwork = network)
        }
    }

    private fun registerNetworkCallback() {
        if (!networkCallbackRegistered.compareAndSet(false, true)) return
        runCatching {
            networks.clear()
            connectivity?.registerNetworkCallback(request, callback)
        }.onFailure {
            networkCallbackRegistered.set(false)
            android.util.Log.e("VpnPlugin", "Failed to register network callback: ${it.message}")
            return
        }
        registerDefaultNetworkCallback()
    }

    private fun registerDefaultNetworkCallback() {
        val cm = connectivity ?: return
        val handler = Handler(Looper.getMainLooper())
        defaultNetwork = null
        defaultNetworkTracked = false
        runCatching {
            when {
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
                    cm.registerBestMatchingNetworkCallback(request, defaultNetworkCallback, handler)
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.P ->
                    cm.requestNetwork(request, defaultNetworkCallback, handler)
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.O ->
                    cm.registerDefaultNetworkCallback(defaultNetworkCallback, handler)
                else -> cm.registerDefaultNetworkCallback(defaultNetworkCallback)
            }
        }.onFailure {
            android.util.Log.e("VpnPlugin", "Failed to register default network callback: ${it.message}")
        }
    }

    private fun unRegisterNetworkCallback() {
        if (!networkCallbackRegistered.compareAndSet(true, false)) return
        cancelOfflineUnderlyingCheck()
        runCatching {
            connectivity?.unregisterNetworkCallback(defaultNetworkCallback)
        }
        runCatching {
            connectivity?.unregisterNetworkCallback(callback)
        }.onFailure {
            android.util.Log.e("VpnPlugin", "Failed to unregister network callback: ${it.message}")
        }.also {
            defaultNetwork = null
            defaultNetworkTracked = false
            networks.clear()
            networkDnsMap.clear()
            onUpdateNetwork()
        }
    }

    private fun handleDefaultNetworkChanged(network: Network) {
        val changed = defaultNetworkTracked && network != defaultNetwork
        defaultNetwork = network
        defaultNetworkTracked = true
        onUpdateNetwork()
        val physicalAvailable = network.takeIf {
            isPhysicalInternetCapabilities(connectivity?.getNetworkCapabilities(it))
        }
        syncUnderlyingNetworks(availableNetwork = physicalAvailable)
        if (changed) {
            defaultNetworkChangedAt = SystemClock.elapsedRealtime()
            ServicePlugin.notifyNetworkChanged()
        }
        SmartAutoStop.check(defaultChanged = changed)
    }

    fun handleQuickResponse() {
        if (GlobalState.currentRunState != RunState.START) return
        if (defaultNetworkChangedAt <= maxOf(tunStartedAt, quickResponseAt)) return
        quickResponseAt = SystemClock.elapsedRealtime()
        android.util.Log.d("VpnPlugin", "Quick Response: Default network changed")
        scope.launch { Core.onNetworkChanged() }
    }

    fun requestSmartAutoStopCheck() = SmartAutoStop.check()

    private suspend fun startForeground() {
        val shouldUpdate = GlobalState.runLock.withLock {
            GlobalState.currentRunState == RunState.START || GlobalState.isSmartStopped
        }
        if (!shouldUpdate) return

        try {
            bettBoxService?.startForeground()
        } catch (e: Exception) {
            android.util.Log.e("VpnPlugin", "startForeground error: ${e.message}")
        }
        ensureSpeedTicker()
    }

    fun handleUpdateNotificationSpeed(profileName: String, speedInfo: String) {
        if (profileName != GlobalState.currentProfileName ||
            !GlobalState.isSpeedNotificationEnabled
        ) {
            GlobalState.currentProfileName = profileName
            GlobalState.isSpeedNotificationEnabled = true
        }
        updateNotificationSpeed(profileName, speedInfo)
        ensureSpeedTicker()
    }

    private fun isInteractive(): Boolean =
        BettboxApplication.getAppContext().getSystemService<PowerManager>()?.isInteractive != false

    private fun ensureSpeedTicker() {
        synchronized(speedTickerLock) {
            if (!GlobalState.isSpeedNotificationEnabled) return
            if (GlobalState.currentRunState != RunState.START) return
            if (speedTickerJob?.isActive == true) return
            if (!isInteractive()) return
            speedTickerJob = scope.launch {
                val trafficPair = LongArray(2)
                var lastUp = -1L
                var lastDown = -1L
                var lastProfile = ""
                while (isActive) {
                    delay(1000)
                    if (!GlobalState.isSpeedNotificationEnabled || !isInteractive()) break
                    if (GlobalState.currentRunState == RunState.STOP) break
                    if (GlobalState.currentRunState != RunState.START || bettBoxService == null) {
                        continue
                    }
                    if (!Core.readTraffic(trafficPair)) continue
                    val up = trafficPair[0]
                    val down = trafficPair[1]
                    val profileName = GlobalState.currentProfileName
                    if (up == lastUp && down == lastDown && profileName == lastProfile) {
                        continue
                    }
                    lastUp = up
                    lastDown = down
                    lastProfile = profileName
                    applyNotificationSpeed(profileName, trafficSpeedInfo(up, down))
                }
            }
        }
    }

    private fun stopSpeedTicker() {
        synchronized(speedTickerLock) {
            speedTickerJob?.cancel()
            speedTickerJob = null
        }
    }

    private suspend fun applyNotificationSpeed(profileName: String, speedInfo: String) {
        runCatching {
            when (val service = bettBoxService) {
                is BettboxVpnService -> service.updateNotificationSpeed(profileName, speedInfo)
                is BettboxService -> service.updateNotificationSpeed(profileName, speedInfo)
                else -> Unit
            }
        }.onFailure {
            android.util.Log.e("VpnPlugin", "updateNotificationSpeed error: ${it.message}")
        }
    }

    fun updateNotificationSpeed(profileName: String, speedInfo: String) {
        scope.launch {
            applyNotificationSpeed(profileName, speedInfo)
        }
    }

    fun restoreNotification() {
        stopSpeedTicker()
        scope.launch {
            runCatching {
                when (val service = bettBoxService) {
                    is BettboxVpnService -> service.restoreNotification()
                    is BettboxService -> service.restoreNotification()
                    else -> Unit
                }
            }.onFailure {
                android.util.Log.e("VpnPlugin", "restoreNotification error: ${it.message}")
            }
        }
    }

    fun setHighPriorityNotification(enabled: Boolean) {
        GlobalState.isNotificationHighPriority = enabled
        (bettBoxService as? BettboxService)?.resetNotificationBuilder()
        (bettBoxService as? BettboxVpnService)?.resetNotificationBuilder()
        if (GlobalState.currentRunState == RunState.START) {
            scope.launch {
                startForeground()
            }
        }
    }

    fun getStatus(): Boolean {
        return GlobalState.runLock.withLock {
            GlobalState.currentRunState == RunState.START && bettBoxService != null
        }
    }

    private fun handleStartService() {
        if (GlobalState.isCurrentlyStopping()) {
            android.util.Log.w("VpnPlugin", "VPN is in stopping state, delay start request")
            scope.launch {
                repeat(10) {
                    delay(100)
                    if (!GlobalState.isCurrentlyStopping()) {
                        handleStartService()
                        return@launch
                    }
                }
                GlobalState.updateRunState(RunState.STOP)
                ServicePlugin.notifyVpnStartFailed()
            }
            return
        }
        if (bettBoxService == null) {
            bindService()
            return
        }

        scope.launch {
            try {
                val currentOptions = options
                var wasSmartStopped = false
                val startAllowed = GlobalState.runLock.withLock {
                    if (GlobalState.currentRunState == RunState.START) {
                        android.util.Log.d("VpnPlugin", "Service already running, refreshing notification")
                        scope.launch { startForeground() }
                        return@withLock false
                    }
                    if (currentOptions == null) {
                        ServicePlugin.appError("VpnPlugin", "Start failed, no options")
                        GlobalState.updateRunState(RunState.STOP)
                        return@withLock false
                    }
                    wasSmartStopped = GlobalState.isSmartStopped
                    GlobalState.isSmartStopped = false
                    GlobalState.smartStopOverride = if (wasSmartStopped) {
                        getDefaultPhysicalUpstreamNetwork()?.networkHandle
                    } else null
                    GlobalState.updateRunState(RunState.START)
                    lastStartForegroundParams = null
                    true
                }

                if (!startAllowed || currentOptions == null) return@launch

                val started = performStartCore(
                    currentOptions,
                    retry = true,
                    notifyOnFailure = true,
                )
                if (!started) return@launch
                requestSmartAutoStopCheck()
                if (wasSmartStopped) {
                    ServicePlugin.notifyNetworkChanged()
                }
            } catch (e: Exception) {
                ServicePlugin.appError("VpnPlugin", "Start failed: ${e.message}")
                GlobalState.updateRunState(RunState.STOP)
            }
        }
    }

    private suspend fun performStartCore(
        currentOptions: VpnOptions,
        retry: Boolean,
        notifyOnFailure: Boolean,
    ): Boolean {
        resumeCore()
        var fd: Int? = 0
        try {
            fd = bettBoxService?.start(currentOptions)
        } catch (e: Exception) {
            android.util.Log.e("VpnPlugin", "First start attempt failed: ${e.message}")
        }

        if (currentOptions.enable && (fd == null || fd <= 0)) {
            val prepareIntent = runCatching {
                android.net.VpnService.prepare(BettboxApplication.getAppContext())
            }.getOrNull()
            if (prepareIntent != null) {
                var wasBound = false
                val shouldHandle = GlobalState.runLock.withLock {
                    if (GlobalState.currentRunState != RunState.START) {
                        false
                    } else {
                        GlobalState.updateRunState(RunState.STOP)
                        wasBound = isBind
                        isBind = false
                        bettBoxService = null
                        true
                    }
                }
                if (wasBound) {
                    runCatching {
                        BettboxApplication.getAppContext().unbindService(connection)
                    }.onFailure {
                        android.util.Log.e("VpnPlugin", "unbindService error: ${it.message}")
                    }
                }
                if (!shouldHandle) return false
                val appPlugin = if (notifyOnFailure) GlobalState.getCurrentAppPlugin() else null
                if (appPlugin != null) {
                    withContext(Dispatchers.Main) {
                        appPlugin.requestVpnPermission {
                            val granted = runCatching {
                                android.net.VpnService.prepare(BettboxApplication.getAppContext())
                            }.getOrNull() == null
                            if (granted) handleStartService() else ServicePlugin.notifyVpnStartFailed()
                        }
                    }
                    return false
                }
                ServicePlugin.appWarn("VpnPlugin", "VPN permission required")
                if (notifyOnFailure) {
                    ServicePlugin.notifyVpnStartFailed()
                }
                return false
            }
        }

        if (fd == null || (currentOptions.enable && fd <= 0)) {
            if (retry) {
                android.util.Log.w("VpnPlugin", "VPN establish failed, retrying...")
                delay(300)
                try {
                    fd = bettBoxService?.start(currentOptions)
                } catch (e: Exception) {
                    android.util.Log.e("VpnPlugin", "Retry start failed: ${e.message}")
                }
            }
        }

        if (fd == null || (currentOptions.enable && fd <= 0)) {
            ServicePlugin.appError("VpnPlugin", "Establish VPN failed after retry")
            GlobalState.runLock.withLock { GlobalState.updateRunState(RunState.STOP) }
            if (notifyOnFailure) {
                ServicePlugin.notifyVpnStartFailed()
            }
            return false
        }

        val canStart = GlobalState.runLock.withLock {
            if (GlobalState.currentRunState != RunState.START) {
                bettBoxService?.stop()
                false
            } else true
        }
        if (!canStart) return false

        tunStartedAt = SystemClock.elapsedRealtime()
        val tunStarted = com.appshub.bettbox.core.Core.startTun(
            fd = fd ?: 0,
            protect = this@VpnPlugin::protect,
            resolverProcess = this@VpnPlugin::resolverProcess,
        )
        if (!tunStarted) {
            ServicePlugin.appError("VpnPlugin", "Start TUN failed")
            GlobalState.runLock.withLock { GlobalState.updateRunState(RunState.STOP) }
            if (notifyOnFailure) {
                ServicePlugin.notifyVpnStartFailed()
            }
            return false
        }

        val started = GlobalState.runLock.withLock {
            if (GlobalState.currentRunState != RunState.START) {
                Core.stopTun()
                return@withLock false
            }
            GlobalState.isSmartStopped = false
            scope.launch {
                startForeground()
                startStickyService()
            }
            Core.screenStateChanged(isInteractive())
            if (currentOptions.dozeSuspend) {
                suspendModule?.uninstall()
                suspendModule = SuspendModule(BettboxApplication.getAppContext())
                suspendModule?.install()
            }
            true
        }
        onUpdateNetwork()
        if (started) {
            syncUnderlyingNetworks()
            ServicePlugin.notifyRunStateChanged(RunState.START)
        }
        return started
    }

    private fun startStickyService() {
        GlobalState.runLock.withLock {
            if (GlobalState.currentRunState != RunState.START) return
            if (bettBoxService !is BettboxVpnService) return
            val context = BettboxApplication.getAppContext()
            runCatching {
                context.startService(Intent(context, BettboxVpnService::class.java))
            }.onFailure {
                android.util.Log.w("VpnPlugin", "startService error: ${it.message}")
            }
        }
    }

    private fun protect(fd: Int): Boolean {
        var retries = 0
        while (retries < 5) {
            val success = runCatching {
                (bettBoxService as? BettboxVpnService)?.protect(fd) == true
            }.getOrDefault(false)
            
            if (success) return true
            
            retries++
            if (retries < 5) {
                Thread.sleep(60)
            }
        }
        android.util.Log.e("VpnPlugin", "protect failed for fd $fd after retries")
        return false
    }

    private fun resolverProcess(
        protocol: Int,
        source: InetSocketAddress,
        target: InetSocketAddress,
        uid: Int,
    ): String = runCatching {
        val nextUid = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            connectivity?.getConnectionOwnerUid(protocol, source, target) ?: -1
        } else {
            uid
        }
        if (nextUid == -1) {
            return@runCatching ""
        }
        uidPageNameMap.getOrPut(nextUid) {
            BettboxApplication.getAppContext().packageManager?.getPackagesForUid(nextUid)
                ?.firstOrNull() ?: ""
        }
    }.getOrElse {
        android.util.Log.e("VpnPlugin", "resolverProcess error: ${it.message}")
        ""
    }

    fun handleStop(force: Boolean = false) {
        val serviceRef: BaseServiceInterface?
        val wasBound: Boolean
        val shouldForceStop: Boolean
        GlobalState.runLock.withLock {
            if (!force && GlobalState.currentRunState == RunState.STOP && !GlobalState.isSmartStopped) return
            GlobalState.isSmartStopped = false
            GlobalState.smartStopOverride = null
            GlobalState.updateIsStopping(true)
            GlobalState.updateRunState(RunState.STOP)
            if (!force) {
                ServicePlugin.notifyRunStateChanged(RunState.STOP)
            }
            serviceRef = bettBoxService
            wasBound = isBind
            shouldForceStop = force || bettBoxService == null
        }

        stopSpeedTicker()
        cancelOfflineUnderlyingCheck()
        suspendModule?.uninstall()
        suspendModule = null
        Core.stopTun()
        (serviceRef as? BettboxVpnService)?.clearEstablishedState()
        serviceRef?.stop()

        runCatching {
            if (wasBound) {
                BettboxApplication.getAppContext().unbindService(connection)
                isBind = false
            }
            bettBoxService = null
        }.onFailure {
            android.util.Log.e("VpnPlugin", "unbindService error: ${it.message}")
        }

        val context = BettboxApplication.getAppContext()
        if (shouldForceStop) {
            context.stopService(Intent(context, BettboxVpnService::class.java))
            context.stopService(Intent(context, BettboxService::class.java))
        }

        runCatching {
            context.getSystemService<android.app.NotificationManager>()
                ?.cancel(GlobalState.NOTIFICATION_ID)
        }.onFailure {
            android.util.Log.e("VpnPlugin", "cancel notification error: ${it.message}")
        }

        scope.launch {
            delay(300)
            GlobalState.updateIsStopping(false)
            delay(200)
            withContext(Dispatchers.Main) {
                releaseIdleNetworkCallback()
            }
        }
    }

    private fun releaseIdleNetworkCallback() {
        if (GlobalState.flutterEngine != null) return
        if (GlobalState.currentRunState != RunState.STOP || GlobalState.isSmartStopped) return
        unRegisterNetworkCallback()
    }

    fun handleSmartStop() {
        GlobalState.runLock.withLock {
            if (GlobalState.currentRunState != RunState.START || bettBoxService == null) return
            GlobalState.updateRunState(RunState.STOP)
            GlobalState.isSmartStopped = true
        }
        stopSpeedTicker()
        cancelOfflineUnderlyingCheck()
        suspendModule?.uninstall()
        suspendModule = null
        Core.stopTun()
        (bettBoxService as? BettboxVpnService)?.clearEstablishedState()
        Core.suspended(true)
        (bettBoxService as? BettboxService)?.resetNotificationBuilder()
        (bettBoxService as? BettboxVpnService)?.resetNotificationBuilder()
        scope.launch {
            startForeground()
        }
        scope.launch(Dispatchers.Main) {
            Toast.makeText(BettboxApplication.getAppContext(), "Bettbox Suspended", Toast.LENGTH_SHORT).show()
        }
        ServicePlugin.notifyNetworkChanged()
    }

    suspend fun handleSmartResume(options: VpnOptions) {
        GlobalState.runLock.withLock {
            if (!GlobalState.isSmartStopped || GlobalState.currentRunState != RunState.STOP) return
            this.options = options
            if (bettBoxService == null) {
                bindService(smartResume = true)
                return
            }
            GlobalState.updateRunState(RunState.START)
            lastStartForegroundParams = null
        }

        (bettBoxService as? BettboxService)?.resetNotificationBuilder()
        (bettBoxService as? BettboxVpnService)?.resetNotificationBuilder()
        // Only a successful start clears the suspension. Manual stop clears it independently.
        try {
            if (performStartCore(options, retry = false, notifyOnFailure = false)) {
                withContext(Dispatchers.Main) {
                    Toast.makeText(BettboxApplication.getAppContext(), "Bettbox Connected", Toast.LENGTH_SHORT).show()
                }
            }
        } finally {
            GlobalState.runLock.withLock {
                if (GlobalState.isSmartStopped) {
                    GlobalState.updateRunState(RunState.STOP)
                    (bettBoxService as? BettboxVpnService)?.clearEstablishedState()
                    Core.suspended(true)
                }
            }
            ServicePlugin.notifyNetworkChanged()
        }
    }

    fun resumeCore() {
        Core.suspended(false)
    }

    private fun bindService(smartResume: Boolean = false) {
        if (!isBinding.compareAndSet(false, true)) return
        bindingForSmartResume = smartResume

        bindTimeoutJob?.cancel()
        bindTimeoutJob = scope.launch {
            delay(10_000L)
            if (isBinding.compareAndSet(true, false)) {
                ServicePlugin.appWarn("VpnPlugin", "Bind service timeout")
                GlobalState.runLock.withLock {
                    if (GlobalState.currentRunState == RunState.PENDING) {
                        GlobalState.updateRunState(RunState.STOP)
                    }
                }
            }
        }

        try {
            if (isBind) {
                BettboxApplication.getAppContext().unbindService(connection)
                isBind = false
            }
            val intent = Intent(
                BettboxApplication.getAppContext(),
                if (options?.enable == true) BettboxVpnService::class.java else BettboxService::class.java
            )
            val res = BettboxApplication.getAppContext().bindService(intent, connection, Context.BIND_AUTO_CREATE)
            if (!res) {
                isBinding.set(false)
                bindTimeoutJob?.cancel()
                bindTimeoutJob = null
                ServicePlugin.appError("VpnPlugin", "Bind service rejected")
            }
        } catch (e: Exception) {
            isBinding.set(false)
            bindTimeoutJob?.cancel()
            bindTimeoutJob = null
            ServicePlugin.appError("VpnPlugin", "Bind service failed: ${e.message}")
        }
    }
}