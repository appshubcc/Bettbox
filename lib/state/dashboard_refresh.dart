import 'dart:async';

import 'package:bett_box/enum/enum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/state.dart';

class DashboardRefreshManager {
  Timer? _timer;
  bool _isRunning = false;
  int _counter = 0;
  int _tickToken = 0;

  final tick1s = ValueNotifier<int>(0);
  final tick2s = ValueNotifier<int>(0);
  final tick5s = ValueNotifier<int>(0);
  final dashboardSettled = ValueNotifier<int>(0);
  var _dashboardTransitioning = false;
  var _dashboardSlideAnimated = false;

  bool get isRunning => _isRunning;

  bool get isDashboardTransitioning => _dashboardTransitioning;

  bool get lastDashboardSlideAnimated => _dashboardSlideAnimated;

  void beginDashboardEnter({required bool animated}) {
    _dashboardTransitioning = true;
    _dashboardSlideAnimated = animated;
  }

  void cancelDashboardEnter() {
    _dashboardTransitioning = false;
  }

  void markDashboardSettled() {
    _dashboardTransitioning = false;
    dashboardSettled.value++;
  }

  Future<bool> isActive() => _isActive();

  Future<bool> _isActive() async {
    if (system.isDesktop) {
      return !globalState.backgroundMode.value;
    }

    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    if (lifecycleState != null &&
        lifecycleState != AppLifecycleState.resumed &&
        lifecycleState != AppLifecycleState.inactive) {
      return false;
    }

    if (globalState.appState.pageLabel != PageLabel.dashboard) {
      return false;
    }

    return true;
  }

  void triggerImmediateTick() {
    _tryTick(_tickToken);
  }

  Future<void> _tryTick(int token) async {
    if (!await _isActive()) {
      return;
    }
    if (token != _tickToken) return;
    _counter++;
    tick1s.value++;
    if (_counter % 2 == 0) {
      tick2s.value++;
    }
    if (_counter % 5 == 0) {
      tick5s.value++;
    }
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _tryTick(_tickToken);
    });
  }

  void stop() {
    if (!_isRunning) return;
    _tickToken++;
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
  }
}

final dashboardRefreshManager = DashboardRefreshManager();
