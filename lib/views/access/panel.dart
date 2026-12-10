part of '../access.dart';

class AccessControlPanel extends ConsumerStatefulWidget {
  const AccessControlPanel({super.key});

  @override
  ConsumerState createState() => _AccessControlPanelState();
}

class _AccessControlPanelState extends ConsumerState<AccessControlPanel> {
  IconData _getIconWithAccessControlMode(AccessControlMode mode) {
    return switch (mode) {
      AccessControlMode.acceptSelected => Icons.adjust_outlined,
      AccessControlMode.rejectSelected => Icons.block_outlined,
    };
  }

  String _getTextWithAccessControlMode(AccessControlMode mode) {
    return switch (mode) {
      AccessControlMode.acceptSelected => appLocalizations.whitelistMode,
      AccessControlMode.rejectSelected => appLocalizations.blacklistMode,
    };
  }

  String _getTextWithAccessSortType(AccessSortType type) {
    return switch (type) {
      AccessSortType.none => appLocalizations.defaultText,
      AccessSortType.installTime => appLocalizations.installTime,
      AccessSortType.updateTime => appLocalizations.updateTime,
    };
  }

  IconData _getIconWithProxiesSortType(AccessSortType type) {
    return switch (type) {
      AccessSortType.none => Icons.sort,
      AccessSortType.installTime => Icons.install_mobile,
      AccessSortType.updateTime => Icons.update,
    };
  }

  List<Widget> _buildModeSetting() {
    return generateSection(
      plain: true,
      isFirst: true,
      title: appLocalizations.mode,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final accessControlMode = ref.watch(
                vpnSettingProvider.select((state) => state.accessControl.mode),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in AccessControlMode.values)
                    SettingInfoCard(
                      Info(
                        label: _getTextWithAccessControlMode(item),
                        iconData: _getIconWithAccessControlMode(item),
                      ),
                      isSelected: accessControlMode == item,
                      onPressed: () {
                        ref
                            .read(vpnSettingProvider.notifier)
                            .updateState(
                              (state) =>
                                  state.copyWith.accessControl(mode: item),
                            );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildSortSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.sort,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final accessSortType = ref.watch(
                vpnSettingProvider.select((state) => state.accessControl.sort),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in AccessSortType.values)
                    SettingInfoCard(
                      Info(
                        label: _getTextWithAccessSortType(item),
                        iconData: _getIconWithProxiesSortType(item),
                      ),
                      isSelected: accessSortType == item,
                      onPressed: () {
                        ref
                            .read(vpnSettingProvider.notifier)
                            .updateState(
                              (state) =>
                                  state.copyWith.accessControl(sort: item),
                            );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildSourceSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.source,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final (isFilterSystemApp, isFilterNonInternetApp) = ref.watch(
                vpnSettingProvider.select(
                  (state) => (
                    state.accessControl.isFilterSystemApp,
                    state.accessControl.isFilterNonInternetApp,
                  ),
                ),
              );
              return Wrap(
                spacing: 16,
                children: [
                  SettingTextCard(
                    appLocalizations.systemApp,
                    isSelected: isFilterSystemApp == false,
                    onPressed: () {
                      ref
                          .read(vpnSettingProvider.notifier)
                          .updateState(
                            (state) => state.copyWith.accessControl(
                              isFilterSystemApp: !isFilterSystemApp,
                            ),
                          );
                    },
                  ),
                  SettingTextCard(
                    appLocalizations.noNetworkApp,
                    isSelected: isFilterNonInternetApp == false,
                    onPressed: () {
                      ref
                          .read(vpnSettingProvider.notifier)
                          .updateState(
                            (state) => state.copyWith.accessControl(
                              isFilterNonInternetApp: !isFilterNonInternetApp,
                            ),
                          );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _copyToClipboard() async {
    await globalState.appController.safeRun(() {
      final data = globalState.config.vpnProps.accessControl.toJson();
      Clipboard.setData(ClipboardData(text: json.encode(data)));
    });
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _cancelSelectAll() async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.cancelSelectAllConfirm),
    );
    if (res != true || !mounted) return;
    ref
        .read(vpnSettingProvider.notifier)
        .updateState(
          (state) => switch (state.accessControl.mode) {
            AccessControlMode.acceptSelected => state.copyWith.accessControl(
              acceptList: [],
            ),
            AccessControlMode.rejectSelected => state.copyWith.accessControl(
              rejectList: [],
            ),
          },
        );
    Navigator.of(context).pop();
  }

  Future<void> _pasteToClipboard() async {
    await globalState.appController.safeRun(() async {
      final data = await Clipboard.getData('text/plain');
      final text = data?.text;
      if (text == null) return;

      AccessControl newAccessControl;
      try {
        newAccessControl = AccessControl.fromJson(
          json.decode(text) as Map<String, Object?>,
        );
      } catch (_) {
        final packages = text
            .split(_packageSplitRegex)
            .map((e) => e.trim())
            .where((e) => _packageNameRegex.hasMatch(e))
            .toList();

        final currentState = ref.read(vpnSettingProvider).accessControl;
        final isAccept = currentState.mode == AccessControlMode.acceptSelected;
        final currentList = isAccept
            ? currentState.acceptList
            : currentState.rejectList;
        final newList = {...currentList, ...packages}.toList();
        final newManualList = {
          ...currentState.manualList,
          ...packages,
        }.toList();

        newAccessControl = currentState.copyWith(
          acceptList: isAccept ? newList : currentState.acceptList,
          rejectList: !isAccept ? newList : currentState.rejectList,
          manualList: newManualList,
        );
      }

      ref
          .read(vpnSettingProvider.notifier)
          .updateState(
            (state) => state.copyWith(accessControl: newAccessControl),
          );
    });
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  List<Widget> _buildActionSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.action,
      items: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            runSpacing: 16,
            spacing: 16,
            children: [
              CommonChip(
                avatar: const AppIcon(Icons.paste),
                label: appLocalizations.clipboardImport,
                onPressed: _pasteToClipboard,
              ),
              CommonChip(
                avatar: const AppIcon(Icons.content_copy),
                label: appLocalizations.clipboardExport,
                onPressed: _copyToClipboard,
              ),
              CommonChip(
                avatar: const AppIcon(Icons.deselect),
                label: appLocalizations.cancelSelectAll,
                onPressed: _cancelSelectAll,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScrollEdgeRise(
      builder: (_, rise) => SingleChildScrollView(
        padding: EdgeInsets.only(top: 8 + rise),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: 32 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ..._buildModeSetting(),
              ..._buildSortSetting(),
              ..._buildSourceSetting(),
              ..._buildActionSetting(),
            ],
          ),
        ),
      ),
    );
  }
}
