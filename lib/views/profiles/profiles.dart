import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/editor.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/profiles/edit_profile.dart';
import 'package:bett_box/views/profiles/merge_profile.dart';
import 'package:bett_box/views/profiles/override_profile.dart';
import 'package:bett_box/views/profiles/scripts.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'add_profile.dart';
import 'nodes.dart';

part 'profiles/profile_item.dart';
part 'profiles/reorder_sheet.dart';

class ProfilesView extends ConsumerStatefulWidget {
  const ProfilesView({super.key});

  @override
  ConsumerState<ProfilesView> createState() => _ProfilesViewState();
}

class _ProfilesViewState extends ConsumerState<ProfilesView>
    with TickerProviderStateMixin {
  static final _expandSlide = Tween<Offset>(
    begin: const Offset(0, -0.16),
    end: Offset.zero,
  );
  static final List<CurveTween> _rowFadeTweens = List<CurveTween>.generate(7, (
    index,
  ) {
    final begin = index * 0.07;
    return CurveTween(
      curve: Interval(begin, begin + 0.58, curve: Curves.easeOutCubic),
    );
  }, growable: false);

  Function? applyConfigDebounce;
  final Set<String> _expanded = {};
  late final AnimationController _expandController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final AnimationController _flashController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  static final _flashCurve = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 25,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.easeIn)),
      weight: 75,
    ),
  ]);
  static const _searchLimit = 12;

  String? _expandingId;
  String _query = '';
  Set<String>? _selectedNodes;
  final _scrollController = ScrollController();
  bool get _showNodes => ref.read(profilesSlideProvider).showNodes;

  void _handleSearch(String value) {
    if (_query == value) return;
    setState(() {
      _query = value;
      if (_selectedNodes != null) _selectedNodes = {};
    });
  }

  void _handleSelectNode(String id) {
    final selected = _selectedNodes;
    if (selected == null) return;
    setState(
      () => _selectedNodes = selected.contains(id)
          ? selected.difference({id})
          : {...selected, id},
    );
  }

  void _handleStartSelect([String? id]) {
    if (system.isAndroid &&
        id != null &&
        ref.read(
          appSettingProvider.select((s) => s.enableNavBarHapticFeedback),
        )) {
      HapticFeedback.mediumImpact();
    }
    setState(() => _selectedNodes = {?id});
  }

  void _handleSelectAllNodes() {
    final selected = _selectedNodes;
    if (selected == null) return;
    final ids = {
      for (final node in filterNodes(ref.read(nodesProvider), _query)) node.id,
    };
    setState(() => _selectedNodes = ids.every(selected.contains) ? {} : ids);
  }

  Future<void> _handleDeleteNodes() async {
    final selected = _selectedNodes;
    if (selected == null || selected.isEmpty) return;
    final deleted = await globalState.appController.deleteNodes(
      selected,
      message: appLocalizations.deleteMultipTip(appLocalizations.node),
    );
    if (!deleted || !mounted) return;
    setState(() => _selectedNodes = null);
  }

  void _handleSearchProfiles(String value) => _handleSearch(value);

  void _handleSearchNodes(String value) => _handleSearch(value);

  void _handleSlideChanged(int index) {
    final showNodes = index == 1;
    if (_showNodes == showNodes) return;
    ref.read(profilesSlideProvider.notifier).show(showNodes);
  }

  void _handleShowAddNode() {
    final context = globalState.navigatorKey.currentState?.context;
    if (context == null) return;
    showEditNode(context);
  }

  void _toggleExpanded(String id) {
    if (system.isAndroid &&
        ref.read(
          appSettingProvider.select((s) => s.enableNavBarHapticFeedback),
        )) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      if (_expanded.remove(id)) {
        if (_expandingId == id) _expandingId = null;
        return;
      }
      _expanded.add(id);
      if (!TickerMode.valuesOf(context).enabled) return;
      _expandingId = id;
      _expandController.forward(from: 0);
    });
  }

  Widget _buildRevealed(Widget child, int row) {
    final animation = _expandController.drive(_rowFadeTweens[math.min(row, 6)]);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: animation.drive(_expandSlide),
        child: child,
      ),
    );
  }

  @override
  void dispose() {
    _expandController.dispose();
    _flashController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildProfileItem(
    Profile profile,
    List<Profile> profiles,
    String? currentProfileId, {
    bool nested = false,
    bool? expanded,
  }) {
    return ProfileItem(
      key: Key(profile.id),
      profile: profile,
      nested: nested,
      expanded: expanded,
      onToggleExpanded: expanded == null
          ? null
          : () => _toggleExpanded(profile.id),
      mergedInto: switch (profiles.bundlesOf(profile.id).firstOrNull) {
        final bundle? => bundle.label ?? bundle.id,
        null => null,
      },
      groupValue: currentProfileId,
      onChanged: (profileId) {
        ref.read(currentProfileIdProvider.notifier).value = profileId;
      },
    );
  }

  List<GridItem> _buildGridItems(
    List<Profile> profiles,
    String? currentProfileId,
    int columns,
    Set<String> folded,
  ) {
    final items = <GridItem>[];
    for (final profile in profiles) {
      if (folded.contains(profile.id)) continue;
      final bundle = profile.bundle;
      if (bundle == null || !bundle.collapsed || bundle.members.isEmpty) {
        items.add(
          GridItem(
            key: ValueKey(profile.id),
            child: _buildProfileItem(profile, profiles, currentProfileId),
          ),
        );
        continue;
      }
      final expanded = _expanded.contains(profile.id);
      items.add(
        GridItem(
          key: ValueKey(profile.id),
          crossAxisCellCount: columns,
          child: _buildProfileItem(
            profile,
            profiles,
            currentProfileId,
            expanded: expanded,
          ),
        ),
      );
    
      final allMembers = [
        for (final member in bundle.members)
          if (profiles.getProfile(member.id) case final target?) target,
      ];
      final selectedRow = allMembers.indexWhere(
        (member) => member.id == currentProfileId,
      );
      final members = [
        for (final (index, member) in allMembers.indexed)
          if (expanded ||
              (selectedRow >= 0 && index ~/ columns == selectedRow ~/ columns))
            member,
      ];
      if (members.isEmpty) continue;
      final revealing = expanded && _expandingId == profile.id;
      var revealed = 0;
      items.add(
        GridItem(
          key: ValueKey('${profile.id}/members'),
          crossAxisCellCount: columns,
          child: _ProfileFold(
            columns: columns,
            children: [
              for (final member in members)
                switch (_buildProfileItem(
                  member,
                  profiles,
                  currentProfileId,
                  nested: true,
                )) {
                  final child when revealing && member.id != currentProfileId =>
                    _buildRevealed(child, revealed++ ~/ columns),
                  final child => child,
                },
            ],
          ),
        ),
      );
    }
    return items;
  }

  void _handleShowAddExtendPage() {
    showExtend(
      globalState.navigatorKey.currentState!.context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          body: AddProfileView(
            context: globalState.navigatorKey.currentState!.context,
          ),
          title: appLocalizations.add,
        );
      },
    );
  }

  Future<void> _updateProfiles() async {
    final profiles = globalState.config.profiles;
    final messages = <String>[];
    final updateProfiles = profiles.map<Future<void>>((profile) async {
      if (profile.type != ProfileType.url) return;
      globalState.appController.setProfile(profile.copyWith(isUpdating: true));
      try {
        await globalState.appController.updateProfile(profile);
      } on Object catch (e) {
        messages.add('${profile.label ?? profile.id}: ${e.formatError}\n');
        globalState.appController.setProfile(
          profile.copyWith(isUpdating: false),
        );
      }
    });
    await Future.wait(updateProfiles);
    if (messages.isNotEmpty) {
      unawaited(
        globalState.showMessage(
          title: appLocalizations.tip,
          message: TextSpan(
            children: [for (final message in messages) TextSpan(text: message)],
          ),
          cancelable: false,
        ),
      );
    }
  }

  Widget _buildSwitchAction() {
    final color = context.colorScheme.secondaryContainer;
    return AnimatedBuilder(
      animation: _flashController,
      builder: (_, child) => IconButton(
        onPressed: () => ref.read(profilesSlideProvider.notifier).toggle(),
        tooltip: _showNodes ? appLocalizations.profiles : appLocalizations.node,
        style: IconButton.styleFrom(
          backgroundColor: color.withValues(
            alpha: _flashCurve.evaluate(_flashController),
          ),
        ),
        icon: child!,
      ),
      child: AppIcon(
        _showNodes ? Icons.description_outlined : Icons.hive_outlined,
      ),
    );
  }

  void _handleSort() {
    final profiles = globalState.config.profiles;
    showSheet(
      context: context,
      builder: (_, type) {
        return _ReorderableSheet<Profile>(
          type: type,
          title: appLocalizations.profilesSort,
          items: profiles,
          keyOf: (profile) => profile.id,
          labelOf: (profile) => profile.label ?? profile.id,
          onSave: globalState.appController.setProfiles,
        );
      },
    );
  }

  void _handleSortNodes() {
    final nodes = ref.read(nodesProvider);
    showSheet(
      context: context,
      builder: (_, type) {
        return _ReorderableSheet<ProxyNode>(
          type: type,
          title: appLocalizations.nodesSort,
          items: nodes,
          keyOf: (node) => node.id,
          labelOf: (node) => node.name,
          onSave: (list) => ref.read(nodesProvider.notifier).value = list,
        );
      },
    );
  }

  List<Widget> _buildActions() {
    if (_selectedNodes != null) {
      return [
        IconButton(
          onPressed: _handleSelectAllNodes,
          tooltip: appLocalizations.selectAll,
          icon: const AppIcon(Icons.select_all_rounded),
        ),
        IconButton(
          onPressed: () => setState(() => _selectedNodes = null),
          tooltip: appLocalizations.cancel,
          icon: const AppIcon(Icons.close_rounded),
        ),
      ];
    }
    return [
      IconButton(
        onPressed: () {
          showExtend(
            context,
            builder: (_, type) {
              return const ScriptsView();
            },
          );
        },
        tooltip: appLocalizations.script,
        icon: Consumer(
          builder: (_, ref, _) {
            final isScriptMode =
                ref.watch(currentProfileScriptProvider) != null ||
                ref.watch(
                  currentProfileProvider.select(
                    (profile) => profile?.isManaged ?? false,
                  ),
                );
            return AppIcon(
              Icons.terminal_outlined,
              color: isScriptMode ? context.colorScheme.primary : null,
            );
          },
        ),
      ),
      _buildSwitchAction(),
      if (_showNodes)
        CommonPopupBox(
          popup: CommonPopupMenu(
            items: [
              PopupMenuItemData(
                icon: Icons.sort,
                label: appLocalizations.sort,
                onPressed: _handleSortNodes,
              ),
              PopupMenuItemData(
                icon: Icons.edit_outlined,
                label: appLocalizations.edit,
                onPressed: _handleStartSelect,
              ),
            ],
          ),
          targetBuilder: (open) => IconButton(
            onPressed: open,
            tooltip: appLocalizations.more,
            icon: const AppIcon(Icons.more_vert),
          ),
        )
      else
        CommonPopupBox(
          popup: CommonPopupMenu(
            items: [
              PopupMenuItemData(
                icon: Icons.sync,
                label: appLocalizations.syncAll,
                onPressed: _updateProfiles,
              ),
              PopupMenuItemData(
                icon: Icons.sort,
                label: appLocalizations.sort,
                onPressed: _handleSort,
              ),
            ],
          ),
          targetBuilder: (open) => IconButton(
            onPressed: open,
            tooltip: appLocalizations.more,
            icon: const AppIcon(Icons.more_vert),
          ),
        ),
    ];
  }

  Widget _buildFAB() {
    final isMobileView = ref.watch(isMobileViewProvider);
    final selected = _selectedNodes;
    final label = _showNodes
        ? appLocalizations.addNode
        : appLocalizations.addProfile;
    final scheme = context.colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        bottom: isMobileView
            ? getFloatingBottomBarFABReserveHeight(context)
            : 0,
      ),
      child: WallpaperFab(
        child: selected != null && _showNodes
            ? FloatingActionButton.extended(
                heroTag: null,
                onPressed: selected.isEmpty ? null : _handleDeleteNodes,
                backgroundColor: Color.alphaBlend(
                  scheme.error.withValues(alpha: 0.14),
                  scheme.surfaceContainerHigh,
                ),
                foregroundColor: scheme.error,
                icon: const AppIcon(Icons.delete_outline),
                label: Text(appLocalizations.delete),
              )
            : FloatingActionButton.extended(
                heroTag: null,
                onPressed: _showNodes
                    ? _handleShowAddNode
                    : _handleShowAddExtendPage,
                icon: const AppIcon(Icons.add),
                label: Text(label),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appSettingProvider.select((state) => state.locale));
    final (:showNodes, :animate) = ref.watch(profilesSlideProvider);
    final nodesEmpty = ref.watch(
      nodesProvider.select((nodes) => nodes.isEmpty),
    );
    final searchable = showNodes
        ? ref.watch(
            nodesProvider.select((nodes) => nodes.length > _searchLimit),
          )
        : ref.watch(
            profilesProvider.select(
              (profiles) => profiles.length > _searchLimit,
            ),
          );
    ref.listen(profilesSlideProvider, (prev, next) {
      if (prev?.showNodes == next.showNodes) return;
      if (_selectedNodes != null) setState(() => _selectedNodes = null);
      _handleSearch('');
      if (!next.animate) return;
      _flashController.forward(from: 0);
    });
    ref.listen(
      profilesProvider.select((profiles) => profiles.length > _searchLimit),
      (_, next) {
        if (!next && !_showNodes) _handleSearch('');
      },
    );
    ref.listen(nodesProvider.select((nodes) => nodes.length > _searchLimit), (
      _,
      next,
    ) {
      if (!next && _showNodes) _handleSearch('');
    });
    final selected = showNodes ? _selectedNodes : null;
    return PopScope(
      canPop: selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _selectedNodes = null);
      },
      child: CommonScaffold(
        title: selected != null
            ? appLocalizations.selectedCountTitle(selected.length)
            : showNodes
            ? appLocalizations.node
            : appLocalizations.profiles,
        floatingActionButton: _buildFAB(),
        searchState: searchable
            ? AppBarSearchState(
                onSearch: showNodes
                    ? _handleSearchNodes
                    : _handleSearchProfiles,
              )
            : null,
        actions: _buildActions(),
        body: SlidePages(
          index: showNodes ? 1 : 0,
          animate: animate,
          scrollable: !(system.isAndroid && nodesEmpty && !showNodes),
          onChanged: _handleSlideChanged,
          children: [
            _buildProfiles(showNodes ? '' : _query),
            if (showNodes)
              NodesBody(
                query: _query,
                selected: selected,
                onSelect: _handleSelectNode,
                onLongPress: _handleStartSelect,
              )
            else
              const NodesBody(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfiles(String query) {
    final keyword = query.toLowerCase();
    return ActiveConsumer(
      builder: (_, ref) {
        final profilesSelectorState = ref.watch(profilesSelectorStateProvider);
        final isMobileView = ref.watch(isMobileViewProvider);
        final profiles = profilesSelectorState.profiles;
        if (profiles.isEmpty) {
          return NullStatus(
            label: appLocalizations.nullProfileDesc,
            icon: Icons.description_outlined,
          );
        }
        final matches = keyword.isEmpty
            ? null
            : [
                for (final profile in profiles)
                  if ((profile.label ?? profile.id).toLowerCase().contains(
                    keyword,
                  ))
                    profile,
              ];
        if (matches != null && matches.isEmpty) {
          return NullStatus(label: appLocalizations.noData, icon: Icons.search);
        }
        final folded = matches == null
            ? profiles.collapsedMemberIds
            : const <String>{};
        final topLevel =
            matches?.length ??
            profiles.where((profile) => !folded.contains(profile.id)).length;
        final roomyColumns = ref.watch(
          viewWidthProvider.select(utils.getProfilesRoomyColumns),
        );
        final mergedMemberCount = matches == null
            ? profiles.fold<int>(0, (maxCount, profile) {
                if (folded.contains(profile.id)) return maxCount;
                final bundle = profile.bundle;
                if (bundle == null ||
                    !bundle.collapsed ||
                    bundle.members.isEmpty) {
                  return maxCount;
                }
                final count = bundle.members
                    .where((member) => profiles.getProfile(member.id) != null)
                    .length;
                return math.max(maxCount, count).toInt();
              })
            : 0;
        final columnLimit = (mergedMemberCount > 0
                ? mergedMemberCount
                : topLevel)
            .clamp(1, 3)
            .toInt();
        final widthColumns = system.isAndroid
            ? roomyColumns
            : profilesSelectorState.columns;
        final columns = isMobileView
            ? 1
            : math.min(widthColumns, columnLimit).toInt();
        final currentProfileId = profilesSelectorState.currentProfileId;
        final items = matches == null
            ? _buildGridItems(profiles, currentProfileId, columns, folded)
            : [
                for (final profile in matches)
                  GridItem(
                    key: ValueKey(profile.id),
                    child: _buildProfileItem(
                      profile,
                      profiles,
                      currentProfileId,
                    ),
                  ),
              ];
        return ScrollEdgeRise(
          builder: (context, rise) {
            final padding = EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16 + rise,
              bottom:
                  (folded.isNotEmpty || topLevel % columns == 0 ? 88 : 16) +
                  (isMobileView
                      ? getFloatingBottomBarReserveHeight(context)
                      : 0),
            );
            return CommonScrollBar(
              controller: _scrollController,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: columns == 1
                      ? ListView.separated(
                          key: profilesStoreKey,
                          controller: _scrollController,
                          padding: padding,
                          itemCount: items.length,
                          itemBuilder: (_, index) => KeyedSubtree(
                            key: items[index].key,
                            child: items[index].child,
                          ),
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                        )
                      : SingleChildScrollView(
                          key: profilesStoreKey,
                          controller: _scrollController,
                          padding: padding,
                          child: Grid(
                            rowAligned: true,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            crossAxisCount: columns,
                            children: items,
                          ),
                        ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ProfileFold extends StatelessWidget {
  final int columns;
  final List<Widget> children;

  const _ProfileFold({required this.columns, required this.children});

  @override
  Widget build(BuildContext context) {
    const spacing = 14.0;
    final color = context.colorScheme.outlineVariant;
    return Grid(
      rowAligned: true,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      crossAxisCount: columns,
      children: [
        for (final (index, child) in children.indexed)
          GridItem(
            child: columns > 1
                ? child
                : CustomPaint(
                    painter: _BranchPainter(
                      color: color,
                      top: index == 0 ? 0 : spacing,
                      last: index == children.length - 1,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: child,
                    ),
                  ),
          ),
      ],
    );
  }
}

class _BranchPainter extends CustomPainter {
  final Color color;
  final double top;
  final bool last;

  const _BranchPainter({
    required this.color,
    required this.top,
    required this.last,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const x = 7.0;
    const radius = 12.0;
    final center = size.height / 2;
    final path = Path()
      ..moveTo(x, -top)
      ..lineTo(x, center - radius)
      ..arcToPoint(
        Offset(x + radius, center),
        radius: const Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo(20, center);
    if (!last) {
      path
        ..moveTo(x, center - radius)
        ..lineTo(x, size.height);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_BranchPainter oldDelegate) =>
      color != oldDelegate.color ||
      top != oldDelegate.top ||
      last != oldDelegate.last;
}
