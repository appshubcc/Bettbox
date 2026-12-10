import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/plugins/app.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'access/package_picker.dart';
part 'access/search.dart';
part 'access/panel.dart';

final _packageNameRegex = RegExp(r'^[a-zA-Z0-9_]+(\.[a-zA-Z0-9_]+)+$');
final _packageSplitRegex = RegExp(r'[\n,\s]+');

final _packageIconPathCache = <String, String?>{};
final _packageIconPathPending = <String, Future<String?>>{};
const _maxPackageIconCacheSize = 256;

void _cachePackageIconPath(String packageName, String? path) {
  _packageIconPathCache.remove(packageName);
  while (_packageIconPathCache.length >= _maxPackageIconCacheSize) {
    _packageIconPathCache.remove(_packageIconPathCache.keys.first);
  }
  _packageIconPathCache[packageName] = path;
}

Future<String?> _getPackageIconPath(
  String packageName, {
  bool forceRefresh = false,
}) {
  if (forceRefresh) {
    _packageIconPathCache.remove(packageName);
    _packageIconPathPending.remove(packageName);
  }
  if (_packageIconPathCache.containsKey(packageName)) {
    final path = _packageIconPathCache[packageName];
    _cachePackageIconPath(packageName, path);
    return Future.value(path);
  }
  return _packageIconPathPending.putIfAbsent(packageName, () async {
    try {
      final path = await app.getPackageIconPath(
        packageName,
        forceRefresh: forceRefresh,
      );
      _cachePackageIconPath(packageName, path);
      return path;
    } finally {
      unawaited(_packageIconPathPending.remove(packageName));
    }
  });
}

class AccessView extends ConsumerStatefulWidget {
  const AccessView({super.key});

  @override
  ConsumerState<AccessView> createState() => _AccessViewState();
}

class _AccessViewState extends ConsumerState<AccessView>
    with WidgetsBindingObserver {
  List<String> acceptList = [];
  List<String> rejectList = [];
  late ScrollController _controller;
  final Completer<void> _completer = Completer<void>();
  bool _requestedPackageListPermission = false;
  bool _notifiedPackageListPermissionDenied = false;
  bool _isCheckingPermissionOrLoading = false;
  bool _packageListPermissionDenied = false;

  @override
  void initState() {
    super.initState();
    _updateInitList();
    _controller = ScrollController();
    WidgetsBinding.instance.addObserver(this);
    _prefetchPackages();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() {
        if (!mounted) return;
        _checkPermissionAndLoadPackages(interactive: true);
      });
    });
  }

  Future<void> _prefetchPackages() async {
    if (ref.read(packagesProvider).isNotEmpty) return;
    try {
      if (!await app.hasPackageListPermission()) return;
      await app.getPackages();
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (!mounted) return;
    if (ref.read(packagesProvider).isNotEmpty &&
        !_packageListPermissionDenied) {
      return;
    }
    _checkPermissionAndLoadPackages(interactive: false);
  }

  void _completeLoadingIfNeeded() {
    if (_completer.isCompleted) return;
    _completer.complete();
  }

  Widget _buildPackageListPermissionDeniedView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              Icons.apps_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              appLocalizations.packageListPermissionDenied,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              appLocalizations.packageListPermissionRequired,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () async {
                    _requestedPackageListPermission = true;
                    await app.requestPackageListPermission();
                  },
                  icon: const AppIcon(Icons.settings),
                  label: Text(appLocalizations.openSettings),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkPermissionAndLoadPackages({
    required bool interactive,
    bool forceReload = false,
    bool openSettingsFallback = false,
  }) async {
    if (_isCheckingPermissionOrLoading) return;
    _isCheckingPermissionOrLoading = true;
    try {
      final hasPermission = await app.hasPackageListPermission();
      if (!mounted) return;

      if (!hasPermission) {
        if (!_packageListPermissionDenied) {
          setState(() {
            _packageListPermissionDenied = true;
          });
        }
        if (interactive) {
          if (openSettingsFallback) {
            _requestedPackageListPermission = true;
            await app.requestPackageListPermission();
          } else {
            final res = await globalState.showMessage(
              title: appLocalizations.tip,
              message: TextSpan(
                text: appLocalizations.packageListPermissionRequired,
              ),
              confirmText: appLocalizations.openSettings,
            );
            if (!mounted) return;
            if (res == true) {
              _requestedPackageListPermission = true;
              await app.requestPackageListPermission();
            } else if (!_notifiedPackageListPermissionDenied) {
              _notifiedPackageListPermissionDenied = true;
              globalState.showNotifier(
                appLocalizations.packageListPermissionDenied,
              );
            }
          }
        } else if (_requestedPackageListPermission &&
            !_notifiedPackageListPermissionDenied) {
          _notifiedPackageListPermissionDenied = true;
          globalState.showNotifier(
            appLocalizations.packageListPermissionDenied,
          );
        }
        _completeLoadingIfNeeded();
        return;
      }

      if (_packageListPermissionDenied) {
        setState(() {
          _packageListPermissionDenied = false;
        });
      }
      await globalState.appController.getPackages(forceRefresh: forceReload);
      if (!mounted) return;
      if (system.isAndroid && ref.read(packagesProvider).isEmpty) {
        if (!_packageListPermissionDenied) {
          setState(() {
            _packageListPermissionDenied = true;
          });
        }
        if (interactive) {
          final res = await globalState.showMessage(
            title: appLocalizations.tip,
            message: TextSpan(
              text: appLocalizations.packageListPermissionRequired,
            ),
            confirmText: appLocalizations.openSettings,
          );
          if (!mounted) return;
          if (res == true) {
            _requestedPackageListPermission = true;
            await app.requestPackageListPermission();
          }
        }
        _completeLoadingIfNeeded();
        return;
      }
      _completeLoadingIfNeeded();
    } catch (e) {
      _completeLoadingIfNeeded();
      if (e is PlatformException && e.code == 'PACKAGE_LIST_PERMISSION') {
        if (!mounted) return;
        if (!_packageListPermissionDenied) {
          setState(() {
            _packageListPermissionDenied = true;
          });
        }
        if (interactive) {
          if (openSettingsFallback) {
            _requestedPackageListPermission = true;
            await app.requestPackageListPermission();
            return;
          }
          final res = await globalState.showMessage(
            title: appLocalizations.tip,
            message: TextSpan(
              text: appLocalizations.packageListPermissionRequired,
            ),
            confirmText: appLocalizations.openSettings,
          );
          if (!mounted) return;
          if (res == true) {
            _requestedPackageListPermission = true;
            await app.requestPackageListPermission();
          } else if (!_notifiedPackageListPermissionDenied) {
            _notifiedPackageListPermissionDenied = true;
            globalState.showNotifier(
              appLocalizations.packageListPermissionDenied,
            );
          }
          return;
        }
        if (_requestedPackageListPermission &&
            !_notifiedPackageListPermissionDenied) {
          _notifiedPackageListPermissionDenied = true;
          globalState.showNotifier(
            appLocalizations.packageListPermissionDenied,
          );
          return;
        }
      }
      globalState.showNotifier(e.toString());
    } finally {
      _isCheckingPermissionOrLoading = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  void _updateInitList() {
    acceptList = globalState.config.vpnProps.accessControl.acceptList;
    rejectList = globalState.config.vpnProps.accessControl.rejectList;
  }

  Widget _buildSearchButton() {
    return IconButton(
      tooltip: appLocalizations.search,
      onPressed: () {
        showSearch(
          context: context,
          delegate: AccessControlSearchDelegate(
            acceptList: acceptList,
            rejectList: rejectList,
          ),
        ).then((_) {
          if (mounted) {
            setState(() {
              _updateInitList();
            });
          }
        });
      },
      icon: const AppIcon(Icons.search),
    );
  }

  Widget _buildRefreshButton() {
    return IconButton(
      tooltip: appLocalizations.refreshAppList,
      onPressed: () async {
        final res = await globalState.showMessage(
          title: appLocalizations.tip,
          message: TextSpan(text: appLocalizations.refreshAppListConfirm),
        );
        if (res != true) return;

        // Reload app list (auto-checks and requests permissions)
        await globalState.appController.safeRun(() async {
          // Clear cache, force reload
          _packageIconPathCache.clear();
          _packageIconPathPending.clear();
          // Mark as force refresh mode
          ref.read(forceRefreshIconProvider.notifier).value = true;
          await _checkPermissionAndLoadPackages(
            interactive: true,
            forceReload: true,
          );
          // Reset force refresh flag
          if (mounted) {
            ref.read(forceRefreshIconProvider.notifier).value = false;
          }
        }, needLoading: true);

        if (mounted) {
          setState(() {
            _updateInitList();
          });
        }
      },
      icon: const AppIcon(Icons.sync),
    );
  }

  Widget _buildIntelligentButton() {
    return IconButton(
      tooltip: appLocalizations.intelligentSelected,
      onPressed: () async {
        final res = await globalState.showMessage(
          title: appLocalizations.tip,
          message: TextSpan(text: appLocalizations.intelligentSelectedConfirm),
        );
        if (res != true) return;
        await _intelligentSelected();
      },
      icon: const AppIcon(Icons.auto_awesome),
    );
  }

  Future<void> _intelligentSelected() async {
    final commonScaffoldState = context.commonScaffoldState;
    if (commonScaffoldState?.mounted != true) return;
    final chinaPackageNames = await globalState.appController
        .safeRun<List<String>>(needLoading: true, () async {
          return await app.getChinaPackageNames();
        });
    if (chinaPackageNames == null || !mounted) return;
    final china = chinaPackageNames.toSet();
    final visible = ref
        .read(packageListSelectorStateProvider)
        .list
        .map((item) => item.packageName)
        .toSet();
    List<String> withVisible(List<String> list, bool Function(String) test) => [
      ...list.where((item) => !visible.contains(item)),
      ...visible.where(test),
    ];
    ref
        .read(vpnSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith.accessControl(
            acceptList: withVisible(
              state.accessControl.acceptList,
              (item) => !china.contains(item),
            ),
            rejectList: withVisible(
              state.accessControl.rejectList,
              china.contains,
            ),
          ),
        );
  }

  Widget _buildSettingButton() {
    return IconButton(
      onPressed: () async {
        await showSheet<int>(
          context: context,
          props: SheetProps(isScrollControlled: true),
          builder: (_, type) {
            return AdaptiveSheetScaffold(
              type: type,
              body: AccessControlPanel(),
              title: appLocalizations.proxiesSetting,
            );
          },
        );
      },
      icon: const AppIcon(Icons.tune),
    );
  }

  void _handleSelected(Set<String> selectedSet, Package package, bool? value) {
    final newSelectedSet = Set<String>.of(selectedSet);
    if (value == true) {
      newSelectedSet.add(package.packageName);
    } else {
      newSelectedSet.remove(package.packageName);
    }
    final valueList = newSelectedSet.toList();
    ref.read(vpnSettingProvider.notifier).updateState((state) {
      final currentManualList = state.accessControl.manualList;
      final newManualList =
          value == false && currentManualList.contains(package.packageName)
          ? currentManualList.where((e) => e != package.packageName).toList()
          : currentManualList;
      return switch (state.accessControl.mode ==
          AccessControlMode.acceptSelected) {
        true => state.copyWith.accessControl(
          acceptList: valueList,
          manualList: newManualList,
        ),
        false => state.copyWith.accessControl(
          rejectList: valueList,
          manualList: newManualList,
        ),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(packageListSelectorStateProvider);
    final accessControl = state.accessControl;
    final accessControlMode = accessControl.mode;
    final packages = state.getSortList(
      accessControlMode == AccessControlMode.acceptSelected
          ? acceptList
          : rejectList,
    );
    final currentList = accessControl.currentList;
    final currentSet = currentList.toSet();
    final selectedSet = <String>{};
    for (final package in packages) {
      if (currentSet.contains(package.packageName)) {
        selectedSet.add(package.packageName);
      }
    }
    final describe = accessControlMode == AccessControlMode.acceptSelected
        ? '${appLocalizations.accessControlAllowDesc} (${appLocalizations.whitelistMode})'
        : '${appLocalizations.accessControlNotAllowDesc} (${appLocalizations.blacklistMode})';

    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        Flexible(
          flex: 0,
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 12),
            child: CommonCard(
              type: CommonCardType.filled,
              child: ListItem.switchItem(
                title: Text(appLocalizations.appAccessControl),
                trailing: accessControl.enable ? _buildRefreshButton() : null,
                delegate: SwitchDelegate(
                  value: accessControl.enable,
                  onChanged: (enable) {
                    ref
                        .read(vpnSettingProvider.notifier)
                        .updateState(
                          (state) =>
                              state.copyWith.accessControl(enable: enable),
                        );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Flexible(
          child: DisabledMask(
            status: !accessControl.enable,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: CommonCard(
                    type: CommonCardType.filled,
                    child: ActivateBox(
                      active: accessControl.enable,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: 4,
                          bottom: 4,
                          left: 16,
                          right: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Expanded(
                              child: IntrinsicHeight(
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              appLocalizations.selected,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .primary,
                                                  ),
                                            ),
                                          ),
                                          const Flexible(
                                            child: SizedBox(width: 8),
                                          ),
                                          Flexible(
                                            child: Text(
                                              '${selectedSet.length}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .primary,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Flexible(child: Text(describe)),
                                  ],
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Flexible(child: _buildSearchButton()),
                                Flexible(child: _buildIntelligentButton()),
                                Flexible(child: _buildSettingButton()),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: FutureBuilder(
                    future: _completer.future,
                    builder: (_, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(
                          child: SyncedLoading(
                            size: 40,
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      if (_packageListPermissionDenied) {
                        return _buildPackageListPermissionDeniedView();
                      }
                      return packages.isEmpty
                          ? NullStatus(label: appLocalizations.noData)
                          : CommonScrollBar(
                              controller: _controller,
                              child: ListView.builder(
                                controller: _controller,
                                itemCount: packages.length,
                                addAutomaticKeepAlives: false,
                                padding: const EdgeInsets.only(
                                  bottom: 24,
                                  top: 4,
                                ),
                                prototypeItem: _PackageRow(
                                  package: packages.first,
                                  value: false,
                                  isActive: accessControl.enable,
                                  onChanged: (_) {},
                                ),
                                itemBuilder: (_, index) {
                                  final package = packages[index];
                                  return _PackageRow(
                                    key: Key(package.packageName),
                                    package: package,
                                    value: selectedSet.contains(
                                      package.packageName,
                                    ),
                                    isActive: accessControl.enable,
                                    showDivider: index < packages.length - 1,
                                    onChanged: (value) {
                                      _handleSelected(
                                        selectedSet,
                                        package,
                                        value,
                                      );
                                    },
                                  );
                                },
                              ),
                            );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
