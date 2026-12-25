import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:dio/dio.dart';
import 'package:xml/xml.dart';

final class DAVException implements Exception {
  final String method;
  final String path;
  final int? statusCode;
  final String? reasonPhrase;

  const DAVException({
    required this.method,
    required this.path,
    this.statusCode,
    this.reasonPhrase,
  });

  @override
  String toString() {
    final reason = reasonPhrase?.trim();
    final detail = [
      if (statusCode != null) '$statusCode',
      if (reason != null && reason.isNotEmpty) reason,
    ].join(' ');
    return 'WebDAV $method $path failed: ${detail.isEmpty ? 'no response' : detail}';
  }
}

final class DAVFile {
  final String name;
  final int size;
  final DateTime? mTime;

  const DAVFile({required this.name, required this.size, this.mTime});
}

final class DAVResource {
  const DAVResource(this.bytes, this.strongETag, {this.weakETag = false});

  final Uint8List bytes;
  final String? strongETag;
  final bool weakETag;
}

class DAVTransport {
  DAVTransport({
    required String uri,
    required this.user,
    required this.password,
  }) : _base = Uri.parse(uri.trim()),
       _dio = Dio(
         BaseOptions(
           connectTimeout: const Duration(seconds: 15),
           sendTimeout: const Duration(seconds: 120),
           receiveTimeout: const Duration(seconds: 120),
         ),
       );

  static const _maxRedirects = 5;
  static const _propfindBody =
      '<?xml version="1.0" encoding="utf-8"?>'
      '<d:propfind xmlns:d="DAV:"><d:prop>'
      '<d:resourcetype/><d:getcontentlength/><d:getlastmodified/>'
      '</d:prop></d:propfind>';

  final String user;
  final String password;
  final Uri _base;
  final Dio _dio;

  _DigestChallenge? _digest;
  int _digestNonceCount = 0;

  Uri resolve(String path, {bool collection = false}) {
    final segments = [
      ..._base.pathSegments.where((segment) => segment.isNotEmpty),
      ...path.split('/').where((segment) => segment.isNotEmpty),
    ];
    return Uri(
      scheme: _base.scheme,
      host: _base.host,
      port: _base.hasPort ? _base.port : null,
      pathSegments: ['', ...segments, if (collection || segments.isEmpty) ''],
    );
  }

  Future<void> options(String path) async {
    await _send('OPTIONS', path, collection: true, accept: const {200, 204});
  }

  Future<void> mkcol(String path) async {
    await _send(
      'MKCOL',
      path,
      collection: true,
      accept: const {200, 201, 204, 405},
    );
  }

  Future<void> delete(String path) async {
    await _send('DELETE', path, accept: const {200, 202, 204, 404});
  }

  Future<void> put(String path, Uint8List bytes) async {
    await _send(
      'PUT',
      path,
      body: bytes,
      headers: {Headers.contentTypeHeader: 'application/octet-stream'},
      accept: const {200, 201, 204},
    );
  }

  Future<Uint8List> get(String path) async {
    final response = await _send(
      'GET',
      path,
      responseType: ResponseType.bytes,
      accept: const {200, 206},
    );
    final data = response.data;
    final bytes = switch (data) {
      Uint8List() => data,
      List<int>() => Uint8List.fromList(data),
      _ => Uint8List(0),
    };
    if (response.statusCode == 206 &&
        !_coversWhole(
          response.headers['content-range']?.firstOrNull,
          bytes.length,
        )) {
      throw DAVException(
        method: 'GET',
        path: path,
        statusCode: 206,
        reasonPhrase: response.statusMessage,
      );
    }
    return bytes;
  }

  // Sync must address the same resource for reads and writes. A redirect can
  // invalidate that invariant, even on the same origin. Keep legacy backup's
  // redirect behavior separate from the exact-resource operations below.
  Future<void> makeSyncCollection(String path) async {
    await _send(
      'MKCOL',
      path,
      collection: true,
      exact: true,
      accept: const {200, 201, 204, 405},
    );
  }

  Future<DAVResource?> getSyncResource(
    String path, {
    required int maxBytes,
  }) async {
    final response = await _send(
      'GET',
      path,
      exact: true,
      headers: const {
        'accept-encoding': 'identity',
        'cache-control': 'no-cache, no-store',
      },
      accept: const {200, 404},
    );
    if (response.statusCode == 404) {
      _discardResponse(response);
      return null;
    }
    final body = response.data as ResponseBody;
    final length = response.headers[Headers.contentLengthHeader];
    final size = length?.length == 1 ? int.tryParse(length!.single) : null;
    final encoding = response.headers[HttpHeaders.contentEncodingHeader];
    if (response.headers['content-range'] != null ||
        (encoding != null &&
            (encoding.length != 1 ||
                encoding.single.toLowerCase() != 'identity')) ||
        (length != null && (size == null || size < 0 || size > maxBytes))) {
      _discardResponse(response);
      throw const FormatException(
        'Invalid WebDAV sync response length or encoding',
      );
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in body.stream) {
      if (chunk.length > maxBytes - bytes.length) {
        _discardResponse(response);
        throw const FormatException('WebDAV sync response is too large');
      }
      bytes.add(chunk);
    }
    if (size != null && size != bytes.length) {
      throw const FormatException('Incomplete WebDAV sync response');
    }
    final tags = response.headers[HttpHeaders.etagHeader];
    final tag = tags?.length == 1 ? tags!.single.trim() : null;
    return DAVResource(
      bytes.takeBytes(),
      tag != null && _isStrongETag(tag) ? tag : null,
      weakETag:
          tag != null &&
          tag.startsWith('W/') &&
          _isStrongETag(tag.substring(2)),
    );
  }

  static final _strongETag = RegExp(r'^"[\x21\x23-\x7e]*"$');

  static bool _isStrongETag(String tag) =>
      tag.length <= 512 && _strongETag.firstMatch(tag)?.end == tag.length;

  // Omitting ifMatch means creation only, never an unconditional PUT.
  Future<void> putSyncResource(
    String path,
    Uint8List bytes, {
    String? ifMatch,
  }) async {
    if (ifMatch != null && !_isStrongETag(ifMatch)) {
      throw ArgumentError('A strong entity tag is required');
    }
    await _send(
      'PUT',
      path,
      body: bytes,
      exact: true,
      headers: {
        Headers.contentTypeHeader: 'application/octet-stream',
        if (ifMatch == null)
          HttpHeaders.ifNoneMatchHeader: '*'
        else
          HttpHeaders.ifMatchHeader: ifMatch,
      },
      accept: const {200, 201, 204},
    );
  }

  Future<void> deleteSyncResource(String path) async {
    await _send('DELETE', path, exact: true, accept: const {200, 204, 404});
  }

  Future<List<DAVFile>> list(String path, {int depth = 1}) async {
    final response = await _send(
      'PROPFIND',
      path,
      collection: true,
      body: utf8.encode(_propfindBody),
      headers: {
        Headers.contentTypeHeader: 'application/xml; charset=utf-8',
        'depth': '$depth',
        'accept': 'application/xml, text/xml',
      },
      accept: const {207},
    );
    final data = response.data;
    if (data is! String) return const [];
    return _parseMultiStatus(data);
  }

  static List<DAVFile> _parseMultiStatus(String xml) {
    final document = XmlDocument.parse(xml);
    final files = <DAVFile>[];
    for (final response in document.findAllElements(
      'response',
      namespace: '*',
    )) {
      final href = response
          .findElements('href', namespace: '*')
          .firstOrNull
          ?.innerText
          .trim();
      if (href == null || href.isEmpty || href.endsWith('/')) continue;
      final props = response
          .findElements('propstat', namespace: '*')
          .where(
            (propstat) => _okStatus.hasMatch(
              propstat
                      .findElements('status', namespace: '*')
                      .firstOrNull
                      ?.innerText ??
                  ' 200 ',
            ),
          )
          .expand((propstat) => propstat.findElements('prop', namespace: '*'))
          .toList();
      if (props.isEmpty) continue;
      String? propText(String name) => props
          .expand((prop) => prop.findElements(name, namespace: '*'))
          .firstOrNull
          ?.innerText
          .trim();
      final isDir = props
          .expand((prop) => prop.findElements('resourcetype', namespace: '*'))
          .any(
            (type) =>
                type.findElements('collection', namespace: '*').isNotEmpty,
          );
      if (isDir) continue;
      final name = _lastSegment(href);
      if (name == null) continue;
      files.add(
        DAVFile(
          name: name,
          size: int.tryParse(propText('getcontentlength') ?? '') ?? 0,
          mTime: _parseHttpDate(propText('getlastmodified')),
        ),
      );
    }
    return files;
  }

  static final _okStatus = RegExp(r'(^|\s)200(\s|$)');

  static String? _lastSegment(String href) {
    final path = Uri.tryParse(href)?.path ?? href;
    final raw = path
        .split('/')
        .lastWhere((s) => s.isNotEmpty, orElse: () => '');
    if (raw.isEmpty) return null;
    try {
      return Uri.decodeComponent(raw);
    } catch (_) {
      return raw;
    }
  }

  static DateTime? _parseHttpDate(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      return HttpDate.parse(value).toLocal();
    } catch (_) {
      return DateTime.tryParse(value)?.toLocal();
    }
  }

  static bool _coversWhole(String? contentRange, int length) {
    final match = RegExp(
      r'^bytes\s+(\d+)-(\d+)/(\d+)$',
      caseSensitive: false,
    ).firstMatch(contentRange?.trim() ?? '');
    if (match == null) return false;
    final start = int.tryParse(match[1] ?? '');
    final end = int.tryParse(match[2] ?? '');
    final total = int.tryParse(match[3] ?? '');
    return start == 0 && end == length - 1 && total == length;
  }

  Future<Response<dynamic>> _send(
    String method,
    String path, {
    bool collection = false,
    Uint8List? body,
    Map<String, dynamic> headers = const {},
    ResponseType responseType = ResponseType.plain,
    bool exact = false,
    required Set<int> accept,
  }) async {
    var uri = resolve(path, collection: collection);
    var retriedAuth = false;
    var redirects = 0;
    while (true) {
      final response = await _dio.requestUri<dynamic>(
        uri,
        data: body,
        cancelToken: exact ? CancelToken() : null,
        options: Options(
          method: method,
          headers: {...headers, ..._authorization(method, uri)},
          responseType: exact ? ResponseType.stream : responseType,
          followRedirects: false,
          maxRedirects: 0,
          validateStatus: (_) => true,
        ),
      );
      final status = response.statusCode;
      if (status != null && accept.contains(status)) {
        if (exact && method != 'GET') _discardResponse(response);
        return response;
      }
      if (exact) _discardResponse(response);
      if (status == 401 &&
          !retriedAuth &&
          _sameOrigin(uri, _base) &&
          _adoptChallenge(response)) {
        retriedAuth = true;
        continue;
      }
      final location = exact ? null : _redirectTarget(response);
      if (location != null && redirects < _maxRedirects) {
        redirects++;
        uri = uri.resolveUri(location);
        continue;
      }
      throw DAVException(
        method: method,
        path: path,
        statusCode: status,
        reasonPhrase: exact ? null : response.statusMessage,
      );
    }
  }

  static void _discardResponse(Response<dynamic> response) {
    response.requestOptions.cancelToken?.cancel();
  }

  Uri? _redirectTarget(Response<dynamic> response) {
    const redirects = {301, 302, 303, 307, 308};
    if (!redirects.contains(response.statusCode)) return null;
    final location = response.headers[HttpHeaders.locationHeader]?.firstOrNull;
    if (location == null || location.isEmpty) return null;
    return Uri.tryParse(location);
  }

  bool _adoptChallenge(Response<dynamic> response) {
    final headerValues = response.headers[HttpHeaders.wwwAuthenticateHeader];
    if (headerValues == null) return false;
    for (final header in headerValues) {
      final challenge = _DigestChallenge.parse(header);
      if (challenge != null) {
        _digest = challenge;
        _digestNonceCount = 0;
        return true;
      }
    }
    return false;
  }

  static bool _sameOrigin(Uri a, Uri b) {
    return a.scheme.toLowerCase() == b.scheme.toLowerCase() &&
        a.host.toLowerCase() == b.host.toLowerCase() &&
        _port(a) == _port(b);
  }

  static int _port(Uri uri) {
    if (uri.hasPort) return uri.port;
    return uri.scheme.toLowerCase() == 'https' ? 443 : 80;
  }

  Map<String, dynamic> _authorization(String method, Uri uri) {
    if (!_sameOrigin(uri, _base)) return const {};
    if (user.isEmpty && password.isEmpty) return const {};
    final digest = _digest;
    if (digest == null) {
      final credentials = base64.encode(utf8.encode('$user:$password'));
      return {HttpHeaders.authorizationHeader: 'Basic $credentials'};
    }
    return {
      HttpHeaders.authorizationHeader: digest.authorize(
        user: user,
        password: password,
        method: method,
        uri: uri,
        nonceCount: ++_digestNonceCount,
      ),
    };
  }
}

class _DigestChallenge {
  const _DigestChallenge({
    required this.realm,
    required this.nonce,
    this.qop,
    this.opaque,
    this.algorithm,
  });

  final String realm;
  final String nonce;
  final String? qop;
  final String? opaque;
  final String? algorithm;

  static _DigestChallenge? parse(String header) {
    final start = header.toLowerCase().indexOf('digest');
    if (start == -1) return null;
    var params = header.substring(start + 6);
    final next = RegExp(
      r',\s*(basic|bearer|negotiate|ntlm)\b',
      caseSensitive: false,
    ).firstMatch(params);
    if (next != null) params = params.substring(0, next.start);
    final values = <String, String>{};
    final pattern = RegExp(r'(\w+)\s*=\s*(?:"([^"]*)"|([^\s,]+))');
    for (final match in pattern.allMatches(params)) {
      final key = match.group(1);
      final value = match.group(2) ?? match.group(3);
      if (key != null && value != null) values[key.toLowerCase()] = value;
    }
    final nonce = values['nonce'];
    if (nonce == null || nonce.isEmpty) return null;
    final algorithm = values['algorithm'];
    if (algorithm != null && algorithm.toUpperCase() != 'MD5') return null;
    final rawQop = values['qop'];
    final qop = _pickQop(rawQop);
    if (rawQop != null && qop == null) return null;
    return _DigestChallenge(
      realm: values['realm'] ?? '',
      nonce: nonce,
      qop: qop,
      opaque: values['opaque'],
      algorithm: algorithm,
    );
  }

  static String? _pickQop(String? raw) {
    if (raw == null) return null;
    final options = raw.split(',').map((item) => item.trim().toLowerCase());
    return options.contains('auth') ? 'auth' : null;
  }

  String authorize({
    required String user,
    required String password,
    required String method,
    required Uri uri,
    required int nonceCount,
  }) {
    final path = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
    final ha1 = '$user:$realm:$password'.toMd5();
    final ha2 = '$method:$path'.toMd5();
    final count = nonceCount.toRadixString(16).padLeft(8, '0');
    final cnonce = _cnonce();
    final response = qop == null
        ? '$ha1:$nonce:$ha2'.toMd5()
        : '$ha1:$nonce:$count:$cnonce:$qop:$ha2'.toMd5();
    final parts = [
      'username="$user"',
      'realm="$realm"',
      'nonce="$nonce"',
      'uri="$path"',
      'response="$response"',
      if (algorithm != null) 'algorithm=$algorithm',
      if (opaque != null) 'opaque="$opaque"',
      if (qop != null) 'qop=$qop',
      if (qop != null) 'nc=$count',
      if (qop != null) 'cnonce="$cnonce"',
    ];
    return 'Digest ${parts.join(', ')}';
  }

  static String _cnonce() {
    final random = Random.secure();
    final bytes = List<int>.generate(8, (_) => random.nextInt(256));
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }
}

class DAVClient {
  DAVClient(DAV dav)
    : _transport = DAVTransport(
        uri: dav.uri,
        user: dav.user,
        password: dav.password,
      ),
      fileName = dav.fileName;

  final DAVTransport _transport;
  final String fileName;

  late final Future<bool> ping = _ping();

  Future<bool> _ping() async {
    try {
      try {
        await _transport.options('/');
      } on DAVException catch (e) {
        if (_isAuthError(e)) rethrow;
        await _transport.list('/', depth: 0);
      }
      commonPrint.debug('WebDAV ping ok', module: 'Backup');
      return true;
    } catch (e) {
      commonPrint.warn('WebDAV ping failed: $e', module: 'Backup');
      return false;
    }
  }

  String get root => '/$appName';

  String get baseName =>
      fileName.replaceAll(RegExp(r'\.zip$', caseSensitive: false), '');

  String get backupFile => '$root/$fileName';

  RegExp get _backupPattern => RegExp(
    '^${RegExp.escape(baseName)}(?:_(\\d{8})_(\\d{2}))?\\.zip\$',
    caseSensitive: false,
  );

  Future<List<DAVFile>> getBackupFiles() {
    return _retryOperation(_listBackupFiles, operationName: 'list');
  }

  Future<List<DAVFile>> _listBackupFiles() async {
    final List<DAVFile> rawFiles;
    try {
      rawFiles = await _transport.list(root);
    } on DAVException catch (e) {
      if (e.statusCode == 404) return [];
      rethrow;
    }
    final reg = _backupPattern;
    final validFiles = rawFiles.where((f) => reg.hasMatch(f.name)).toList();

    validFiles.sort((a, b) {
      final matchA = reg.firstMatch(a.name);
      final matchB = reg.firstMatch(b.name);
      final dateA = matchA?.group(1);
      final seqA = matchA?.group(2);
      final dateB = matchB?.group(1);
      final seqB = matchB?.group(2);
      if (dateA != null && seqA != null && dateB != null && seqB != null) {
        final cmpDate = dateB.compareTo(dateA);
        if (cmpDate != 0) return cmpDate;
        return seqB.compareTo(seqA);
      }
      if (dateA != null && dateB == null) return -1;
      if (dateA == null && dateB != null) return 1;
      final timeA = a.mTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      final timeB = b.mTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      return timeB.compareTo(timeA);
    });

    return validFiles;
  }

  Future<String> _nextBackupFileName() async {
    final now = DateTime.now();
    final dateStr =
        '${now.year.toString().padLeft(4, '0')}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final reg = RegExp(
      '^${RegExp.escape(baseName)}_${dateStr}_(\\d{2})\\.zip\$',
      caseSensitive: false,
    );
    var maxSeq = 0;
    try {
      for (final f in await _listBackupFiles()) {
        final seq = int.tryParse(reg.firstMatch(f.name)?.group(1) ?? '') ?? 0;
        if (seq > maxSeq) maxSeq = seq;
      }
    } catch (e) {
      if (_isFatal(e)) rethrow;
      commonPrint.debug('List backups skipped: $e', module: 'Backup');
    }
    final nextSeq = (maxSeq + 1).toString().padLeft(2, '0');
    return '${baseName}_${dateStr}_$nextSeq.zip';
  }

  Future<void> _pruneOldBackups() async {
    final files = await _listBackupFiles();
    if (files.length <= 10) return;
    for (final f in files.sublist(10)) {
      try {
        await _transport.delete('$root/${f.name}');
      } catch (e) {
        commonPrint.warn('Prune backups failed: $e', module: 'Backup');
      }
    }
  }

  Future<bool> backup(Uint8List data) async {
    return await _retryOperation(() async {
      try {
        await _transport.mkcol(root);
      } catch (e) {
        if (_isFatal(e)) rethrow;
        commonPrint.debug('Create dir skipped: $e', module: 'Backup');
      }
      final targetName = await _nextBackupFileName();
      await _transport.put('$root/$targetName', data);
      commonPrint.log('Uploaded $targetName', module: 'Backup');

      try {
        await _pruneOldBackups();
      } catch (e) {
        commonPrint.warn('Prune backups failed: $e', module: 'Backup');
      }

      return true;
    }, operationName: 'backup');
  }

  Future<List<int>> recovery([String? targetFileName]) async {
    return await _retryOperation(() async {
      final target = targetFileName ?? backupFile;
      final targetPath = target.startsWith('/') ? target : '$root/$target';
      final data = await _transport.get(targetPath);
      commonPrint.log('Downloaded $target', module: 'Backup');
      return data;
    }, operationName: 'recovery');
  }

  static bool _isAuthError(DAVException e) {
    return e.statusCode == 401 || e.statusCode == 403;
  }

  static bool _isFatal(Object error) {
    return (error is DAVException && _isAuthError(error)) ||
        _isRetryable(error);
  }

  static bool _isNetworkError(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.unknown =>
        error.error is SocketException ||
            error.error is HttpException ||
            error.error is TimeoutException,
      _ => false,
    };
  }

  static bool _isRetryable(Object error) {
    if (error is DioException) return _isNetworkError(error);
    if (error is! DAVException) return false;
    final status = error.statusCode;
    return status == null || status == 408 || status == 429 || status >= 500;
  }

  Future<T> _retryOperation<T>(
    Future<T> Function() operation, {
    required String operationName,
    int maxAttempts = 3,
  }) async {
    var attempt = 0;
    var delay = const Duration(seconds: 2);

    while (true) {
      attempt++;
      try {
        return await operation();
      } catch (e) {
        if (attempt >= maxAttempts || !_isRetryable(e)) {
          throw 'WebDAV $operationName failed: ${_formatError(e)}';
        }
        commonPrint.warn(
          'WebDAV $operationName attempt $attempt failed: $e',
          module: 'Backup',
        );
        await Future.delayed(delay);
        delay *= 2;
      }
    }
  }

  String _formatError(Object error) {
    if (error is DAVException) {
      return switch (error.statusCode) {
        401 =>
          'Authentication failed. Please check your username and password.',
        403 => 'Access denied. Please check your account permissions.',
        404 => 'Backup file or directory not found on server.',
        507 =>
          'Server storage is full. Please free up space on your WebDAV server.',
        _ => error.toString(),
      };
    }
    if (error is DioException) {
      return switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => 'Operation timed out. Please check your network connection or try again later.',
        _ when _isNetworkError(error) => 'Network connection failed. Please check your internet connection and WebDAV server address.',
        _ => error.message ?? error.toString(),
      };
    }
    return error.toString();
  }
}
