import 'dart:io';
import 'dart:math' as math;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/state.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_ext/window_ext.dart';
import 'package:window_manager/window_manager.dart';

const _minimumSize = Size(372, 492);
const _windowsHiddenBorder = 8.0;

typedef WindowDisplay = ({Rect bounds, Rect workArea, double scale});
typedef WindowPlacement = ({Offset? position, Size size, bool isCut});

WindowDisplay _toWindowDisplay(Display display) {
  final scale = (display.scaleFactor ?? 1).toDouble();
  final origin = (display.visiblePosition ?? Offset.zero) * scale;
  return (
    bounds: origin & display.size * scale,
    workArea: origin & (display.visibleSize ?? display.size) * scale,
    scale: scale,
  );
}

WindowPlacement _limitSize(WindowProps props, {Size? room, Size? visible}) {
  final isDefault =
      props.width == defaultWindowProps.width &&
      props.height == defaultWindowProps.height;
  final limit =
      (isDefault && visible != null ? visible * 0.9 : room) ?? Size.infinite;
  final size = Size(
    math.max(math.min(props.width, limit.width), _minimumSize.width),
    math.max(math.min(props.height, limit.height), _minimumSize.height),
  );
  return (
    position: null,
    size: size,
    isCut: size.width < props.width || size.height < props.height,
  );
}

@visibleForTesting
WindowPlacement placeWindow(
  WindowProps props, {
  required List<WindowDisplay> displays,
  required WindowDisplay primary,
  required Offset cursor,
  double hiddenBorder = 0,
  bool limitByLargest = false,
}) {
  final left = props.left;
  final top = props.top;
  final saved = left == null || top == null
      ? null
      : Offset(left, top) * props.scaleFactor;

  double titleBarShare(WindowDisplay display) {
    if (saved == null) return 0;
    final area = display.workArea;
    final edge = hiddenBorder * display.scale;
    final titleBar = saved & Size(props.width, kHeaderHeight) * display.scale;
    if (titleBar.top < area.top - edge ||
        titleBar.bottom > area.bottom + edge) {
      return 0;
    }
    final visible =
        math.min(titleBar.right, area.right) -
        math.max(titleBar.left, area.left);
    return math.max(0, visible / titleBar.width);
  }

  final kept = displays.map(titleBarShare).sum >= 0.5 ? saved : null;
  final display = kept == null
      ? displays.firstWhere(
          (display) => display.bounds.contains(cursor),
          orElse: () => primary,
        )
      : maxBy(displays, titleBarShare) ?? primary;
  Size visibleSize(WindowDisplay display) =>
      display.workArea.size / display.scale;
  final largest = limitByLargest
      ? maxBy(displays.map(visibleSize), (size) => size.width * size.height)
      : null;
  final visible = largest ?? visibleSize(display);
  final limited = _limitSize(
    props,
    visible: visible,
    room: Size(visible.width + hiddenBorder * 2, visible.height + hiddenBorder),
  );

  final area = display.workArea;
  final edge = hiddenBorder * display.scale;
  final size = limited.size * display.scale;
  final target = kept ?? area.center - size.center(Offset.zero);
  double fit(double value, double start, double end) =>
      value.clamp(start, math.max(start, end));
  return (
    position: Offset(
      kept != null && limited.size.width >= props.width
          ? target.dx
          : fit(target.dx, area.left - edge, area.right + edge - size.width),
      kept != null && limited.size.height >= props.height
          ? target.dy
          : fit(target.dy, area.top, area.bottom + edge - size.height),
    ),
    size: limited.size,
    isCut: limited.isCut,
  );
}

class Window {
  Size? _cutSize;

  Future<void> init() async {
    final props = globalState.config.windowProps;
    if (system.isWindows && !appPath.isPortable) {
      protocol.register('clash');
      protocol.register('clashmeta');
      protocol.register('flclash');
      protocol.register('bettbox');
    }
    await windowManager.ensureInitialized();
    if (system.isMacOS && !globalState.config.appSetting.keepDockIcon) {
      try {
        await windowExtManager.setDockIconVisible(false);
      } catch (e) {
        commonPrint.warn('Apply dock icon failed: $e', module: 'System');
      }
    }
    final placement = await _resolvePlacement(props);
    final position = placement.position;
    _cutSize = placement.isCut ? placement.size : null;
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    await windowManager.setAlwaysOnTop(props.isPinned);
    if (position != null) {
      await windowManager.setPosition(
        position / windowManager.getDevicePixelRatio(),
      );
    }
    await windowManager.waitUntilReadyToShow(
      WindowOptions(size: placement.size, minimumSize: _minimumSize),
      () async {
        await windowManager.setPreventClose(true);
      },
    );
  }

  Future<WindowPlacement> _resolvePlacement(WindowProps props) async {
    try {
      final primary = _toWindowDisplay(
        await screenRetriever.getPrimaryDisplay(),
      );
      if (system.isMacOS) {
        return _limitSize(
          props,
          visible: primary.workArea.size / primary.scale,
        );
      }
      final displays = await screenRetriever.getAllDisplays();
      final cursor = await screenRetriever.getCursorScreenPoint();
      return placeWindow(
        props,
        displays: displays.map(_toWindowDisplay).toList(),
        primary: primary,
        cursor: cursor * windowManager.getDevicePixelRatio(),
        hiddenBorder: system.isWindows ? _windowsHiddenBorder : 0,
        limitByLargest: system.isLinux,
      );
    } catch (e) {
      commonPrint.warn('Resolve window placement failed: $e', module: 'System');
      return _limitSize(props);
    }
  }

  bool isStillCut(Size size) {
    final cut = _cutSize;
    if (cut != null &&
        (size.width - cut.width).abs() <= 1 &&
        (size.height - cut.height).abs() <= 1) {
      return true;
    }
    _cutSize = null;
    return false;
  }

  void updateMacOSBrightness(Brightness brightness) {}

  Future<void> show() async {
    globalState.handleForeground();
    render?.resume();
    if (await isMinimized) {
      await windowManager.restore();
    }
    await windowManager.show();
    await windowManager.focus();
    if (!system.isMacOS) {
      await windowManager.setSkipTaskbar(false);
    }
    await _syncDockIcon(true);
    await globalState.resumeForegroundUpdates();
    await globalState.appController.syncWakelockIfNeeded();
  }

  Future<void> _syncDockIcon(bool visible) async {
    if (!system.isMacOS || globalState.config.appSetting.keepDockIcon) return;
    try {
      await windowExtManager.setDockIconVisible(visible);
    } catch (e) {
      commonPrint.warn('Sync dock icon failed: $e', module: 'System');
    }
  }

  Future<bool> get isVisible async {
    return await windowManager.isVisible();
  }

  Future<bool> get isMinimized async {
    return await windowManager.isMinimized();
  }

  Future<void> close() async {
    try {
      await trayManager.destroy();
      commonPrint.debug('Tray destroyed', module: 'System');
    } catch (e) {
      commonPrint.warn('Destroy tray failed: $e', module: 'System');
    }

    exit(0);
  }

  Future<void> hide() async {
    await windowManager.hide();
    if (!system.isMacOS) {
      await windowManager.setSkipTaskbar(true);
    }
    await _syncDockIcon(false);
    await globalState.handleBackground();
  }
}

final window = system.isDesktop ? Window() : null;
