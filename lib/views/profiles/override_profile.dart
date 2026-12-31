import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/sync/merge.dart';
import 'package:bett_box/views/profiles/add_rule_dialog.dart';
import 'package:bett_box/views/profiles/rule_draft.dart';
import 'package:bett_box/widgets/widgets.dart';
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
  final _editorOverride = profileOverrideStateProvider.overrideWith(
    ProfileOverrideState.new,
  );
  double _currentMaxWidth = 0;
  bool _initialized = false;
  bool _unavailable = false;
  bool _saving = false;
  ProfileOverrideStateModel? _base;

  void _initState(WidgetRef ref) {
    if (_initialized) return;
    _initialized = true;
    final store = ProviderScope.containerOf(ref.context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() async {
        final rawConfig = await globalState.getProfileSnippet(
          widget.profileId,
          effective: true,
        );
        if (!mounted) return;
        final snippet = ClashConfigSnippet.fromJson(rawConfig);
        final base = readRuleDraft(store, widget.profileId);
        if (base == null) {
          setState(() => _unavailable = true);
          return;
        }
        _base = base;
        ref
            .read(profileOverrideStateProvider.notifier)
            .updateState(
              (_) => base.copyWith(
                snippet: snippet,
                nodes: globalState.appController.ruleNodeTargets(
                  widget.profileId,
                  snippet,
                  managed: base.managed,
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

  Future<bool> _handleSave(WidgetRef ref, {bool leaving = false}) async {
    final base = _base;
    if (base == null || _saving) return false;
    final store = ProviderScope.containerOf(ref.context, listen: false);
    final draft = store.read(profileOverrideStateProvider);
    final l = appLocalizations;
    _saving = true;
    try {
      final save = await globalState.showCommonDialog<bool>(
        child: Builder(
          builder: (context) => CommonDialog(
            title: l.saveChanges,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.cancel),
              ),
              if (leaving)
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l.syncDraftDiscard),
                ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l.save),
              ),
            ],
          ),
        ),
      );
      if (!mounted || save == null) return false;
      if (ruleDraftChanged(draft, store.read(profileOverrideStateProvider))) {
        globalState.showNotifier(l.syncStaleError);
        return false;
      }
      if (!save) return leaving;
      final result = await saveRuleDraft(
        store: store,
        profileId: widget.profileId,
        base: base,
        choose: _chooseRule,
      );
      if (!mounted) return false;
      switch (result) {
        case RuleSave.cancelled:
          return false;
        case RuleSave.unavailable:
          globalState.showNotifier(l.syncDraftUnavailable);
          return false;
        case RuleSave.invalid:
          globalState.showNotifier(l.syncDataError);
          return false;
        case RuleSave.stale:
          globalState.showNotifier(l.syncStaleError);
          return false;
        case RuleSave.saved:
        case RuleSave.unchanged:
          setState(() => _base = store.read(profileOverrideStateProvider));
          if (result == RuleSave.saved) {
            globalState.appController.setupClashConfigDebounce();
          }
          return true;
      }
    } finally {
      _saving = false;
    }
  }

  Future<bool?> _chooseRule(
    SyncConflict conflict,
    ProfileOverrideStateModel draft,
    ProfileOverrideStateModel latest,
  ) async {
    final l = appLocalizations;
    String describe(Object? value, ProfileOverrideStateModel state) {
      if (identical(value, syncMissing)) return l.syncRemoved;
      if (value is SyncDoc) {
        final scope = value['shared'] == true ? l.applyToAllManaged : l.profile;
        return '$scope · ${value['value']}';
      }
      if (value is List<Object?>) {
        final rules = {
          for (final rule in state.overrideData!.rule.rules)
            rule.id: rule.value,
        };
        return [
          for (final (index, id) in value.indexed)
            if (rules[id] case final rule?) '${index + 1}. $rule',
        ].join('\n');
      }
      if (value is bool) return value ? l.enabled : l.disabled;
      return value as String;
    }

    final choice = await globalState.showCommonDialog<bool>(
      child: Builder(
        builder: (context) => CommonDialog(
          title: conflict.path.endsWith('/#order')
              ? l.syncOrderChanged
              : l.syncConflict,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.cancel),
            ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.syncDraftChanged),
              if (!identical(conflict.base, syncMissing))
                ListTile(
                  title: Text(l.syncBefore),
                  subtitle: Text(describe(conflict.base, _base!)),
                ),
              for (final (local, label, value, state) in [
                (true, l.syncDraftKeep, conflict.local, draft),
                (false, l.syncDraftLatest, conflict.remote, latest),
              ])
                ListTile(
                  title: Text(label),
                  subtitle: Text(describe(value, state)),
                  onTap: () => Navigator.of(context).pop(local),
                ),
            ],
          ),
        ),
      ),
    );
    return mounted ? choice : null;
  }

  Future<void> _handleDelete(WidgetRef ref) async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        text: appLocalizations.deleteMultipTip(appLocalizations.rule),
      ),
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
    if (_unavailable) {
      return Center(child: Text(appLocalizations.syncDraftUnavailable));
    }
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
      overrides: [_editorOverride],
      child: Consumer(
        builder: (_, ref, child) {
          _initState(ref);
          return child ?? const SizedBox();
        },
        child: Consumer(
          builder: (_, ref, _) {
            final draft = ref.watch(profileOverrideStateProvider);
            final selectCount = draft.selectedRules.length;
            final base = _base;
            final hasUnsavedChanges =
                base != null && ruleDraftChanged(base, draft);

            return CommonPopScope(
              onPop: () async {
                if (selectCount > 0 || _saving) return false;
                if (!hasUnsavedChanges) return true;
                return _handleSave(ref, leaving: true);
              },
              child: CommonScaffold(
                title: appLocalizations.override,
                body: _buildContent(),
                actions: [
                  if (hasUnsavedChanges && selectCount == 0)
                    IconButton(
                      onPressed: () => _handleSave(ref),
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
  final String type;
  final String content;
  final String target;
  final List<String> flags;

  const _RuleParts({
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
      type: index == -1 ? raw : raw.substring(0, index).trim(),
      content: parsed.content ?? parsed.ruleProvider ?? '',
      target: parsed.ruleTarget ?? parsed.subRule ?? '',
      flags: [if (parsed.src) 'src', if (parsed.noResolve) 'no-resolve'],
    );
  }
}

class RuleRow extends StatefulWidget {
  const RuleRow({
    super.key,
    required this.rule,
    required this.index,
    required this.isSelected,
    required this.isShared,
    required this.isSelectMode,
    required this.onEdit,
    required this.onTab,
  });

  final Rule rule;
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
    final parts = _RuleParts.of(widget.rule);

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
                                          color: context.colorScheme.outline,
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
                        child: EmojiText(
                          parts.content,
                          style: context.textTheme.bodyMedium?.toJetBrainsMono,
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

  void _handleSelect(WidgetRef ref, String ruleId) {
    ref.read(profileOverrideStateProvider.notifier).updateState((state) {
      final newSelectedRules = Set<String>.from(state.selectedRules);
      if (newSelectedRules.contains(ruleId)) {
        newSelectedRules.remove(ruleId);
      } else {
        newSelectedRules.add(ruleId);
      }
      return state.copyWith(selectedRules: newSelectedRules);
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
    return CacheItemExtentSliverReorderableList(
      tag: CacheTag.rules,
      itemBuilder: (context, index) {
        final rule = rules[index];
        return RuleRow(
          key: ObjectKey(rule),
          rule: rule,
          index: index,
          isSelected: selectedRules.contains(rule.id),
          isShared: sharedRules.contains(rule.id),
          isSelectMode: isSelectMode,
          onEdit: () {
            _handleAddOrUpdate(ref, rule);
          },
          onTab: () {
            _handleSelect(ref, rule.id);
          },
        );
      },
      proxyDecorator: proxyDecorator,
      itemCount: rules.length,
      onReorder: (oldIndex, newIndex) {
        if (oldIndex < newIndex) {
          newIndex -= 1;
        }
        final newRules = List<Rule>.from(rules);
        final item = newRules.removeAt(oldIndex);
        newRules.insert(newIndex, item);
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
        return rules[index].value;
      },
      itemExtentBuilder: (index) {
        final content = _RuleParts.of(rules[index]).content;
        if (content.isEmpty) return 60;
        return 66 +
            globalState.measure
                .computeTextSize(
                  Text(
                    content,
                    style: context.textTheme.bodyMedium?.toJetBrainsMono,
                  ),
                  maxWidth: maxWidth,
                )
                .height;
      },
    );
  }
}

Future<void> _handleAddOrUpdate(WidgetRef ref, [Rule? rule]) async {
  final (managed, shared, nodes) = ref.read(
    profileOverrideStateProvider.select(
      (state) => (
        state.managed,
        rule != null && state.sharedRules.contains(rule.id),
        state.nodes,
      ),
    ),
  );
  final result = await globalState
      .showAdaptiveSheet<({List<Rule> rules, bool shared})>(
        child: AddRuleDialog(
          rule: rule,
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
  final ids = {for (final item in result.rules) item.id};
  ref.read(profileOverrideStateProvider.notifier).updateState((state) {
    final model = state.copyWith.overrideData!(
      rule: state.overrideData!.rule.updateRules((rules) {
        final updated = {
          for (final item in result.rules)
            if (rules.any((rule) => rule.id == item.id)) item.id: item,
        };
        return [
          for (final item in result.rules)
            if (!updated.containsKey(item.id)) item,
          for (final item in rules) updated[item.id] ?? item,
        ];
      }),
    );
    return model.copyWith(
      sharedRules: result.shared
          ? {...state.sharedRules, ...ids}
          : {
              for (final id in state.sharedRules)
                if (!ids.contains(id)) id,
            },
    );
  });
}
