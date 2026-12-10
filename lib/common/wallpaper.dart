import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/state.dart';
import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart';

bool get isWallpaperSupported => !globalState.isAndroidTV;

const wallpaperTabs = {
  PageLabel.dashboard: WallpaperPage.dashboard,
  PageLabel.proxies: WallpaperPage.proxyTab,
  PageLabel.profiles: WallpaperPage.profileTab,
  PageLabel.tools: WallpaperPage.toolTab,
};

const maxWallpaperImages = 12;
const maxWallpaperBlur = 30.0;
const maxCardBlur = 20.0;

/// 导航栏 / 侧栏模糊 sigma 上限（卡片取 [maxCardBlur]）。
const maxBarBlur = maxCardBlur * 0.8;
const minWallpaperOpacity = 0.5;
const wallpaperPanelRadius = 16.0;
const wallpaperFabRadius = 20.0;
const _screenScale = 0.75;
const _desktopBounds = Size(2560, 1600);
const _maxStoredPixels = 12e6;
const _maxStoredSide = 4096;
const _maxSourcePixels = 50e6;
const _blurUnit = 900.0;
const _veil = 0.6;
const _floorSlack = 0.2;
const _mistRows = 12;
const _mistExtent = 160.0;
const _mistOpacity = 0.5;
const _mistContrast = 3.0;
const _center = Offset(0.5, 0.5);

typedef WallpaperStop = ({double at, double alpha});

typedef WallpaperSample = ({int width, int height, List<Color> pixels});

typedef WallpaperPicture = ({
  ui.Image image,
  bool isCropped,
  Size sourceSize,
  WallpaperSample sample,
});

typedef WallpaperFloors = ({double title, double opacity, double veil});

typedef WallpaperSidebarLook = ({
  double opacity,
  double limit,
  double card,
  List<Color> mist,
});

/// 壁纸源文件指纹（绝对路径 + mtime + size）。
///
/// 预模糊纹理磁盘缓存用它判断「源是否还有效」：源文件被删除 / 被重新保存
/// （mtime、size 变化）时，对应缓存条目会被自动清理。
typedef WallpaperSourceInfo = ({String path, int modifiedMs, int size});

/// 空指纹（无源文件，例如壁纸设置页的预览）。
const WallpaperSourceInfo emptyWallpaperSource = (
  path: '',
  modifiedMs: 0,
  size: 0,
);

typedef WallpaperFrame = ({
  ui.Image image,
  Offset focus,
  Color page,
  List<WallpaperStop> stops,
  double title,
  double opacity,
  WallpaperSidebarLook sidebar,
  double navBar,
  double veil,
  WallpaperFloors floors,

  /// 预模糊纹理缓存的「源标识」（见 [wallpaperBlurCacheKey]）。
  ///
  /// 只与「决定纹理像素内容」的因素有关：壁纸文件指纹、focus、stops、page 颜色。
  /// 透明度等纯观感参数**不在**里面 —— 调透明度不会让纹理缓存失效。
  String cacheKey,

  /// 壁纸源文件指纹（供缓存做「源有效性」校验与 manifest 记录）。
  WallpaperSourceInfo source,
});

typedef WallpaperRequest = ({
  WallpaperProps props,
  ColorScheme scheme,
  Size size,
  double ratio,
  double head,
  double blend,
});

typedef WallpaperSpec = ({
  String path,
  double blur,
  double saturation,
  Size bounds,
  bool crop,
  Offset focus,
});

extension WallpaperEffectExt on WallpaperEffect {
  double fade(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    return switch (this) {
      WallpaperEffect.clear => isLight ? 0.10 : 0.22,
      WallpaperEffect.muted => 0.30,
      WallpaperEffect.blur => isLight ? 0.36 : 0.50,
      WallpaperEffect.fade => isLight ? 0.74 : 0.78,
      WallpaperEffect.top => 0,
      WallpaperEffect.original => isLight ? 0 : 0.30,
    };
  }

  double get blur => switch (this) {
    WallpaperEffect.blur => 16,
    WallpaperEffect.top => 4,
    _ => 0,
  };

  double opacity(Brightness brightness) {
    return switch (this) {
      WallpaperEffect.clear ||
      WallpaperEffect.muted => brightness == Brightness.light ? 0.78 : 0.74,
      WallpaperEffect.blur => 0.74,
      WallpaperEffect.fade => 0.80,
      WallpaperEffect.top => 1,
      WallpaperEffect.original => brightness == Brightness.light ? 0.72 : 0.66,
    };
  }

  double get saturation => this == WallpaperEffect.muted ? 0.35 : 1;

  double get titleContrast => switch (this) {
    WallpaperEffect.clear || WallpaperEffect.muted => 3.5,
    _ => 4.5,
  };
}

extension WallpaperPropsExt on WallpaperProps {
  double fadeOf(Brightness brightness) => fade ?? effect.fade(brightness);

  double get blurValue => blur ?? effect.blur;

  double get cardBlurValue => cardBlur ?? 0;

  double get barBlurValue => barBlur ?? 0;

  Offset get focus => Offset(focusX, focusY);

  WallpaperSidebar get sidebarLook =>
      legible && sidebarStyle == WallpaperSidebar.none
      ? WallpaperSidebar.card
      : sidebarStyle;

  Set<String> get files => {?file, for (final item in history) ?item.file};

  List<WallpaperProps> _keep(String? file, Iterable<WallpaperProps> items) {
    final seen = {?file};
    return [
      for (final item in items)
        if (item.file case final name? when seen.add(name)) item,
    ].take(maxWallpaperImages - (file == null ? 0 : 1)).toList();
  }

  Iterable<WallpaperProps> get _withCurrent => [
    if (file != null) copyWith(history: const []),
    ...history,
  ];

  WallpaperProps showFile(String file) {
    final saved = history.where((item) => item.file == file).firstOrNull;
    final look = separate ? saved ?? this : this;
    return look.copyWith(
      file: file,
      focusX: saved?.focusX ?? 0.5,
      focusY: saved?.focusY ?? 0.5,
      hiddenPages: hiddenPages,
      separate: separate,
      history: _keep(file, _withCurrent),
    );
  }

  WallpaperProps hide() =>
      copyWith(file: null, history: _keep(null, _withCurrent));

  WallpaperProps forget(String file) {
    final current = this.file == file ? null : this.file;
    return copyWith(
      file: current,
      history: _keep(current, history.where((item) => item.file != file)),
    );
  }
}

double _titleAlpha(WallpaperEffect effect, double fade) => switch (effect) {
  WallpaperEffect.fade => 0,
  WallpaperEffect.blur => math.min(0.25, fade),
  _ => fade,
};

double _limitOf(double floor, double auto) =>
    math.max(0, math.min(floor, auto - _floorSlack));

List<WallpaperStop> _overlayStops(
  WallpaperEffect effect, {
  required double fade,
  required double top,
  required double head,
  required double blend,
}) {
  WallpaperStop stop(double at, double alpha) =>
      (at: at.clamp(0.0, 1.0), alpha: alpha.clamp(0.0, 1.0));
  return [
    stop(0, blend > 0 ? 1 : top),
    if (blend > 0) stop(blend, top),
    stop(head, top),
    ...switch (effect) {
      WallpaperEffect.clear || WallpaperEffect.muted => [
        stop(head + 0.085, fade + (top - fade) * 0.45),
        stop(head + 0.17, fade),
      ],
      WallpaperEffect.top => [
        stop(head + 0.21, math.max(0.8, top)),
        stop(head + 0.35, 1),
      ],
      _ => [stop(math.max(0.62, head + 0.3), fade)],
    },
    stop(1, effect == WallpaperEffect.top ? 1 : fade),
  ];
}

double _overlayAlpha(List<WallpaperStop> stops, double position) {
  for (var i = 1; i < stops.length; i++) {
    final (at: from, alpha: start) = stops[i - 1];
    final (at: to, alpha: end) = stops[i];
    if (position > to) continue;
    if (to <= from) return end;
    return start + (end - start) * ((position - from) / (to - from));
  }
  return stops.last.alpha;
}

final _linearTable = [
  for (var i = 0; i < 256; i++) Color.fromARGB(255, i, i, i).computeLuminance(),
];

double _linearOf(double from, double to, double alpha) =>
    _linearTable[((from + (to - from) * alpha) * 255).round()];

double _requiredAlpha(
  Iterable<Color> pixels, {
  required Color cover,
  required Color text,
  required double contrast,
}) {
  final textLuminance = text.computeLuminance() + 0.05;
  final lighter = cover.computeLuminance() + 0.05 > textLuminance;
  bool isLegible(Color pixel, double alpha) {
    final luminance =
        0.2126 * _linearOf(pixel.r, cover.r, alpha) +
        0.7152 * _linearOf(pixel.g, cover.g, alpha) +
        0.0722 * _linearOf(pixel.b, cover.b, alpha) +
        0.05;
    return lighter
        ? luminance >= textLuminance * contrast
        : luminance * contrast <= textLuminance;
  }

  final values = <double>[];
  for (final pixel in pixels) {
    if (isLegible(pixel, 0)) {
      values.add(0);
      continue;
    }
    var low = 0.0;
    var high = 1.0;
    for (var i = 0; i < 7; i++) {
      final middle = (low + high) / 2;
      isLegible(pixel, middle) ? high = middle : low = middle;
    }
    values.add(high);
  }
  if (values.isEmpty) return 0;
  values.sort();
  return values[((values.length - 1) * 0.98).floor()];
}

Color _averageOf(List<Color> colors) {
  var red = 0.0;
  var green = 0.0;
  var blue = 0.0;
  for (final color in colors) {
    red += color.r;
    green += color.g;
    blue += color.b;
  }
  final count = math.max(1, colors.length);
  return Color.from(
    alpha: 1,
    red: red / count,
    green: green / count,
    blue: blue / count,
  );
}

ColorFilter _saturationFilter(double value) {
  const red = 0.2126;
  const green = 0.7152;
  const blue = 0.0722;
  final rest = 1 - value;
  return ColorFilter.matrix([
    ...[red * rest + value, green * rest, blue * rest, 0, 0],
    ...[red * rest, green * rest + value, blue * rest, 0, 0],
    ...[red * rest, green * rest, blue * rest + value, 0, 0],
    ...[0, 0, 0, 1, 0],
  ]);
}

Rect wallpaperSourceRect(Size source, Size target, Offset focus) {
  final scale = math.min(
    source.width / target.width,
    source.height / target.height,
  );
  final view = target * scale;
  return Rect.fromLTWH(
    (focus.dx * source.width - view.width / 2).clamp(
      0.0,
      math.max(0.0, source.width - view.width),
    ),
    (focus.dy * source.height - view.height / 2).clamp(
      0.0,
      math.max(0.0, source.height - view.height),
    ),
    view.width,
    view.height,
  );
}

/// 稳定的摘要（sha1 十六进制，跨进程/跨 SDK 一致）。
///
/// 专门用于缓存键：`String.hashCode` 不保证跨进程/跨版本稳定，不能落盘做文件名。
String stableDigest(String value, {int length = 40}) {
  final digest = sha1.convert(utf8.encode(value)).toString();
  if (length >= digest.length) return digest;
  return digest.substring(0, length);
}

/// 预模糊纹理缓存的「源标识」（[WallpaperFrame.cacheKey]）。
///
/// 组成：壁纸文件指纹（绝对路径 + modified + size，由 provider 侧传入
/// [layoutWallpaper] 的 `sourceKey`）+ focus + stops 摘要 + `page` 颜色。
///
/// * 壁纸换图 / focus / effect（fade、title、head、blend 等 → stops）/ 主题取色
///   变化 → key 变化（纹理像素真的会变）；
/// * **仅透明度变化不变 key**：stops 只记录 at/alpha 比例，与 `opacity` 无关，
///   所以拖透明度滑块不会让纹理缓存失效。
String wallpaperBlurCacheKey({
  required WallpaperSourceInfo source,
  required Offset focus,
  required List<WallpaperStop> stops,
  required Color page,
}) {
  final buffer = StringBuffer();
  for (final stop in stops) {
    buffer
      ..write(stop.at.toStringAsFixed(4))
      ..write(':')
      ..write(stop.alpha.toStringAsFixed(4))
      ..write(';');
  }
  return [
    '${source.path}|${source.modifiedMs}|${source.size}',
    'focus=${focus.dx.toStringAsFixed(4)},${focus.dy.toStringAsFixed(4)}',
    'stops=${stops.isEmpty ? '-' : stableDigest(buffer.toString(), length: 16)}',
    'page=${page.toARGB32().toRadixString(16)}',
  ].join('|');
}

void paintWallpaper(Canvas canvas, Rect rect, WallpaperFrame frame) {
  if (rect.isEmpty) return;
  final image = frame.image;
  final stops = frame.stops;
  canvas
    ..drawImageRect(
      image,
      wallpaperSourceRect(
        Size(image.width.toDouble(), image.height.toDouble()),
        rect.size,
        frame.focus,
      ),
      rect,
      Paint()..filterQuality = FilterQuality.medium,
    )
    ..drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomLeft,
          [for (final stop in stops) frame.page.withValues(alpha: stop.alpha)],
          [for (final stop in stops) stop.at],
        ),
    );
}

void _paintSource(
  Canvas canvas,
  ui.Image source,
  Rect sourceRect,
  Rect rect, {
  required double sigma,
  required double saturation,
}) {
  final paint = Paint()..filterQuality = FilterQuality.medium;
  if (sigma > 0) {
    paint.imageFilter = ui.ImageFilter.blur(
      sigmaX: sigma,
      sigmaY: sigma,
      tileMode: TileMode.mirror,
    );
  }
  if (saturation != 1) paint.colorFilter = _saturationFilter(saturation);
  canvas
    ..clipRect(rect)
    ..drawImageRect(source, sourceRect, rect, paint);
}

Future<ui.Image> _toImage(Size size, void Function(Canvas canvas) paint) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(size.width.round(), size.height.round());
  } finally {
    picture.dispose();
  }
}

Future<WallpaperSample> _samplePixels(
  ui.Image source, {
  required double sigma,
  required double saturation,
}) async {
  const longest = 64;
  final size = Size(source.width.toDouble(), source.height.toDouble());
  final scale = longest / size.longestSide;
  final width = math.max(1, (size.width * scale).round());
  final height = math.max(1, (size.height * scale).round());
  final rect = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  final image = await _toImage(
    rect.size,
    (canvas) => _paintSource(
      canvas,
      source,
      Offset.zero & size,
      rect,
      sigma: sigma * scale,
      saturation: saturation,
    ),
  );
  try {
    final data = await image.toByteData();
    return (
      width: width,
      height: height,
      pixels: [
        if (data != null)
          for (var i = 0; i < width * height * 4; i += 4)
            Color.fromARGB(
              255,
              data.getUint8(i),
              data.getUint8(i + 1),
              data.getUint8(i + 2),
            ),
      ],
    );
  } finally {
    image.dispose();
  }
}

Size wallpaperAreaOf(Size window) {
  final isMobileView = utils.getViewMode(window.width) == ViewMode.mobile;
  return Size(
    math.max(1, window.width),
    math.max(1, window.height - (isMobileView ? kHeaderHeight : 0)),
  );
}

double wallpaperHeadOf(Size window, double paddingTop) {
  final size = wallpaperAreaOf(window);
  final header = math.max(0, window.height - size.height);
  final head = paddingTop + kToolbarHeight + kHeaderHeight - header;
  return (head / size.height).clamp(0.0, 1.0);
}

WallpaperSpec wallpaperSpecOf(
  String path,
  WallpaperRequest request, {
  double scale = 1,
  bool? crop,
}) {
  final props = request.props;
  final isCropped = crop ?? system.isAndroid;
  final blur = props.blurValue;
  final detail = switch (blur) {
    >= 8 => 0.35,
    >= 4 => 0.5,
    _ => 1.0,
  };
  return (
    path: path,
    blur: blur,
    saturation: props.effect.saturation,
    bounds: isCropped
        ? request.size * (request.ratio * _screenScale * scale * detail)
        : _desktopBounds * (scale * detail),
    crop: isCropped,
    focus: isCropped ? props.focus : _center,
  );
}

Future<WallpaperPicture> prepareWallpaper(WallpaperSpec spec) async {
  final (:path, :blur, :saturation, :bounds, :crop, :focus) = spec;
  final source = await decodeWallpaper(path, bounds, crop: crop);
  final sourceSize = Size(source.width.toDouble(), source.height.toDouble());
  final full = Offset.zero & sourceSize;
  final visible = wallpaperSourceRect(sourceSize, bounds, focus);
  final isCropped =
      crop && visible.width * visible.height * 1.25 < full.width * full.height;
  final rect = isCropped ? visible : full;
  final isPlain = !isCropped && blur == 0 && saturation == 1;
  final sigma = blur * visible.longestSide / _blurUnit;
  try {
    final sample = await _samplePixels(
      source,
      sigma: sigma,
      saturation: saturation,
    );
    if (isPlain) {
      return (
        image: source.clone(),
        isCropped: false,
        sourceSize: sourceSize,
        sample: sample,
      );
    }
    final size = Size(
      math.max(1, rect.width.roundToDouble()),
      math.max(1, rect.height.roundToDouble()),
    );
    final image = await _toImage(
      size,
      (canvas) => _paintSource(
        canvas,
        source,
        rect,
        Offset.zero & size,
        sigma: sigma,
        saturation: saturation,
      ),
    );
    return (
      image: image,
      isCropped: isCropped,
      sourceSize: sourceSize,
      sample: sample,
    );
  } finally {
    source.dispose();
  }
}

WallpaperFrame layoutWallpaper(
  WallpaperPicture picture,
  WallpaperRequest request, {

  /// 壁纸源文件指纹（绝对路径 + mtime + size），由 provider 侧计算后传入；
  /// 只有它才让「换图/改图」真正失效纹理缓存，也用于缓存的「源有效性」校验。
  WallpaperSourceInfo source = emptyWallpaperSource,
}) {
  final (:props, :scheme, :size, ratio: _, :head, :blend) = request;
  final (:image, :isCropped, :sourceSize, :sample) = picture;
  final brightness = scheme.brightness;
  final effect = props.effect;
  final fade = props.fadeOf(brightness);
  final page = scheme.pageColor;
  final text = scheme.onSurfaceVariant;
  final view = wallpaperSourceRect(sourceSize, size, props.focus);
  final rowCount = math
      .sqrt(1200 * size.height / size.width)
      .clamp(12, 64)
      .round();
  final columnCount = (1200 / rowCount).round();
  Color pixelAt(int row, int column) {
    final x = view.left + view.width * (column + 0.5) / columnCount;
    final y = view.top + view.height * (row + 0.5) / rowCount;
    final sampleX = (x / sourceSize.width * sample.width).floor();
    final sampleY = (y / sourceSize.height * sample.height).floor();
    return sample.pixels[sampleY.clamp(0, sample.height - 1) * sample.width +
        sampleX.clamp(0, sample.width - 1)];
  }

  final headRows = math.min(rowCount, (rowCount * head).ceil());
  final isChecked = props.legible && sample.pixels.isNotEmpty;
  Iterable<Color> pixelsOf(
    int from,
    int to,
    List<WallpaperStop> stops, {
    int? columns,
  }) sync* {
    for (var row = from; row < to; row++) {
      final alpha = stops.isEmpty
          ? 0.0
          : _overlayAlpha(stops, (row + 0.5) / rowCount);
      for (var column = 0; column < (columns ?? columnCount); column++) {
        yield Color.lerp(pixelAt(row, column), page, alpha) ?? page;
      }
    }
  }

  final titleFloor = isChecked
      ? _requiredAlpha(
          pixelsOf(0, headRows, const []),
          cover: page,
          text: text,
          contrast: effect.titleContrast,
        )
      : 0.0;
  final autoTitle = math.max(_titleAlpha(effect, fade), titleFloor);
  final titleLimit = _limitOf(titleFloor, autoTitle);
  final title = math.max(props.title ?? autoTitle, titleLimit);
  final stops = _overlayStops(
    effect,
    fade: fade,
    top: title,
    head: head,
    blend: blend,
  );
  final floor = isChecked
      ? math.max(
          minWallpaperOpacity,
          _requiredAlpha(
            pixelsOf(headRows, rowCount, stops),
            cover: scheme.cardColor,
            text: text,
            contrast: 4.5,
          ),
        )
      : 0.0;
  final veilFloor = isChecked
      ? _requiredAlpha(
          pixelsOf(0, rowCount, stops),
          cover: page,
          text: text,
          contrast: 4.5,
        )
      : 0.0;
  final autoOpacity = math.max(effect.opacity(brightness), floor);
  final opacityLimit = isChecked
      ? math.max(minWallpaperOpacity, _limitOf(floor, autoOpacity))
      : 0.0;
  final opacity = math.max(props.opacity ?? autoOpacity, opacityLimit);
  final autoVeil = math.max(_veil, veilFloor);
  final veilLimit = _limitOf(veilFloor, autoVeil);
  List<Color> mistOf(double strength) {
    final share = math.min(1.0, _mistExtent / size.width);
    final colors = <Color>[];
    final alphas = <double>[];
    for (var i = 0; i < _mistRows; i++) {
      final pixels = pixelsOf(
        math.max(0, (rowCount * (i - 1) / _mistRows).floor()),
        math.min(rowCount, (rowCount * (i + 2) / _mistRows).ceil()),
        stops,
        columns: (columnCount * share).ceil(),
      ).toList();
      final color = _averageOf(pixels).mistOn(page);
      colors.add(color);
      alphas.add(
        math.min(
          _mistOpacity,
          _requiredAlpha(
            pixels,
            cover: color,
            text: text,
            contrast: _mistContrast,
          ),
        ),
      );
    }
    double alphaAt(int index) => alphas[index.clamp(0, _mistRows - 1)];
    return [
      for (final (i, color) in colors.indexed)
        color.withValues(
          alpha:
              (alphaAt(i - 1) + 2 * alphaAt(i) + alphaAt(i + 1)) / 4 * strength,
        ),
    ];
  }

  final sidebar = props.sidebar;
  final sidebarLimit = math.max(minWallpaperOpacity, floor);
  final sidebarAid = sidebar == null || sidebar >= sidebarLimit
      ? 0.0
      : (1 - sidebar / sidebarLimit) / (1 - sidebar);
  final hasSidebar = utils.getViewMode(size.width) != ViewMode.mobile;
  final hasMist =
      hasSidebar &&
      sidebarAid > 0 &&
      sample.pixels.isNotEmpty &&
      props.sidebarLook == WallpaperSidebar.fade;
  final frameFocus = isCropped ? _center : props.focus;
  return (
    image: image,
    focus: frameFocus,
    page: page,
    stops: stops,
    title: title,
    opacity: opacity,
    sidebar: (
      opacity: sidebar ?? opacity,
      limit: sidebarLimit,
      card: props.sidebarLook == WallpaperSidebar.card
          ? opacity * sidebarAid
          : 0,
      mist: hasMist ? mistOf(sidebarAid) : const [],
    ),
    navBar: math.max(props.navBar ?? opacity, opacityLimit),
    veil: math.max(props.veil ?? autoVeil, veilLimit),
    floors: (title: titleLimit, opacity: opacityLimit, veil: veilLimit),
    cacheKey: wallpaperBlurCacheKey(
      source: source,
      focus: frameFocus,
      stops: stops,
      page: page,
    ),
    source: source,
  );
}

ui.TargetImageSize _scaledSize(int width, int height, double scale) {
  if (scale >= 1) return ui.TargetImageSize(width: width, height: height);
  return ui.TargetImageSize(
    width: math.max(1, (width * scale).round()),
    height: math.max(1, (height * scale).round()),
  );
}

double _coverScale(int width, int height, Size bounds) =>
    math.max(bounds.width / width, bounds.height / height);

double _pixelScale(int width, int height, double pixels) =>
    math.sqrt(pixels / (width * height));

Future<ui.Image> _decode(
  ui.ImmutableBuffer buffer,
  ui.TargetImageSizeCallback getTargetSize,
) async {
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: getTargetSize,
  );
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

Future<ui.Image> decodeWallpaper(
  String path,
  Size bounds, {
  required bool crop,
}) async {
  return _decode(
    await ui.ImmutableBuffer.fromFilePath(path),
    (width, height) => _scaledSize(
      width,
      height,
      crop
          ? _coverScale(width, height, bounds)
          : _pixelScale(width, height, bounds.width * bounds.height),
    ),
  );
}

Future<bool> _isJpeg(String path) async {
  final file = await File(path).open();
  try {
    final head = await file.read(2);
    return head.length == 2 && head[0] == 0xFF && head[1] == 0xD8;
  } finally {
    await file.close();
  }
}

Future<Uint8List> _encodeJpeg(Uint8List bytes, int width, int height) {
  return Isolate.run(
    () => img.encodeJpg(
      img.Image.fromBytes(
        width: width,
        height: height,
        bytes: bytes.buffer,
        numChannels: 4,
      ),
      quality: 92,
    ),
  );
}

Future<String> importWallpaper(String path, Size display) async {
  final isJpeg = await _isJpeg(path);
  var isTooLarge = false;
  final ui.Image decoded;
  try {
    decoded = await _decode(await ui.ImmutableBuffer.fromFilePath(path), (
      width,
      height,
    ) {
      isTooLarge = !isJpeg && width * height > _maxSourcePixels;
      if (isTooLarge) throw const FileSystemException();
      final limit = math.min(
        _pixelScale(width, height, _maxStoredPixels),
        _maxStoredSide / math.max(width, height),
      );
      return _scaledSize(
        width,
        height,
        system.isAndroid
            ? math.min(limit, _coverScale(width, height, display))
            : limit,
      );
    });
  } catch (e) {
    commonPrint.warn('Decode wallpaper failed: $e');
    throw isTooLarge
        ? appLocalizations.wallpaperTooLarge
        : appLocalizations.wallpaperDecodeFailed;
  }
  final size = Size(decoded.width.toDouble(), decoded.height.toDouble());
  final ui.Image flattened;
  try {
    flattened = await _toImage(size, (canvas) {
      canvas
        ..drawColor(Colors.white, BlendMode.src)
        ..drawImage(decoded, Offset.zero, Paint());
    });
  } finally {
    decoded.dispose();
  }
  final ByteData? data;
  try {
    data = await flattened.toByteData();
  } finally {
    flattened.dispose();
  }
  if (data == null) throw appLocalizations.wallpaperDecodeFailed;
  final bytes = await _encodeJpeg(
    data.buffer.asUint8List(),
    size.width.round(),
    size.height.round(),
  );
  final directory = Directory(await appPath.wallpaperPath);
  await directory.create(recursive: true);
  final name = '${DateTime.now().millisecondsSinceEpoch}.jpg';
  final file = File(join(directory.path, name));
  await file.writeAsBytes(bytes, flush: true);
  return name;
}

Future<void> deleteWallpaper(String name) async {
  final file = File(join(await appPath.wallpaperPath, name));
  if (await file.exists()) await file.delete();
}

Future<void> cleanWallpapers({Set<String> keep = const {}}) async {
  final directory = Directory(await appPath.wallpaperPath);
  if (!await directory.exists()) return;
  await for (final entity in directory.list()) {
    if (keep.contains(basename(entity.path))) continue;
    try {
      await entity.delete(recursive: true);
    } catch (e) {
      commonPrint.warn('Delete wallpaper failed: $e');
    }
  }
}
