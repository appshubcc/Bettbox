import 'dart:collection';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef OnSelected = void Function(int index);

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final Map<int, FocusNode> _navFocusNodes = {};
  int _currentNavIndex = 0;

  /// 手机端底部导航栏专用的稳定 BackdropKey。
  ///
  /// 底栏的 `BackdropFilter.grouped` 以「最近 BackdropGroup 的 backdropKey」共享同一次
  /// backdrop 捕获。此前底栏与 body 卡片共用 `WallpaperBackdrop` 的那个 key：切页时
  /// body 卡片 filter 整批增删/重建会让这一次共享捕获在当帧失效，底栏就闪一帧
  /// 「白底/清晰」（与 AppBar 同一根因）。给底栏一个 **State 生命周期内恒定** 的
  /// 独立 key 后，底栏的捕获只由它自己决定，不再受页面切换影响。
  final BackdropKey _navBarBackdropKey = BackdropKey();

  /// 手机端 tab 页的有界 LRU 缓存（最近访问的页面，容量见 [_recentPagesCapacity]）。
  ///
  /// 之前 `keep:false` 让离屏页立即销毁，切回去要整套 rebuild+layout 重页 → 卡顿。
  /// 这里只保留「当前 + 最近 3 个」共 4 页常驻（keepAlive），常见 4 个主 tab 来回
  /// 切换时命中缓存、无需重建；冷页仍按需构建；内存上限 4 页（不是全 tab 常驻）。
  static const int _recentPagesCapacity = 4;
  final LinkedHashSet<PageLabel> _recentPages = LinkedHashSet<PageLabel>();

  /// 把当前显示的 tab（经 `shownPageLabelOf` 归一化到导航项）记为最近使用。
  void _touchRecentPage() {
    final items = ref.read(currentNavigationItemsStateProvider).value;
    final label = shownPageLabelOf(ref.read(currentPageLabelProvider), items);
    if (_recentPages.isNotEmpty && _recentPages.last == label) return;
    _recentPages
      ..remove(label)
      ..add(label);
    while (_recentPages.length > _recentPagesCapacity) {
      _recentPages.remove(_recentPages.first);
    }
  }

  FocusNode _getNavFocusNode(int index) {
    return _navFocusNodes.putIfAbsent(index, () => FocusNode());
  }

  void _requestNavFocus(int index) {
    if (!globalState.isAndroidTV) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _getNavFocusNode(index).requestFocus();
      }
    });
  }

  bool get isNavFocused => _navFocusNodes.values.any((node) => node.hasFocus);

  void focusNav() {
    if (!globalState.isAndroidTV || !mounted) return;
    _getNavFocusNode(_currentNavIndex).requestFocus();
  }

  @override
  void initState() {
    super.initState();
    if (globalState.isAndroidTV) {
      _requestNavFocus(0);
    }
    // 初始化 LRU：先把当前页记入；之后每次切页更新「当前 + 最近 3 个」。
    _touchRecentPage();
    ref.listenManual(currentPageLabelProvider, (prev, next) {
      if (prev == next) return;
      setState(_touchRecentPage);
    });
  }

  @override
  void dispose() {
    for (final node in _navFocusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HomeBackScope(
      onTvBack: () {
        final currentPage = globalState.appState.pageLabel;
        final isNav = isNavFocused;

        if (isNav) {
          if (currentPage == PageLabel.dashboard) {
            return false;
          }
          globalState.appController.toPage(PageLabel.dashboard);
          return true;
        }

        focusNav();
        return true;
      },
      child: Consumer(
        builder: (context, ref, child) {
          final (isMobile, navigationItems, currentIndex) = ref.watch(
            navigationStateProvider.select(
              (state) => (
                state.viewMode == ViewMode.mobile,
                state.navigationItems,
                state.currentIndex,
              ),
            ),
          );
          final bottomNavigationBar = globalState.isAndroidTV
              ? _buildTVBottomNavBar(
                  context,
                  navigationItems: navigationItems,
                  currentIndex: currentIndex,
                )
              : GoogleBottomNavBar(
                  navigationItems: navigationItems,
                  selectedIndex: currentIndex,
                  onTabChange: (index) {
                    globalState.appController.toPage(
                      navigationItems[index].label,
                    );
                  },
                  onTabReselect: (index) {
                    globalState.appController.reselectPage(
                      navigationItems[index].label,
                    );
                  },
                );
          final tab =
              wallpaperTabs[navigationItems
                  .elementAtOrNull(currentIndex)
                  ?.label];
          final isTabShown = ref.watch(
            themeSettingProvider.select(
              (state) =>
                  tab == null || !state.wallpaper.hiddenPages.contains(tab),
            ),
          );
          if (child == null) {
            return const SizedBox();
          }
          Widget bodyWidget = child;
          if (isMobile && globalState.isAndroidTV) {
            bodyWidget = Column(
              children: [
                Expanded(
                  child: RepaintBoundary(
                    child: MediaQuery.removePadding(
                      removeBottom: true,
                      removeLeft: true,
                      removeRight: true,
                      context: context,
                      child: child,
                    ),
                  ),
                ),
                RepaintBoundary(
                  child: MediaQuery.removePadding(
                    removeTop: true,
                    removeLeft: true,
                    removeRight: true,
                    context: context,
                    child: bottomNavigationBar,
                  ),
                ),
              ],
            );
          } else if (isMobile) {
            final pageContent = MediaQuery.removePadding(
              removeTop: false,
              removeBottom: false,
              removeLeft: true,
              removeRight: true,
              context: context,
              child: FloatingBottomBarScope(child: child),
            );
            final navBar = MediaQuery.removePadding(
              removeTop: true,
              removeBottom: false,
              removeLeft: true,
              removeRight: true,
              context: context,
              child: bottomNavigationBar,
            );
            bodyWidget = WallpaperBackdrop(
              child: Stack(
                children: [
                  // 卡片自绘模糊需每帧按卡片当前位置重算：此处不能再包 RepaintBoundary，
                  // 否则滚动/切换时卡片图层被缓存平移，模糊贴图会“冻结”不跟随背景。
                  Positioned.fill(child: pageContent),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    // 底栏用**独立且稳定**的 BackdropGroup（key = _navBarBackdropKey）：
                    // 切页时 body 卡片 filter 的增删不再打断底栏的 backdrop 捕获，
                    // 底栏上沿不再闪「白底/清晰」，模糊保持稳定。
                    child: BackdropGroup(
                      backdropKey: _navBarBackdropKey,
                      child: RepaintBoundary(
                        child: WallpaperGate(
                          isEnabled: isTabShown,
                          child: navBar,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return Material(
            color: isMobile
                ? context.colorScheme.pageColor
                : Colors.transparent,
            child: bodyWidget,
          );
        },
        child: Consumer(
          builder: (_, ref, _) {
            final navigationItems = ref
                .watch(currentNavigationItemsStateProvider)
                .value;
            final isMobile = ref.watch(isMobileViewProvider);
            return _HomePageView(
              navigationItems: navigationItems,
              pageBuilder: (_, index) {
                final navigationItem = navigationItems[index];
                return _NavigationPage(
                  key: ValueKey(navigationItem.label),
                  item: navigationItem,
                  isMobile: isMobile,
                  // 手机端：有界 LRU 缓存（当前 + 最近 3 个，共 4 页常驻），
                  // 常见主 tab 来回切换命中缓存不重建 → 顺滑；冷页仍按需构建；
                  // 内存上限 4 页（不是全 tab 常驻）。
                  // 桌面端 / Android TV 维持原有 keep 语义（navigationItem.keep）。
                  // 注意 isMobileViewProvider 在 AndroidTV 上也返回 true，
                  // 所以这里额外排除 isAndroidTV，避免 TV 被误判成手机。
                  keep: (isMobile && !globalState.isAndroidTV)
                      ? _recentPages.contains(navigationItem.label)
                      : navigationItem.keep,
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildTVBottomNavBar(
    BuildContext context, {
    required List<NavigationItem> navigationItems,
    required int currentIndex,
  }) {
    if (_currentNavIndex != currentIndex) {
      _currentNavIndex = currentIndex;
      _requestNavFocus(currentIndex);
    }

    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer,
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            color: Colors.black.withValues(alpha: 0.15),
          ),
        ],
      ),
      child: SafeArea(
        child: Focus(
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent) return KeyEventResult.ignored;
            if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
              return KeyEventResult.handled;
            }
            if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
              final focusedIndex = navigationItems.indexWhere(
                (item) =>
                    _navFocusNodes[navigationItems.indexOf(item)]?.hasFocus ==
                    true,
              );
              if (focusedIndex > 0) {
                _getNavFocusNode(focusedIndex - 1).requestFocus();
                return KeyEventResult.handled;
              } else if (focusedIndex == 0) {
                return KeyEventResult.handled;
              }
            }
            if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
              final focusedIndex = navigationItems.indexWhere(
                (item) =>
                    _navFocusNodes[navigationItems.indexOf(item)]?.hasFocus ==
                    true,
              );
              if (focusedIndex >= 0 &&
                  focusedIndex < navigationItems.length - 1) {
                _getNavFocusNode(focusedIndex + 1).requestFocus();
                return KeyEventResult.handled;
              } else if (focusedIndex == navigationItems.length - 1) {
                return KeyEventResult.handled;
              }
            }
            return KeyEventResult.ignored;
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: navigationItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isSelected = index == currentIndex;
              final focusNode = _getNavFocusNode(index);
              return FocusTraversalOrder(
                order: NumericFocusOrder(index.toDouble()),
                child: AnimatedBuilder(
                  animation: focusNode,
                  builder: (context, child) {
                    final isFocused = focusNode.hasFocus;
                    return InkWell(
                      focusNode: focusNode,
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        if (isSelected) {
                          globalState.appController.reselectPage(item.label);
                          return;
                        }
                        globalState.appController.toPage(item.label);
                      },
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 120),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 36,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? context.colorScheme.primary.withValues(
                                  alpha:
                                      context.colorScheme.brightness ==
                                          Brightness.light
                                      ? 0.20
                                      : 0.26,
                                )
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: isFocused
                              ? Border.all(
                                  color: context.colorScheme.primary,
                                  width: 2,
                                )
                              : Border.all(color: Colors.transparent, width: 2),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconTheme(
                              data: IconThemeData(
                                color: isSelected
                                    ? context.colorScheme.primary
                                    : context.colorScheme.onSurfaceVariant,
                                size: 24,
                              ),
                              child:
                                  context.resolveIconWidget(item.icon) ??
                                  item.icon,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.label.localizedName,
                              style: TextStyle(
                                color: isSelected
                                    ? context.colorScheme.onSecondaryContainer
                                    : context.colorScheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavigationPage extends ConsumerStatefulWidget {
  final NavigationItem item;
  final bool isMobile;
  final bool keep;

  const _NavigationPage({
    super.key,
    required this.item,
    required this.isMobile,
    required this.keep,
  });

  @override
  ConsumerState<_NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends ConsumerState<_NavigationPage>
    with WidgetsBindingObserver {
  Widget? _view;
  bool _released = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget _buildView(BuildContext context) {
    final view = widget.item.builder(context);
    if (!isWallpaperSupported) return view;
    return WallpaperPanel(page: wallpaperTabs[widget.item.label], child: view);
  }

  @override
  void didHaveMemoryPressure() {
    final isActive =
        ref.read(navigationStateProvider).pageLabel == widget.item.label;
    if (isActive || _released) return;
    setState(() => _released = true);
  }

  @override
  Widget build(BuildContext context) {
    final view = _view ??= _buildView(context);
    final isActive = ref.watch(
      navigationStateProvider.select(
        (state) => state.pageLabel == widget.item.label,
      ),
    );
    if (isActive) _released = false;
    return PageActivityScope(
      isActive: isActive,
      child: TickerMode(
        enabled: isActive,
        child: ExcludeFocus(
          excluding: !isActive,
          child: KeepScope(
            key: ValueKey(widget.item.label),
            keep: widget.keep && !_released,
            child: widget.isMobile
                ? view
                : Navigator(
                    key: ValueKey('${widget.item.label.name}_navigator'),
                    pages: [MaterialPage(child: view)],
                    onDidRemovePage: (_) {},
                  ),
          ),
        ),
      ),
    );
  }
}

class _HomePageView extends ConsumerStatefulWidget {
  final IndexedWidgetBuilder pageBuilder;
  final List<NavigationItem> navigationItems;

  const _HomePageView({
    required this.pageBuilder,
    required this.navigationItems,
  });

  @override
  ConsumerState createState() => _HomePageViewState();
}

class _HomePageViewState extends ConsumerState<_HomePageView> {
  late PageController _pageController;
  late final ProviderSubscription<PageLabel> _pageLabelSubscription;
  List<int>? _order;
  int _slide = 0;

  /// 卡片模糊是否实际生效（等价于页内 `WallpaperScope.cardBlurSigmaOf(context) > 0`）。
  ///
  /// 每个 tab 页的 `WallpaperScope` 在 `WallpaperPanel` 内部（即本组件之下），
  /// 因此这里用同一套条件自行推导：存在壁纸（opacity 非 null 且非全不透明）且
  /// 卡片模糊强度 > 0。
  ///
  /// 为 true 时页面**不套** `SlideSnapshot`：滑动快照会把尚未就绪的
  /// `BackdropFilter.grouped` 结果缓存成一张静态图（快照场景里没有可捕获的
  /// 背景），于是整段动画期间都是「先清晰/空白、动画结束才变模糊」，缩短动画
  /// 时长只能把闪的时间缩短而已。直接渲染页面内容即可保证首帧就模糊。
  bool get _isCardBlurActive {
    if (!isWallpaperSupported) return false;
    final opacity = ref.watch(
      wallpaperProvider.select((state) => state?.opacity),
    );
    if (opacity == null || opacity == 1) return false;
    return ref.watch(
          themeSettingProvider.select((state) => state.wallpaper.cardBlurValue),
        ) >
        0;
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _pageIndex, keepPage: false);
    _pageLabelSubscription = ref.listenManual(currentPageLabelProvider, (
      prev,
      next,
    ) {
      if (prev == next) return;
      final transition = _toPage(next);
      if (next != PageLabel.dashboard || system.isDesktop) return;
      transition.whenComplete(() {
        if (!mounted ||
            ref.read(currentPageLabelProvider) != PageLabel.dashboard) {
          return;
        }
        dashboardRefreshManager.triggerImmediateTick();
        globalState.appController.updateTraffic();
      });
    });
  }

  @override
  void didUpdateWidget(covariant _HomePageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(
      [for (final item in oldWidget.navigationItems) item.label],
      [for (final item in widget.navigationItems) item.label],
    )) {
      _order = null;
      _toPage(ref.read(currentPageLabelProvider), false);
    }
  }

  int get _pageIndex => _indexOf(globalState.appState.pageLabel);

  int _indexOf(PageLabel pageLabel) {
    final label = shownPageLabelOf(pageLabel, widget.navigationItems);
    return widget.navigationItems.indexWhere((item) => item.label == label);
  }

  Future<void> _toPage(PageLabel pageLabel, [bool animate = true]) async {
    FrameProbe.mark('tab:${pageLabel.name}');
    final index = _indexOf(pageLabel);
    if (index == -1) return;
    if (!globalState.isAndroidTV) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    if (!_pageController.hasClients) return;
    final slide = ++_slide;
    final page = _pageController.page?.round() ?? index;
    final current = _order?[page] ?? page;
    if (_order != null) {
      setState(() => _order = null);
      _pageController.jumpToPage(current);
    }
    if (!animate ||
        !ref.read(isMobileViewProvider) ||
        !ref.read(appSettingProvider).enableNavBarHapticFeedback ||
        context.reduceMotion) {
      _pageController.jumpToPage(index);
      return;
    }
    if ((index - current).abs() > 1) {
      // 长距离跳页：先把「当前页」换到相邻位置，jump 过去并等一帧。
      // 配合 PageView 的 allowImplicitScrolling（cacheExtent = 1 屏），目标页
      // 会落在缓存区里完成 build+layout（缓存区内的子页不参与绘制），再动画
      // 过去时目标页已是「热」的 → 首帧就有正确的模糊，不会再闪。
      final adjacent = index > current ? index - 1 : index + 1;
      setState(() {
        _order = List.generate(widget.navigationItems.length, (item) => item)
          ..[adjacent] = current
          ..[current] = adjacent;
      });
      _pageController.jumpToPage(adjacent);
      // 等待这一帧的 build+layout 完成（Offstage 级预热：不绘制）。
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || slide != _slide) return;
    }
    await _pageController.animateToPage(
      index,
      duration: kTabScrollDuration,
      curve: Curves.easeOut,
    );
    if (mounted && slide == _slide && _order != null) {
      setState(() => _order = null);
    }
  }

  @override
  void dispose() {
    _pageLabelSubscription.close();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = _pageIndex < 0 ? 0 : _pageIndex;
    if (!_pageController.hasClients && _pageController.initialPage != index) {
      _order = null;
      _pageController.dispose();
      _pageController = PageController(initialPage: index, keepPage: false);
    }
    // 卡片模糊生效时不套 SlideSnapshot（快照层会缓存尚未就绪的 backdrop 模糊，
    // 造成切页「先清晰后模糊」）；0% / 无壁纸时保持原行为。
    final isCardBlurActive = _isCardBlurActive;
    return PageView.builder(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      scrollBehavior: ScrollConfiguration.of(context)
          .copyWith(scrollbars: false),
      itemCount: widget.navigationItems.length,
      // 预构建相邻页（cacheExtent = 1 屏）：相邻 tab 提前 build+layout，
      // BackdropFilter 层在切页前就挂好，切过去首帧即模糊（长距离跳页的
      // 目标页也在 _toPage 里借这个缓存区预热一帧）。
      allowImplicitScrolling: true,
      findChildIndexCallback: (key) {
        if (key is! ValueKey<PageLabel>) return null;
        final index = widget.navigationItems.indexWhere(
          (item) => item.label == key.value,
        );
        return index == -1 ? null : _order?.indexOf(index) ?? index;
      },
      itemBuilder: (context, index) {
        final page = widget.pageBuilder(context, _order?[index] ?? index);
        if (isCardBlurActive) return page;
        return SlideSnapshot(
          key: page.key,
          controller: _pageController,
          position: index,
          child: page,
        );
      },
    );
  }
}

class HomeBackScope extends ConsumerWidget {
  final Widget child;
  final bool Function()? onTvBack;

  const HomeBackScope({super.key, required this.child, this.onTvBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (system.isAndroid) {
      final backBlock = ref.watch(backBlockProvider);
      final currentPage = ref.watch(currentPageLabelProvider);
      final rootPageLabels = ref.watch(
        currentNavigationItemsStateProvider.select(
          (state) => state.value.map((item) => item.label).toSet(),
        ),
      );
      final morePageLabels = ref.watch(
        moreToolsSelectorStateProvider.select(
          (state) => state.navigationItems.map((item) => item.label).toSet(),
        ),
      );
      final isCurrentRootPage = rootPageLabels.contains(currentPage);

      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || backBlock) return;
          if (!routeIdleObserver.isSettled) {
            commonPrint.debug('Back ignored during transition');
            return;
          }
          final navigatorState = globalState.navigatorKey.currentState;

          if (globalState.isAndroidTV) {
            final tvBack = onTvBack;
            if (tvBack != null && tvBack()) return;
          }

          if (!isCurrentRootPage) {
            globalState.appController.toPage(
              morePageLabels.contains(currentPage)
                  ? PageLabel.tools
                  : PageLabel.dashboard,
            );
            return;
          }
          if (navigatorState != null && navigatorState.canPop()) {
            navigatorState.pop();
            return;
          }
          await globalState.appController.handleBackOrExit();
        },
        child: child,
      );
    }
    return child;
  }
}
