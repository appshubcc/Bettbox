import 'dart:async';
import 'dart:math';

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../widgets/widgets.dart';

part 'logs/console.dart';

const _dnsModule = 'DNS';

class _LogColors {
  final Color time;
  final Color tag;
  final Color appTag;
  final Color text;
  final Color dim;
  final Color error;
  final Color warning;
  final Color expanded;
  final Color hover;
  final double tintAlpha;

  const _LogColors({
    required this.time,
    required this.tag,
    required this.appTag,
    required this.text,
    required this.dim,
    required this.error,
    required this.warning,
    required this.expanded,
    required this.hover,
    required this.tintAlpha,
  });

  factory _LogColors.of(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final warning = isDark ? const Color(0xFFFFD54F) : const Color(0xFFB26A00);
    return _LogColors(
      time: scheme.onSurfaceVariant.opacity80,
      tag: scheme.primary,
      appTag: scheme.tertiary,
      text: scheme.onSurface,
      dim: scheme.onSurfaceVariant,
      error: scheme.error,
      warning: warning.harmonizeWith(scheme.primary),
      expanded: scheme.onSurface.withValues(alpha: 0.06),
      hover: scheme.onSurface.withValues(alpha: 0.04),
      tintAlpha: 0.06,
    );
  }

  Color tagOf(Log log) => log.source == LogSource.app ? appTag : tag;

  Color? accent(LogLevel level) => switch (level) {
    LogLevel.error => error,
    LogLevel.warning => warning,
    _ => null,
  };

  Color payload(LogLevel level) => switch (level) {
    LogLevel.error => error,
    LogLevel.debug || LogLevel.silent => dim,
    _ => text,
  };
}

class _LogMetrics {
  static const stripeWidth = 3.0;
  static const margin = 16.0;
  static const dividerHeight = 1.0;
  static const metaGap = 4.0;
  static const actionsHeight = 40.0;

  final TextStyle style;
  final TextScaler textScaler;
  final Locale? locale;
  final TextHeightBehavior? textHeightBehavior;
  final double width;
  final bool compact;
  final bool relaxed;
  final double charWidth;
  final double lineHeight;

  const _LogMetrics({
    required this.style,
    required this.textScaler,
    required this.locale,
    required this.textHeightBehavior,
    required this.width,
    required this.compact,
    required this.relaxed,
    required this.charWidth,
    required this.lineHeight,
  });

  double get padding => 16;

  double get verticalPadding => relaxed ? 12 : 8;

  double get timeWidth => compact ? 0 : charWidth * (relaxed ? 11 : 14);

  double get tagWidth => compact ? 0 : charWidth * (relaxed ? 9 : 11);

  double get textWidth =>
      max(width - padding * 2 - timeWidth - tagWidth, charWidth * 8);

  int get maxLines => compact ? 3 : (relaxed ? 2 : 1);

  double get rowHeight => lineHeight + verticalPadding * 2;

  double get metaWidth => max(width - padding * 2, charWidth * 8);

  double get expandedExtra => verticalPadding * 2 + metaGap + actionsHeight;

  EdgeInsets get rowPadding => EdgeInsets.fromLTRB(
    padding - stripeWidth,
    verticalPadding,
    padding,
    verticalPadding,
  );

  bool sameFont(TextStyle style, TextScaler textScaler, Locale? locale) =>
      this.style == style &&
      this.textScaler == textScaler &&
      this.locale == locale;

  double measure(InlineSpan span, {double? maxWidth, int? maxLines}) {
    final painter = TextPainter(
      text: span,
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: maxLines,
      ellipsis: maxLines == null ? null : '…',
      locale: locale,
      textHeightBehavior: textHeightBehavior,
    )..layout(maxWidth: maxWidth ?? textWidth);
    final height = painter.height;
    painter.dispose();
    return height;
  }
}

TextSpan _logSpan(Log log, _LogMetrics metrics, _LogColors colors) {
  final style = metrics.style.copyWith(color: colors.payload(log.logLevel));
  final tag = log.tag;
  return TextSpan(
    style: style,
    children: [
      if (metrics.compact) ...[
        TextSpan(
          text: '${log.time.showFullMillis.substring(11, 19)} ',
          style: TextStyle(color: colors.time),
        ),
        TextSpan(
          text: '[$tag] ',
          style: TextStyle(color: colors.tagOf(log)),
        ),
      ],
      ...EmojiText.buildSpans(log.payload, style),
    ],
  );
}

TextSpan _metaSpan(Log log, _LogMetrics metrics, _LogColors colors) {
  return TextSpan(
    text: [
      log.time.showFullMillis,
      log.source == LogSource.app
          ? appLocalizations.app
          : appLocalizations.core,
      ?log.module,
      log.logLevel.label,
    ].join(' · '),
    style: metrics.style.copyWith(color: colors.dim),
  );
}

class _LogScrollPosition extends ScrollPositionWithSingleContext {
  _LogScrollPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  void shiftBy(double delta) {
    final current = activity;
    if (current is DragScrollActivity) {
      correctBy(delta);
      return;
    }
    if (current is BallisticScrollActivity &&
        pixels + delta <= maxScrollExtent) {
      final velocity = current.velocity;
      correctBy(delta);
      goBallistic(velocity);
      return;
    }
    jumpTo(pixels + delta);
  }
}

class _LogScrollController extends ScrollController {
  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _LogScrollPosition(
      physics: physics,
      context: context,
      initialPixels: initialScrollOffset,
      keepScrollOffset: keepScrollOffset,
      oldPosition: oldPosition,
      debugLabel: debugLabel,
    );
  }

  void shiftBy(double delta) {
    final current = position;
    if (current is _LogScrollPosition) {
      current.shiftBy(delta);
      return;
    }
    jumpTo(offset + delta);
  }
}

class LogsView extends ConsumerStatefulWidget implements WallpaperTarget {
  final bool respectCurrentPage;

  const LogsView({super.key, this.respectCurrentPage = true});

  @override
  WallpaperPage get wallpaperPage => WallpaperPage.logs;

  @override
  ConsumerState<LogsView> createState() => _LogsViewState();
}

class _LogsViewState extends ConsumerState<LogsView>
    with WidgetsBindingObserver {
  var _autoScroll = false;
  var _isStreaming = false;
  ProviderSubscription<PageLabel>? _pageLabelSubscription;

  bool get _isActivePage =>
      !widget.respectCurrentPage ||
      ref.read(currentPageLabelProvider) == PageLabel.logs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    globalState.backgroundMode.addListener(_handleBackgroundModeChanged);
    if (widget.respectCurrentPage) {
      _pageLabelSubscription = ref.listenManual(currentPageLabelProvider, (
        prev,
        next,
      ) {
        if (prev == next) return;
        if (next == PageLabel.logs) {
          _initLogs();
        } else if (prev == PageLabel.logs) {
          _stopLogs();
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(_initLogs);
    });
  }

  void _initLogs() async {
    if (!mounted ||
        !_isActivePage ||
        globalState.backgroundMode.value ||
        _isStreaming) {
      return;
    }
    _isStreaming = true;
    clashCore.startLog();
    final history = await clashCore.getLogs();
    if (!mounted || !_isActivePage || globalState.backgroundMode.value) return;
    if (history.isNotEmpty) {
      ref.read(logsProvider.notifier).mergeHistory(history);
    }
  }

  void _stopLogs() {
    if (!_isStreaming) return;
    _isStreaming = false;
    clashCore.stopLog();
  }

  void _handleBackgroundModeChanged() {
    if (globalState.backgroundMode.value) {
      _stopLogs();
    } else {
      _initLogs();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _stopLogs();
    } else if (state == AppLifecycleState.resumed) {
      _initLogs();
    }
  }

  @override
  void dispose() {
    _pageLabelSubscription?.close();
    globalState.backgroundMode.removeListener(_handleBackgroundModeChanged);
    WidgetsBinding.instance.removeObserver(this);
    _stopLogs();
    super.dispose();
  }

  void _toggleAutoScroll() {
    setState(() {
      _autoScroll = !_autoScroll;
    });
  }

  void _cancelAutoScroll() {
    if (!_autoScroll) return;
    setState(() {
      _autoScroll = false;
    });
  }

  void _onSearch(String value) {
    ref.read(logsFilterProvider.notifier).setQuery(value);
  }

  Future<void> _handleLogLevelSettings() async {
    final currentLogLevel = ref.read(
      patchClashConfigProvider.select((state) => state.logLevel),
    );

    final selectedLogLevel = await globalState.showAdaptiveSheet<LogLevel>(
      child: OptionsDialog<LogLevel>(
        title: appLocalizations.logLevel,
        options: LogLevel.values,
        value: currentLogLevel,
        textBuilder: (logLevel) => logLevel.label,
      ),
    );

    if (selectedLogLevel != null && selectedLogLevel != currentLogLevel) {
      ref
          .read(patchClashConfigProvider.notifier)
          .updateState((state) => state.copyWith(logLevel: selectedLogLevel));
    }
  }

  Future<void> _handleExport() async {
    final res = await globalState.appController.safeRun<bool>(
      () async {
        return await globalState.appController.exportLogs();
      },
      needLoading: true,
      title: appLocalizations.exportLogs,
    );
    if (res != true) return;
    unawaited(
      globalState.showMessage(
        title: appLocalizations.tip,
        message: TextSpan(text: appLocalizations.exportSuccess),
        cancelable: false,
      ),
    );
  }

  void _handleClearLogs() {
    ref.read(logsProvider.notifier).clearLogs();
    clashCore.clearLogs();
  }

  @override
  Widget build(BuildContext context) {
    final level = ref.watch(
      patchClashConfigProvider.select((state) => state.logLevel),
    );
    final aiSearch = ref.watch(
      appSettingProvider.select((state) => state.logAiSearch),
    );
    return CommonScaffold(
      actions: [
        IconButton(
          style: _autoScroll
              ? ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(
                    context.colorScheme.secondaryContainer,
                  ),
                )
              : null,
          onPressed: _toggleAutoScroll,
          tooltip: appLocalizations.autoScroll,
          icon: const AppIcon(Icons.vertical_align_top_outlined),
        ),
        CommonPopupBox(
          targetBuilder: (open) {
            return IconButton(
              onPressed: () {
                open(offset: const Offset(0, 20));
              },
              tooltip: appLocalizations.more,
              icon: const AppIcon(Icons.more_vert),
            );
          },
          popup: CommonPopupMenu(
            items: [
              PopupMenuItemData(
                icon: Icons.tune,
                label: '${appLocalizations.logLevel} · ${level.label}',
                onPressed: _handleLogLevelSettings,
              ),
              PopupMenuItemData(
                icon: aiSearch
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                checked: aiSearch,
                label: appLocalizations.logAiSearch,
                onPressed: () {
                  ref
                      .read(appSettingProvider.notifier)
                      .updateState(
                        (state) => state.copyWith(logAiSearch: !aiSearch),
                      );
                },
              ),
              PopupMenuItemData(
                icon: Icons.file_copy_outlined,
                label: appLocalizations.export,
                onPressed: _handleExport,
              ),
              PopupMenuItemData(
                icon: Icons.delete_sweep_outlined,
                label: appLocalizations.clear,
                onPressed: _handleClearLogs,
              ),
            ],
          ),
        ),
      ],
      searchState: AppBarSearchState(onSearch: _onSearch),
      title: appLocalizations.logs,
      body: LogsConsole(
        onAdjustLevel: _handleLogLevelSettings,
        autoScroll: _autoScroll,
        onCancelAutoScroll: _cancelAutoScroll,
      ),
    );
  }
}
