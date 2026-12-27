import 'dart:async';
import 'dart:math';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/profiles/add_rule_dialog.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OverrideProfileView extends StatefulWidget with WallpaperProfilesTarget {
  final String profileId;

  const OverrideProfileView({super.key, required this.profileId});

  @override
  State<OverrideProfileView> createState() => _OverrideProfileViewState();
}

class _OverrideProfileViewState extends State<OverrideProfileView> {
  final _controller = ScrollController();
  double _currentMaxWidth = 0;
  bool _initialized = false;

  void _initState(WidgetRef ref) {
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() async {
        final rawConfig = await globalState.getProfileSnippet(
          widget.profileId,
          effective: true,
        );
        if (!mounted) return;
        final snippet = ClashConfigSnippet.fromJson(rawConfig);
        final (managed, sharedRules) = _readShared(ref);
        final overrideData = _withShared(
          ref.read(getProfileOverrideDataProvider(widget.profileId)),
          sharedRules,
        );
        ref
            .read(profileOverrideStateProvider.notifier)
            .updateState(
              (state) => state.copyWith(
                snippet: snippet,
                overrideData: overrideData,
                managed: managed,
                sharedRules: {for (final rule in sharedRules) rule.id},
                nodes: globalState.appController.ruleNodeTargets(
                  widget.profileId,
                  snippet,
                  managed: managed,
                ),
              ),
            );
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  (bool, List<Rule>) _readShared(WidgetRef ref) {
    final managed =
        ref.read(profilesProvider).getProfile(widget.profileId)?.isManaged ??
        false;
    return (
      managed,
      managed ? ref.read(managedSettingProvider).rules : const <Rule>[],
    );
  }

  OverrideData? _withShared(OverrideData? overrideData, List<Rule> shared) {
    if (overrideData == null || shared.isEmpty) return overrideData;
    return overrideData.copyWith(
      rule: overrideData.rule.updateRules((rules) => [...rules, ...shared]),
    );
  }

  void _handleSave(WidgetRef ref, OverrideData overrideData) {
    final (managed, sharedIds) = ref.read(
      profileOverrideStateProvider.select(
        (state) => (state.managed, state.sharedRules),
      ),
    );
    final own = <Rule>[];
    final shared = <Rule>[];
    for (final rule in overrideData.rule.rules) {
      (managed && sharedIds.contains(rule.id) ? shared : own).add(rule);
    }
    ref
        .read(profilesProvider.notifier)
        .updateProfile(
          widget.profileId,
          (state) => state.copyWith(
            overrideData: overrideData.copyWith(
              rule: overrideData.rule.updateRules((_) => own),
            ),
          ),
        );
    if (managed) {
      ref
          .read(managedSettingProvider.notifier)
          .updateState((state) => state.copyWith(rules: shared));
    }
    ref
        .read(profileOverrideStateProvider.notifier)
        .updateState(
          (state) => state.copyWith(
            overrideData: overrideData.copyWith(
              rule: overrideData.rule.updateRules((_) => [...own, ...shared]),
            ),
            sharedRules: {for (final rule in shared) rule.id},
          ),
        );
    globalState.appController.setupClashConfigDebounce();
  }

  Future<void> _handleDelete(WidgetRef ref) async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        text: appLocalizations.deleteMultipTip(appLocalizations.rule),
      ),
      confirmText: appLocalizations.delete,
    );
    if (res != true) {
      return;
    }
    final selectedRules = ref.read(
      profileOverrideStateProvider.select((state) => state.selectedRules),
    );
    ref.read(profileOverrideStateProvider.notifier).updateState((state) {
      final overrideData = state.overrideData;
      if (overrideData == null) return state;
      final overrideRule = overrideData.rule.updateRules(
        (rules) =>
            List.from(rules.where((item) => !selectedRules.contains(item.id))),
      );
      return state.copyWith(
        overrideData: overrideData.copyWith(rule: overrideRule),
      );
    });
    ref
        .read(profileOverrideStateProvider.notifier)
        .updateState(
          (state) => state.copyWith(
            selectedRules: {},
            sharedRules: state.sharedRules.difference(selectedRules),
          ),
        );
  }

  Widget _buildContent() {
    return Consumer(
      builder: (_, ref, child) {
        final isInit = ref.watch(
          profileOverrideStateProvider.select(
            (state) => state.snippet != null && state.overrideData != null,
          ),
        );
        if (!isInit) {
          return const Center(
            child: SyncedLoading(size: 40, child: CircularProgressIndicator()),
          );
        }
        return FadeBox(child: child ?? const SizedBox());
      },
      child: LayoutBuilder(
        builder: (_, constraints) {
          _currentMaxWidth = constraints.maxWidth - 66;
          return ScrollEdgeRise(
            builder: (_, rise) => CommonScrollBar(
              controller: _controller,
              child: CustomScrollView(
                controller: _controller,
                scrollCacheExtent: const ScrollCacheExtent.pixels(500),
                slivers: [
                  SliverToBoxAdapter(child: SizedBox(height: 8 + rise)),
                  SliverToBoxAdapter(child: SizedBox(height: 8)),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(child: OverrideSwitch()),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(left: 8, right: 8),
                      child: RuleTitle(profileId: widget.profileId),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 0,
                    ),
                    sliver: RuleContent(maxWidth: _currentMaxWidth),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        profileOverrideStateProvider.overrideWith(() => ProfileOverrideState()),
      ],
      child: Consumer(
        builder: (_, ref, child) {
          _initState(ref);
          return child ?? const SizedBox();
        },
        child: Consumer(
          builder: (_, ref, _) {
            final selectCount = ref.watch(
              profileOverrideStateProvider.select(
                (state) => state.selectedRules.length,
              ),
            );
            final isSelectMode = selectCount != 0;
            final managed = ref.watch(
              profilesProvider.select(
                (state) =>
                    state.getProfile(widget.profileId)?.isManaged ?? false,
              ),
            );
            final sharedRules = managed
                ? ref.watch(
                    managedSettingProvider.select((state) => state.rules),
                  )
                : const <Rule>[];
            final overrideData = _withShared(
              ref.watch(getProfileOverrideDataProvider(widget.profileId)),
              sharedRules,
            );
            final newOverrideData = ref.watch(
              profileOverrideStateProvider.select(
                (state) => state.overrideData,
              ),
            );
            final newSharedRules = ref.watch(
              profileOverrideStateProvider.select((state) => state.sharedRules),
            );
            final equals =
                overrideData == newOverrideData &&
                setEquals({
                  for (final rule in sharedRules) rule.id,
                }, newSharedRules);
            final hasUnsavedChanges =
                !isSelectMode && !equals && newOverrideData != null;

            return CommonPopScope(
              onPop: () async {
                if (!hasUnsavedChanges) {
                  return true;
                }
                final res = await globalState.showMessage(
                  message: TextSpan(text: appLocalizations.saveChanges),
                );
                if (res == null) {
                  return false;
                }
                if (res == true && context.mounted) {
                  _handleSave(ref, newOverrideData);
                }
                return true;
              },
              child: CommonScaffold(
                title: appLocalizations.override,
                body: _buildContent(),
                actions: [
                  if (hasUnsavedChanges)
                    IconButton(
                      onPressed: () async {
                        final res = await globalState.showMessage(
                          message: TextSpan(text: appLocalizations.saveChanges),
                        );
                        if (res != true) {
                          return;
                        }
                        _handleSave(ref, newOverrideData);
                      },
                      tooltip: appLocalizations.save,
                      icon: AppIcon(Icons.save),
                    ),
                  if (selectCount > 0)
                    IconButton(
                      onPressed: () {
                        _handleDelete(ref);
                      },
                      tooltip: appLocalizations.delete,
                      icon: AppIcon(Icons.delete),
                    ),
                ],
                editState: AppBarEditState(
                  editCount: selectCount,
                  onExit: () {
                    ref
                        .read(profileOverrideStateProvider.notifier)
                        .updateState(
                          (state) => state.copyWith(selectedRules: {}),
                        );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class OverrideSwitch extends ConsumerWidget {
  const OverrideSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enable = ref.watch(
      profileOverrideStateProvider.select(
        (state) => state.overrideData?.enable,
      ),
    );
    return CommonCard(
      onPressed: () {},
      type: CommonCardType.filled,
      radius: 18,
      child: ListItem.switchItem(
        padding: const EdgeInsets.only(left: 16, right: 16),
        title: Text(appLocalizations.enableOverride),
        delegate: SwitchDelegate(
          value: enable ?? false,
          onChanged: (value) {
            ref.read(profileOverrideStateProvider.notifier).updateState((
              state,
            ) {
              final data = state.overrideData;
              if (data == null) return state;
              return state.copyWith(overrideData: data.copyWith(enable: value));
            });
          },
        ),
      ),
    );
  }
}

class RuleTitle extends ConsumerWidget {
  final String profileId;

  const RuleTitle({super.key, required this.profileId});

  @override
  Widget build(BuildContext context, ref) {
    final (isSelectMode, isSelectAll) = ref.watch(
      profileOverrideStateProvider.select((state) {
        final overrideRule = state.overrideData?.rule;
        final rules = overrideRule?.rules ?? [];
        return (
          state.selectedRules.isNotEmpty,
          rules.isNotEmpty &&
              rules.every((item) => state.selectedRules.contains(item.id)),
        );
      }),
    );
    return FilledButtonTheme(
      data: FilledButtonThemeData(
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
          visualDensity: VisualDensity.compact,
        ),
      ),
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: ButtonStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.zero),
            visualDensity: VisualDensity.compact,
            iconSize: WidgetStatePropertyAll(20),
          ),
        ),
        child: ListHeader(
          title: appLocalizations.rule,
          subTitle: appLocalizations.addedOriginRules,
          space: 8,
          actions: [
            !isSelectMode
                ? FilledButton.tonal(
                    onPressed: () {
                      _handleAddOrUpdate(ref);
                    },
                    child: Text(appLocalizations.add),
                  )
                : isSelectAll
                ? FilledButton(
                    onPressed: () {
                      ref
                          .read(profileOverrideStateProvider.notifier)
                          .updateState(
                            (state) => state.copyWith(selectedRules: {}),
                          );
                    },
                    child: Text(appLocalizations.selectAll),
                  )
                : FilledButton.tonal(
                    onPressed: () {
                      ref
                          .read(profileOverrideStateProvider.notifier)
                          .updateState(
                            (state) => state.copyWith(
                              selectedRules:
                                  state.overrideData?.rule.rules
                                      .map((item) => item.id)
                                      .toSet() ??
                                  {},
                            ),
                          );
                    },
                    child: Text(appLocalizations.selectAll),
                  ),
          ],
        ),
      ),
    );
  }
}

class _RuleParts {
  final RuleCategory category;
  final String type;
  final String content;
  final String target;
  final List<String> flags;

  const _RuleParts({
    required this.category,
    required this.type,
    required this.content,
    required this.target,
    required this.flags,
  });

  static final _partsCache = Expando<_RuleParts>();

  static _RuleParts of(Rule rule) {
    final cached = _partsCache[rule];
    if (cached != null) return cached;
    final parts = _RuleParts.parse(rule.value);
    _partsCache[rule] = parts;
    return parts;
  }

  factory _RuleParts.parse(String value) {
    final raw = value.trim();
    final index = raw.indexOf(',');
    final parsed = ParsedRule.parseString(raw);
    return _RuleParts(
      category: parsed.ruleAction.category,
      type: index == -1 ? raw : raw.substring(0, index).trim(),
      content: parsed.content ?? parsed.ruleProvider ?? '',
      target: parsed.ruleTarget ?? parsed.subRule ?? '',
      flags: [if (parsed.src) 'src', if (parsed.noResolve) 'no-resolve'],
    );
  }

  bool canMerge(_RuleParts other) =>
      category != RuleCategory.other &&
      type == other.type &&
      target == other.target &&
      listEquals(flags, other.flags);
}

const _maxPreviewCount = 3;

List<List<Rule>> _mergeRules(List<Rule> rules, Set<String> sharedRules) {
  final groups = <List<Rule>>[];
  for (final rule in rules) {
    final previous = groups.lastOrNull?.last;
    if (previous != null &&
        sharedRules.contains(previous.id) == sharedRules.contains(rule.id) &&
        _RuleParts.of(previous).canMerge(_RuleParts.of(rule))) {
      groups.last.add(rule);
    } else {
      groups.add([rule]);
    }
  }
  return groups;
}

class RuleRow extends StatefulWidget {
  const RuleRow({
    super.key,
    required this.rules,
    required this.index,
    required this.isSelected,
    required this.isShared,
    required this.isSelectMode,
    required this.onEdit,
    required this.onTab,
  });

  final List<Rule> rules;
  final int index;
  final bool isSelected;
  final bool isShared;
  final bool isSelectMode;
  final VoidCallback onEdit;
  final VoidCallback onTab;

  @override
  State<RuleRow> createState() => _RuleRowState();
}

class _RuleRowState extends State<RuleRow> {
  static const _longPressDelay = kLongPressTimeout;

  Timer? _hapticTimer;
  Offset? _pressOrigin;
  double _slop = kTouchSlop;
  int? _iconDragPointer;
  bool _hovered = false;

  @override
  void dispose() {
    _cancelHaptic();
    super.dispose();
  }

  void _cancelHaptic() {
    _hapticTimer?.cancel();
    _hapticTimer = null;
    _pressOrigin = null;
  }

  void _startDrag(
    PointerDownEvent event,
    MultiDragGestureRecognizer recognizer,
  ) {
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    SliverReorderableList.maybeOf(context)?.startItemDragReorder(
      index: widget.index,
      event: event,
      recognizer: recognizer..gestureSettings = settings,
    );
  }

  void _handleCardPointerDown(PointerDownEvent event) {
    if (!widget.isSelectMode || event.pointer == _iconDragPointer) {
      return;
    }
    _cancelHaptic();
    _pressOrigin = event.position;
    _slop = computeHitSlop(
      event.kind,
      MediaQuery.maybeGestureSettingsOf(context),
    );
    _hapticTimer = Timer(_longPressDelay, HapticFeedback.selectionClick);
    _startDrag(event, DelayedMultiDragGestureRecognizer());
  }

  void _handleIconPointerDown(PointerDownEvent event) {
    _iconDragPointer = event.pointer;
    _startDrag(event, ImmediateMultiDragGestureRecognizer());
  }

  void _handlePointerMove(PointerMoveEvent event) {
    final origin = _pressOrigin;
    if (origin != null && (event.position - origin).distance > _slop) {
      _cancelHaptic();
    }
  }

  void _handlePointerEnd(PointerEvent event) {
    _cancelHaptic();
    _iconDragPointer = null;
  }

  void _handleTap() {
    if (widget.isSelectMode) {
      widget.onTab();
    } else {
      widget.onEdit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final showControls = widget.isSelectMode || _hovered;
    final parts = _RuleParts.of(widget.rules.first);
    final count = widget.rules.length;
    final contentStyle = context.textTheme.bodyMedium?.toJetBrainsMono;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (!_hovered) {
          setState(() => _hovered = true);
        }
      },
      onExit: (_) {
        if (_hovered) {
          setState(() => _hovered = false);
        }
      },
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: CommonCard(
            elevated: false,
            padding: EdgeInsets.zero,
            radius: 18,
            type: CommonCardType.filled,
            isSelected: widget.isSelected,
            onPressed: _handleTap,
            onLongPress: widget.isSelectMode ? null : widget.onTab,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _handleCardPointerDown,
              onPointerMove: _handlePointerMove,
              onPointerUp: _handlePointerEnd,
              onPointerCancel: _handlePointerEnd,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 24,
                      child: Row(
                        spacing: 6,
                        children: [
                          Expanded(
                            child: Row(
                              spacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.colorScheme.primary
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    parts.type,
                                    maxLines: 1,
                                    style: context.textTheme.labelSmall
                                        ?.copyWith(
                                          color: context.colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                if (parts.target.isNotEmpty) ...[
                                  AppIcon(
                                    Icons.arrow_right_alt,
                                    size: 16,
                                    color: context.colorScheme.outline,
                                  ),
                                  Flexible(
                                    child: EmojiText(
                                      parts.target,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.textTheme.labelLarge
                                          ?.copyWith(
                                            color: context
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                ],
                                if (widget.isShared)
                                  Tooltip(
                                    message: appLocalizations.applyToAllManaged,
                                    child: AppIcon(
                                      Icons.public,
                                      size: 16,
                                      color: context.colorScheme.primary,
                                    ),
                                  ),
                                for (final flag in parts.flags)
                                  Text(
                                    flag,
                                    maxLines: 1,
                                    style: context.textTheme.labelSmall
                                        ?.copyWith(
                                          color: context
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                              ],
                            ),
                          ),
                          if (showControls) ...[
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: ExcludeSemantics(
                                excluding: widget.isSelectMode,
                                child: Checkbox(
                                  shape: const CircleBorder(),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  value: widget.isSelected,
                                  onChanged: (_) => widget.onTab(),
                                ),
                              ),
                            ),
                            Listener(
                              behavior: HitTestBehavior.opaque,
                              onPointerDown: _handleIconPointerDown,
                              child: Tooltip(
                                message: appLocalizations.sort,
                                child: InkResponse(
                                  onTap: _handleTap,
                                  mouseCursor: SystemMouseCursors.move,
                                  radius: 16,
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: AppIcon(
                                      Icons.drag_indicator,
                                      size: 20,
                                      color: context.colorScheme.outline,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (parts.content.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: count == 1
                            ? EmojiText(parts.content, style: contentStyle)
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final (index, rule)
                                      in widget.rules
                                          .take(_maxPreviewCount)
                                          .indexed)
                                    Row(
                                      spacing: 8,
                                      children: [
                                        Expanded(
                                          child: EmojiText(
                                            _RuleParts.of(rule).content,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: contentStyle,
                                          ),
                                        ),
                                        if (count > _maxPreviewCount &&
                                            index == _maxPreviewCount - 1)
                                          Text(
                                            appLocalizations.ruleCount(count),
                                            style: context.textTheme.labelSmall
                                                ?.copyWith(
                                                  color: context
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                      ],
                                    ),
                                ],
                              ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RuleContent extends ConsumerWidget {
  final double maxWidth;

  const RuleContent({super.key, required this.maxWidth});

  void _handleSelect(WidgetRef ref, List<Rule> rules) {
    final ids = {for (final rule in rules) rule.id};
    ref.read(profileOverrideStateProvider.notifier).updateState((state) {
      final selectedRules = state.selectedRules;
      return state.copyWith(
        selectedRules: selectedRules.containsAll(ids)
            ? selectedRules.difference(ids)
            : selectedRules.union(ids),
      );
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (rules, selectedRules, sharedRules) = ref.watch(
      profileOverrideStateProvider.select((state) {
        final overrideRule = state.overrideData?.rule;
        return (
          overrideRule?.rules ?? [],
          state.selectedRules,
          state.sharedRules,
        );
      }),
    );
    final isSelectMode = selectedRules.isNotEmpty;
    if (rules.isEmpty) {
      return SliverToBoxAdapter(
        child: SizedBox(
          height: 300,
          child: Center(child: Text(appLocalizations.noData)),
        ),
      );
    }
    final groups = _mergeRules(rules, sharedRules);
    return CacheItemExtentSliverReorderableList(
      tag: CacheTag.rules,
      itemBuilder: (context, index) {
        final group = groups[index];
        final rule = group.first;
        return RuleRow(
          key: ObjectKey(rule),
          rules: group,
          index: index,
          isSelected: group.every((item) => selectedRules.contains(item.id)),
          isShared: sharedRules.contains(rule.id),
          isSelectMode: isSelectMode,
          onEdit: () {
            _handleAddOrUpdate(ref, group);
          },
          onTab: () {
            _handleSelect(ref, group);
          },
        );
      },
      proxyDecorator: proxyDecorator,
      itemCount: groups.length,
      onReorder: (oldIndex, newIndex) {
        if (oldIndex < newIndex) {
          newIndex -= 1;
        }
        final newGroups = List.of(groups);
        newGroups.insert(newIndex, newGroups.removeAt(oldIndex));
        final newRules = [for (final group in newGroups) ...group];
        ref.read(profileOverrideStateProvider.notifier).updateState((state) {
          final data = state.overrideData;
          if (data == null) return state;
          return state.copyWith(
            overrideData: data.copyWith(
              rule: data.rule.updateRules((_) => newRules),
            ),
          );
        });
      },
      keyBuilder: (int index) {
        return groups[index]
            .take(_maxPreviewCount)
            .map((rule) => rule.value)
            .join('\n');
      },
      itemExtentBuilder: (index) {
        final group = groups[index];
        var extent = 66.0;
        for (final rule in group.take(_maxPreviewCount)) {
          final content = _RuleParts.of(rule).content;
          if (content.isEmpty) return 60;
          extent += globalState.measure
              .computeTextSize(
                Text(
                  content,
                  maxLines: group.length > 1 ? 1 : null,
                  style: context.textTheme.bodyMedium?.toJetBrainsMono,
                ),
                maxWidth: maxWidth,
              )
              .height;
        }
        return extent;
      },
    );
  }
}

Future<void> _handleAddOrUpdate(
  WidgetRef ref, [
  List<Rule> rules = const [],
]) async {
  final (managed, shared, nodes) = ref.read(
    profileOverrideStateProvider.select(
      (state) => (
        state.managed,
        rules.isNotEmpty && state.sharedRules.contains(rules.first.id),
        state.nodes,
      ),
    ),
  );
  final result = await globalState
      .showAdaptiveSheet<({List<Rule> rules, bool shared})>(
        child: AddRuleDialog(
          rules: rules,
          shared: managed ? shared : null,
          nodes: nodes,
          snippet: ref.read(
            profileOverrideStateProvider.select((state) => state.snippet!),
          ),
        ),
      );
  if (result == null) {
    return;
  }
  final previousIds = {for (final item in rules) item.id};
  ref.read(profileOverrideStateProvider.notifier).updateState((state) {
    final model = state.copyWith.overrideData!(
      rule: state.overrideData!.rule.updateRules((current) {
        final index = max(
          0,
          current.indexWhere((item) => previousIds.contains(item.id)),
        );
        return [
          ...current.take(index),
          ...result.rules,
          for (final item in current.skip(index))
            if (!previousIds.contains(item.id)) item,
        ];
      }),
    );
    return model.copyWith(
      sharedRules: {
        ...state.sharedRules.difference(previousIds),
        if (result.shared)
          for (final item in result.rules) item.id,
      },
    );
  });
}
