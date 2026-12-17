import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/state.dart';
import 'package:flutter/scheduler.dart';

class Render {
  static Render? _instance;
  bool _isPaused = false;
  final _dispatcher = SchedulerBinding.instance.platformDispatcher;
  FrameCallback? _beginFrame;
  VoidCallback? _drawFrame;

  Render._internal();

  factory Render() {
    _instance ??= Render._internal();
    return _instance!;
  }

  void pause() {
    throttler.call(
      FunctionTag.renderPause,
      _pause,
      duration: const Duration(seconds: 5),
    );
  }

  void resume() {
    throttler.cancel(FunctionTag.renderPause);
    _resume();
  }

  Future<void> _pause() async {
    if (!system.isDesktop || _isPaused || !globalState.backgroundMode.value) {
      return;
    }
    final isVisible = await window?.isVisible ?? true;
    final isMinimized = await window?.isMinimized ?? false;
    if (_isPaused ||
        !globalState.backgroundMode.value ||
        (isVisible && !isMinimized)) {
      return;
    }
    _isPaused = true;
    _beginFrame = _dispatcher.onBeginFrame;
    _drawFrame = _dispatcher.onDrawFrame;
    _dispatcher.onBeginFrame = null;
    _dispatcher.onDrawFrame = null;
  }

  void _resume() {
    if (!_isPaused) return;
    _isPaused = false;
    _dispatcher.onBeginFrame = _beginFrame;
    _dispatcher.onDrawFrame = _drawFrame;
    _dispatcher.scheduleFrame();
  }
}

final Render? render = system.isDesktop ? Render() : null;
