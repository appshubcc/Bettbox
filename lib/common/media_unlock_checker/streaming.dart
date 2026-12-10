part of '../media_unlock_checker.dart';

extension MediaUnlockCheckerStreaming on MediaUnlockChecker {
  Future<MediaUnlockResult> checkNetflix() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: false);
    try {
      final res1 = await dio.get<ResponseBody>(
        'https://www.netflix.com/title/70143836',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final loc1 = res1.headers.value('location') ?? '';
      final regionMatch = RegExp(
        r'netflix\.com/([a-z]{2})(?:-[a-z]{2})?/title/',
      ).firstMatch(loc1);
      final MediaUnlockStatus status;
      String? region = regionMatch?.group(1)?.toUpperCase();

      if ((res1.statusCode == 301 || res1.statusCode == 302) &&
          loc1.contains('/title/70143836')) {
        status = MediaUnlockStatus.unlocked;
      } else if (res1.statusCode == 200) {
        status = MediaUnlockStatus.unlocked;
      } else {
        final res2 = await dio.get<ResponseBody>(
          'https://www.netflix.com/title/81280792',
          options: Options(
            responseType: ResponseType.stream,
            receiveTimeout: const Duration(seconds: 4),
            sendTimeout: const Duration(seconds: 4),
          ),
        );
        final loc2 = res2.headers.value('location') ?? '';
        final regionMatch2 = RegExp(
          r'netflix\.com/([a-z]{2})(?:-[a-z]{2})?/title/',
        ).firstMatch(loc2);
        region = regionMatch2?.group(1)?.toUpperCase() ?? region;
        if ((res2.statusCode == 301 || res2.statusCode == 302) &&
            loc2.contains('/title/81280792')) {
          status = MediaUnlockStatus.limited;
        } else {
          status = MediaUnlockStatus.blocked;
        }
      }
      return MediaUnlockResult(
        platform: MediaPlatform.netflix,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.netflix,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkDisney() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.head<void>(
        'https://www.disneyplus.com/',
        options: Options(
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final loc =
          res.headers.value('physical-location') ?? res.headers.value('region');
      final region = (loc != null && loc.isNotEmpty) ? loc.toUpperCase() : null;
      final MediaUnlockStatus status;

      if (res.statusCode == 200) {
        final uriStr = res.realUri.toString();
        status = uriStr.contains('unavailable')
            ? MediaUnlockStatus.blocked
            : MediaUnlockStatus.unlocked;
      } else {
        status = MediaUnlockStatus.blocked;
      }
      return MediaUnlockResult(
        platform: MediaPlatform.disney,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.disney,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkYouTube() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<ResponseBody>(
        'https://www.youtube.com/premium',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final realUrl = res.realUri.toString();
      if (realUrl.contains('sorry.google.com')) {
        return MediaUnlockResult(
          platform: MediaPlatform.youtube,
          status: MediaUnlockStatus.blocked,
          latency: sw.elapsedMilliseconds,
        );
      }

      final responseBody = res.data;
      final chunks = <int>[];
      if (responseBody != null) {
        try {
          await for (final chunk in responseBody.stream) {
            chunks.addAll(chunk);
            if (chunks.length >= 150 * 1024) break;
            final currentStr = utf8.decode(chunks, allowMalformed: true);
            if (currentStr.contains('"INNERTUBE_CONTEXT_GL"') ||
                currentStr.contains('Premium is not available') ||
                currentStr.contains('unavailable in your country')) {
              break;
            }
          }
        } catch (_) {}
      }

      final MediaUnlockStatus status;
      String? region;
      if (res.statusCode == 200) {
        final body = utf8.decode(chunks, allowMalformed: true);
        final glMatch = RegExp(r'"INNERTUBE_CONTEXT_GL"\s*:\s*"([A-Z]{2})"')
            .firstMatch(body);
        final ccMatch = RegExp(r'"countryCode"\s*:\s*"([A-Z]{2})"')
            .firstMatch(body);
        final reqDomainMatch = RegExp(r'"REQUEST_DOMAIN"\s*:\s*"([a-zA-Z]{2})"')
            .firstMatch(body);
        region =
            glMatch?.group(1) ??
            ccMatch?.group(1) ??
            reqDomainMatch?.group(1)?.toUpperCase();

        if (body.contains('Premium is not available in your country') ||
            body.contains('unavailable in your country')) {
          status = MediaUnlockStatus.flagged;
        } else {
          status = MediaUnlockStatus.unlocked;
        }
      } else {
        status = MediaUnlockStatus.blocked;
      }
      return MediaUnlockResult(
        platform: MediaPlatform.youtube,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.youtube,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkYouTubeMusic() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<ResponseBody>(
        'https://music.youtube.com/',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
          headers: {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36',
            'Accept-Language': 'en-US,en;q=0.9',
          },
        ),
      );
      final realUrl = res.realUri.toString();
      if (realUrl.contains('sorry.google.com') ||
          realUrl.contains('unavailable')) {
        return MediaUnlockResult(
          platform: MediaPlatform.youtubemusic,
          status: MediaUnlockStatus.blocked,
          latency: sw.elapsedMilliseconds,
        );
      }

      final responseBody = res.data;
      final chunks = <int>[];
      if (responseBody != null) {
        try {
          await for (final chunk in responseBody.stream) {
            chunks.addAll(chunk);
            if (chunks.length >= 150 * 1024) break;
            final currentStr = utf8.decode(chunks, allowMalformed: true);
            if (currentStr.contains('"INNERTUBE_CONTEXT_GL"') ||
                currentStr.contains('"countryCode"') ||
                currentStr.contains('not available in your') ||
                currentStr.contains('unavailable in your country')) {
              break;
            }
          }
        } catch (_) {}
      }

      final MediaUnlockStatus status;
      String? region;
      if (res.statusCode == 200) {
        final body = utf8.decode(chunks, allowMalformed: true);
        final glMatch = RegExp(
          r'"(?:INNERTUBE_CONTEXT_GL|countryCode|GL)"\s*:\s*"([A-Z]{2})"',
        ).firstMatch(body);
        region = glMatch?.group(1);

        if (body.contains('not available in your area') ||
            body.contains('not available in your country') ||
            body.contains('unavailable in your country') ||
            region == 'CN' ||
            region == 'RU') {
          status = MediaUnlockStatus.blocked;
        } else {
          status = MediaUnlockStatus.unlocked;
        }
      } else {
        status = MediaUnlockStatus.blocked;
      }
      return MediaUnlockResult(
        platform: MediaPlatform.youtubemusic,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.youtubemusic,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkSpotify() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final res = await dio.get<ResponseBody>(
        'https://www.spotify.com/signup',
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 4),
          sendTimeout: const Duration(seconds: 4),
        ),
      );
      final finalUrl = res.realUri.toString();
      final pathMatch = RegExp(r'spotify\.com/([a-z]{2})(?:-[a-z]{2})?/')
          .firstMatch(finalUrl);
      String? rawRegion = pathMatch?.group(1)?.toUpperCase();

      if (rawRegion == null) {
        final responseBody = res.data;
        final chunks = <int>[];
        if (responseBody != null) {
          try {
            await for (final chunk in responseBody.stream) {
              chunks.addAll(chunk);
              if (chunks.length >= 48 * 1024) break;
              final currentStr = utf8.decode(chunks, allowMalformed: true);
              if (currentStr.contains('geoCountry')) break;
            }
          } catch (_) {}
        }
        final body = utf8.decode(chunks, allowMalformed: true);
        final geoMatch = RegExp(r'geoCountry"?\s*:\s*"([A-Z]{2})"')
            .firstMatch(body);
        rawRegion = geoMatch?.group(1);
      }

      final region = rawRegion != null
          ? utils.normalizeRegion(rawRegion)
          : null;
      final MediaUnlockStatus status;
      if (finalUrl.contains('why-not-available')) {
        status = MediaUnlockStatus.blocked;
      } else if (finalUrl.contains('signup') &&
          (res.statusCode == 200 || (res.statusCode ?? 0) < 400)) {
        status = MediaUnlockStatus.unlocked;
      } else if (res.statusCode == 403 || res.statusCode == 429) {
        status = MediaUnlockStatus.blocked;
      } else {
        status = (res.statusCode ?? 0) < 400
            ? MediaUnlockStatus.unlocked
            : MediaUnlockStatus.blocked;
      }

      return MediaUnlockResult(
        platform: MediaPlatform.spotify,
        status: status,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.spotify,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkTikTok() async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      Response<dynamic>? res;
      try {
        final r1 = await dio.head<dynamic>(
          'https://perfops1.byteperf.com/500b-bench.jpg',
        );
        if (r1.statusCode == 200) {
          res = r1;
        } else {
          res = await dio.head<dynamic>(
            'https://perfops2.byteperf.com/500b-bench.jpg',
          );
        }
      } catch (_) {
        res = await dio.head<dynamic>(
          'https://perfops2.byteperf.com/500b-bench.jpg',
        );
      }

      final statusCode = res.statusCode ?? 0;
      final via = res.headers.value('via') ?? '';
      final cinfo =
          res.headers.value('x-response-cinfo') ??
          res.headers.value('x-request-ip') ??
          '';
      final viaMatch = RegExp(
        r'oversea-([A-Z]{2})-',
        caseSensitive: false,
      ).firstMatch(via);
      final cinfoMatch = RegExp(r'\b([A-Z]{2})\b')
          .firstMatch(cinfo.replaceAll(RegExp(r'\d+\.\d+\.\d+\.\d+'), ''));
      final rawRegion = viaMatch?.group(1) ?? cinfoMatch?.group(1);
      final region = rawRegion != null
          ? utils.normalizeRegion(rawRegion)
          : null;
      final isSuccess = statusCode >= 200 && statusCode < 400;
      return MediaUnlockResult(
        platform: MediaPlatform.tiktok,
        status: isSuccess
            ? MediaUnlockStatus.unlocked
            : MediaUnlockStatus.blocked,
        region: region,
        latency: sw.elapsedMilliseconds,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: MediaPlatform.tiktok,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }
}
