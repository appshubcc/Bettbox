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

part 'media_unlock/batch_sheet.dart';

void showMediaUnlock(BuildContext context) {
  showSheet<void>(
    context: context,
    props: const SheetProps(initialFraction: 0.86),
    builder: (_, type) => MediaUnlockPage(type: type),
  );
}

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
        expandable: true,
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
    showSheet(
      context: context,
      props: const SheetProps(initialFraction: 0.86),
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
          body: Material(
            type: MaterialType.transparency,
            child: _PinnedSettingsView(
              categories: categories,
              labelBuilder: _getCategoryLabel,
              iconBuilder: (platform) => _buildPlatformIcon(platform, size: 18),
            ),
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
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isLight
            ? context.colorScheme.surfaceContainerLowest
            : context.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.45 : 0.25,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem(
            isStreaming
                ? appLocalizations.mediaUnlocked
                : appLocalizations.unlocked,
            '$unlocked',
            mediaUnlockGreen(context.colorScheme),
          ),
          Container(
            height: 24,
            width: 1,
            color: context.colorScheme.outlineVariant.withValues(
              alpha: isLight ? 0.45 : 0.25,
            ),
          ),
          _buildSummaryItem(
            appLocalizations.notUnlocked,
            '$blocked',
            context.colorScheme.error,
          ),
          Container(
            height: 24,
            width: 1,
            color: context.colorScheme.outlineVariant.withValues(
              alpha: isLight ? 0.45 : 0.25,
            ),
          ),
          _buildSummaryItem(
            appLocalizations.other,
            '$other',
            mediaUnlockOrange(context.colorScheme),
          ),
        ],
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

    return RepaintBoundary(
      key: ValueKey(platform),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isLight
              ? context.colorScheme.surfaceContainerLowest
              : context.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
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
                              color:
                                  context.colorScheme.surfaceContainerHighest,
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
                              color: mediaUnlockOrange(context.colorScheme)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'WARP',
                              style: context.textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: mediaUnlockOrange(context.colorScheme),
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
                Expanded(
                  child: TabBarView(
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
    return CustomScrollView(
      key: PageStorageKey(category),
      slivers: [
        ..._buildStatusSectionSlivers(
          title: category == MediaCategory.streaming
              ? appLocalizations.mediaUnlocked
              : appLocalizations.unlocked,
          icon: Icons.check_circle_outline_rounded,
          color: mediaUnlockGreen(context.colorScheme),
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
          color: mediaUnlockOrange(context.colorScheme),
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
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        20 + MediaQuery.paddingOf(context).bottom,
      ),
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
