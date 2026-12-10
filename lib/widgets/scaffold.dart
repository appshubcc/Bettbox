import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';

import 'dart:async';

import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/app.dart';
import 'package:bett_box/providers/config.dart';
import 'package:bett_box/widgets/fade_box.dart';
import 'package:bett_box/widgets/pop_scope.dart';
import 'package:bett_box/widgets/wallpaper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'action_group.dart';
import 'chip.dart';
import 'text.dart';
import 'tv_text_field.dart';

typedef OnKeywordsUpdateCallback = void Function(List<String> keywords);

typedef AppBarSearchStateBuilder = AppBarSearchState? Function(
  AppBarSearchState? state,
);

class CommonScaffold extends StatefulWidget {
  final AppBar? appBar;
  final Widget body;
  final Color? backgroundColor;
  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget>? actions;
  final bool? centerTitle;
  final Widget? floatingActionButton;
  final AppBarEditState? editState;
  final AppBarSearchState? searchState;
  final OnKeywordsUpdateCallback? onKeywordsUpdate;
  final bool scrollEdgeFade;
  final VoidCallback? onAppBarDoubleTap;

  const CommonScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.backgroundColor,
    this.leading,
    this.title,
    this.titleWidget,
    this.actions,
    this.centerTitle,
    this.editState,
    this.searchState,
    this.floatingActionButton,
    this.onKeywordsUpdate,
    this.scrollEdgeFade = true,
    this.onAppBarDoubleTap,
  });

  @override
  State<CommonScaffold> createState() => CommonScaffoldState();
}

class CommonScaffoldState extends State<CommonScaffold> {
  late final ValueNotifier<AppBarState> _appBarState;
  final ValueNotifier<Widget?> _floatingActionButton = ValueNotifier(null);
  final ValueNotifier<List<String>> _keywordsNotifier = ValueNotifier([]);
  final _textController = TextEditingController();
  final _searchFocusNode = FocusNode();

  /// AppBar 按钮组专用的稳定 BackdropKey。
  ///
  /// 背景模糊的 `BackdropFilter.grouped` 以「最近的 `BackdropGroup` 的 backdropKey」
  /// 共享同一次 backdrop 捕获。若与 body 里卡片共用同一个 key，body 内任何 filter
  /// 图的增删（例如流量统计页切周期时 `_result = null` → 卡片整批消失/重建）都会
  /// 让这一次共享捕获在那一帧失效 → AppBar 按钮先露半透底「白块/清晰」一帧再模糊。
  ///
  /// 这里给 AppBar 一个**生命周期内不变**的独立 BackdropKey：它的捕获只取决于
  /// AppBar 自己的按钮（切周期时这些按钮完全不变），因此不受 body 抖动影响，
  /// 首帧即模糊。
  final BackdropKey _appBarBackdropKey = BackdropKey();

  bool get _isSearch {
    return _appBarState.value.searchState?.query != null;
  }

  // ── AppBar 记忆化（避免 body setState 连带重建 AppBar 的模糊图层）──────────
  // 页面 body setState（例如流量统计页切「今日/本周/月」）会让本 State 的 build
  // 重新执行，从而重新构建 AppBar。AppBar 内 `ActionGroup` 的
  // `ClipRSuperellipse + BackdropFilter.grouped` 图层一旦跟着重建，重建的那一帧
  // 拿不到（尚未捕获的）BackdropGroup 背景 → 按钮先「清晰/白块」一帧再模糊。
  //
  // 这里在「AppBar 输入值未变」时复用同一个 AppBar widget **实例**：
  // `Element.updateChild` 对同一个 Widget 实例走 identical 短路，整棵 AppBar 子树
  // （含 ActionGroup 的 BackdropFilter/裁剪图层）保持挂载、完全不重建，
  // 于是切周期时按钮的首帧就是正确模糊、不再闪。
  //
  // 只有「值稳定」的输入才命中缓存（tear-off / const / 相同实例）；任何新创建的
  // 闭包（`() => xxx`）都会被判为变化 → 照常重建，确保不会用到过期回调。
  PreferredSizeWidget? _cachedAppBar;
  ActionStyle? _cachedAppBarStyle;
  Widget? _cachedAppBarOverride;
  String? _cachedAppBarTitle;
  Widget? _cachedAppBarTitleWidget;
  bool? _cachedAppBarCenterTitle;
  Widget? _cachedAppBarLeading;
  VoidCallback? _cachedAppBarDoubleTap;
  List<Widget>? _cachedAppBarActions;

  static bool _sameAction(Widget a, Widget b) {
    if (identical(a, b)) return true;
    if (a.runtimeType != b.runtimeType || a.key != b.key) return false;
    if (a is IconButton && b is IconButton) {
      // onPressed 若是同一对象的方法 tear-off 则 `==` 为真；build 里新建的闭包为假
      // → 判为变化、照常重建（宁多重建成，也不用过期回调）。
      return a.onPressed == b.onPressed &&
          identical(a.icon, b.icon) &&
          a.tooltip == b.tooltip &&
          a.isSelected == b.isSelected &&
          a.iconSize == b.iconSize &&
          identical(a.style, b.style);
    }
    return false;
  }

  static bool _sameActions(List<Widget>? a, List<Widget>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_sameAction(a[i], b[i])) return false;
    }
    return true;
  }

  bool _appBarUnchanged(ActionStyle actionStyle) =>
      _cachedAppBar != null &&
      _cachedAppBarStyle == actionStyle &&
      identical(_cachedAppBarOverride, widget.appBar) &&
      _cachedAppBarTitle == widget.title &&
      identical(_cachedAppBarTitleWidget, widget.titleWidget) &&
      _cachedAppBarCenterTitle == widget.centerTitle &&
      identical(_cachedAppBarLeading, widget.leading) &&
      identical(_cachedAppBarDoubleTap, widget.onAppBarDoubleTap) &&
      _sameActions(_cachedAppBarActions, widget.actions);

  bool get _isEdit {
    final editState = _appBarState.value.editState;
    if (editState == null) {
      return false;
    }
    return editState.editCount > 0;
  }

  @override
  void initState() {
    super.initState();
    _appBarState = ValueNotifier(
      AppBarState(editState: widget.editState, searchState: widget.searchState),
    );
  }

  Future<void> _updateSearchState(AppBarSearchStateBuilder builder) async {
    _appBarState.value = _appBarState.value.copyWith(
      searchState: builder(_appBarState.value.searchState),
    );
  }

  set floatingActionButton(Widget? floatingActionButton) {
    if (_floatingActionButton.value != floatingActionButton) {
      _floatingActionButton.value = floatingActionButton;
    }
  }

  Widget _buildSearchingAppBarTheme(Widget child) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    return Theme(
      data: theme.copyWith(
        appBarTheme: theme.appBarTheme.copyWith(
          backgroundColor: Colors.transparent,
          iconTheme: theme.primaryIconTheme.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          titleTextStyle: theme.textTheme.titleLarge,
          toolbarTextStyle: theme.textTheme.bodyMedium,
        ),
        inputDecorationTheme: InputDecorationTheme(
          hintStyle: theme.inputDecorationTheme.hintStyle,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
        ),
      ),
      child: child,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 主题 / 语言 / MediaQuery 等 inherited 依赖变化时，AppBar 的样式与文案可能
    // 失效 → 丢弃记忆化结果，强制按新依赖重建一次。
    _cachedAppBar = null;
  }

  @override
  void didUpdateWidget(CommonScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.editState != widget.editState) {
      _appBarState.value = _appBarState.value.copyWith(
        editState: widget.editState,
      );
    }
    if (oldWidget.searchState != widget.searchState) {
      _textController.clear();
      _appBarState.value = _appBarState.value.copyWith(
        searchState: widget.searchState,
      );
    }
  }

  void _handleClearInput() {
    _textController.text = '';
    if (_appBarState.value.searchState != null) {
      _appBarState.value.searchState!.onSearch('');
    }
  }

  void _handleClear() {
    if (_textController.text.isNotEmpty) {
      _handleClearInput();
      return;
    }
    _searchFocusNode.unfocus();
    _updateSearchState((state) => state?.copyWith(query: null));
  }

  void _handleExitSearching() {
    _searchFocusNode.unfocus();
    _handleClearInput();
    _updateSearchState((state) => state?.copyWith(query: null));
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _appBarState.dispose();
    _textController.dispose();
    _floatingActionButton.dispose();
    _keywordsNotifier.dispose();
    super.dispose();
  }

  void addKeyword(String keyword) {
    final isContains = _keywordsNotifier.value.contains(keyword);
    if (isContains) return;
    final keywords = List<String>.from(_keywordsNotifier.value)..add(keyword);
    _keywordsNotifier.value = keywords;
  }

  void _deleteKeyword(String keyword) {
    final isContains = _keywordsNotifier.value.contains(keyword);
    if (!isContains) return;
    final keywords = List<String>.from(_keywordsNotifier.value)
      ..remove(keyword);
    _keywordsNotifier.value = keywords;
  }

  Widget? _buildLeading() {
    if (_isEdit) {
      return IconButton(
        onPressed: _appBarState.value.editState?.onExit,
        icon: Icon(context.resolveIcon(Icons.close)),
        tooltip: appLocalizations.cancel,
      );
    }
    if (_isSearch) {
      return IconButton(
        onPressed: _handleExitSearching,
        icon: Icon(context.resolveIcon(Icons.arrow_back)),
        tooltip: appLocalizations.back,
      );
    }
    return widget.leading;
  }

  Widget _buildTitle(AppBarSearchState? startState) {
    return _isSearch
        ? TvTextField(
            focusNode: _searchFocusNode,
            builder: (tv) => TextField(
              focusNode: tv.focusNode,
              readOnly: tv.readOnly,
              showCursor: tv.showCursor,
              controller: _textController,
              style: context.textTheme.titleLarge,
              onChanged: (value) {
                if (startState != null) {
                  startState.onSearch(value);
                }
              },
              decoration: InputDecoration(hintText: appLocalizations.search),
            ),
          )
        : !_isEdit && widget.titleWidget != null
        ? widget.titleWidget!
        : EmojiText(
            !_isEdit
                ? widget.title!
                : appLocalizations.selectedCountTitle(
                    '${_appBarState.value.editState?.editCount ?? 0}',
                  ),
          );
  }

  List<Widget> _buildActions(
    bool hasSearch,
    List<Widget> actions,
    ActionStyle style,
  ) {
    return genStyledActions(
      context,
      _buildActionItems(hasSearch, actions),
      style,
    );
  }

  List<Widget> _buildActionItems(bool hasSearch, List<Widget> actions) {
    if (_isSearch) {
      return [
        IconButton(
          onPressed: _handleClear,
          icon: Icon(context.resolveIcon(Icons.close)),
          tooltip: appLocalizations.clear,
        ),
      ];
    }
    return [
      if (hasSearch)
        IconButton(
          onPressed: () {
            _updateSearchState((state) => state?.copyWith(query: ''));
            unawaited(_searchFocusNode.requestFocusWhenIdle());
          },
          icon: Icon(context.resolveIcon(Icons.search)),
          tooltip: appLocalizations.search,
        ),
      ...actions,
    ];
  }

  Widget _buildAppBarWrap(Widget child) {
    final appBar = _isSearch ? _buildSearchingAppBarTheme(child) : child;
    if (_isEdit || _isSearch) {
      return SystemBackBlock(
        child: CommonPopScope(
          onPop: () {
            if (_isEdit || _isSearch) {
              _handleExitSearching();
              _appBarState.value.editState?.onExit();
              return false;
            }
            return true;
          },
          child: appBar,
        ),
      );
    }
    return appBar;
  }

  Widget _buildLoading() {
    return Consumer(
      builder: (_, ref, _) {
        final loading = ref.watch(loadingProvider);
        final isMobileView = ref.watch(isMobileViewProvider);
        return loading && isMobileView
            ? const LinearProgressIndicator()
            : Container();
      },
    );
  }

  PreferredSizeWidget _buildAppBar(ActionStyle actionStyle) {
    // 输入值未变 → 复用同一个 AppBar 实例（见上方记忆化说明）：Scaffold 侧的
    // `updateChild` 会因 identical 而短路，AppBar 子树（含按钮模糊图层）不重建。
    if (_appBarUnchanged(actionStyle)) return _cachedAppBar!;
    final appBar = PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      // AppBar 按钮组的模糊走**独立且稳定**的 BackdropGroup（key 见 _appBarBackdropKey）：
      // 这样 AppBar 的 backdrop 捕获只由它自己的按钮决定，不会因 body setState 时
      // 卡片 filter 的增删（共享 key 时会让当帧捕获失效）而闪一帧「清晰/白块」。
      child: BackdropGroup(
        backdropKey: _appBarBackdropKey,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            widget.appBar ??
                ValueListenableBuilder<AppBarState>(
                  valueListenable: _appBarState,
                  builder: (_, state, _) {
                    return _buildAppBarWrap(
                      AppBar(
                        centerTitle: widget.centerTitle ?? false,
                        titleTextStyle: _isSearch
                            ? null
                            : pageTitleStyle(context),
                        leading: genStyledLeading(
                          context,
                          _buildLeading(),
                          actionStyle,
                        ),
                        flexibleSpace: widget.onAppBarDoubleTap != null
                            ? GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onDoubleTap: widget.onAppBarDoubleTap,
                              )
                            : null,
                        title: _buildTitle(state.searchState),
                        actions: _buildActions(
                          state.searchState != null,
                          state.actions.isNotEmpty
                              ? state.actions
                              : widget.actions ?? [],
                          actionStyle,
                        ),
                      ),
                    );
                  },
                ),
            _buildLoading(),
          ],
        ),
      ),
    );
    _cachedAppBar = appBar;
    _cachedAppBarStyle = actionStyle;
    _cachedAppBarOverride = widget.appBar;
    _cachedAppBarTitle = widget.title;
    _cachedAppBarTitleWidget = widget.titleWidget;
    _cachedAppBarCenterTitle = widget.centerTitle;
    _cachedAppBarLeading = widget.leading;
    _cachedAppBarDoubleTap = widget.onAppBarDoubleTap;
    _cachedAppBarActions = widget.actions;
    return appBar;
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.appBar != null ||
          widget.title != null ||
          widget.titleWidget != null,
    );
    final body = SafeArea(
      top: false,
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ValueListenableBuilder(
            valueListenable: _keywordsNotifier,
            builder: (_, keywords, _) {
              if (widget.onKeywordsUpdate != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  widget.onKeywordsUpdate!(keywords);
                });
              }
              if (keywords.isEmpty) {
                return SizedBox();
              }
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Wrap(
                  runSpacing: 8,
                  spacing: 8,
                  children: [
                    for (final keyword in keywords)
                      CommonChip(
                        label: keyword,
                        type: ChipType.delete,
                        onPressed: () {
                          _deleteKeyword(keyword);
                        },
                      ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: widget.scrollEdgeFade
                ? _ScrollEdgeFade(
                    backgroundColor: widget.backgroundColor,
                    child: widget.body,
                  )
                : widget.body,
          ),
        ],
      ),
    );
    return DesktopBackShortcutWrapper(
      child: Consumer(
        builder: (context, ref, _) {
          final isSolid =
              ref.watch(isMobileViewProvider) &&
              WallpaperScope.opacityOf(context) == null;
          final actionStyle = ref.watch(
            themeSettingProvider.select((state) => state.actionStyle),
          );
          return Scaffold(
            appBar: _buildAppBar(actionStyle),
            body: body,
            resizeToAvoidBottomInset: true,
            backgroundColor:
                widget.backgroundColor ??
                (isSolid ? context.colorScheme.pageColor : Colors.transparent),
            floatingActionButton:
                widget.floatingActionButton ??
                ValueListenableBuilder<Widget?>(
                  valueListenable: _floatingActionButton,
                  builder: (_, value, _) {
                    return IntrinsicWidth(
                      child: IntrinsicHeight(
                        child: FadeScaleBox(child: value ?? const SizedBox()),
                      ),
                    );
                  },
                ),
          );
        },
      ),
    );
  }
}

class _ScrollEdgeFade extends ConsumerStatefulWidget {
  final Color? backgroundColor;
  final Widget child;

  const _ScrollEdgeFade({required this.backgroundColor, required this.child});

  @override
  ConsumerState<_ScrollEdgeFade> createState() => _ScrollEdgeFadeState();
}

class _ScrollEdgeFadeState extends ConsumerState<_ScrollEdgeFade> {
  static const _extent = 24.0;
  static final _stops = [for (var i = 0; i <= 8; i++) i / 8];
  static final _alphas = [
    for (final stop in _stops) (1 - stop) * (1 - stop) * (1 + stop),
  ];
  bool _scrolledUnder = false;
  double _rise = 0;

  double? get _bodyHeight {
    final box = context.findRenderObject();
    return box is RenderBox ? box.constraints.maxHeight : null;
  }

  bool _handleScroll(ScrollMetrics metrics, int depth, BuildContext? source) {
    if (depth != 0 || metrics.axis != Axis.vertical) return false;
    final viewport = source?.findRenderObject();
    final box = context.findRenderObject();
    if (viewport is! RenderBox || box is! RenderBox) return false;
    final top = viewport.localToGlobal(Offset.zero, ancestor: box).dy;
    final rise = (top + ScrollEdgeRise.extent).abs() < 1
        ? ScrollEdgeRise.extent
        : 0.0;
    final scrolledUnder = (top + rise).abs() < 1 && metrics.extentBefore > 0;
    if (scrolledUnder == _scrolledUnder && (!scrolledUnder || rise == _rise)) {
      return false;
    }
    void apply() {
      if (!mounted) return;
      setState(() {
        _scrolledUnder = scrolledUnder;
        if (scrolledUnder) _rise = rise;
      });
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.backgroundColor ??
        (ref.watch(isMobileViewProvider) &&
                WallpaperScope.opacityOf(context) == null
            ? context.colorScheme.pageColor
            : null);
    final opaque = color != null && color.a == 1;
    // 卡片模糊走 BackdropFilter.grouped 实时背景捕获；顶边渐隐用的是 ShaderMaskLayer
    // （saveLayer），会阻断 grouped 捕获壁纸，故卡片模糊开启时禁用该 mask，保持模糊正确。
    final blurActive = WallpaperScope.cardBlurSigmaOf(context) > 0;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) => _handleScroll(
        notification.metrics,
        notification.depth,
        notification.context,
      ),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) => _handleScroll(
          notification.metrics,
          notification.depth,
          notification.context,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _scrolledUnder ? 1 : 0),
          duration: const Duration(milliseconds: 200),
          child: _ScrollEdgeScope(state: this, child: widget.child),
          builder: (_, value, child) {
            return Stack(
              fit: StackFit.passthrough,
              clipBehavior: Clip.none,
              children: [
                _EdgeMask(
                  extent: _extent,
                  rise: _rise,
                  strength: (opaque || blurActive) ? 0 : value,
                  stops: _stops,
                  alphas: _alphas,
                  child: child,
                ),
                if (opaque && value > 0)
                  Positioned(
                    top: -_rise,
                    left: 0,
                    right: 0,
                    height: _extent,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: _stops,
                            colors: [
                              for (final alpha in _alphas)
                                color.withValues(alpha: alpha * value),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ScrollEdgeScope extends InheritedWidget {
  final _ScrollEdgeFadeState state;

  const _ScrollEdgeScope({required this.state, required super.child});

  @override
  bool updateShouldNotify(_ScrollEdgeScope oldWidget) => false;
}

class ScrollEdgeSource extends StatelessWidget {
  final Widget child;

  const ScrollEdgeSource({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final state = context
        .getInheritedWidgetOfExactType<_ScrollEdgeScope>()
        ?.state;
    if (state == null) return child;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) => state._handleScroll(
        notification.metrics,
        notification.depth,
        notification.context,
      ),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) => state._handleScroll(
          notification.metrics,
          notification.depth,
          notification.context,
        ),
        child: child,
      ),
    );
  }
}

class ScrollEdgeRise extends StatefulWidget {
  static const extent = 8.0;

  final Widget Function(BuildContext context, double rise) builder;

  const ScrollEdgeRise({super.key, required this.builder});

  @override
  State<ScrollEdgeRise> createState() => _ScrollEdgeRiseState();
}

class _ScrollEdgeRiseState extends State<ScrollEdgeRise> {
  Widget? _child;
  double? _rise;

  @override
  void didUpdateWidget(ScrollEdgeRise oldWidget) {
    super.didUpdateWidget(oldWidget);
    _child = null;
  }

  Widget _childOf(double rise) {
    final child = _child;
    if (child != null && rise == _rise) return child;
    _rise = rise;
    return _child = Builder(
      builder: (context) => widget.builder(context, rise),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context
        .dependOnInheritedWidgetOfExactType<_ScrollEdgeScope>()
        ?.state;
    if (state == null) return widget.builder(context, 0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final bodyHeight = state._bodyHeight;
        final risen =
            height.isFinite && bodyHeight != null && height >= bodyHeight;
        const extent = ScrollEdgeRise.extent;
        return OverflowBox(
          alignment: Alignment.bottomCenter,
          minHeight: risen ? height + extent : null,
          maxHeight: risen ? height + extent : null,
          fit: risen ? OverflowBoxFit.max : OverflowBoxFit.deferToChild,
          child: _childOf(risen ? extent : 0),
        );
      },
    );
  }
}

class _EdgeMask extends SingleChildRenderObjectWidget {
  final double extent;
  final double rise;
  final double strength;
  final List<double> stops;
  final List<double> alphas;

  const _EdgeMask({
    required this.extent,
    required this.rise,
    required this.strength,
    required this.stops,
    required this.alphas,
    super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderEdgeMask(extent, rise, strength, stops, alphas);
  }

  @override
  void updateRenderObject(BuildContext context, _RenderEdgeMask renderObject) {
    renderObject
      ..rise = rise
      ..strength = strength;
  }
}

class _RenderEdgeMask extends RenderProxyBox {
  final double extent;
  final List<double> stops;
  final List<double> alphas;
  double _rise;
  double _strength;

  _RenderEdgeMask(
    this.extent,
    this._rise,
    this._strength,
    this.stops,
    this.alphas,
  );

  set rise(double value) {
    if (value == _rise) return;
    _rise = value;
    markNeedsPaint();
  }

  set strength(double value) {
    if (value == _strength) return;
    final needed = alwaysNeedsCompositing;
    _strength = value;
    if (needed != alwaysNeedsCompositing) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _strength > 0;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || _strength == 0 || size.height < extent) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final rect = Rect.fromLTRB(0, -_rise, size.width, size.height);
    final mask = (layer as ShaderMaskLayer?) ?? ShaderMaskLayer();
    layer = mask
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [for (final stop in stops) stop * extent / rect.height],
        colors: [
          for (final alpha in alphas)
            Colors.black.withValues(alpha: 1 - alpha * _strength),
        ],
      ).createShader(Offset.zero & rect.size)
      ..maskRect = rect.shift(offset)
      ..blendMode = BlendMode.dstIn;
    context.pushLayer(mask, super.paint, offset);
  }
}

Widget _resolveAction(BuildContext context, Widget action) {
  final enabled = AppIconScope.of(context);
  if (action is IconButton) {
    final icon = action.icon;
    final selectedIcon = action.selectedIcon;
    final resolvedIcon = resolveIconWidget(icon, enabled: enabled);
    if (!identical(icon, resolvedIcon) && resolvedIcon != null) {
      return IconButton(
        key: action.key,
        iconSize: action.iconSize,
        visualDensity: action.visualDensity,
        padding: action.padding,
        alignment: action.alignment,
        splashRadius: action.splashRadius,
        color: action.color,
        focusColor: action.focusColor,
        hoverColor: action.hoverColor,
        highlightColor: action.highlightColor,
        splashColor: action.splashColor,
        disabledColor: action.disabledColor,
        onPressed: action.onPressed,
        mouseCursor: action.mouseCursor,
        focusNode: action.focusNode,
        autofocus: action.autofocus,
        tooltip: action.tooltip,
        enableFeedback: action.enableFeedback,
        constraints: action.constraints,
        style: action.style,
        isSelected: action.isSelected,
        selectedIcon: selectedIcon == null
            ? null
            : resolveIconWidget(selectedIcon, enabled: enabled),
        icon: resolvedIcon,
      );
    }
  }
  return resolveIconWidget(action, enabled: enabled) ?? action;
}

List<Widget> genActions(
  BuildContext context,
  List<Widget> actions, {
  double? space,
}) {
  return <Widget>[
    ...actions
        .map((action) => _resolveAction(context, action))
        .separated(SizedBox(width: space ?? 4)),
    const SizedBox(width: 8),
  ];
}

List<Widget> genStyledActions(
  BuildContext context,
  List<Widget> actions,
  ActionStyle style,
) {
  if (style == ActionStyle.plain) return genActions(context, actions);
  return groupActions([
    for (final action in actions) _resolveAction(context, action),
  ], style);
}

TextStyle? pageTitleStyle(BuildContext context) =>
    context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w500);

Widget? genStyledLeading(
  BuildContext context,
  Widget? leading,
  ActionStyle style,
) {
  if (style == ActionStyle.plain) return leading;
  if (leading != null) return circleAction(leading);
  final route = ModalRoute.of(context);
  if (!(route?.impliesAppBarDismissal ?? false)) return null;
  return circleAction(
    route is PageRoute && route.fullscreenDialog
        ? const CloseButton()
        : const BackButton(),
  );
}

class DesktopBackShortcutWrapper extends StatelessWidget {
  final Widget child;

  const DesktopBackShortcutWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!system.isDesktop) return child;
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        if (!system.isMacOS)
          const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): () {
            Navigator.maybePop(context);
          },
        if (system.isMacOS)
          const SingleActivator(
            LogicalKeyboardKey.bracketLeft,
            meta: true,
          ): () {
            Navigator.maybePop(context);
          },
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}
