part of '../media_unlock_checker.dart';

extension MediaUnlockCheckerCn on MediaUnlockChecker {
  Future<MediaUnlockResult> checkTencent() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<String>(
        'https://r.inews.qq.com/api/ip2city?otype=jsonp',
      );
      final raw = res.data ?? '';
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      String? ip;
      String? desc;
      String? region;
      if (start >= 0 && end > start) {
        final jsonStr = raw.substring(start, end + 1);
        final json = jsonDecode(jsonStr);
        if (json is Map<String, dynamic>) {
          ip = json['ip']?.toString();
          final country = json['country']?.toString() ?? '';
          final province = json['province']?.toString() ?? '';
          final city = json['city']?.toString() ?? '';
          final isp = json['isp']?.toString() ?? '';
          if (country == '中国' || country == 'CN') {
            region = 'CN';
          }
          final parts = [
            province,
            city,
            isp,
          ].where((s) => s.isNotEmpty).toList();
          desc = parts.isNotEmpty ? parts.join(' ') : country;
        }
      }
      return MediaUnlockResult(
        platform: MediaPlatform.tencent,
        status: (ip != null && ip.isNotEmpty)
            ? MediaUnlockStatus.unlocked
            : MediaUnlockStatus.failed,
        region: region ?? 'CN',
        colo: desc,
        ip: ip,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.tencent,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkAlibaba() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final rand = List.generate(16, (_) => (ts % 16).toRadixString(16)).join();
      final res = await dio.get<String>(
        'https://$ts-$rand.dns-detect.alicdn.com/api/detect/DescribeDNSLookup?cb=cb',
      );
      final raw = res.data ?? '';
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      String? ip;
      String? ldns;
      if (start >= 0 && end > start) {
        final jsonStr = raw.substring(start, end + 1);
        final json = jsonDecode(jsonStr);
        if (json is Map<String, dynamic>) {
          final content = json['content'];
          if (content is Map<String, dynamic>) {
            ip = content['localIp']?.toString();
            ldns = content['ldns']?.toString();
          }
        }
      }
      final latency = sw.elapsedMilliseconds;
      return MediaUnlockResult(
        platform: MediaPlatform.alibaba,
        status: (ip != null && ip.isNotEmpty)
            ? MediaUnlockStatus.unlocked
            : MediaUnlockStatus.failed,
        region: 'CN',
        colo: ldns != null ? 'DNS: $ldns' : null,
        ip: ip,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.alibaba,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkNetease() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://necaptcha.nosdn.127.net/ab7f4275c1744aa28e0a8f3a1c58c532.png',
      );
      final ip = res.headers.value('cdn-user-ip');
      final latency = sw.elapsedMilliseconds;
      return MediaUnlockResult(
        platform: MediaPlatform.netease,
        status: (ip != null && ip.isNotEmpty)
            ? MediaUnlockStatus.unlocked
            : (res.statusCode == 200
                  ? MediaUnlockStatus.unlocked
                  : MediaUnlockStatus.failed),
        region: 'CN',
        ip: ip,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.netease,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkDouyin() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://perfops.byte-test.com/500b-bench.jpg',
      );
      final ip =
          res.headers.value('x-request-ip') ??
          res.headers.value('x-response-cinfo');
      final latency = sw.elapsedMilliseconds;
      return MediaUnlockResult(
        platform: MediaPlatform.douyin,
        status: (ip != null && ip.isNotEmpty)
            ? MediaUnlockStatus.unlocked
            : (res.statusCode == 200
                  ? MediaUnlockStatus.unlocked
                  : MediaUnlockStatus.failed),
        region: 'CN',
        ip: ip,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.douyin,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkIqiyi() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://www.iq.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final cookies = res.headers['set-cookie']?.join('; ') ?? '';
      final customIp = res.headers.value('x-custom-client-ip') ?? '';
      final modMatch = RegExp(r'mod=([a-zA-Z]+)')
          .firstMatch('$cookies $customIp');
      final rawMod = modMatch?.group(1)?.toUpperCase();
      final region = rawMod != null ? utils.normalizeRegion(rawMod) : null;
      final status = res.statusCode == 200
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.iqiyi,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.iqiyi,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkBilibili() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      String? region;
      MediaUnlockStatus status = MediaUnlockStatus.blocked;

      final resZone = await dio.get<dynamic>(
        'https://api.bilibili.com/x/web-interface/zone',
      );
      final zoneJson = _parseJson(resZone.data);
      if (zoneJson != null && zoneJson['code'] == 0) {
        final data = zoneJson['data'];
        if (data is Map<String, dynamic>) {
          final code = data['country_code']?.toString();
          final country = data['country']?.toString() ?? '';
          if (code == '86' || country.contains('中国')) {
            region = 'CN';
          } else if (code == '886' ||
              country.contains('台湾') ||
              country.contains('台灣') ||
              country.contains('中華民國') ||
              country.contains('中华民国')) {
            region = 'TW';
          } else if (code == '852' || country.contains('香港')) {
            region = 'HK';
          } else if (code == '853' || country.contains('澳门')) {
            region = 'MO';
          }
        }
      }

      final resPlay = await dio.get<dynamic>(
        'https://api.bilibili.com/pgc/player/web/playurl?avid=82846771&qn=0&type=&otype=json&ep_id=307247&fourk=1&fnver=0&fnval=16&module=bangumi',
      );
      final playJson = _parseJson(resPlay.data);
      final playCode = playJson?['code'];

      if (playCode == 0) {
        status = MediaUnlockStatus.unlocked;
        region ??= 'CN';
      } else {
        final resTw = await dio.get<dynamic>(
          'https://api.bilibili.com/pgc/player/web/playurl?avid=18281381&cid=29892777&qn=0&type=&otype=json&ep_id=183799&fourk=1&fnver=0&fnval=16&module=bangumi',
        );
        final twJson = _parseJson(resTw.data);
        if (twJson?['code'] == 0) {
          status = MediaUnlockStatus.unlocked;
          region ??= 'TW';
        } else if (resZone.statusCode == 200) {
          status = MediaUnlockStatus.limited;
        }
      }

      return MediaUnlockResult(
        platform: MediaPlatform.bilibili,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.bilibili,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }
}
