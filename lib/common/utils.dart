import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lpinyin/lpinyin.dart';

part 'utils/network.dart';
part 'utils/region_codes.dart';

enum IpCategory { tun, lan, public }

typedef _DefaultRoute = ({String gateway, String interfaceName});

final _virtualInterfaceRegExp = RegExp(
  'tun|tap|vpn|ppp|meta|clash|${RegExp.escape(tunDeviceName)}',
  caseSensitive: false,
);

final _bridgeInterfaceRegExp = RegExp(
  r'^(docker|veth|br-|vmnet|vboxnet|virbr|awdl|llw|bridge|zt|tailscale|wg)',
  caseSensitive: false,
);

bool _isVirtualInterface(String name) =>
    _virtualInterfaceRegExp.hasMatch(name) ||
    _bridgeInterfaceRegExp.hasMatch(name);

class Utils {
  Color? getDelayColor(int? delay, ColorScheme colorScheme) {
    if (delay == null) return null;
    if (delay < 0) return colorScheme.dangerColor;
    if (delay < 600) return colorScheme.successColor;
    return colorScheme.warningColor;
  }

  String countryCodeToEmoji(String countryCode) {
    final String code = countryCode.toUpperCase();
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(code)) {
      return countryCode;
    }
    final int firstLetter = code.codeUnitAt(0) - 0x41 + 0x1F1E6;
    final int secondLetter = code.codeUnitAt(1) - 0x41 + 0x1F1E6;
    return String.fromCharCode(firstLetter) + String.fromCharCode(secondLetter);
  }

  String normalizeRegion(String region) {
    final clean = region.trim().toUpperCase();
    final mapped = _regionToCountryCodeMap[clean];
    if (mapped != null) {
      return mapped;
    }
    if (clean.length == 2 && RegExp(r'^[A-Z]{2}$').hasMatch(clean)) {
      return clean;
    }
    return region;
  }

  bool isTunIp(String ip, [InternetAddress? parsedAddress]) {
    final address = parsedAddress ?? InternetAddress.tryParse(ip.trim());
    if (address == null) return false;
    if (address.type == InternetAddressType.IPv4) {
      final raw = address.rawAddress;
      final p0 = raw[0];
      final p1 = raw[1];
      final p2 = raw[2];
      if (p0 == 198 && p1 == 51 && p2 == 100) return true;
      if (p0 == 198 && (p1 == 18 || p1 == 19)) return true;
    } else if (address.type == InternetAddressType.IPv6) {
      final clean = ip.trim().toLowerCase();
      if (clean.startsWith('fdfe:dcba:9876:')) return true;
    }
    return false;
  }

  IpCategory classifyIp(String ip) {
    final clean = ip.trim();
    final address = InternetAddress.tryParse(clean);
    if (address == null) return IpCategory.public;
    if (isTunIp(clean, address)) {
      return IpCategory.tun;
    }
    if (isPrivateOrReservedIp(clean, address)) {
      return IpCategory.lan;
    }
    return IpCategory.public;
  }

  bool isPrivateOrReservedIp(String ip, [InternetAddress? parsedAddress]) {
    final address = parsedAddress ?? InternetAddress.tryParse(ip.trim());
    if (address == null) return false;

    if (address.isLoopback || address.isLinkLocal || address.isMulticast) {
      return true;
    }

    if (address.type == InternetAddressType.IPv4) {
      final raw = address.rawAddress;
      final p0 = raw[0];
      final p1 = raw[1];
      final p2 = raw[2];

      if (p0 == 0) return true;
      if (p0 == 10) return true;
      if (p0 == 100 && (p1 >= 64 && p1 <= 127)) return true;
      if (p0 == 127) return true;
      if (p0 == 169 && p1 == 254) return true;
      if (p0 == 172 && (p1 >= 16 && p1 <= 31)) return true;
      if (p0 == 192 && p1 == 0 && p2 == 0) return true;
      if (p0 == 192 && p1 == 0 && p2 == 2) return true;
      if (p0 == 192 && p1 == 88 && p2 == 99) return true;
      if (p0 == 192 && p1 == 168) return true;
      if (p0 == 198 && (p1 == 18 || p1 == 19)) return true;
      if (p0 == 198 && p1 == 51 && p2 == 100) return true;
      if (p0 == 203 && p1 == 0 && p2 == 113) return true;
      if (p0 >= 224 && p0 <= 239) return true;
      if (p0 >= 240) return true;
    } else if (address.type == InternetAddressType.IPv6) {
      final clean = ip.trim().toLowerCase();
      if (clean == '::1' || clean == '::') return true;
      if (clean.startsWith('fe8') ||
          clean.startsWith('fe9') ||
          clean.startsWith('fea') ||
          clean.startsWith('feb')) {
        return true;
      }
      if (clean.startsWith('fc') || clean.startsWith('fd')) {
        return true;
      }
      if (clean.startsWith('ff')) {
        return true;
      }
      if (clean.startsWith('2001:db8:')) {
        return true;
      }
    }

    return false;
  }

  String get id {
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final random = Random();
    final randomStr = String.fromCharCodes(
      List.generate(8, (_) => random.nextInt(26) + 97),
    );
    return '$timestamp$randomStr';
  }

  String getDateStringLast2(int value) {
    var valueRaw = '0$value';
    return valueRaw.substring(valueRaw.length - 2);
  }

  String get uuidV4 {
    final Random random = Random();
    final bytes = List.generate(16, (_) => random.nextInt(256));

    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;

    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();

    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }

  String getTimeDifference(DateTime dateTime) {
    var currentDateTime = DateTime.now();
    var difference = currentDateTime.difference(dateTime);
    var inHours = difference.inHours;
    var inMinutes = difference.inMinutes;
    var inSeconds = difference.inSeconds;

    return '${getDateStringLast2(inHours)}:${getDateStringLast2(inMinutes)}:${getDateStringLast2(inSeconds)}';
  }

  String getTimeText(int? timeStamp) {
    if (timeStamp == null) {
      return '00:00:00';
    }
    final diff = timeStamp / 1000;
    final inHours = (diff / 3600).floor();
    if (inHours > 99) {
      return '99:59:59';
    }
    final inMinutes = (diff / 60 % 60).floor();
    final inSeconds = (diff % 60).floor();

    return '${getDateStringLast2(inHours)}:${getDateStringLast2(inMinutes)}:${getDateStringLast2(inSeconds)}';
  }

  Locale getSystemLocale() {
    final platformLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final supportedLocales = AppLocalizations.delegate.supportedLocales;

    if (platformLocale.languageCode.toLowerCase() == 'zh') {
      final isTraditional =
          (platformLocale.countryCode?.toUpperCase() == 'TW') ||
          (platformLocale.countryCode?.toUpperCase() == 'HK') ||
          (platformLocale.countryCode?.toUpperCase() == 'MO') ||
          (platformLocale.scriptCode?.toLowerCase() == 'hant');
      return isTraditional
          ? const Locale('zh', 'TC')
          : const Locale('zh', 'CN');
    }

    for (final locale in supportedLocales) {
      if (locale.languageCode == platformLocale.languageCode) {
        return locale;
      }
    }

    return const Locale('zh', 'CN');
  }

  Locale? getLocaleForString(String? localString) {
    if (localString == null) return null;
    var localSplit = localString.split('_');
    if (localSplit.length == 1) {
      return Locale(localSplit[0]);
    }
    if (localSplit.length == 2) {
      return Locale(localSplit[0], localSplit[1]);
    }
    if (localSplit.length == 3) {
      return Locale.fromSubtags(
        languageCode: localSplit[0],
        scriptCode: localSplit[1],
        countryCode: localSplit[2],
      );
    }
    return null;
  }

  int sortByChar(String a, String b) {
    final length = min(a.length, b.length);
    for (var i = 0; i < length; i++) {
      final charA = a[i];
      final charB = b[i];
      if (charA != charB) {
        return charA.compareToLower(charB);
      }
    }
    return a.length.compareTo(b.length);
  }

  String getOverwriteLabel(String label) {
    final reg = RegExp(r'\((\d+)\)$');
    final matches = reg.allMatches(label);
    if (matches.isNotEmpty) {
      final match = matches.last;
      final number = int.parse(match[1] ?? '0') + 1;
      return label.replaceFirst(reg, '($number)', label.length - 3 - 1);
    } else {
      return '$label(1)';
    }
  }

  String getTrayIconPath({
    required Brightness brightness,
    bool isStart = false,
    bool invertTrayIcon = false,
  }) {
    if (system.isLinux) {
      return 'assets/images/icon.png';
    }

    if (system.isMacOS && isStart) {
      return 'assets/images/icon_black.png';
    }

    final suffix = system.isWindows ? 'ico' : 'png';

    final darkPath = !isStart
        ? 'assets/images/icon_light.$suffix'
        : 'assets/images/icon_white.$suffix';
    final lightPath = !isStart
        ? 'assets/images/icon.$suffix'
        : 'assets/images/icon_black.$suffix';

    if (invertTrayIcon) {
      return brightness == Brightness.dark ? lightPath : darkPath;
    }

    return brightness == Brightness.dark ? darkPath : lightPath;
  }

  int compareVersions(String version1, String version2) {
    List<String> v1 = version1.split('+')[0].split('.');
    List<String> v2 = version2.split('+')[0].split('.');
    int major1 = int.parse(v1[0]);
    int major2 = int.parse(v2[0]);
    if (major1 != major2) {
      return major1.compareTo(major2);
    }
    int minor1 = v1.length > 1 ? int.parse(v1[1]) : 0;
    int minor2 = v2.length > 1 ? int.parse(v2[1]) : 0;
    if (minor1 != minor2) {
      return minor1.compareTo(minor2);
    }
    int patch1 = v1.length > 2 ? int.parse(v1[2]) : 0;
    int patch2 = v2.length > 2 ? int.parse(v2[2]) : 0;
    if (patch1 != patch2) {
      return patch1.compareTo(patch2);
    }
    int build1 = version1.contains('+') ? int.parse(version1.split('+')[1]) : 0;
    int build2 = version2.contains('+') ? int.parse(version2.split('+')[1]) : 0;
    return build1.compareTo(build2);
  }

  final Map<String, String> _pinyinCache = {};

  String getPinyin(String value) {
    if (value.isEmpty) return '';
    return _pinyinCache.putIfAbsent(
      value.substring(0, 1),
      () => PinyinHelper.getFirstWordPinyin(value.substring(0, 1)),
    );
  }

  String? getFileNameForDisposition(String? disposition) {
    if (disposition == null) return null;
    final parseValue = HeaderValue.parse(disposition);
    final parameters = parseValue.parameters;
    final fileNamePointKey = parameters.keys.firstWhere(
      (key) => key == 'filename*',
      orElse: () => '',
    );
    if (fileNamePointKey.isNotEmpty) {
      final res = parameters[fileNamePointKey]?.split("''") ?? [];
      if (res.length >= 2) {
        return Uri.decodeComponent(res[1]);
      }
    }
    final fileNameKey = parameters.keys.firstWhere(
      (key) => key == 'filename',
      orElse: () => '',
    );
    if (fileNameKey.isEmpty) return null;
    return parameters[fileNameKey];
  }

  FlutterView getScreen() {
    return WidgetsBinding.instance.platformDispatcher.views.first;
  }

  ViewMode getViewMode(double viewWidth) {
    if (viewWidth <= maxMobileWidth) return ViewMode.mobile;
    if (viewWidth <= maxLaptopWidth) return ViewMode.laptop;
    return ViewMode.desktop;
  }

  int getProxiesColumns(double viewWidth, ProxiesLayout proxiesLayout) {
    final columns = max((viewWidth / 300).ceil(), 2);
    return switch (proxiesLayout) {
      ProxiesLayout.tight => columns + 1,
      ProxiesLayout.standard => columns,
      ProxiesLayout.loose => columns - 1,
    };
  }

  int getProfilesColumns(double viewWidth) {
    return max(min(viewWidth ~/ 320, 3), getProfilesRoomyColumns(viewWidth));
  }

  int getProfilesRoomyColumns(double viewWidth) => max(viewWidth ~/ 400, 1);

  final _indexPrimary = [50, 100, 200, 300, 400, 500, 600, 700, 800, 850, 900];

  MaterialColor _createPrimarySwatch(Color color) {
    final Map<int, Color> swatch = <int, Color>{};
    final int a = color.alpha8bit;
    final int r = color.red8bit;
    final int g = color.green8bit;
    final int b = color.blue8bit;
    for (final int strength in _indexPrimary) {
      final double ds = 0.5 - strength / 1000;
      swatch[strength] = Color.fromARGB(
        a,
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
      );
    }
    swatch[50] = swatch[50]!.lighten(18);
    swatch[100] = swatch[100]!.lighten(16);
    swatch[200] = swatch[200]!.lighten(14);
    swatch[300] = swatch[300]!.lighten(10);
    swatch[400] = swatch[400]!.lighten(6);
    swatch[700] = swatch[700]!.darken(2);
    swatch[800] = swatch[800]!.darken(3);
    swatch[900] = swatch[900]!.darken(4);
    return MaterialColor(color.value32bit, swatch);
  }

  List<Color> getMaterialColorShades(Color color) {
    final swatch = _createPrimarySwatch(color);
    return <Color>[
      if (swatch[50] != null) swatch[50]!,
      if (swatch[100] != null) swatch[100]!,
      if (swatch[200] != null) swatch[200]!,
      if (swatch[300] != null) swatch[300]!,
      if (swatch[400] != null) swatch[400]!,
      if (swatch[500] != null) swatch[500]!,
      if (swatch[600] != null) swatch[600]!,
      if (swatch[700] != null) swatch[700]!,
      if (swatch[800] != null) swatch[800]!,
      if (swatch[850] != null) swatch[850]!,
      if (swatch[900] != null) swatch[900]!,
    ];
  }

  String getBackupFileName() {
    return '${appName}_backup_${DateTime.now().show}.zip';
  }

  String get logFile {
    return '${appName}_${DateTime.now().show}.log';
  }

  SingleActivator controlSingleActivator(LogicalKeyboardKey trigger) {
    final control = system.isMacOS ? false : true;
    return SingleActivator(trigger, control: control, meta: !control);
  }

  FutureOr<T> handleWatch<T>(FutureOr<T> Function() function) async {
    if (kDebugMode) {
      final stopwatch = Stopwatch()..start();
      final res = await function();
      stopwatch.stop();
      commonPrint.debug('Took ${stopwatch.elapsedMilliseconds} ms');
      return res;
    }
    return await function();
  }

  String generateSecret() {
    const groups = [
      'ABCDEFGHJKLMNPQRSTUVWXYZ',
      'abcdefghijkmnpqrstuvwxyz',
      '23456789',
      '!@*-_~',
    ];
    final random = Random.secure();
    final all = groups.join();
    String pick(String chars) => chars[random.nextInt(chars.length)];
    final chars = [
      for (final group in groups) pick(group),
      for (var i = groups.length; i < 10; i++) pick(all),
    ]..shuffle(random);
    return chars.join();
  }

  String patchYamlConfig(String content) {
    if (!content.contains('\t')) return content;
    return content.replaceAllMapped(
      RegExp(r'^[ \t]*\t[ \t]*', multiLine: true),
      (match) => match.group(0)!.replaceAll('\t', '  '),
    );
  }

  String patchValidateConfig(String content) {
    final patched = patchYamlConfig(content);
    final regExp = RegExp(
      r'^(\s*geodata-mode\s*:\s*)(true|\x27true\x27|\x22true\x22)(.*)$',
      multiLine: true,
      caseSensitive: false,
    );
    return patched.replaceAllMapped(regExp, (match) {
      return '${match.group(1)}false${match.group(3)}';
    });
  }

  String encryptSecret(String raw) {
    if (raw.isEmpty) return raw;
    const salt = 'Bettbox';
    final step1 = base64.encode(utf8.encode(raw));
    final step2 = base64.encode(utf8.encode('$salt:$step1'));
    return 'ENC~$step2';
  }

  String decryptSecret(String text) {
    if (!text.startsWith('ENC~')) return text;
    try {
      const salt = 'Bettbox';
      final cipher = text.substring(4);
      final salted = utf8.decode(base64.decode(cipher));
      if (salted.startsWith('$salt:')) {
        final step1 = salted.substring(salt.length + 1);
        return utf8.decode(base64.decode(step1));
      }
      return text;
    } catch (_) {
      return text;
    }
  }
}

final utils = Utils();
