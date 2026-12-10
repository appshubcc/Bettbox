import 'dart:async';
import 'dart:math' as math;

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/svg.dart';

import 'speed_test.dart';

class MediaUnlockPage extends ConsumerStatefulWidget with WallpaperToolsTarget {
  final SheetType type;

  const MediaUnlockPage({super.key, this.type = SheetType.page});

  @override
  ConsumerState<MediaUnlockPage> createState() => _MediaUnlockPageState();
}

class _MediaUnlockPageState extends ConsumerState<MediaUnlockPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  List<MediaCategory?> _categories = const [];
  int _tabIndex = 0;
  bool _isStart = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isChinese = Localizations.localeOf(context).languageCode == 'zh';
    final categories = <MediaCategory?>[
      null,
      ...MediaCategory.values.where(
        (c) => isChinese || c != MediaCategory.china,
      ),
    ];
    if (listEquals(categories, _categories)) return;
    final previous = _categories.isEmpty ? null : _categories[_tabIndex];
    final hadController = _categories.isNotEmpty;
    if (hadController) {
      _tabController.removeListener(_onTabChanged);
      _tabController.dispose();
    }
    _categories = categories;
    _tabIndex = math.max(categories.indexOf(previous), 0);
    _tabController = TabController(
      length: categories.length,
      initialIndex: _tabIndex,
      vsync: this,
    )..addListener(_onTabChanged);
  }

  void _onTabChanged() {
    final index = _tabController.index;
    if (index == _tabIndex || !mounted) return;
    setState(() => _tabIndex = index);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    mediaUnlockState.cancelUnattended();
    super.dispose();
  }

  Future<void> _openBatch(MediaPlatform platform) async {
    final groups = ref.read(currentGroupsStateProvider).value;
    final target = await showBatchOutboundPicker(groups: groups);
    if (target == null || !mounted) return;
    final nodes = collectBatchNodes(groups, target);
    unawaited(
      showSheet<void>(
        context: context,
        props: const SheetProps(maxWidth: 480),
        builder: (_, type) => _MediaBatchSheet(
          type: type,
          title: appLocalizations.mediaBatchTest,
          subject:
              '${platform.defaultName} · ${switch (target.scope) {
                OutboundBatchScope.all => appLocalizations.mediaBatchAll,
                _ => target.name,
              }}',
          targets: [for (final node in nodes) (node, platform)],
          icon: _buildPlatformIcon(platform, size: 22),
        ),
      ),
    );
  }

  String _getCategoryLabel(MediaCategory? category) {
    if (category == null) return appLocalizations.categoryAll;
    return switch (category) {
      MediaCategory.ai => appLocalizations.categoryAi,
      MediaCategory.streaming => appLocalizations.categoryStreaming,
      MediaCategory.china => appLocalizations.categoryChina,
      MediaCategory.social => appLocalizations.categorySocial,
      MediaCategory.developer => appLocalizations.categoryDeveloper,
      MediaCategory.gaming => appLocalizations.categoryGaming,
      MediaCategory.crypto => appLocalizations.categoryCrypto,
    };
  }

  Widget _buildCategoryTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: GroupTabBar(
        controller: _tabController,
        labels: [for (final c in _categories) _getCategoryLabel(c)],
      ),
    );
  }

  String _getStatusText(MediaUnlockStatus status, [MediaPlatform? platform]) =>
      mediaStatusText(status, platform);

  Widget _buildPlatformIcon(
    MediaPlatform platform, {
    MediaUnlockStatus? status,
    double size = 20,
  }) => mediaPlatformIcon(context, platform, status: status, size: size);

  void _showPinnedSettingsDialog() {
    final isChinese = Localizations.localeOf(context).languageCode == 'zh';
    final categories = isChinese
        ? MediaCategory.values
        : MediaCategory.values.where((c) => c != MediaCategory.china).toList();
    showExtend(
      context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          title: appLocalizations.mediaUnlockDisplaySettings,
          actions: [
            IconButton(
              icon: const AppIcon(Icons.settings_outlined),
              tooltip: appLocalizations.mediaUnlockMiscSettings,
              onPressed: _showMiscSettingsDialog,
            ),
          ],
          body: _PinnedSettingsView(
            categories: categories,
            labelBuilder: _getCategoryLabel,
            iconBuilder: (platform) => _buildPlatformIcon(platform, size: 18),
          ),
        );
      },
    );
  }

  void _showMiscSettingsDialog() {
    globalState.showAdaptiveSheet<void>(
      child: CommonDialog(
        title: appLocalizations.mediaUnlockMiscSettings,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(
          width: 320.ap,
          child: Consumer(
            builder: (context, ref, _) {
              final setting = ref.watch(appSettingProvider);
              void updateSetting(
                AppSettingProps Function(AppSettingProps) updater,
              ) {
                final latest = ref.read(appSettingProvider);
                ref.read(appSettingProvider.notifier).value = updater(latest);
                globalState.appController.savePreferencesDebounce();
              }

              final divider = Divider(
                height: 1,
                thickness: 1,
                color: context.colorScheme.outlineVariant.withValues(
                  alpha: context.colorScheme.brightness == Brightness.light
                      ? 0.6
                      : 0.45,
                ),
                indent: 16,
                endIndent: 16,
              );

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListItem.switchItem(
                    title: Text(
                      appLocalizations.mediaUnlockMoreStreamingPlatforms,
                    ),
                    delegate: SwitchDelegate(
                      value: setting.mediaUnlockMoreStreamingPlatforms,
                      onChanged: (value) {
                        updateSetting(
                          (s) => s.copyWith(
                            mediaUnlockMoreStreamingPlatforms: value,
                          ),
                        );
                      },
                    ),
                  ),
                  divider,
                  ListItem.switchItem(
                    title: Text(appLocalizations.mediaUnlockExtraDetails),
                    delegate: SwitchDelegate(
                      value: setting.mediaUnlockExtraDetails,
                      onChanged: (value) {
                        updateSetting(
                          (s) => s.copyWith(mediaUnlockExtraDetails: value),
                        );
                      },
                    ),
                  ),
                  divider,
                  ListItem.switchItem(
                    title: Text(
                      appLocalizations.mediaUnlockRefreshOnNodeChange,
                    ),
                    delegate: SwitchDelegate(
                      value: setting.mediaUnlockRefreshOnNodeChange,
                      onChanged: (value) {
                        updateSetting(
                          (s) =>
                              s.copyWith(mediaUnlockRefreshOnNodeChange: value),
                        );
                      },
                    ),
                  ),
                  divider,
                  ListItem.switchItem(
                    title: Text(appLocalizations.mediaUnlockColorfulIcons),
                    delegate: SwitchDelegate(
                      value: setting.mediaUnlockColorfulIcons,
                      onChanged: (value) {
                        updateSetting(
                          (s) => s.copyWith(mediaUnlockColorfulIcons: value),
                        );
                      },
                    ),
                  ),
                  divider,
                  ListItem.switchItem(
                    title: Text(appLocalizations.mediaUnlockRefreshByCategory),
                    delegate: SwitchDelegate(
                      value: setting.mediaUnlockRefreshByCategory,
                      onChanged: (value) {
                        updateSetting(
                          (s) =>
                              s.copyWith(mediaUnlockRefreshByCategory: value),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    int unlocked,
    int blocked,
    int other, {
    bool isStreaming = false,
  }) {
    final isLight = context.colorScheme.brightness == Brightness.light;
    final dividerColor = context.colorScheme.outlineVariant.withValues(
      alpha: isLight ? 0.45 : 0.25,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: CardSurface(
        radius: 20,
        // 保持迁移前的汇总卡底色（light: surfaceContainerLowest / dark:
        // surfaceContainerHigh），0%/无壁纸时与旧实现等价；边框由 [CardSurface]
        // 提供（无壁纸下仍保留 outlineVariant 细边框，壁纸下为统一高光边框）。
        color: isLight
            ? context.colorScheme.surfaceContainerLowest
            : context.colorScheme.surfaceContainerHigh,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem(
              isStreaming
                  ? appLocalizations.mediaUnlocked
                  : appLocalizations.unlocked,
              '$unlocked',
              mediaUnlockGreen,
            ),
            Container(height: 24, width: 1, color: dividerColor),
            _buildSummaryItem(
              appLocalizations.notUnlocked,
              '$blocked',
              context.colorScheme.error,
            ),
            Container(height: 24, width: 1, color: dividerColor),
            _buildSummaryItem(
              appLocalizations.other,
              '$other',
              mediaUnlockOrange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildPlatformRow(
    MediaPlatform platform,
    MediaUnlockResult? result, {
    bool isItemTesting = false,
    required bool showExtraDetails,
  }) {
    final isLight = context.colorScheme.brightness == Brightness.light;
    final isTesting =
        isItemTesting || result?.status == MediaUnlockStatus.testing;
    final status =
        result?.status ??
        (isTesting ? MediaUnlockStatus.testing : MediaUnlockStatus.unknown);
    final color = isTesting
        ? context.colorScheme.primary
        : status.statusColor(context.colorScheme);
    final statusText = isTesting
        ? appLocalizations.testing
        : _getStatusText(status, platform);
    final rawRegion = result?.region;
    final region = rawRegion != null && rawRegion.isNotEmpty
        ? utils.normalizeRegion(rawRegion)
        : null;
    final regionDisplay = region != null && region.isNotEmpty
        ? (region.length == 2
              ? '${utils.countryCodeToEmoji(region)} $region'
              : region)
        : null;
    final latencyText = result?.latency != null ? '${result!.latency}ms' : null;
    final isBrandColor =
        status == MediaUnlockStatus.unknown ||
        status == MediaUnlockStatus.testing ||
        status == MediaUnlockStatus.unlocked ||
        status == MediaUnlockStatus.limited ||
        status == MediaUnlockStatus.flagged;
    final colo = result?.colo;
    final ip = result?.ip;
    final isWarp = result?.isWarp == true;
    final isChinaCategory = platform.category == MediaCategory.china;
    final showColo =
        !isChinaCategory &&
            (showExtraDetails || platform.pinColoBadge) &&
            colo != null &&
            colo.isNotEmpty
        ? colo
        : null;
    final showWarp = !isChinaCategory && showExtraDetails && isWarp;
    final showIp = showExtraDetails && ip != null && ip.isNotEmpty ? ip : null;

    // 统一使用 [CardSurface]（底色/圆角/壁纸边框/实时模糊），margin 由外层
    // Padding 承担，保证 clip/blur 恰好等于卡片矩形。
    //
    // texture 模式（[kUseBlurTextureDefault]）：逐行由 [CardSurface] 做纹理模糊
    // （enableBlur + useBlurTexture），[WallpaperBlurPatch] 以 radius 16 严格裁剪
    // 纹理到行卡自身 —— 行间沟槽/圆角外不再出现越界模糊（修复真机截图里
    // 「模糊超出卡片」的问题）。此模式下外层不再包 [CardBlurViewport]。
    //
    // 实时模糊回退模式（texture=false）仍保持 enableBlur:false：整页模糊由外层
    // [CardBlurViewport] 单个 filter 统一完成，避免逐行 filter 滚动时各自采样
    // backdrop 出现「模糊偏移/清晰带」，以及 N 行 N 次昂贵的捕获+模糊 pass。
    final card = CardSurface(
      radius: 16,
      // 保持迁移前的平台行底色；且平台行原本无边框，这里显式关闭，
      // 保证 0%/无壁纸时与旧实现等价（壁纸下也为无边框）。
      color: isLight
          ? context.colorScheme.surfaceContainerLowest
          : context.colorScheme.surfaceContainerHigh,
      border: false,
      enableBlur: kUseBlurTextureDefault,
      useBlurTexture: kUseBlurTextureDefault,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isBrandColor
                  ? (isLight
                        ? context.colorScheme.surfaceContainer
                        : context.colorScheme.surfaceContainerHighest)
                  : color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: _buildPlatformIcon(platform, status: status, size: 25),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  platform.defaultName,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (regionDisplay != null ||
                    latencyText != null ||
                    showColo != null ||
                    showWarp ||
                    showIp != null) ...[
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (regionDisplay != null)
                        EmojiText(
                          regionDisplay,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      if (showColo != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: context.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            showColo,
                            style: context.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: context.colorScheme.primary,
                            ),
                          ),
                        ),
                      if (showWarp)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: mediaUnlockOrange.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'WARP',
                            style: context.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: mediaUnlockOrange,
                            ),
                          ),
                        ),
                      if (showIp != null)
                        Text(
                          showIp,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.8),
                            fontSize: 11,
                          ),
                        ),
                      if (latencyText != null)
                        Text(
                          latencyText,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isTesting) ...[
                  RepaintBoundary(
                    child: SizedBox(
                      width: 10,
                      height: 10,
                      child: SpinKitRing(
                        color: color,
                        lineWidth: 1.2,
                        size: 10,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ] else ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  statusText,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (_isStart && !isChinaCategory)
            SizedBox(
              width: 32,
              height: 32,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: appLocalizations.mediaBatchTest,
                onPressed: () => _openBatch(platform),
                icon: AppIcon(
                  Icons.fact_check_outlined,
                  size: 17,
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          SizedBox(
            width: 32,
            height: 32,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: isTesting
                  ? null
                  : () {
                      mediaUnlockState.checkSingle(platform);
                    },
              icon: AppIcon(
                Icons.refresh_rounded,
                size: 18,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );

    // 行卡内已无 BackdropFilter，RepaintBoundary 只用于隔离单行重绘（状态/延迟
    // 变化时不必重绘整个列表），并作为滚动列表的稳定 ValueKey。
    // 背景模糊：texture 模式下由行卡自身 [CardSurface] 的纹理 patch 提供（逐行
    // 裁剪到 radius 16）；实时模糊回退模式下由列表外层的 CardBlurViewport 提供，
    // 与该边界无关。
    return RepaintBoundary(
      key: ValueKey(platform),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: card,
      ),
    );
  }

  List<Widget> _buildStatusSectionSlivers({
    required String title,
    required IconData icon,
    required Color color,
    required List<MediaPlatform> platforms,
    required MediaUnlockState state,
    required bool showExtraDetails,
  }) {
    if (platforms.isEmpty) return const [];
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 16, 6),
          child: Row(
            children: [
              AppIcon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                '$title (${platforms.length})',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
      SliverList.builder(
        itemCount: platforms.length,
        itemBuilder: (context, index) {
          final platform = platforms[index];
          return _buildPlatformRow(
            platform,
            state.results[platform],
            isItemTesting: state.testingPlatforms.contains(platform),
            showExtraDetails: showExtraDetails,
          );
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    _isStart = ref.watch(runTimeProvider.select((state) => state != null));
    final isChinese = Localizations.localeOf(context).languageCode == 'zh';
    final (showExtraDetails, refreshByCategory, showMoreStreaming) = ref.watch(
      appSettingProvider.select(
        (state) => (
          state.mediaUnlockExtraDetails,
          state.mediaUnlockRefreshByCategory,
          state.mediaUnlockMoreStreamingPlatforms,
        ),
      ),
    );

    return ValueListenableBuilder<MediaUnlockState>(
      valueListenable: mediaUnlockState.state,
      builder: (context, state, _) {
        final basePlatforms =
            (isChinese
                    ? MediaPlatform.values
                    : MediaPlatform.values.where(
                        (p) => p.category != MediaCategory.china,
                      ))
                .where(
                  (p) =>
                      showMoreStreaming || !moreStreamingPlatforms.contains(p),
                )
                .toList();

        List<MediaPlatform> platformsOf(MediaCategory? category) =>
            category == null
            ? basePlatforms
            : basePlatforms.where((p) => p.category == category).toList();

        final selectedCategory = _categories[_tabIndex];
        final displayedPlatforms = platformsOf(selectedCategory);
        final isCategoryLoading = refreshByCategory
            ? mediaUnlockState.isBatchChecking(displayedPlatforms)
            : mediaUnlockState.isBatchChecking();
        final (unlockedList, blockedList, otherList) = _splitByStatus(
          displayedPlatforms,
          state,
        );

        final tabBarView = TabBarView(
          controller: _tabController,
          children: [
            for (final category in _categories)
              _buildCategoryPage(
                category,
                platformsOf(category),
                state,
                showExtraDetails,
              ),
          ],
        );

        return AdaptiveSheetScaffold(
          type: widget.type,
          title: appLocalizations.mediaUnlock,
          actions: [
            IconButton(
              icon: const AppIcon(Icons.tune_rounded),
              tooltip: appLocalizations.mediaUnlockDisplaySettings,
              onPressed: _showPinnedSettingsDialog,
            ),
            IconButton(
              onPressed: isCategoryLoading
                  ? null
                  : () {
                      mediaUnlockState.checkAll(
                        force: true,
                        platforms: refreshByCategory
                            ? displayedPlatforms
                            : null,
                      );
                    },
              tooltip: appLocalizations.retry,
              icon: isCategoryLoading
                  ? RepaintBoundary(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: SyncedLoading(
                          size: 16,
                          child: SpinKitRing(
                            color: context.colorScheme.primary,
                            lineWidth: 1.5,
                            size: 16,
                          ),
                        ),
                      ),
                    )
                  : const AppIcon(Icons.sync),
            ),
          ],
          body: ScrollEdgeRise(
            builder: (_, rise) => Column(
              children: [
                SizedBox(height: rise),
                _buildSummaryCard(
                  unlockedList.length,
                  blockedList.length,
                  otherList.length,
                  isStreaming: selectedCategory == MediaCategory.streaming,
                ),
                _buildCategoryTabs(),
                // texture 模式（[kUseBlurTextureDefault]）：行卡逐行做纹理模糊
                // （见 _buildPlatformRow 的 enableBlur/useBlurTexture），外层不再包
                // [CardBlurViewport] —— 整块模糊层圆角 20 会覆盖行间沟槽、越出行卡
                // 圆角 16，产生「模糊超出卡片」的观感；直接铺 TabBarView 即可。
                //
                // 实时模糊回退模式：仍用整块 CardBlurViewport 单个静态 filter 统一
                // 模糊，分类页在其上横滑不会出现未模糊竖带；行卡自身不模糊
                // （enableBlur:false），行卡左右各缩进 16，模糊区同步内缩 16。
                Expanded(
                  child: kUseBlurTextureDefault
                      ? tabBarView
                      : CardBlurViewport(
                          radius: 20,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: tabBarView,
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  (List<MediaPlatform>, List<MediaPlatform>, List<MediaPlatform>)
  _splitByStatus(List<MediaPlatform> platforms, MediaUnlockState state) {
    final unlocked = <MediaPlatform>[];
    final blocked = <MediaPlatform>[];
    final other = <MediaPlatform>[];
    for (final p in platforms) {
      final status = state.results[p]?.status;
      if (status == MediaUnlockStatus.unlocked) {
        unlocked.add(p);
      } else if (status == MediaUnlockStatus.blocked ||
          status == MediaUnlockStatus.failed) {
        blocked.add(p);
      } else {
        other.add(p);
      }
    }
    return (unlocked, blocked, other);
  }

  Widget _buildCategoryPage(
    MediaCategory? category,
    List<MediaPlatform> platforms,
    MediaUnlockState state,
    bool showExtraDetails,
  ) {
    final (unlockedList, blockedList, otherList) = _splitByStatus(
      platforms,
      state,
    );
    // 分类页只负责滚动内容本身：背景模糊由外层包住整个 TabBarView 的
    // [CardBlurViewport] 统一提供（1 个静态 filter，切换分类无未模糊竖带）。
    return CustomScrollView(
      key: PageStorageKey(category),
      slivers: [
        ..._buildStatusSectionSlivers(
          title: category == MediaCategory.streaming
              ? appLocalizations.mediaUnlocked
              : appLocalizations.unlocked,
          icon: Icons.check_circle_outline_rounded,
          color: mediaUnlockGreen,
          platforms: unlockedList,
          state: state,
          showExtraDetails: showExtraDetails,
        ),
        ..._buildStatusSectionSlivers(
          title: appLocalizations.notUnlocked,
          icon: Icons.cancel_outlined,
          color: context.colorScheme.error,
          platforms: blockedList,
          state: state,
          showExtraDetails: showExtraDetails,
        ),
        ..._buildStatusSectionSlivers(
          title: appLocalizations.other,
          icon: Icons.help_outline_rounded,
          color: mediaUnlockOrange,
          platforms: otherList,
          state: state,
          showExtraDetails: showExtraDetails,
        ),
        SliverToBoxAdapter(
          child: SizedBox(height: globalState.isAndroidTV ? 48.0 : 24.0),
        ),
      ],
    );
  }
}

class _PinnedSettingsView extends ConsumerWidget with WallpaperToolsTarget {
  final List<MediaCategory> categories;
  final String Function(MediaCategory category) labelBuilder;
  final Widget Function(MediaPlatform platform) iconBuilder;

  const _PinnedSettingsView({
    required this.categories,
    required this.labelBuilder,
    required this.iconBuilder,
  });

  void _handleChanged(WidgetRef ref, MediaPlatform platform, bool checked) {
    final setting = ref.read(appSettingProvider);
    final pinned = List<MediaPlatform>.from(setting.pinnedMediaPlatforms);
    if (checked) {
      if (pinned.length >= 3) {
        globalState.showNotifier(appLocalizations.mediaUnlockSelectLimit);
        return;
      }
      pinned.add(platform);
    } else {
      if (pinned.length <= 1) return;
      pinned.remove(platform);
    }
    ref.read(appSettingProvider.notifier).value = setting.copyWith(
      pinnedMediaPlatforms: pinned,
    );
    globalState.appController.savePreferencesDebounce();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (pinned, showMore) = ref.watch(
      appSettingProvider.select(
        (state) => (
          state.pinnedMediaPlatforms,
          state.mediaUnlockMoreStreamingPlatforms,
        ),
      ),
    );
    final items = <Object>[
      for (final category in categories) ...[
        category,
        ...MediaPlatform.values.where(
          (p) =>
              p.category == category &&
              (showMore || !moreStreamingPlatforms.contains(p)),
        ),
      ],
    ];
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              appLocalizations.mediaUnlockPinnedSettingsDesc,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }
        final item = items[index - 1];
        if (item is MediaCategory) {
          return Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Text(
              labelBuilder(item),
              style: context.textTheme.labelMedium?.copyWith(
                color: context.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }
        final platform = item as MediaPlatform;
        return CheckboxListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          secondary: Container(
            width: 32,
            height: 32,
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: iconBuilder(platform),
          ),
          title: Text(
            platform.defaultName,
            style: context.textTheme.bodyMedium,
          ),
          value: pinned.contains(platform),
          onChanged: (checked) =>
              _handleChanged(ref, platform, checked == true),
        );
      },
    );
  }
}

const _batchConcurrency = 4;

class _MediaBatchItem {
  final String name;
  final MediaPlatform platform;
  final MediaUnlockResult? result;
  final bool testing;

  const _MediaBatchItem({
    required this.name,
    required this.platform,
    this.result,
    this.testing = false,
  });

  _MediaBatchItem reset() => _MediaBatchItem(name: name, platform: platform);
}

class _MediaBatchSheet extends ConsumerStatefulWidget {
  final SheetType type;
  final String title;
  final String subject;
  final List<(String, MediaPlatform)> targets;
  final Widget icon;
  final bool byPlatform;

  const _MediaBatchSheet({
    required this.type,
    required this.title,
    required this.subject,
    required this.targets,
    required this.icon,
    this.byPlatform = false,
  });

  @override
  ConsumerState<_MediaBatchSheet> createState() => _MediaBatchSheetState();
}

class _MediaBatchSheetState extends ConsumerState<_MediaBatchSheet> {
  List<_MediaBatchItem> _items = [];
  final Set<MediaUnlockChecker> _checkers = {};
  bool _running = false;
  bool _proxyHeld = false;
  int _serial = 0;

  @override
  void initState() {
    super.initState();
    _items = [
      for (final (name, platform) in widget.targets)
        _MediaBatchItem(name: name, platform: platform),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _stop();
    if (_proxyHeld) clashCore.stopToolProxy();
    super.dispose();
  }

  void _stop() {
    _serial++;
    for (final checker in _checkers) {
      checker.cancel();
    }
    _checkers.clear();
    if (mounted && _running) {
      setState(() {
        _running = false;
        _items = [
          for (final item in _items) item.testing ? item.reset() : item,
        ];
      });
    }
  }

  Future<void> _start() async {
    if (_running || _items.isEmpty) return;
    final serial = ++_serial;
    setState(() {
      _running = true;
      _items = [for (final item in _items) item.reset()];
    });
    final acquire = !_proxyHeld;
    _proxyHeld = true;
    final port = await clashCore.startToolProxy(acquire: acquire);
    if (!mounted || serial != _serial) return;
    if (port <= 0) {
      setState(() => _running = false);
      return;
    }
    final queue = List<int>.generate(_items.length, (index) => index);
    Future<void> worker() async {
      while (queue.isNotEmpty && serial == _serial && mounted) {
        final index = queue.removeAt(0);
        final item = _items[index];
        final name = item.name;
        _update(
          serial,
          index,
          _MediaBatchItem(name: name, platform: item.platform, testing: true),
        );
        final checker = MediaUnlockChecker(
          proxy: clashCore.toolProxyRoute(name, port),
        );
        _checkers.add(checker);
        MediaUnlockResult result;
        try {
          result = await checker.checkPlatform(item.platform);
        } catch (_) {
          result = MediaUnlockResult(
            platform: item.platform,
            status: MediaUnlockStatus.failed,
          );
        }
        _checkers.remove(checker);
        _update(
          serial,
          index,
          _MediaBatchItem(name: name, platform: item.platform, result: result),
        );
      }
    }

    await Future.wait(List.generate(_batchConcurrency, (_) => worker()));
    if (!mounted || serial != _serial) return;
    setState(() => _running = false);
  }

  void _update(int serial, int index, _MediaBatchItem item) {
    if (!mounted || serial != _serial) return;
    setState(() => _items = [..._items]..[index] = item);
  }

  int _rank(_MediaBatchItem item) => switch (item.result?.status) {
    MediaUnlockStatus.unlocked => 0,
    MediaUnlockStatus.limited || MediaUnlockStatus.flagged => 1,
    null when item.testing => 2,
    null => 3,
    MediaUnlockStatus.blocked => 4,
    _ => 5,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final done = _items.where((item) => item.result != null).length;
    final unlocked = _items
        .where((item) => item.result?.status == MediaUnlockStatus.unlocked)
        .length;
    final sorted = [..._items]
      ..sort((a, b) {
        final rank = _rank(a).compareTo(_rank(b));
        if (rank != 0) return rank;
        return (a.result?.latency ?? 1 << 30).compareTo(
          b.result?.latency ?? 1 << 30,
        );
      });
    return AdaptiveSheetScaffold(
      type: widget.type,
      title: widget.title,
      actions: [
        IconButton(
          tooltip: _running ? appLocalizations.stop : appLocalizations.retry,
          onPressed: _running ? _stop : _start,
          icon: AppIcon(_running ? Icons.stop_rounded : Icons.refresh_rounded),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(child: widget.icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EmojiText(
                        widget.subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        appLocalizations.mediaBatchSummary(
                          done,
                          _items.length,
                          unlocked,
                        ),
                        style: context.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_running)
            LinearProgressIndicator(
              minHeight: 2,
              value: _items.isEmpty ? null : done / _items.length,
            )
          else
            const SizedBox(height: 2),
          Expanded(
            child: _items.isEmpty
                ? Center(
                    child: Text(
                      appLocalizations.mediaBatchNoNodes,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: sorted.length,
                    itemBuilder: (context, index) {
                      final item = sorted[index];
                      final result = item.result;
                      final status = item.testing
                          ? MediaUnlockStatus.testing
                          : result?.status ?? MediaUnlockStatus.unknown;
                      final color = item.testing
                          ? colorScheme.primary
                          : status.statusColor(colorScheme);
                      final region = result?.region;
                      final normalized = region == null || region.isEmpty
                          ? ''
                          : utils.normalizeRegion(region);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            if (widget.byPlatform) ...[
                              mediaPlatformIcon(
                                context,
                                item.platform,
                                status: status,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: EmojiText(
                                widget.byPlatform
                                    ? item.platform.defaultName
                                    : item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.bodyMedium,
                              ),
                            ),
                            if (normalized.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Text(
                                normalized.length == 2
                                    ? '${utils.countryCodeToEmoji(normalized)} $normalized'
                                    : normalized,
                                style: context.textTheme.labelSmall,
                              ),
                            ],
                            if (result?.latency case final latency?) ...[
                              const SizedBox(width: 8),
                              Text(
                                '${latency}ms',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(width: 10),
                            Text(
                              mediaStatusText(status, item.platform),
                              style: context.textTheme.labelSmall?.copyWith(
                                color: color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

String mediaStatusText(MediaUnlockStatus status, [MediaPlatform? platform]) {
  switch (status) {
    case MediaUnlockStatus.unlocked:
      if (platform?.category == MediaCategory.streaming) {
        return appLocalizations.mediaUnlocked;
      }
      return appLocalizations.unlocked;
    case MediaUnlockStatus.limited:
      if (platform?.category == MediaCategory.streaming) {
        return appLocalizations.limitedUnlock;
      }
      return appLocalizations.flagged;
    case MediaUnlockStatus.flagged:
      return appLocalizations.flagged;
    case MediaUnlockStatus.blocked:
      return appLocalizations.notUnlocked;
    case MediaUnlockStatus.failed:
      return appLocalizations.checkFailed;
    case MediaUnlockStatus.testing:
      return appLocalizations.testing;
    case MediaUnlockStatus.unknown:
      return '-';
  }
}

Widget mediaPlatformIcon(
  BuildContext context,
  MediaPlatform platform, {
  MediaUnlockStatus? status,
  double size = 20,
}) {
  final assetPath = 'assets/svg/${platform.icon}';
  final scale = size / 20.0;
  final iconSize = platform.iconSize;
  final iconWidth = iconSize.width * scale;
  final iconHeight = iconSize.height * scale;

  final isUnlocked =
      status == null ||
      status == MediaUnlockStatus.unlocked ||
      status == MediaUnlockStatus.limited ||
      status == MediaUnlockStatus.flagged;
  final isTestingOrUnknown =
      status == MediaUnlockStatus.unknown ||
      status == MediaUnlockStatus.testing;

  final Widget icon;
  if (platform.isMonochrome) {
    icon = SvgPicture.asset(
      assetPath,
      width: iconWidth,
      height: iconHeight,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(
        isUnlocked
            ? context.colorScheme.onSurface
            : (isTestingOrUnknown
                  ? context.colorScheme.onSurfaceVariant
                  : status.statusColor(context.colorScheme)),
        BlendMode.srcIn,
      ),
    );
  } else if (isUnlocked) {
    icon = SvgPicture.asset(
      assetPath,
      width: iconWidth,
      height: iconHeight,
      fit: BoxFit.contain,
    );
  } else {
    icon = ColorFiltered(
      colorFilter: monochromeColorFilter,
      child: SvgPicture.asset(
        assetPath,
        width: iconWidth,
        height: iconHeight,
        fit: BoxFit.contain,
      ),
    );
  }

  return SizedBox(
    width: size,
    height: size,
    child: Center(child: icon),
  );
}

void showNodeMediaUnlock(BuildContext context, String node) {
  final isChinese = Localizations.localeOf(context).languageCode == 'zh';
  final showMoreStreaming =
      globalState.config.appSetting.mediaUnlockMoreStreamingPlatforms;
  final platforms = MediaPlatform.values.where(
    (p) =>
        (isChinese || p.category != MediaCategory.china) &&
        (showMoreStreaming || !moreStreamingPlatforms.contains(p)),
  );
  showSheet<void>(
    context: context,
    props: const SheetProps(maxWidth: 480),
    builder: (_, type) => _MediaBatchSheet(
      type: type,
      title: appLocalizations.mediaUnlock,
      subject: node,
      targets: [for (final platform in platforms) (node, platform)],
      icon: AppIcon(
        Icons.travel_explore_rounded,
        color: context.colorScheme.primary,
      ),
      byPlatform: true,
    ),
  );
}
