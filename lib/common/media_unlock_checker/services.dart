part of '../media_unlock_checker.dart';

extension MediaUnlockCheckerServices on MediaUnlockChecker {
  MediaUnlockResult _telegramResult(int latency) {
    return MediaUnlockResult(
      platform: MediaPlatform.telegram,
      status: MediaUnlockStatus.unlocked,
      region: 'SG',
      colo: 'DC5',
      latency: latency,
    );
  }

  bool _isCleartextBlocked(Object error) {
    final raw = error is DioException ? (error.error ?? error) : error;
    return raw.toString().toLowerCase().contains('insecure http');
  }

  Future<int?> _tcpConnectRtt(String host, int port) async {
    if (this.proxy != null) return null;
    final sw = Stopwatch()..start();
    Socket? socket;
    try {
      socket = await Socket.connect(host, port, timeout: _timeout);
      final rtt = sw.elapsedMilliseconds;
      return rtt > 0 ? rtt : 1;
    } catch (_) {
      return null;
    } finally {
      socket?.destroy();
    }
  }

  Future<MediaUnlockResult> checkTelegram() async {
    final sw = Stopwatch()..start();
    final dio = _createDio();
    try {
      final res = await dio.get<void>('http://$_telegramDcHost/');
      if ((res.statusCode ?? 0) > 0) {
        return _telegramResult(sw.elapsedMilliseconds);
      }
    } catch (e) {
      if (_isCleartextBlocked(e)) {
        final rtt = await _tcpConnectRtt(_telegramDcHost, _telegramDcPort);
        if (rtt != null) return _telegramResult(rtt);
      }
    } finally {
      dio.close(force: true);
    }
    return MediaUnlockResult(
      platform: MediaPlatform.telegram,
      status: MediaUnlockStatus.failed,
      latency: sw.elapsedMilliseconds,
    );
  }

  Future<MediaUnlockResult> checkReddit() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://www.reddit.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final timing = res.headers.value('server-timing') ?? '';
      final popMatch = RegExp(r'p=([A-Z]{3})').firstMatch(timing);
      final rawRegion = popMatch?.group(1);
      final region = rawRegion != null
          ? utils.normalizeRegion(rawRegion)
          : null;
      final MediaUnlockStatus status;

      if (res.statusCode == 200) {
        status = MediaUnlockStatus.unlocked;
      } else if (res.statusCode == 403) {
        status = MediaUnlockStatus.blocked;
      } else {
        final statusCode = res.statusCode ?? 0;
        status = statusCode >= 200 && statusCode < 400
            ? MediaUnlockStatus.unlocked
            : MediaUnlockStatus.blocked;
      }
      return MediaUnlockResult(
        platform: MediaPlatform.reddit,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.reddit,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkGitHub() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://github.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final edge = res.headers.value('x-github-edge-region') ?? '';
      final rawEdge = edge.isNotEmpty ? edge.toUpperCase() : null;
      final region = rawEdge != null ? utils.normalizeRegion(rawEdge) : null;
      final MediaUnlockStatus status;
      if (res.statusCode == 200) {
        status = MediaUnlockStatus.unlocked;
      } else if (res.statusCode == 403) {
        status = MediaUnlockStatus.blocked;
      } else {
        status = MediaUnlockStatus.failed;
      }
      return MediaUnlockResult(
        platform: MediaPlatform.github,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.github,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkWikipedia() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<ResponseBody>(
        'https://www.wikipedia.org/',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final cookies = res.headers['set-cookie']?.join('; ') ?? '';
      final geoMatch = RegExp(r'GeoIP=([A-Z]{2}):').firstMatch(cookies);
      final region = geoMatch?.group(1);
      final status = res.statusCode == 200
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.wikipedia,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.wikipedia,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkSteam() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<ResponseBody>(
        'https://store.steampowered.com/',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final responseBody = res.data;
      final chunks = <int>[];
      if (responseBody != null) {
        try {
          await for (final chunk in responseBody.stream) {
            chunks.addAll(chunk);
            if (chunks.length >= 64 * 1024) break;
            final currentStr = utf8.decode(chunks, allowMalformed: true);
            if (currentStr.contains('country_code') ||
                currentStr.contains('countrycode') ||
                currentStr.contains('COUNTRY')) {
              break;
            }
          }
        } catch (_) {}
      }

      final body = utf8.decode(chunks, allowMalformed: true);
      final countryMatch = RegExp(
        r'(?:COUNTRY|country_code|countrycode)(?:&quot;|"):\s*(?:&quot;|")([A-Z]{2})',
      ).firstMatch(body);
      String? region = countryMatch?.group(1);
      final status = res.statusCode == 200
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.steam,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.steam,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkGemini() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<String>(
        'https://gemini.google.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 6),
          sendTimeout: const Duration(seconds: 6),
          headers: {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36',
            'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7',
            'Accept-Language': 'en-US,en;q=0.9',
            'sec-ch-ua': '"Not(A:Brand";v="99", "Google Chrome";v="133", "Chromium";v="133"',
            'sec-ch-ua-mobile': '?0',
            'sec-ch-ua-platform': '"Windows"',
            'sec-fetch-dest': 'document',
            'sec-fetch-mode': 'navigate',
            'sec-fetch-site': 'none',
            'sec-fetch-user': '?1',
            'upgrade-insecure-requests': '1',
          },
        ),
      );
      final realUrl = res.realUri.toString();
      if (realUrl.contains('sorry.google.com')) {
        return MediaUnlockResult(
          platform: MediaPlatform.gemini,
          status: MediaUnlockStatus.blocked,
          latency: sw.elapsedMilliseconds,
        );
      }

      final body = res.data ?? '';
      final regMatch = RegExp(r',2,1,200,"([A-Z]{3})"').firstMatch(body);
      final altMatch = RegExp(r'\[1,null,null,\d+,\d+,"([A-Z]{3})"')
          .firstMatch(body);
      final rawRegion = regMatch?.group(1) ?? altMatch?.group(1);
      final region = rawRegion != null
          ? utils.normalizeRegion(rawRegion)
          : null;

      final lowerBody = body.toLowerCase();
      final hasFeatureFlag =
          body.contains('"45631641":true') ||
          body.contains('45631641,null,true');
      final isUnavailable =
          realUrl.contains('unavailable') ||
          lowerBody.contains('not supported in your country') ||
          lowerBody.contains("isn't supported in your country") ||
          lowerBody.contains('not available in your country') ||
          lowerBody.contains('unavailable in your country') ||
          lowerBody.contains('not currently supported') ||
          lowerBody.contains("isn't currently supported") ||
          body.contains('不支持您所在的国家') ||
          body.contains('不支持你所在的国家') ||
          body.contains('无法在您所在的国家') ||
          body.contains('無法在您所在的國家') ||
          body.contains('ご利用いただけません');

      final isBlockedRegion =
          (region != null && _geminiUnsupportedRegions.contains(region)) ||
          (rawRegion != null && _geminiUnsupportedRegions.contains(rawRegion));

      final MediaUnlockStatus status;
      if (res.statusCode != 200 || isUnavailable || isBlockedRegion) {
        status = MediaUnlockStatus.blocked;
      } else if (hasFeatureFlag || region != null || res.statusCode == 200) {
        status = MediaUnlockStatus.unlocked;
      } else {
        status = MediaUnlockStatus.blocked;
      }

      return MediaUnlockResult(
        platform: MediaPlatform.gemini,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.gemini,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkApple() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<String>(
        'https://gspe1-ssl.ls.apple.com/pep/gcc',
      );
      final text = (res.data ?? '').trim().toUpperCase();
      final region = text.length == 2 ? text : null;
      final status = (res.statusCode == 200 && region != null)
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.apple,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.apple,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkOneTrust() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<String>(
        'https://geolocation.onetrust.com/cookieconsentpub/v1/geo/location',
      );
      final body = res.data ?? '';
      final countryMatch = RegExp(r'"country":\s*"([A-Z]{2})"')
          .firstMatch(body);
      final region = countryMatch?.group(1);
      final status = (res.statusCode == 200 && region != null)
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.onetrust,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.onetrust,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkPayPal() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: false);
    try {
      final res = await dio.head<void>(
        'https://www.paypal.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final latency = sw.elapsedMilliseconds;
      final statusCode = res.statusCode ?? 0;
      if (statusCode == 403) {
        return MediaUnlockResult(
          platform: MediaPlatform.paypal,
          status: MediaUnlockStatus.blocked,
          latency: latency,
        );
      }
      final location = res.headers.value('location') ?? '';
      final uri = Uri.tryParse(location);
      String? region;
      if (uri != null && uri.pathSegments.isNotEmpty) {
        final seg = uri.pathSegments.first.toLowerCase();
        if (seg == 'c2') {
          region = 'CN';
        } else if (seg.length == 2) {
          region = seg.toUpperCase();
        }
      }
      final status = (statusCode >= 200 && statusCode < 400)
          ? MediaUnlockStatus.unlocked
          : MediaUnlockStatus.blocked;
      return MediaUnlockResult(
        platform: MediaPlatform.paypal,
        status: status,
        region: region,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.paypal,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }
}
