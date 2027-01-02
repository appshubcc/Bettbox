part of '../profiles.dart';

class ProfileItem extends StatelessWidget {
  final Profile profile;
  final String? groupValue;
  final String? mergedInto;
  final bool nested;
  final bool? expanded;
  final VoidCallback? onToggleExpanded;
  final void Function(String? value) onChanged;

  const ProfileItem({
    super.key,
    required this.profile,
    required this.groupValue,
    required this.onChanged,
    this.mergedInto,
    this.nested = false,
    this.expanded,
    this.onToggleExpanded,
  });

  Future<void> _handleDeleteProfile(BuildContext context) async {
    final bundleLabel = mergedInto;
    final config = globalState.config;
    final count = profile.isLocalNodes
        ? config.nodes.localOnlyIds(config.profiles).length
        : 0;
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        text: [
          bundleLabel != null
              ? appLocalizations.deleteMemberTip(bundleLabel)
              : appLocalizations.deleteTip(appLocalizations.profile),
          if (count > 0) appLocalizations.deleteLocalNodesTip(count),
        ].join('\n'),
      ),
      confirmText: appLocalizations.delete,
    );
    if (res != true) {
      return;
    }
    await globalState.appController.deleteProfile(profile.id);
  }

  Future<void> _handlePreviewRuntimeConfig(BuildContext context) async {
    await globalState.appController.safeRun(
      () async {
        final patchConfig = globalState.config.patchClashConfig;
        final content = await globalState.getRuntimeConfigContent(
          patchConfig: patchConfig,
          profile: profile,
        );
        if (!context.mounted) {
          return;
        }

        final previewPage = EditorPage(
          title:
              '${appLocalizations.runtimeConfig} - ${profile.label ?? profile.id}',
          content: content,
          readOnly: true,
        );
        unawaited(
          BaseNavigator.push<String>(
            context,
            previewPage,
            maintainState: false,
          ),
        );
      },
      needLoading: true,
      title: appLocalizations.tip,
    );
  }

  Future<void> updateProfile() async {
    final appController = globalState.appController;
    if (profile.type == ProfileType.file) return;
    if (profile.type == ProfileType.bundle) {
      await appController.safeRun(
        () => appController.generateBundle(profile.id, refresh: true),
        silence: false,
      );
      return;
    }
    try {
      appController.setProfile(profile.copyWith(isUpdating: true));
      await appController.updateProfile(profile);
    } on Object catch (e) {
      appController.setProfile(profile.copyWith(isUpdating: false));
      unawaited(
        globalState.showMessage(
          title: appLocalizations.tip,
          message: TextSpan(
            text: '${profile.label ?? profile.id}: ${e.formatError}',
          ),
          cancelable: false,
        ),
      );
    }
  }

  void _handleShowEditExtendPage(BuildContext context) {
    if (profile.bundle != null) {
      showExtend(
        context,
        builder: (_, type) {
          return AdaptiveSheetScaffold(
            type: type,
            body: MergeProfileView(profile: profile, context: context),
            title: appLocalizations.edit,
          );
        },
      );
      return;
    }
    final editKey = GlobalKey<EditProfileViewState>();
    showExtend(
      context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          actions: [EditProfileMenu(editKey: editKey)],
          body: EditProfileView(
            key: editKey,
            profile: profile,
            context: context,
          ),
          title: appLocalizations.edit,
        );
      },
    );
  }

  Widget _buildTitleRow(BuildContext context) {
    final usages = profile.subscriptionUsages;
    final usage = ProfileUsage.of(profile);
    final subtitleStyle = context.textTheme.labelMedium;
    final subtitleText = usages.length > 1
        ? profile.usageExpireText(usage)
        : profile.isLocalNodes
        ? appLocalizations.singleNode
        : profile.type == ProfileType.file
        ? appLocalizations.localFile
        : (usages.firstOrNull?.value ?? profile.subscriptionInfo)?.expireDesc;

    return Row(
      children: [
        Flexible(
          child: EmojiText(
            profile.label ?? profile.id,
            style: context.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (subtitleText != null && subtitleText.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text('·', style: context.textTheme.labelMedium?.toLight),
          const SizedBox(width: 6),
          Text(
            subtitleText,
            style: usage?.isExpired == true
                ? subtitleStyle?.copyWith(color: context.colorScheme.error)
                : subtitleStyle?.toLight,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildBottomText(
    BuildContext context,
    String? lead,
    List<String> details,
  ) {
    final style = context.textTheme.labelMedium?.toLight;
    final bundle = profile.bundle;
    if (bundle == null) {
      return Consumer(
        builder: (_, ref, _) {
          final count =
              ref
                  .watch(
                    profileProxyCountProvider(
                      profile.id,
                      profile.lastUpdateDate,
                    ),
                  )
                  .value ??
              0;
          return Text(
            [
              ?lead,
              if (count > 0) appLocalizations.bundleProxies(count),
              ...details,
              if (!nested)
                if (mergedInto != null) appLocalizations.merged,
            ].join(' · '),
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        },
      );
    }
    final failures = bundle.failures.length;
    final summary = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${appLocalizations.bundleSummary(bundle.members.length)} · ',
          ),
          failures > 0
              ? TextSpan(
                  text: appLocalizations.bundleFailures(failures),
                  style: TextStyle(color: context.colorScheme.error),
                )
              : TextSpan(
                  text: appLocalizations.bundleProxies(bundle.report.proxies),
                ),
          if (profile.lastUpdateDate case final date?)
            TextSpan(text: ' · ${date.lastUpdateTimeDesc}'),
        ],
      ),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (onToggleExpanded == null) return summary;
    return Padding(padding: const EdgeInsets.only(right: 28), child: summary);
  }

  Widget _buildExpandButton(BuildContext context, {double size = 22}) {
    final isExpanded = expanded ?? false;
    return IconButton(
      padding: EdgeInsets.zero,
      onPressed: onToggleExpanded,
      tooltip: isExpanded
          ? appLocalizations.collapse
          : appLocalizations.bundleExpand,
      icon: Icon(
        context.resolveIcon(isExpanded ? Icons.expand_less : Icons.expand_more),
        size: size,
      ),
    );
  }

  double? _usageRatio(SubscriptionInfo info) => info.total > 0
      ? ((info.upload + info.download) / info.total).clamp(0.0, 1.0)
      : null;

  String _usagePercent(SubscriptionInfo info) => switch (_usageRatio(info)) {
    final ratio? => '${(ratio * 100).round()}%',
    null => '∞',
  };

  String _compactTrafficText(SubscriptionInfo info) {
    final used = TrafficValue(value: info.upload + info.download);
    if (info.total <= 0) return '${used.shortShow} / ∞';
    final total = TrafficValue(value: info.total);
    return '${used.shortShow} / ${total.shortShow}';
  }

  TextStyle? _providerTrafficStyle(
    BuildContext context,
    SubscriptionInfo info,
  ) {
    final expired =
        info.expire > 0 &&
        info.expire * 1000 < DateTime.now().millisecondsSinceEpoch;
    return expired
        ? context.textTheme.labelSmall?.copyWith(
            color: context.colorScheme.error,
          )
        : context.textTheme.labelSmall?.toLight;
  }

  Widget _buildProviderName(BuildContext context, String name) {
    return EmojiText(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.textTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildUsageBar(BuildContext context, double value) {
    final primary = context.colorScheme.primary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: Container(
        height: 4,
        alignment: Alignment.centerLeft,
        color: primary.withValues(alpha: 0.15),
        child: FractionallySizedBox(
          widthFactor: value,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }

  TableRow _buildBarRow(
    BuildContext context,
    MapEntry<String, SubscriptionInfo> usage,
    double top,
  ) {
    final info = usage.value;
    return TableRow(
      children: [
        Padding(
          padding: EdgeInsets.only(top: top, right: 10),
          child: _buildProviderName(context, usage.key),
        ),
        Padding(
          padding: EdgeInsets.only(top: top),
          child: _buildUsageBar(context, _usageRatio(info) ?? 0),
        ),
        Padding(
          padding: EdgeInsets.only(top: top, left: 10),
          child: Text(
            _compactTrafficText(info),
            maxLines: 1,
            textAlign: TextAlign.right,
            style: _providerTrafficStyle(context, info),
          ),
        ),
      ],
    );
  }

  Widget _buildWideBarUsages(
    BuildContext context,
    List<MapEntry<String, SubscriptionInfo>> usages,
  ) {
    return Row(
      children: [
        for (final (index, usage) in usages.indexed) ...[
          if (index > 0) const SizedBox(width: 24),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: _buildProviderName(context, usage.key)),
                    const SizedBox(width: 8),
                    Text(
                      _compactTrafficText(usage.value),
                      maxLines: 1,
                      style: _providerTrafficStyle(context, usage.value),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildUsageBar(context, _usageRatio(usage.value) ?? 0),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSingleUsages(
    BuildContext context,
    List<MapEntry<String, SubscriptionInfo>> usages,
  ) {
    return Row(
      children: [
        for (final (index, usage) in usages.indexed) ...[
          if (index > 0) const SizedBox(width: 3),
          Expanded(
            child: _buildUsageBar(context, _usageRatio(usage.value) ?? 0),
          ),
        ],
      ],
    );
  }

  Widget _buildBarUsages(
    BuildContext context,
    List<MapEntry<String, SubscriptionInfo>> usages,
  ) {
    final top = usages.length > 2 ? 2.5 : 6.0;
    return Table(
      columnWidths: const {
        0: MinColumnWidth(IntrinsicColumnWidth(), FractionColumnWidth(0.3)),
        1: FlexColumnWidth(),
        2: IntrinsicColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (final (index, usage) in usages.indexed)
          _buildBarRow(context, usage, index > 0 ? top : 0),
      ],
    );
  }

  Widget _buildRingUsage(
    BuildContext context,
    MapEntry<String, SubscriptionInfo> usage,
    bool compact,
  ) {
    final info = usage.value;
    final primary = context.colorScheme.primary;
    return Row(
      children: [
        RingChart(
          size: 38,
          strokeWidth: 4,
          total: 1,
          trackColor: primary.withValues(alpha: 0.15),
          segments: [
            RingSegment(value: _usageRatio(info) ?? 0, color: primary),
          ],
          centerChild: Text(
            _usagePercent(info),
            style: context.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProviderName(context, usage.key),
              const SizedBox(height: 1),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  compact
                      ? TrafficValue(value: info.upload + info.download)
                            .shortShow
                      : _compactTrafficText(info),
                  maxLines: 1,
                  style: _providerTrafficStyle(context, info),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRingUsages(
    BuildContext context,
    List<MapEntry<String, SubscriptionInfo>> usages,
    bool wide,
  ) {
    return Row(
      children: [
        for (final (index, usage) in usages.indexed) ...[
          if (index > 0) const SizedBox(width: 10),
          Expanded(
            child: _buildRingUsage(context, usage, usages.length > 2 && !wide),
          ),
        ],
      ],
    );
  }

  Widget _buildConcentricUsages(
    BuildContext context,
    List<MapEntry<String, SubscriptionInfo>> usages,
    bool wide,
  ) {
    final primary = context.colorScheme.primary;
    final colors = [
      for (final alpha in const [1.0, 0.7, 0.45])
        primary.withValues(alpha: alpha),
    ];
    return Row(
      children: [
        SizedBox.square(
          dimension: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (final (index, usage) in usages.indexed)
                RingChart(
                  size: 52 - index * 14,
                  strokeWidth: 5,
                  total: 1,
                  trackColor: primary.withValues(alpha: 0.12),
                  segments: [
                    RingSegment(
                      value: _usageRatio(usage.value) ?? 0,
                      color: colors[index],
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: wide
              ? Row(
                  children: [
                    for (final (index, usage) in usages.indexed) ...[
                      if (index > 0) const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _buildLegendDot(colors[index]),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: _buildProviderName(context, usage.key),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Text(
                                _concentricTrafficText(usage.value),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _providerTrafficStyle(
                                  context,
                                  usage.value,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, usage) in usages.indexed) ...[
                      if (index > 0) const SizedBox(height: 2),
                      Row(
                        children: [
                          _buildLegendDot(colors[index]),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildProviderName(context, usage.key),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _concentricTrafficText(usage.value),
                            maxLines: 1,
                            style: _providerTrafficStyle(context, usage.value),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildLegendDot(Color color) => SizedBox.square(
    dimension: 6,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );

  String _concentricTrafficText(SubscriptionInfo info) => [
    if (_usageRatio(info) != null) _usagePercent(info),
    _compactTrafficText(info),
  ].join(' · ');

  Widget _buildProviderUsages(
    BuildContext context,
    List<MapEntry<String, SubscriptionInfo>> usages,
  ) {
    final shown = usages.topByUsage(3);
    final more = usages.length - shown.length;
    final single = profile.usageStyle == ProfileUsageStyle.single;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: single ? 6 : 8),
        SizedBox(
          height: single ? 14 : 52,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 560;
              return Center(
                child: switch (profile.usageStyle) {
                  ProfileUsageStyle.single => _buildSingleUsages(
                    context,
                    shown,
                  ),
                  ProfileUsageStyle.bar when wide => _buildWideBarUsages(
                    context,
                    shown,
                  ),
                  ProfileUsageStyle.bar => _buildBarUsages(context, shown),
                  ProfileUsageStyle.ring => _buildRingUsages(
                    context,
                    shown,
                    wide,
                  ),
                  ProfileUsageStyle.concentric => _buildConcentricUsages(
                    context,
                    shown,
                    wide,
                  ),
                },
              );
            },
          ),
        ),
        SizedBox(height: single ? 6 : 8),
        _buildBottomText(context, ProfileUsage.of(profile)?.usageText, [
          profile.lastUpdateDate?.lastUpdateTimeDesc ?? '',
          if (more > 0) '+$more',
        ]),
      ],
    );
  }

  Widget _buildLocalInfo(BuildContext context) {
    return Consumer(
      builder: (_, ref, _) {
        final names = ref
            .watch(nodesProvider)
            .where(
              (node) => node.activeOf(
                profile.id,
                managed: false,
                scripted: globalState.nodesScripted(profile),
              ),
            )
            .map((node) => node.name)
            .toList();
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 6),
            SizedBox(
              height: 14,
              child: Align(
                alignment: Alignment.centerLeft,
                child: EmojiText(
                  names.join(', '),
                  style: context.textTheme.labelSmall?.toLight.copyWith(
                    height: 1.0,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              appLocalizations.bundleProxies(names.length),
              style: context.textTheme.labelMedium?.toLight,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        );
      },
    );
  }

  Widget _buildContentInfo(BuildContext context) {
    if (profile.isLocalNodes) return _buildLocalInfo(context);
    final usages = profile.subscriptionUsages;
    if (usages.length > 1) return _buildProviderUsages(context, usages);
    final subscriptionInfo =
        usages.firstOrNull?.value ?? profile.subscriptionInfo;
    final updateTimeText = profile.lastUpdateDate?.lastUpdateTimeDesc ?? '';
    final hasUsageBar =
        subscriptionInfo != null &&
        ((subscriptionInfo.upload + subscriptionInfo.download > 0) ||
            subscriptionInfo.total > 0);

    final String summary;
    if (hasUsageBar) {
      summary = _getTrafficText(subscriptionInfo);
    } else if (profile.type == ProfileType.url) {
      summary = subscriptionInfo != null
          ? _getTrafficText(subscriptionInfo)
          : 'Unlimited';
    } else {
      summary = appLocalizations.lastEdit;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 6),
        SizedBox(
          height: 14,
          child: hasUsageBar
              ? Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2.5),
                    child: Container(
                      height: 5,
                      alignment: Alignment.centerLeft,
                      color: context.colorScheme.primary.withValues(
                        alpha: 0.15,
                      ),
                      child: FractionallySizedBox(
                        widthFactor:
                            (subscriptionInfo.total > 0
                                    ? (subscriptionInfo.upload +
                                              subscriptionInfo.download) /
                                          subscriptionInfo.total
                                    : 0.0)
                                .clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: context.colorScheme.primary,
                            borderRadius: BorderRadius.circular(2.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : Center(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      appLocalizations.noUsageData,
                      style: context.textTheme.labelSmall?.toLight.copyWith(
                        height: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 6),
        _buildBottomText(context, summary, [updateTimeText]),
      ],
    );
  }

  String _getTrafficText(SubscriptionInfo subscriptionInfo) {
    final use = subscriptionInfo.upload + subscriptionInfo.download;
    final total = subscriptionInfo.total;

    // Show Unlimited when no traffic info
    if (use == 0 && total == 0) {
      return 'Unlimited';
    }

    // Total is 0 but has usage
    if (total == 0) {
      final useShow = TrafficValue(value: use).show;
      return '$useShow / Unlimited';
    }

    final useShow = TrafficValue(value: use).show;
    final totalShow = TrafficValue(value: total).show;
    return '$useShow / $totalShow';
  }

  Future<void> _handleChangeUsageStyle() async {
    final value = await globalState.showAdaptiveSheet<ProfileUsageStyle>(
      child: OptionsDialog<ProfileUsageStyle>(
        title: appLocalizations.usageStyle,
        options: ProfileUsageStyle.values,
        textBuilder: (style) => style.localizedName,
        value: profile.usageStyle,
      ),
    );
    if (value == null) return;
    final appController = globalState.appController;
    final latest = appController.ref
        .read(profilesProvider)
        .getProfile(profile.id);
    if (latest == null || latest.usageStyle == value) return;
    appController.setProfile(latest.copyWith(usageStyle: value));
  }

  void _handlePushGenProfilePage(BuildContext context, String id) {
    final overrideProfileView = OverrideProfileView(profileId: id);
    BaseNavigator.push(context, overrideProfileView);
  }

  List<PopupMenuItemData> _buildMenuItems(BuildContext context) {
    return [
      PopupMenuItemData(
        icon: Icons.edit_outlined,
        label: appLocalizations.edit,
        onPressed: () {
          _handleShowEditExtendPage(context);
        },
      ),
      if (profile.type != ProfileType.file) ...[
        PopupMenuItemData(
          icon: Icons.sync_alt_sharp,
          label: appLocalizations.sync,
          onPressed: () {
            updateProfile();
          },
        ),
      ],
      if (profile.url.isNotEmpty)
        PopupMenuItemData(
          icon: Icons.qr_code_2_rounded,
          label: appLocalizations.share,
          onPressed: () {
            showProfileShareDialog(profile);
          },
        ),
      PopupMenuItemData(
        icon: Icons.extension_outlined,
        label: appLocalizations.override,
        onPressed: () {
          _handlePushGenProfilePage(context, profile.id);
        },
      ),
      if (profile.subscriptionUsages.length > 1)
        PopupMenuItemData(
          icon: Icons.donut_large_outlined,
          label: appLocalizations.usageStyle,
          onPressed: _handleChangeUsageStyle,
        ),
      PopupMenuItemData(
        icon: Icons.delete_outlined,
        label: appLocalizations.delete,
        onPressed: () {
          _handleDeleteProfile(context);
        },
      ),
    ];
  }

  void _showTVMenu(BuildContext context) {
    final items = _buildMenuItems(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              ListTile(
                leading: switch (item.icon) {
                  final icon? => Icon(context.resolveIcon(icon)),
                  null => null,
                },
                title: Text(item.label),
                onTap: () {
                  Navigator.of(context).pop();
                  item.onPressed!();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNormalLayout(BuildContext context) {
    final trailingWidget = SizedBox(
      height: 36,
      width: 36,
      child: FadeThroughBox(
        child: profile.isUpdating
            ? Padding(
                padding: const EdgeInsets.all(6),
                child: SyncedLoading(
                  size: 24,
                  child: SpinKitFadingCircle(
                    color: context.colorScheme.primary,
                    size: 24,
                  ),
                ),
              )
            : CommonPopupBox(
                popup: CommonPopupMenu(items: _buildMenuItems(context)),
                targetBuilder: (open) {
                  return IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      open();
                    },
                    tooltip: appLocalizations.more,
                    icon: Icon(context.resolveIcon(Icons.more_vert), size: 20),
                  );
                },
              ),
      ),
    );
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 36),
                child: _buildTitleRow(context),
              ),
              _buildContentInfo(context),
            ],
          ),
        ),
        Positioned(top: 6, right: 6, child: trailingWidget),
        if (onToggleExpanded != null)
          Positioned(
            right: 6,
            bottom: 4,
            child: SizedBox.square(
              dimension: 36,
              child: _buildExpandButton(context),
            ),
          ),
      ],
    );
  }

  Widget _buildTVLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => onChanged(profile.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [_buildTitleRow(context), _buildContentInfo(context)],
              ),
            ),
          ),
        ),
        if (onToggleExpanded != null) _buildExpandButton(context, size: 24),
        IconButton(
          onPressed: () => _showTVMenu(context),
          icon: const AppIcon(Icons.more_vert),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTV = globalState.isAndroidTV;
    final card = CommonCard(
      isSelected: profile.id == groupValue,
      onPressed: isTV ? null : () => onChanged(profile.id),
      onLongPress: isTV ? null : () => _handlePreviewRuntimeConfig(context),
      child: isTV ? _buildTVLayout(context) : _buildNormalLayout(context),
    );
    if (isTV) return card;
    return GestureDetector(
      onSecondaryTapUp: profile.isUpdating
          ? null
          : (details) => showContextMenu(
              context,
              position: details.globalPosition,
              items: _buildMenuItems(context),
            ),
      child: card,
    );
  }
}
