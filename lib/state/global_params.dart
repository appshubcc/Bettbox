part of '../state.dart';

extension GlobalStateParams on GlobalState {
  CoreState getCoreState() {
    final currentProfile = config.currentProfile;
    return CoreState(
      vpnProps: config.vpnProps,
      onlyStatisticsProxy: config.appSetting.onlyStatisticsProxy,
      currentProfileName: currentProfile?.label ?? currentProfile?.id ?? '',
      bypassDomain: config.networkProps.bypassDomain,
      trafficStats: TrafficStatsOptions.fromProps(config.trafficStatsProps),
      delayHistory: config.proxiesStyle.delayStability,
      smartPick:
          config.proxiesStyle.delayStability &&
          config.proxiesStyle.smartTakeover,
      smartNetwork:
          config.proxiesStyle.delayStability &&
          config.proxiesStyle.smartNetwork,
      smartSensitivity: config.proxiesStyle.smartSensitivity,
      networkKey: system.isAndroid
          ? ''
          : appState.localNetwork?.networkKey ?? '',
    );
  }

  Future<SetupParams> buildSetupParams({
    required ClashConfig patchConfig,
    Profile? profile,
    bool runScript = true,
  }) async {
    final targetProfile = profile ?? config.currentProfile;
    final params = SetupParams(
      selectedMap: targetProfile?.selectedMap ?? {},
      testUrl: config.appSetting.testUrl,
    );
    if (targetProfile == null) {
      return params;
    }
    return params.copyWith(
      profilePath: await appPath.getProfilePath(targetProfile.id),
      ageSecretKey: targetProfile.ageSecretKey ?? '',
      scriptedConfig: runScript
          ? await _writeScriptedConfig(targetProfile)
          : '',
      patch: await buildPatchParams(
        patchConfig: patchConfig,
        profile: targetProfile,
      ),
    );
  }

  bool _scriptActive(Profile profile) =>
      profile.runsManagedScript || config.scriptProps.scriptOf(profile) != null;

  bool _groupSwitchesIgnored(Profile profile) =>
      profile.isManaged ||
      config.scriptProps.findScript(profile.scriptId) != null;

  Future<SetupParams?> buildValidateParams(Profile profile) async {
    final currentProfileId = config.currentProfileId;
    if (isService ||
        _scriptActive(profile) ||
        (currentProfileId != null && currentProfileId != profile.id)) {
      return null;
    }
    final patchConfig = config.patchClashConfig;
    return buildSetupParams(
      patchConfig: patchConfig.copyWith.tun(
        enable: patchConfig.tun.enable && appState.realTunEnable,
      ),
      profile: profile,
    );
  }

  Future<String> getRuntimeConfigContent({
    required ClashConfig patchConfig,
    Profile? profile,
  }) async {
    return clashCore.getRuntimeConfig(
      await buildSetupParams(patchConfig: patchConfig, profile: profile),
    );
  }

  Future<({String yaml, String uri})> getProxyConfig(String name) async {
    return clashCore.getProxyConfig(
      await buildSetupParams(patchConfig: config.patchClashConfig),
      name,
    );
  }

  Future<String> validatePatchedConfig({
    required ClashConfig patchConfig,
  }) async {
    return await clashCore.validateConfig(
      '',
      setup: await buildSetupParams(patchConfig: patchConfig),
    );
  }

  Future<Map<String, dynamic>> buildPatchParams({
    required ClashConfig patchConfig,
    required Profile profile,
  }) async {
    if (!isService) {
      await uiManager.initializeUI();
    }
    final tun = patchConfig.tun.getRealTun(
      config.networkProps.bypassPrivateRoute,
      bypassPrivateRouteAddress:
          config.networkProps.realBypassPrivateRouteAddress,
    );
    final externalController = patchConfig.externalController;
    final secret = patchConfig.secret;
    final hasSecret = secret != null && secret.isNotEmpty;
    final hasAuthentication = patchConfig.authentication.isNotEmpty;
    final general = <String, dynamic>{
      'external-controller': patchConfig.allowLan && hasSecret
          ? patchConfig.externalControllerAddress.replaceAll(
              '127.0.0.1',
              '0.0.0.0',
            )
          : patchConfig.externalControllerAddress,
      if (externalController == ExternalControllerStatus.open && hasSecret)
        'secret': secret,
      'external-ui': await appPath.uiPath,
      'external-ui-url': '',
      'external-ui-name': '',
      'tcp-concurrent': patchConfig.tcpConcurrent,
      if (!system.isAndroid && patchConfig.interfaceName.isNotEmpty)
        'interface-name': patchConfig.interfaceName,
      'unified-delay': patchConfig.unifiedDelay,
      'ipv6': patchConfig.ipv6,
      'log-level': patchConfig.logLevel.name,
      'keep-alive-interval': patchConfig.keepAliveInterval,
      'mixed-port': patchConfig.mixedPort,
      'port': patchConfig.port,
      'socks-port': patchConfig.socksPort,
      'redir-port': patchConfig.redirPort,
      'tproxy-port': patchConfig.tproxyPort,
      'find-process-mode': patchConfig.findProcessMode.name,
      'allow-lan': patchConfig.allowLan,
      'authentication': patchConfig.authentication,
      'skip-auth-prefixes':
          hasAuthentication && patchConfig.skipAuthPrefixes.isNotEmpty
          ? patchConfig.skipAuthPrefixes
          : null,
      'mode': patchConfig.mode.name,
      'tun': {
        'enable': tun.enable,
        'device': tun.device,
        if (tun.dnsMode case final dnsMode?) 'dns-mode': dnsMode.name,
        'dns-hijack': tun.dnsHijack,
        'stack': (AppIdentity.isStandard ? tun.stack : TunStack.mips).name,
        'route-address': tun.routeAddress,
        'route-exclude-address': tun.routeExcludeAddress,
        'auto-route': !system.isAndroid,
        'auto-detect-interface': !system.isAndroid,
        'auto-redirect': system.isLinux,
        if (system.isLinux) 'gso': true,
        'strict-route': tun.strictRoute,
        'endpoint-independent-nat': tun.endpointIndependentNat,
        'disable-icmp-forwarding': tun.disableIcmpForwarding,
        'mtu': tun.mtu,
      },
      'geodata-loader': 'memconservative',
      'geodata-mode': false,
      'global-ua': patchConfig.globalUa ?? packageInfo.ua,
    };

    final scriptActive = _groupSwitchesIgnored(profile);
    final overrideData = profile.overrideData;
    final listenPorts = patchConfig.listenPorts;
    final dns = patchConfig.dns.copyWith(
      fakeIpRangeV6: patchConfig.dns.effectiveFakeIpRangeV6(
        ipv6Enabled: patchConfig.ipv6,
      ),
    );

    return {
      'general': general,
      'geox-url': patchConfig.geoXUrl.toJson(),
      'hosts': [
        for (final host in patchConfig.hosts.entries)
          if (system.isAndroid || host.key != 'services.googleapis.cn')
            {'key': host.key, 'value': host.value.splitByMultipleSeparators},
        if (system.isWindows)
          {
            'key': 'dns.msftncsi.com',
            'value': ['131.107.255.255', 'fd3e:4f5a:5b81::1'],
          },
      ],
      'override-dns':
          config.overrideDns &&
          !profile.isManaged &&
          config.scriptProps.findScript(profile.scriptId) == null,
      'node-dns': config.nodeDns,
      'dns': {
        ...dns.toJson(),
        'nameserver-policy': {
          for (final entry in dns.nameserverPolicy.entries)
            entry.key: [
              for (final server in entry.value.split(RegExp('[,;]')))
                if (server.trim() case final value when value.isNotEmpty) value,
            ],
        },
      },
      'ntp': config.overrideNtp ? patchConfig.ntp.toJson() : null,
      'sniffer': config.overrideSniffer ? patchConfig.sniffer.toJson() : null,
      'experimental': config.overrideExperimental
          ? patchConfig.experimental.toJson()
          : null,
      'tunnels': patchConfig.tunnels.isEmpty
          ? null
          : patchConfig.tunnels.map((item) => item.toClashJson()).toList(),
      'providers-path': await appPath.getProvidersDirPath(profile.id),
      'nodes': config.nodes.patchOf(
        profile.id,
        managed: profile.isManaged,
        scripted: nodesScripted(profile),
      ),
      'node-exclude-filter': config.nodeExcludeFilter,
      'health-check-timeout': config.healthCheckTimeout,
      'test-interval': config.testInterval,
      'test-tolerance': config.testTolerance,
      'override-rules': overrideData.enable
          ? {'rules': overrideData.runningRule}
          : null,
      'shared-rules': profile.isManaged && config.managedProps.rules.isNotEmpty
          ? {
              'rules': [
                for (final rule in config.managedProps.rules) rule.value,
              ],
              'fallback': managedDefaultGroup,
            }
          : null,
      'prepend-rules': [
        if (config.vpnProps.loopbackProtection) ...[
          if (listenPorts.isNotEmpty) ...[
            'AND,((DST-PORT,$listenPorts),(IP-CIDR,127.0.0.0/8,no-resolve)),REJECT',
            'AND,((DST-PORT,$listenPorts),(IP-CIDR6,::1/128,no-resolve)),REJECT',
          ],
          if (system.isAndroid)
            'AND,((DST-PORT,853),(IP-CIDR,198.51.100.0/30,no-resolve)),REJECT',
        ],
      ],
      'disabled-groups': scriptActive
          ? const []
          : [
              for (final entry in profile.groupSwitches.entries)
                if (!entry.value) entry.key,
            ],
      'select-global': profile.selectedMap['GLOBAL'] == null,
    };
  }
}
