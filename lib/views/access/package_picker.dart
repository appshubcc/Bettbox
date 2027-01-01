part of '../access.dart';

class _PackageRow extends StatelessWidget {
  final Package package;
  final bool value;
  final bool isActive;
  final bool showDivider;
  final void Function(bool?) onChanged;

  const _PackageRow({
    super.key,
    required this.package,
    required this.value,
    required this.isActive,
    required this.onChanged,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PackageListItem(
            package: package,
            value: value,
            isActive: isActive,
            onChanged: onChanged,
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: showDivider
                ? colorScheme.outlineVariant.withValues(
                    alpha: colorScheme.brightness == Brightness.light
                        ? 0.3
                        : 0.2,
                  )
                : Colors.transparent,
          ),
        ],
      ),
    );
  }
}

class PackageListItem extends StatelessWidget {
  final Package package;
  final bool value;
  final bool isActive;
  final void Function(bool?) onChanged;

  const PackageListItem({
    super.key,
    required this.package,
    required this.value,
    required this.isActive,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ActivateBox(
      active: isActive,
      child: ListItem.checkbox(
        leading: PackageIcon(packageName: package.packageName),
        title: EmojiText(
          package.label,
          style: const TextStyle(overflow: TextOverflow.ellipsis),
          maxLines: 1,
        ),
        subtitle: Text(
          package.packageName,
          style: const TextStyle(overflow: TextOverflow.ellipsis),
          maxLines: 1,
        ),
        delegate: CheckboxDelegate(
          value: value,
          onChanged: onChanged,
          onLongPress: _openDetails,
        ),
      ),
    );
  }

  Future<void> _openDetails() async {
    if (await app.openAppDetails(package.packageName)) return;
    globalState.showNotifier(appLocalizations.appNotInstalled);
  }
}

class PackageIcon extends ConsumerWidget {
  final String packageName;
  final double size;

  const PackageIcon({super.key, required this.packageName, this.size = 48});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forceRefresh = ref.watch(forceRefreshIconProvider);
    return SizedBox(
      width: size,
      height: size,
      child: FutureBuilder<String?>(
        initialData: _packageIconPathCache[packageName],
        future: _getPackageIconPath(packageName, forceRefresh: forceRefresh),
        builder: (context, snapshot) {
          final path = snapshot.data;
          if (path == null || path.isEmpty) return _buildDefaultIcon(context);
          final cacheSize = (size * MediaQuery.devicePixelRatioOf(context))
              .ceil();
          return Image.file(
            File(path),
            gaplessPlayback: true,
            width: size,
            height: size,
            cacheWidth: cacheSize,
            cacheHeight: cacheSize,
            errorBuilder: (_, _, _) {
              if (_packageIconPathCache[packageName] == path) {
                _packageIconPathCache.remove(packageName);
              }
              return _buildDefaultIcon(context);
            },
          );
        },
      ),
    );
  }

  Widget _buildDefaultIcon(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        context.resolveIcon(Icons.apps),
        size: size / 2,
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

Future<String?> showPackagePicker(BuildContext context) async {
  await context.dismissKeyboard();
  if (!context.mounted) return null;
  return showSheet<String>(
    context: context,
    props: const SheetProps(isScrollControlled: true, minFraction: 0.58),
    builder: (_, type) => AdaptiveSheetScaffold(
      type: type,
      title: appLocalizations.appAccessControl,
      body: const PackagePickerPanel(),
    ),
  );
}

class PackagePickerPanel extends ConsumerStatefulWidget {
  const PackagePickerPanel({super.key});

  @override
  ConsumerState<PackagePickerPanel> createState() => _PackagePickerPanelState();
}

class _PackagePickerPanelState extends ConsumerState<PackagePickerPanel> {
  bool _ready = false;
  bool _denied = false;
  String _query = '';
  final _queryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (ref.read(packagesProvider).isNotEmpty) {
      _ready = true;
      return;
    }
    final loaded = _loadPackages();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() async {
        final denied = !await loaded;
        if (!mounted) return;
        setState(() {
          _denied = denied || ref.read(packagesProvider).isEmpty;
          _ready = true;
        });
      });
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<bool> _loadPackages() async {
    try {
      if (!await app.hasPackageListPermission()) return false;
      await globalState.appController.getPackages();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Center(
        child: SyncedLoading(size: 40, child: CircularProgressIndicator()),
      );
    }
    if (_denied) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Text(
                appLocalizations.packageListPermissionRequired,
                textAlign: TextAlign.center,
              ),
              FilledButton.tonalIcon(
                onPressed: app.requestPackageListPermission,
                icon: const AppIcon(Icons.settings),
                label: Text(appLocalizations.openSettings),
              ),
            ],
          ),
        ),
      );
    }
    final state = ref.watch(packageListSelectorStateProvider);
    final accessControl = state.accessControl;
    final isAccept = accessControl.mode == AccessControlMode.acceptSelected;
    final active = accessControl.enable;
    final currentList = accessControl.currentList;
    final currentSet = currentList.toSet();
    final all = state.getSortList(active ? currentList : const []);
    final query = _query.trim().toLowerCase();
    final packages = query.isEmpty
        ? all
        : all
              .where(
                (item) =>
                    item.label.toLowerCase().contains(query) ||
                    item.packageName.toLowerCase().contains(query),
              )
              .toList();
    final colorScheme = context.colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await context.dismissKeyboard();
        if (!context.mounted) return;
        Navigator.of(context).pop();
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TvTextField(
              builder: (tv) => TextField(
                focusNode: tv.focusNode,
                readOnly: tv.readOnly,
                showCursor: tv.showCursor,
                controller: _queryController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: appLocalizations.search,
                  prefixIcon: Icon(context.resolveIcon(Icons.search)),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: Icon(context.resolveIcon(Icons.clear)),
                          onPressed: () {
                            _queryController.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
            ),
          ),
          if (active)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Icon(
                    context.resolveIcon(
                      isAccept ? Icons.adjust_outlined : Icons.block_outlined,
                    ),
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${isAccept ? appLocalizations.whitelistMode : appLocalizations.blacklistMode} · ${appLocalizations.selected} ${currentSet.length}',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: packages.isEmpty
                ? NullStatus(label: appLocalizations.noData)
                : ListView.builder(
                    itemCount: packages.length,
                    itemExtent: 72,
                    padding: const EdgeInsets.only(bottom: 24),
                    itemBuilder: (context, index) {
                      final package = packages[index];
                      final inList =
                          active && currentSet.contains(package.packageName);
                      return RepaintBoundary(
                        key: Key(package.packageName),
                        child: ListItem(
                          leading: PackageIcon(
                            packageName: package.packageName,
                          ),
                          title: EmojiText(
                            package.label,
                            style: const TextStyle(
                              overflow: TextOverflow.ellipsis,
                            ),
                            maxLines: 1,
                          ),
                          subtitle: Text(
                            package.packageName,
                            style: const TextStyle(
                              overflow: TextOverflow.ellipsis,
                            ),
                            maxLines: 1,
                          ),
                          trailing: inList
                              ? AppIcon(
                                  isAccept
                                      ? Icons.adjust_outlined
                                      : Icons.block_outlined,
                                  color: colorScheme.primary,
                                )
                              : null,
                          onTap: () async {
                            await context.dismissKeyboard();
                            if (!context.mounted) return;
                            Navigator.of(context).pop(package.packageName);
                          },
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
