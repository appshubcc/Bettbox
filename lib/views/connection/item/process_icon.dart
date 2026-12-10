part of '../item.dart';

final _iconCache = <String, Uint8List?>{};
final _iconDecodeSizes = <String, Set<int>>{};
final _iconPending = <String, Future<Uint8List?>>{};
const _maxIconCacheSize = 100;
const _processIconSize = 38;
Uint8List? _defaultIconCache;
Future<Uint8List?>? _defaultIconFuture;

void _addToIconCache(String key, Uint8List? value) {
  _iconCache.remove(key);
  while (_iconCache.length >= _maxIconCacheSize) {
    final evictedKey = _iconCache.keys.first;
    final evicted = _iconCache.remove(evictedKey);
    final sizes = _iconDecodeSizes.remove(evictedKey);
    if (evicted != null) {
      final fallbackDpr =
          WidgetsBinding
              .instance
              .platformDispatcher
              .views
              .firstOrNull
              ?.devicePixelRatio ??
          1.0;
      final fallbackSize = (_processIconSize * fallbackDpr).ceil().clamp(
        1,
        512,
      );
      for (final size in sizes ?? {fallbackSize}) {
        ResizeImage(
              MemoryImage(evicted),
              width: size,
              height: size,
              allowUpscaling: false,
            )
            .obtainKey(ImageConfiguration.empty)
            .then((cacheKey) => imageCache.evict(cacheKey, includeLive: false));
      }
    }
  }
  _iconCache[key] = value;
}

Future<Uint8List?> _loadIcon(String key) async {
  if (system.isDesktop) {
    return processIcon.get(key);
  }
  return await app.getPackageIcon(key) ?? await _getDefaultPackageIcon();
}

Future<Uint8List?> _getIcon(String key) {
  if (key.isEmpty) {
    return system.isDesktop ? Future.value() : _getDefaultPackageIcon();
  }
  if (_iconCache.containsKey(key)) {
    final icon = _iconCache[key];
    _addToIconCache(key, icon);
    return Future.value(icon);
  }
  return _iconPending[key] ??= _loadIcon(key)
      .then((icon) {
        if (icon != null || system.isDesktop) {
          _addToIconCache(key, icon);
        }
        return icon;
      })
      .whenComplete(() {
        _iconPending.remove(key);
      });
}

Future<Uint8List?> _getDefaultPackageIcon() {
  final cachedIcon = _defaultIconCache;
  if (cachedIcon != null) {
    return Future.value(cachedIcon);
  }
  return _defaultIconFuture ??= app.getPackageIcon('').then((icon) {
    if (icon != null) {
      _defaultIconCache = icon;
    }
    _defaultIconFuture = null;
    return icon;
  });
}

class ConnectionProcessIcon extends StatefulWidget {
  final String process;
  final String path;
  final String port;
  final Function(String)? onClick;
  final bool dimmed;

  const ConnectionProcessIcon({
    super.key,
    required this.process,
    required this.path,
    required this.port,
    this.onClick,
    this.dimmed = false,
  });

  @override
  State<ConnectionProcessIcon> createState() => _ConnectionProcessIconState();
}

class _ConnectionProcessIconState extends State<ConnectionProcessIcon> {
  late Future<Uint8List?> _iconFuture;

  String get _cacheKey =>
      system.isDesktop ? processIcon.keyOf(widget.path) : widget.process;

  @override
  void initState() {
    super.initState();
    _iconFuture = _getIcon(_cacheKey);
  }

  IconData get _fallbackIcon {
    if (widget.port == '53') return Icons.dns_outlined;
    if (widget.path.isNotEmpty) return Icons.settings_suggest_outlined;
    return Icons.terminal;
  }

  @override
  void didUpdateWidget(ConnectionProcessIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.process != widget.process || oldWidget.path != widget.path) {
      _iconFuture = _getIcon(_cacheKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cacheKey = _cacheKey;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final decodeSize = (_processIconSize * dpr).ceil().clamp(1, 512);
    if (cacheKey.isNotEmpty) {
      (_iconDecodeSizes[cacheKey] ??= {}).add(decodeSize);
    }
    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          if (widget.process.isEmpty) return;
          widget.onClick?.call(widget.process);
        },
        child: Container(
          width: _processIconSize.toDouble(),
          height: _processIconSize.toDouble(),
          alignment: Alignment.center,
          child: FutureBuilder<Uint8List?>(
            initialData: cacheKey.isEmpty
                ? (system.isDesktop ? null : _defaultIconCache)
                : _iconCache[cacheKey],
            future: _iconFuture,
            builder: (context, snapshot) {
              final iconBytes = snapshot.data;
              if (iconBytes == null) {
                if (system.isDesktop &&
                    snapshot.connectionState == ConnectionState.done) {
                  final onSurfaceVariant = context.colorScheme.onSurfaceVariant;
                  final alphaFactor = widget.dimmed ? 0.6 : 1.0;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: onSurfaceVariant.withAlpha(
                        (15 * alphaFactor).round(),
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SizedBox(
                      width: _processIconSize.toDouble(),
                      height: _processIconSize.toDouble(),
                      child: AppIcon(
                        _fallbackIcon,
                        size: 22,
                        color: onSurfaceVariant.withValues(
                          alpha: 0.8 * alphaFactor,
                        ),
                      ),
                    ),
                  );
                }
                return SizedBox(
                  width: _processIconSize.toDouble(),
                  height: _processIconSize.toDouble(),
                );
              }
              return Image(
                image: ResizeImage(
                  MemoryImage(iconBytes),
                  width: decodeSize,
                  height: decodeSize,
                  allowUpscaling: false,
                ),
                width: _processIconSize.toDouble(),
                height: _processIconSize.toDouble(),
                opacity: widget.dimmed
                    ? const AlwaysStoppedAnimation<double>(0.6)
                    : null,
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
              );
            },
          ),
        ),
      ),
    );
  }
}
