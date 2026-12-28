import 'dart:io';
import 'dart:math' as math;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_ext/window_ext.dart';
import 'package:window_manager/window_manager.dart';

class WindowDisplayInfo {
  final Offset visiblePosition;
  final Size visibleSize;
  final double scaleFactor;

  const WindowDisplayInfo({
    required this.visiblePosition,
    required this.visibleSize,
    required this.scaleFactor,
  });

  double get normalizedScaleFactor =>
      scaleFactor.isFinite && scaleFactor > 0 ? scaleFactor : 1.0;

  Rect get physicalWorkBounds {
    final sf = normalizedScaleFactor;
    return Rect.fromLTWH(
      visiblePosition.dx * sf,
      visiblePosition.dy * sf,
      visibleSize.width * sf,
      visibleSize.height * sf,
    );
  }
}

class ResolvedWindowPlacement {
  final Size size;
  final double targetScaleFactor;
  final Offset? physicalPosition;

  const ResolvedWindowPlacement({
    required this.size,
    required this.targetScaleFactor,
    this.physicalPosition,
  });
}

double _normalizeDpr(double value) => value.isFinite && value > 0 ? value : 1.0;

ResolvedWindowPlacement resolveWindowPlacement({
  required WindowProps props,
  required Size minimumSize,
  required List<WindowDisplayInfo> displays,
  WindowDisplayInfo? primaryDisplay,
}) {
  final savedDpr = _normalizeDpr(props.scaleFactor);
  final rawWidth = props.width.isFinite && props.width > 0
      ? props.width
      : defaultWindowProps.width;
  final rawHeight = props.height.isFinite && props.height > 0
      ? props.height
      : defaultWindowProps.height;

  final left = props.left;
  final top = props.top;
  final hasSavedPosition =
      left != null && top != null && left.isFinite && top.isFinite;

  WindowDisplayInfo? targetDisplay;
  var matchedSavedPosition = false;

  if (hasSavedPosition && displays.isNotEmpty) {
    final savedPhysRect = Rect.fromLTWH(
      left * savedDpr,
      top * savedDpr,
      rawWidth * savedDpr,
      rawHeight * savedDpr,
    );
    var bestArea = 0.0;
    for (final display in displays) {
      final intersection = savedPhysRect.intersect(display.physicalWorkBounds);
      if (intersection.width <= 0 || intersection.height <= 0) {
        continue;
      }
      final area = intersection.width * intersection.height;
      if (area > bestArea) {
        bestArea = area;
        targetDisplay = display;
        matchedSavedPosition = true;
      }
    }
  }

  targetDisplay ??=
      primaryDisplay ?? (displays.isNotEmpty ? displays.first : null);

  var clampedWidth = math.max(rawWidth, minimumSize.width);
  var clampedHeight = math.max(rawHeight, minimumSize.height);
  if (targetDisplay != null) {
    final maxW = targetDisplay.visibleSize.width;
    final maxH = targetDisplay.visibleSize.height;
    if (maxW.isFinite && maxW > 0) {
      clampedWidth = clampedWidth.clamp(
        math.min(minimumSize.width, maxW),
        maxW,
      );
    }
    if (maxH.isFinite && maxH > 0) {
      clampedHeight = clampedHeight.clamp(
        math.min(minimumSize.height, maxH),
        maxH,
      );
    }
  }

  final targetScaleFactor = targetDisplay?.normalizedScaleFactor ?? savedDpr;
  Offset? physicalPosition;
  if (matchedSavedPosition && targetDisplay != null && hasSavedPosition) {
    final work = targetDisplay.physicalWorkBounds;
    final clampedPhysW = clampedWidth * targetScaleFactor;
    final clampedPhysH = clampedHeight * targetScaleFactor;
    final maxLeft = math.max(work.left, work.right - clampedPhysW);
    final maxTop = math.max(work.top, work.bottom - clampedPhysH);
    physicalPosition = Offset(
      (left * savedDpr).clamp(work.left, maxLeft),
      (top * savedDpr).clamp(work.top, maxTop),
    );
  }

  return ResolvedWindowPlacement(
    size: Size(clampedWidth, clampedHeight),
    targetScaleFactor: targetScaleFactor,
    physicalPosition: physicalPosition,
  );
}

Size compensateSizeForDpr(
  Size logicalSize, {
  required double targetDpr,
  required double currentDpr,
}) {
  if (!targetDpr.isFinite ||
      !currentDpr.isFinite ||
      targetDpr <= 0 ||
      currentDpr <= 0 ||
      (targetDpr - currentDpr).abs() < 0.001) {
    return logicalSize;
  }
  final ratio = targetDpr / currentDpr;
  return Size(logicalSize.width * ratio, logicalSize.height * ratio);
}

WindowDisplayInfo? _toDisplayInfo(Display display) {
  final pos = display.visiblePosition;
  if (pos == null) return null;
  return WindowDisplayInfo(
    visiblePosition: pos,
    visibleSize: display.visibleSize ?? display.size,
    scaleFactor: (display.scaleFactor ?? 1.0).toDouble(),
  );
}

class Window {
  static const minimumSize = Size(372, 492);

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
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    await windowManager.setAlwaysOnTop(props.isPinned);

    WindowOptions windowOptions;
    if (system.isMacOS) {
      windowOptions = WindowOptions(
        size: Size(props.width, math.max(props.height, minimumSize.height)),
        minimumSize: minimumSize,
      );
    } else {
      final displayInfos = <WindowDisplayInfo>[];
      WindowDisplayInfo? primaryInfo;
      try {
        final displays = await screenRetriever.getAllDisplays();
        for (final display in displays) {
          final info = _toDisplayInfo(display);
          if (info != null) {
            displayInfos.add(info);
          }
        }
        primaryInfo = _toDisplayInfo(await screenRetriever.getPrimaryDisplay());
      } catch (_) {}

      final placement = resolveWindowPlacement(
        props: props,
        minimumSize: minimumSize,
        displays: displayInfos,
        primaryDisplay: primaryInfo,
      );
      final initialDpr = _normalizeDpr(windowManager.getDevicePixelRatio());
      final physicalPosition = placement.physicalPosition;
      if (physicalPosition != null) {
        await windowManager.setPosition(
          Offset(
            physicalPosition.dx / initialDpr,
            physicalPosition.dy / initialDpr,
          ),
        );
      }
      final postMoveDpr = _normalizeDpr(windowManager.getDevicePixelRatio());
      final effectiveSize = system.isWindows
          ? compensateSizeForDpr(
              placement.size,
              targetDpr: placement.targetScaleFactor,
              currentDpr: postMoveDpr,
            )
          : placement.size;
      windowOptions = WindowOptions(
        size: effectiveSize,
        minimumSize: minimumSize,
        center: physicalPosition == null,
      );
      await windowManager.waitUntilReadyToShow(windowOptions, () async {
        await windowManager.setPreventClose(true);
        if (system.isWindows && physicalPosition != null) {
          final afterDpr = _normalizeDpr(windowManager.getDevicePixelRatio());
          if ((afterDpr - initialDpr).abs() > 0.001) {
            await windowManager.setPosition(
              Offset(
                physicalPosition.dx / afterDpr,
                physicalPosition.dy / afterDpr,
              ),
            );
            await windowManager.setMinimumSize(minimumSize);
          }
        }
      });
      return;
    }

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.setPreventClose(true);
    });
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
