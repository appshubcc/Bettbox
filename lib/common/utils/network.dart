part of '../utils.dart';

extension UtilsNetwork on Utils {
  Future<String?> getLocalIpAddress() async {
    List<NetworkInterface> interfaces =
        await NetworkInterface.list(includeLoopback: false)
          ..sort((a, b) {
            if (a.isWifi && !b.isWifi) return -1;
            if (!a.isWifi && b.isWifi) return 1;
            if (a.includesIPv4 && !b.includesIPv4) return -1;
            if (!a.includesIPv4 && b.includesIPv4) return 1;
            return 0;
          });
    for (final interface in interfaces) {
      final nameLower = interface.name.toLowerCase();
      if (nameLower.contains('tun') ||
          nameLower.contains('vpn') ||
          nameLower.contains('tap') ||
          nameLower.contains('ppp')) {
        continue;
      }
      final addresses = interface.addresses;
      if (addresses.isEmpty) {
        continue;
      }
      addresses.sort((a, b) {
        if (a.isIPv4 && !b.isIPv4) return -1;
        if (!a.isIPv4 && b.isIPv4) return 1;
        return 0;
      });
      return addresses.first.address;
    }
    return '';
  }

  Future<List<String>> getLocalGateways() async {
    if (system.isAndroid) {
      try {
        final gateways = await const MethodChannel('service')
            .invokeListMethod<String>('getLocalGateways');
        if (gateways != null && gateways.isNotEmpty) {
          return gateways;
        }
      } catch (_) {
        try {
          final gateways = await const MethodChannel('vpn')
              .invokeListMethod<String>('getLocalGateways');
          if (gateways != null && gateways.isNotEmpty) {
            return gateways;
          }
        } catch (_) {}
      }
    }
    final routes = await _getDefaultRoutes();
    return routes.map((route) => route.gateway).toList();
  }

  Future<List<String>> getLanAddresses() async {
    final addresses = <String>[];
    void add(String address) {
      if (address.isNotEmpty && !addresses.contains(address)) {
        addresses.add(address);
      }
    }

    try {
      final primary = (await getNetworkInfo()).ip;
      if (primary.isNotEmpty && !primary.contains(':')) add(primary);
      if (system.isAndroid) {
        final list = await const MethodChannel('service')
            .invokeListMethod<String>('getLocalIpAddresses');
        for (final address in list ?? const <String>[]) {
          add(address);
        }
        return addresses;
      }
      for (final address in await getInterfaceIPv4Addresses()) {
        add(address);
      }
    } catch (_) {}
    return addresses;
  }

  Future<List<String>> getInterfaceIPv4Addresses() async {
    final interfaces = await NetworkInterface.list(includeLoopback: false);
    return [
      for (final interface in interfaces)
        if (!_virtualInterfaceRegExp.hasMatch(interface.name) &&
            !_bridgeInterfaceRegExp.hasMatch(interface.name))
          for (final address in interface.addresses)
            if (address.isIPv4 && !address.isLinkLocal) address.address,
    ];
  }

  Future<List<CoreInterface>> getNetworkInterfaces() async {
    final interfaces = await NetworkInterface.list(includeLoopback: false);
    final result = <CoreInterface>[
      for (final interface in interfaces)
        if (interface.addresses.isNotEmpty &&
            !_virtualInterfaceRegExp.hasMatch(interface.name) &&
            !_bridgeInterfaceRegExp.hasMatch(interface.name))
          CoreInterface(
            name: interface.name,
            addresses: [
              for (final address in interface.addresses) address.address,
            ],
          ),
    ];
    return result..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<NetworkInfo> getNetworkInfo() async {
    try {
      if (system.isAndroid) {
        final info = await const MethodChannel('service')
            .invokeMapMethod<String, Object?>('getNetworkInfo');
        return info == null ? const NetworkInfo() : NetworkInfo.fromJson(info);
      }
      final routes = await _getDefaultRoutes();
      final route = routes
          .where(
            (route) =>
                route.gateway != '0.0.0.0' &&
                !_virtualInterfaceRegExp.hasMatch(route.interfaceName),
          )
          .firstOrNull;
      final interfaces = await NetworkInterface.list(includeLoopback: false);
      final matchedInterface = interfaces
          .where((interface) => interface.name == route?.interfaceName)
          .firstOrNull;
      final Iterable<InternetAddress> addresses =
          matchedInterface?.addresses.where(
            (address) => !address.isLinkLocal,
          ) ??
          const <InternetAddress>[];
      final address =
          addresses.where((address) => address.isIPv4).firstOrNull ??
          addresses.firstOrNull;
      return NetworkInfo(
        type: await _getConnectivityType(),
        interfaceName: route?.interfaceName ?? '',
        ip: address?.address ?? await getLocalIpAddress() ?? '',
        gateway: route?.gateway ?? '',
        dns: await _getSystemDns(),
      );
    } catch (_) {
      return const NetworkInfo();
    }
  }

  Future<bool> isCellularNetwork() async {
    return await _getConnectivityType() == 'Cellular';
  }

  Future<String> _getConnectivityType() async {
    try {
      final results = await Connectivity().checkConnectivity();
      if (results.contains(ConnectivityResult.wifi)) return 'Wi-Fi';
      if (results.contains(ConnectivityResult.ethernet)) return 'Ethernet';
      if (results.contains(ConnectivityResult.mobile)) return 'Cellular';
    } catch (_) {}
    return '';
  }

  Future<List<String>> _getSystemDns() async {
    if (Platform.isMacOS) {
      return await MacOS().systemDns ?? [];
    }
    if (Platform.isWindows) {
      return _getWindowsDns();
    }
    if (Platform.isLinux) {
      return _getLinuxDns();
    }
    return [];
  }

  Future<List<String>> _getWindowsDns() async {
    try {
      final result = await Process.run('powershell', [
        '-NoProfile',
        '-Command',
        r'$route = Get-NetRoute -DestinationPrefix "0.0.0.0/0" | Where-Object { $_.InterfaceAlias -notmatch "(?i)(tun|tap|wintun|meta|clash|vpn)" -and $_.NextHop -ne "0.0.0.0" } | Sort-Object RouteMetric | Select-Object -First 1; if ($route) { (Get-DnsClientServerAddress -InterfaceIndex $route.InterfaceIndex -AddressFamily IPv4).ServerAddresses } else { (Get-DnsClientServerAddress -AddressFamily IPv4).ServerAddresses }',
      ]);
      if (result.exitCode != 0) return [];
      final lines = result.stdout.toString().split('\n');
      final servers = <String>[];
      for (final line in lines) {
        final server = line.trim();
        if (server.isEmpty) continue;
        if (!RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(server)) continue;
        if (server.startsWith('198.18.') || server == '127.0.0.1') continue;
        servers.add(server);
      }
      return servers.toSet().toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<String>> _getLinuxDns() async {
    try {
      final file = File('/etc/resolv.conf');
      if (!await file.exists()) return [];
      final lines = await file.readAsLines();
      final servers = <String>[];
      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.startsWith('nameserver ')) {
          final server = trimmed.substring('nameserver '.length).trim();
          if (server.isNotEmpty &&
              !server.startsWith('198.18.') &&
              server != '127.0.0.1') {
            servers.add(server);
          }
        }
      }
      return servers.toSet().toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<_DefaultRoute>> _getDefaultRoutes() async {
    if (Platform.isLinux) {
      return _getLinuxDefaultRoutes();
    }
    if (Platform.isMacOS) {
      return _getMacOSDefaultRoutes();
    }
    if (Platform.isWindows) {
      return _getWindowsDefaultRoutes();
    }
    return [];
  }

  Future<List<_DefaultRoute>> _getLinuxDefaultRoutes() async {
    try {
      final routeFile = File('/proc/net/route');
      if (!await routeFile.exists()) return [];

      final lines = await routeFile.readAsLines();
      final routes = <({_DefaultRoute route, int metric})>[];
      // Header: Iface Destination Gateway Flags RefCnt Use Metric Mask ...
      for (final line in lines.skip(1)) {
        final parts = line.trim().split(RegExp(r'\s+'));
        if (parts.length < 3) continue;
        if (parts[1] != '00000000') continue; // default route destination
        final gwHex = parts[2];
        if (gwHex == '00000000') continue; // no gateway
        // /proc/net/route stores IPv4 in little-endian hex
        final bytes = [
          int.parse(gwHex.substring(6, 8), radix: 16),
          int.parse(gwHex.substring(4, 6), radix: 16),
          int.parse(gwHex.substring(2, 4), radix: 16),
          int.parse(gwHex.substring(0, 2), radix: 16),
        ];
        routes.add((
          route: (gateway: bytes.join('.'), interfaceName: parts[0]),
          metric: int.tryParse(parts.elementAtOrNull(6) ?? '') ?? 0,
        ));
      }
      routes.sort((a, b) => a.metric.compareTo(b.metric));
      return routes.map((e) => e.route).toList();
    } catch (e) {
      commonPrint.warn('Read gateway failed: $e', module: 'AutoStop');
      return [];
    }
  }

  Future<List<_DefaultRoute>> _getMacOSDefaultRoutes() async {
    try {
      final result = await Process.run('route', ['-n', 'get', 'default']);
      if (result.exitCode != 0) return [];

      var gateway = '';
      var interfaceName = '';
      for (final line in result.stdout.toString().split('\n')) {
        final trimmed = line.trim();
        if (trimmed.startsWith('gateway:')) {
          gateway = trimmed.substring('gateway:'.length).trim();
        } else if (trimmed.startsWith('interface:')) {
          interfaceName = trimmed.substring('interface:'.length).trim();
        }
      }
      // Exclude IPv6/link-local gateways
      if (gateway.isEmpty || gateway.contains(':')) return [];
      return [(gateway: gateway, interfaceName: interfaceName)];
    } catch (e) {
      commonPrint.warn('Read gateway failed: $e', module: 'AutoStop');
      return [];
    }
  }

  Future<List<_DefaultRoute>> _getWindowsDefaultRoutes() async {
    try {
      final result = await Process.run('powershell', [
        '-NoProfile',
        '-Command',
        r"Get-NetRoute -DestinationPrefix '0.0.0.0/0' "
            r'| Sort-Object RouteMetric '
            r'| ForEach-Object { "$($_.NextHop)|$($_.InterfaceAlias)" }',
      ]);
      if (result.exitCode != 0) return [];

      final routes = <_DefaultRoute>[];
      for (final line in result.stdout.toString().split('\n')) {
        final parts = line.trim().split('|');
        final gateway = parts.first;
        if (gateway.isEmpty) continue;
        if (!RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(gateway)) continue;
        routes.add((gateway: gateway, interfaceName: parts.skip(1).join('|')));
      }
      return routes;
    } catch (e) {
      commonPrint.warn('Read gateway failed: $e', module: 'AutoStop');
      return [];
    }
  }
}
