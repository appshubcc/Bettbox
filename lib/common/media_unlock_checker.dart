import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/state.dart';

part 'media_unlock_checker/cn.dart';
part 'media_unlock_checker/streaming.dart';
part 'media_unlock_checker/hk_tv.dart';
part 'media_unlock_checker/services.dart';
part 'media_unlock_checker/statics.dart';

class _BatchTokenInterceptor extends Interceptor {
  _BatchTokenInterceptor(this.batchToken, [this.platformToken]);
  final CancelToken batchToken;
  final CancelToken? platformToken;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (batchToken.isCancelled || (platformToken?.isCancelled ?? false)) {
      handler.reject(
        DioException(requestOptions: options, type: DioExceptionType.cancel),
        true,
      );
      return;
    }
    if (platformToken != null) {
      batchToken.whenCancel.then((_) {
        if (!platformToken!.isCancelled) platformToken!.cancel();
      });
      options.cancelToken ??= platformToken;
    } else {
      options.cancelToken ??= batchToken;
    }
    handler.next(options);
  }
}

class MediaUnlockChecker {
  final String? proxy;

  MediaUnlockChecker({this.proxy});

  bool get _useUnifiedDelay => globalState.config.patchClashConfig.unifiedDelay;

  Map<String, dynamic>? _parseJson(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {}
    }
    return null;
  }

  Future<int> _measureLatency(Dio dio, String url, int initialLatency) async {
    if (!_useUnifiedDelay) return initialLatency;
    final sw = Stopwatch()..start();
    try {
      await dio
          .head<void>(
            url,
            options: Options(
              sendTimeout: const Duration(seconds: 2),
              receiveTimeout: const Duration(seconds: 2),
            ),
          )
          .timeout(const Duration(seconds: 3));
      final delay = sw.elapsedMilliseconds;
      return delay > 0 ? delay : initialLatency;
    } catch (_) {
      return initialLatency;
    }
  }

  CancelToken _batchToken = CancelToken();

  CancelToken beginBatch() {
    _batchToken.cancel();
    return _batchToken = CancelToken();
  }

  void cancel() {
    final current = _batchToken;
    _batchToken = CancelToken();
    current.cancel();
  }

  Dio _createDio({bool followRedirects = false}) {
    final dio = Dio(
      BaseOptions(
        connectTimeout: _timeout,
        receiveTimeout: _timeout,
        sendTimeout: _timeout,
        headers: {'User-Agent': browserUa, 'Accept-Language': 'en-US,en;q=0.9'},
        followRedirects: followRedirects,
        validateStatus: (status) => true,
      ),
    );
    final proxy = this.proxy;
    if (proxy != null) {
      dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () => HttpClient()..findProxy = (_) => proxy,
      );
    }
    final platformToken = Zone.current[#_platformCancelToken] as CancelToken?;
    dio.interceptors.add(_BatchTokenInterceptor(_batchToken, platformToken));
    return dio;
  }

  String? _extractColoFromRay(String? ray) {
    if (ray == null) return null;
    final idx = ray.lastIndexOf('-');
    if (idx >= 0 && idx < ray.length - 1) {
      final code = ray.substring(idx + 1).trim().toUpperCase();
      if (code.length >= 3 && code.length <= 4) {
        return code;
      }
    }
    return null;
  }

  bool _isCloudflareChallenge(Response<dynamic> res) {
    final cfMitigated = res.headers.value('cf-mitigated')?.toLowerCase();
    if (cfMitigated == 'challenge') return true;

    final server = res.headers.value('server')?.toLowerCase() ?? '';
    final cfRay = res.headers.value('cf-ray');
    final isCf = server.contains('cloudflare') || cfRay != null;
    if (!isCf) return false;

    final statusCode = res.statusCode ?? 0;
    if (statusCode == 403 || statusCode == 503) return true;

    final data = res.data?.toString() ?? '';
    return data.contains('challenges.cloudflare.com') ||
        data.contains('cf-chl-') ||
        data.contains('/cdn-cgi/challenge-platform/') ||
        data.contains('cf-turnstile') ||
        data.contains(r'__CF$cv$params');
  }

  Future<MediaUnlockResult> _checkCloudflareTrace(
    MediaPlatform platform,
    String domain, {
    List<String>? fallbackDomains,
    Set<String>? unsupportedRegions,
    String? fallbackUrl,
  }) async {
    final sw = Stopwatch()..start();
    final dio = _createDio(followRedirects: true);
    try {
      final domains = [domain, ...?fallbackDomains];
      MediaUnlockStatus? detectedStatus;
      String? detectedRegion;
      String? detectedColo;
      String? detectedIp;
      bool detectedWarp = false;
      String activeDomain = domain;
      bool hasAnyResponse = false;

      for (final candidate in domains) {
        try {
          final url = 'https://$candidate/cdn-cgi/trace';
          final res = await dio.get<String>(url);
          hasAnyResponse = true;
          final statusCode = res.statusCode ?? 0;
          String? ip;
          String? loc;
          String? colo;
          bool isWarp = false;

          if (statusCode >= 200 &&
              statusCode < 400 &&
              res.data != null &&
              !res.data!.contains('<!DOCTYPE')) {
            final lines = res.data!.split('\n');
            for (final line in lines) {
              final idx = line.indexOf('=');
              if (idx > 0) {
                final k = line.substring(0, idx).trim();
                final v = line.substring(idx + 1).trim();
                if (k == 'ip') ip = v;
                if (k == 'loc') loc = v;
                if (k == 'colo') colo = v;
                if (k == 'warp') isWarp = v != 'off';
              }
            }
          }

          colo ??= _extractColoFromRay(res.headers.value('cf-ray'));
          final region = loc?.toUpperCase();

          if (ip != null && ip.isNotEmpty) {
            final isBlocked =
                unsupportedRegions != null &&
                region != null &&
                unsupportedRegions.contains(region);
            detectedStatus = isBlocked
                ? MediaUnlockStatus.blocked
                : MediaUnlockStatus.unlocked;
            detectedRegion = region;
            detectedColo = colo?.toUpperCase();
            detectedIp = ip;
            detectedWarp = isWarp;
            activeDomain = candidate;
            break;
          } else if (_isCloudflareChallenge(res)) {
            detectedStatus = MediaUnlockStatus.flagged;
            detectedColo ??= colo?.toUpperCase();
            activeDomain = candidate;
          }
        } catch (_) {}
      }

      final MediaUnlockStatus status;
      if (detectedStatus != null) {
        status = detectedStatus;
      } else if (fallbackUrl != null) {
        final probe = await dio.get<String>(fallbackUrl);
        hasAnyResponse = true;
        final probeCode = probe.statusCode ?? 0;
        final probeColo = _extractColoFromRay(probe.headers.value('cf-ray'));
        if (_isCloudflareChallenge(probe)) {
          status = MediaUnlockStatus.flagged;
          detectedColo ??= probeColo?.toUpperCase();
        } else if (probeCode >= 200 && probeCode < 400) {
          status = MediaUnlockStatus.unlocked;
          detectedColo ??= probeColo?.toUpperCase();
        } else {
          status = MediaUnlockStatus.blocked;
        }
      } else if (!hasAnyResponse) {
        return MediaUnlockResult(
          platform: platform,
          status: MediaUnlockStatus.failed,
          latency: sw.elapsedMilliseconds,
        );
      } else {
        status = MediaUnlockStatus.blocked;
      }

      final latency = await _measureLatency(
        dio,
        'https://$activeDomain/',
        sw.elapsedMilliseconds,
      );

      return MediaUnlockResult(
        platform: platform,
        status: status,
        region: detectedRegion,
        colo: detectedColo,
        ip: detectedIp,
        isWarp: detectedWarp,
        latency: latency,
      );
    } catch (_) {
      return MediaUnlockResult(
        platform: platform,
        status: MediaUnlockStatus.failed,
        latency: sw.elapsedMilliseconds,
      );
    } finally {
      dio.close(force: true);
    }
  }

  Future<MediaUnlockResult> checkPlatform(MediaPlatform platform) {
    final cancelToken = CancelToken();
    return runZoned(() {
      final checkFuture = switch (platform) {
        MediaPlatform.openai => _checkCloudflareTrace(
          MediaPlatform.openai,
          'chatgpt.com',
          unsupportedRegions: _openaiUnsupportedRegions,
        ),
        MediaPlatform.claude => _checkCloudflareTrace(
          MediaPlatform.claude,
          'api.anthropic.com',
          unsupportedRegions: _claudeUnsupportedRegions,
        ),
        MediaPlatform.gemini => checkGemini(),
        MediaPlatform.grok => _checkCloudflareTrace(
          MediaPlatform.grok,
          'api.x.ai',
        ),
        MediaPlatform.openrouter => _checkCloudflareTrace(
          MediaPlatform.openrouter,
          'openrouter.ai',
        ),
        MediaPlatform.opencode => _checkCloudflareTrace(
          MediaPlatform.opencode,
          'opencode.ai',
        ),
        MediaPlatform.suno => _checkCloudflareTrace(
          MediaPlatform.suno,
          'suno.com',
        ),
        MediaPlatform.cloudflare => _checkCloudflareTrace(
          MediaPlatform.cloudflare,
          'api.cloudflare.com',
        ),
        MediaPlatform.perplexity => _checkCloudflareTrace(
          MediaPlatform.perplexity,
          'www.perplexity.ai',
        ),
        MediaPlatform.netflix => checkNetflix(),
        MediaPlatform.disney => checkDisney(),
        MediaPlatform.youtube => checkYouTube(),
        MediaPlatform.youtubemusic => checkYouTubeMusic(),
        MediaPlatform.spotify => checkSpotify(),
        MediaPlatform.tiktok => checkTikTok(),
        MediaPlatform.bilibili => checkBilibili(),
        MediaPlatform.iqiyi => checkIqiyi(),
        MediaPlatform.crunchyroll => _checkCloudflareTrace(
          MediaPlatform.crunchyroll,
          'crunchyroll.com',
        ),
        MediaPlatform.tencent => checkTencent(),
        MediaPlatform.alibaba => checkAlibaba(),
        MediaPlatform.netease => checkNetease(),
        MediaPlatform.douyin => checkDouyin(),
        MediaPlatform.reddit => checkReddit(),
        MediaPlatform.x => _checkCloudflareTrace(
          MediaPlatform.x,
          'x.com',
          fallbackUrl: 'https://x.com/',
        ),
        MediaPlatform.discord => _checkCloudflareTrace(
          MediaPlatform.discord,
          'gateway.discord.gg',
        ),
        MediaPlatform.v2ex => _checkCloudflareTrace(
          MediaPlatform.v2ex,
          'v2ex.com',
        ),
        MediaPlatform.medium => _checkCloudflareTrace(
          MediaPlatform.medium,
          'medium.com',
        ),
        MediaPlatform.stackoverflow => _checkCloudflareTrace(
          MediaPlatform.stackoverflow,
          'stackoverflow.com',
        ),
        MediaPlatform.quora => _checkCloudflareTrace(
          MediaPlatform.quora,
          'www.quora.com',
        ),
        MediaPlatform.telegram => checkTelegram(),
        MediaPlatform.github => checkGitHub(),
        MediaPlatform.wikipedia => checkWikipedia(),
        MediaPlatform.apple => checkApple(),
        MediaPlatform.onetrust => checkOneTrust(),
        MediaPlatform.gitlab => _checkCloudflareTrace(
          MediaPlatform.gitlab,
          'gitlab.com',
        ),
        MediaPlatform.npm => _checkCloudflareTrace(
          MediaPlatform.npm,
          'registry.npmjs.org',
        ),
        MediaPlatform.cdnjs => _checkCloudflareTrace(
          MediaPlatform.cdnjs,
          'cdnjs.cloudflare.com',
        ),
        MediaPlatform.unpkg => _checkCloudflareTrace(
          MediaPlatform.unpkg,
          'unpkg.com',
        ),
        MediaPlatform.nodejs => _checkCloudflareTrace(
          MediaPlatform.nodejs,
          'nodejs.org',
        ),
        MediaPlatform.steam => checkSteam(),
        MediaPlatform.epic => _checkCloudflareTrace(
          MediaPlatform.epic,
          'store.epicgames.com',
        ),
        MediaPlatform.ubisoft => _checkCloudflareTrace(
          MediaPlatform.ubisoft,
          'store.ubisoft.com',
        ),
        MediaPlatform.humblebundle => _checkCloudflareTrace(
          MediaPlatform.humblebundle,
          'humblebundle.com',
        ),
        MediaPlatform.coinbase => _checkCloudflareTrace(
          MediaPlatform.coinbase,
          'www.coinbase.com',
        ),
        MediaPlatform.okx => _checkCloudflareTrace(
          MediaPlatform.okx,
          'www.okx.com',
        ),
        MediaPlatform.kraken => _checkCloudflareTrace(
          MediaPlatform.kraken,
          'www.kraken.com',
        ),
        MediaPlatform.cryptocom => _checkCloudflareTrace(
          MediaPlatform.cryptocom,
          'crypto.com',
        ),
        MediaPlatform.phantom => _checkCloudflareTrace(
          MediaPlatform.phantom,
          'phantom.com',
        ),
        MediaPlatform.paypal => checkPayPal(),
        MediaPlatform.mytvsuper => checkMyTvSuper(),
        MediaPlatform.viutv => checkViuTv(),
        MediaPlatform.hoytv => checkHoyTv(),
        MediaPlatform.rthk => checkRthk(),
      };
      return checkFuture.timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          cancelToken.cancel('timeout');
          return MediaUnlockResult(
            platform: platform,
            status: MediaUnlockStatus.failed,
          );
        },
      );
    }, zoneValues: {#_platformCancelToken: cancelToken});
  }

  Future<Map<MediaPlatform, MediaUnlockResult>> checkAll({
    List<MediaPlatform>? platforms,
    void Function(MediaUnlockResult result)? onProgress,
  }) async {
    final token = beginBatch();
    final targetPlatforms = platforms ?? MediaPlatform.values;
    final results = <MediaPlatform, MediaUnlockResult>{};
    final queue = List<MediaPlatform>.from(targetPlatforms);
    const concurrency = 8;
    final workers = List.generate(concurrency, (_) async {
      while (true) {
        if (token.isCancelled || queue.isEmpty) break;
        final p = queue.removeAt(0);
        try {
          final r = await checkPlatform(p);
          if (token.isCancelled) break;
          results[p] = r;
          onProgress?.call(r);
        } catch (_) {
          if (token.isCancelled) break;
          final fail = MediaUnlockResult(
            platform: p,
            status: MediaUnlockStatus.failed,
          );
          results[p] = fail;
          onProgress?.call(fail);
        }
      }
    });
    await Future.wait(workers);
    return results;
  }
}
