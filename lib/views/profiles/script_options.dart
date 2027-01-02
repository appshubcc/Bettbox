import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/card.dart';
import 'package:bett_box/widgets/dialog.dart';
import 'package:bett_box/widgets/fade_box.dart';
import 'package:bett_box/widgets/icon.dart';
import 'package:bett_box/widgets/null_status.dart';
import 'package:bett_box/widgets/pop_scope.dart';
import 'package:bett_box/widgets/sheet.dart';
import 'package:bett_box/widgets/text.dart';
import 'package:bett_box/widgets/delay_animation_dialog.dart';
import 'package:bett_box/widgets/wallpaper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

const Duration _kMinLoadingDuration = Duration(seconds: 1);

const _optionIcons = {
  '极简国内外分流模式': Icons.looks_one_outlined,
  '生成地区自动选择组': Icons.auto_mode,
  '隐藏地区手动选择组': Icons.visibility_off,
  '分流组添加所有节点': Icons.playlist_add,
  '生成高低倍率组': Icons.leaderboard_outlined,
  '过滤低倍率节点': Icons.trending_down,
  '过滤高倍率节点': Icons.trending_up,
  '过滤非地区节点': Icons.public_off,
  '优先连接IPv6节点': Icons.looks_6_outlined,
};

bool _isValidIconUrl(String? url) {
  if (url == null || url.isEmpty) return false;
  final lower = url.toLowerCase();
  return lower.startsWith('http://') ||
      lower.startsWith('https://') ||
      lower.startsWith('data:image/');
}

({
  Map<String, bool> options,
  Map<String, String> icons,
  Set<String> policyGroupOptions,
})
processScriptOptions(Map<String, dynamic> data, Script script) {
  final rawOptions = data['options'];
  final rawIcons = data['icons'];

  final options = <String, bool>{};
  if (rawOptions is Map) {
    rawOptions.forEach((k, v) {
      options[k.toString()] = v is bool ? v : true;
    });
  }
  if (script.customOptions != null) {
    script.customOptions!.forEach((k, v) {
      if (options.containsKey(k)) {
        options[k] = v;
      }
    });
  }

  final icons = <String, String>{};
  if (rawIcons is Map) {
    rawIcons.forEach((k, v) {
      if (v != null) {
        icons[k.toString()] = v.toString();
      }
    });
  }

  final rawPolicyGroupOptions = data['policyGroupOptions'];
  final policyGroupOptions = <String>{};
  if (rawPolicyGroupOptions is List) {
    for (final item in rawPolicyGroupOptions) {
      if (item != null) {
        policyGroupOptions.add(item.toString());
      }
    }
  }
  return (
    options: options,
    icons: icons,
    policyGroupOptions: policyGroupOptions,
  );
}

Future<void> showScriptCustomOptions(
  BuildContext context, {
  required Script script,
  List<BundleMember>? members,
  Future<void> Function(Map<String, bool> options)? onSave,
}) async {
  await showSheet(
    context: context,
    props: const SheetProps(initialFraction: 0.86, minFraction: 0.86),
    builder: (_, type) {
      return _ScriptCustomOptionsSheet(
        type: type,
        script: script,
        members: members,
        onSave: onSave,
      );
    },
  );
}

Future<void> showScriptOtherOptions(
  BuildContext context, {
  required Map<String, bool> values,
  required Map<String, String> icons,
  required Future<void> Function(Map<String, bool> values) onSave,
}) async {
  await showSheet(
    context: context,
    builder: (_, type) {
      return _ScriptOtherOptionsSheet(
        type: type,
        values: values,
        icons: icons,
        onSave: onSave,
      );
    },
  );
}

class _ScriptCustomOptionsSheet extends ConsumerStatefulWidget
    with WallpaperProfilesTarget {
  final SheetType type;
  final Script script;
  final List<BundleMember>? members;
  final Future<void> Function(Map<String, bool> options)? onSave;

  const _ScriptCustomOptionsSheet({
    required this.type,
    required this.script,
    this.members,
    this.onSave,
  });

  @override
  ConsumerState<_ScriptCustomOptionsSheet> createState() =>
      __ScriptCustomOptionsSheetState();
}

class __ScriptCustomOptionsSheetState
    extends ConsumerState<_ScriptCustomOptionsSheet> {
  Map<String, bool> _options = {};
  Map<String, String> _icons = {};
  Set<String> _policyGroupOptions = {};
  bool _isLoading = true;
  bool _dirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profiles = ref.read(profilesProvider);
    final scriptContext = profiles.scriptContext(
      widget.members ??
          profiles.bundleMembersWhere(
            (bundle) => bundle.scriptId == widget.script.id,
          ),
    );
    final cached = JavaScriptRuntimeManager.getCachedOptions(
      widget.script,
      scriptContext: scriptContext,
    );
    if (cached != null) {
      _applyData(cached);
      return;
    }
    final options = globalState.appController.safeRun(
      silence: false,
      () => JavaScriptRuntimeManager.extractScriptOptions(
        widget.script,
        scriptContext: scriptContext,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() => _load(options));
    });
  }

  void _applyData(Map<String, dynamic> data) {
    final (:options, :icons, :policyGroupOptions) = processScriptOptions(
      data,
      widget.script,
    );
    _options = options;
    _icons = icons;
    _policyGroupOptions = policyGroupOptions;
    _isLoading = false;
  }

  Future<void> _load(Future<Map<String, dynamic>?> options) async {
    final data = await options;
    if (!mounted) return;
    if (data == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _applyData(data));
  }

  bool get _hasUnsavedChanges => _dirty;

  Future<void> _handleSave({bool popSheet = true}) async {
    if (_isSaving) return;
    final onSave = widget.onSave;
    if (onSave == null) {
      final scripts = ref.read(scriptStateProvider).scripts;
      final index = scripts.indexWhere((item) => item.id == widget.script.id);
      if (index == -1) {
        _dirty = false;
        if (mounted) setState(() {});
        return;
      }
      final updatedScript = scripts[index].copyWith(
        customOptions: {...?scripts[index].customOptions, ..._options},
      );
      ref.read(scriptStateProvider.notifier).setScript(updatedScript);
    }
    _dirty = false;
    if (mounted) setState(() => _isSaving = true);
    try {
      final applyFuture = onSave != null
          ? onSave(Map<String, bool>.from(_options))
          : ref.read(currentProfileScriptProvider)?.id == widget.script.id &&
                ref.read(currentProfileProvider)?.bundle == null
          ? globalState.appController.applyProfile(silence: true)
          : Future.value();
      await Future.wait([applyFuture, Future.delayed(_kMinLoadingDuration)]);
    } finally {
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) {
        setState(() => _isSaving = false);
        if (popSheet) {
          Navigator.of(context).pop();
        }
      }
    }
  }

  Future<void> _handleSaveOtherOptions(Map<String, bool> values) async {
    setState(() {
      _options.addAll(values);
      _dirty = true;
    });
    await _handleSave(popSheet: false);
  }

  Future<void> _handleOpenOtherOptions(List<String> keys) async {
    await showScriptOtherOptions(
      context,
      values: {for (final key in keys) key: _options[key] ?? true},
      icons: _icons,
      onSave: _handleSaveOtherOptions,
    );
  }

  void _onOptionChanged(String key, bool value) {
    setState(() {
      _options[key] = value;
      _dirty = true;
    });
  }

  Future<bool> _confirmDiscard() async {
    if (_isSaving) return false;
    if (!_hasUnsavedChanges) return true;
    return showSaveChangesDialog(onSave: _handleSave);
  }

  ({List<String> groups, List<String> others, bool split}) _splitOptions() {
    final groups = <String>[];
    final others = <String>[];
    for (final key in _options.keys) {
      if (_policyGroupOptions.contains(key)) {
        groups.add(key);
      } else {
        others.add(key);
      }
    }
    return (
      groups: groups,
      others: others,
      split: groups.isNotEmpty && others.isNotEmpty,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keys = _options.keys.toList();
    final (:groups, :others, :split) = _splitOptions();
    final displayKeys = split ? groups : keys;
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AbsorbPointer(
        absorbing: _isSaving,
        child: AdaptiveSheetScaffold(
          type: widget.type,
          title: appLocalizations.customScriptOptions,
          actions: [
            IconButton(
              onPressed: (_dirty && !_isSaving) ? _handleSave : null,
              icon: const AppIcon(Icons.save),
              tooltip: appLocalizations.save,
            ),
          ],
          body: Column(
            children: [
              if (_isSaving)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: context.colorScheme.primary,
                ),
              Expanded(
                child: FadeBox(
                  alignment: Alignment.center,
                  child: _isLoading
                      ? const Center(
                          child: SyncedLoading(
                            size: 40,
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : keys.isEmpty
                      ? NullStatus(label: appLocalizations.noStatusAvailable)
                      : RepaintBoundary(
                          child: ListView.builder(
                            padding: EdgeInsets.fromLTRB(
                              12,
                              16,
                              12,
                              16 + MediaQuery.paddingOf(context).bottom,
                            ),
                            itemCount: displayKeys.length + (split ? 1 : 0),
                            itemBuilder: (_, index) {
                              if (split && index == displayKeys.length) {
                                return RepaintBoundary(
                                  child: _ScriptNavTile(
                                    label: appLocalizations.scriptOtherOptions,
                                    assetIcon: 'assets/images/settings.svg',
                                    onTap: () {
                                      _handleOpenOtherOptions(others);
                                    },
                                  ),
                                );
                              }
                              final key = displayKeys[index];
                              return RepaintBoundary(
                                child: _ScriptOptionTile(
                                  label: key,
                                  value: _options[key] ?? true,
                                  iconUrl: _icons[key],
                                  onChanged: (v) {
                                    _onOptionChanged(key, v);
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScriptOtherOptionsSheet extends StatefulWidget {
  final SheetType type;
  final Map<String, bool> values;
  final Map<String, String> icons;
  final Future<void> Function(Map<String, bool> values) onSave;

  const _ScriptOtherOptionsSheet({
    required this.type,
    required this.values,
    required this.icons,
    required this.onSave,
  });

  @override
  State<_ScriptOtherOptionsSheet> createState() =>
      _ScriptOtherOptionsSheetState();
}

class _ScriptOtherOptionsSheetState extends State<_ScriptOtherOptionsSheet> {
  late Map<String, bool> _options;
  bool _dirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _options = Map<String, bool>.from(widget.values);
  }

  Future<void> _handleSave() async {
    if (_isSaving || !_dirty) return;
    setState(() => _isSaving = true);
    try {
      await widget.onSave(Map<String, bool>.from(_options));
      _dirty = false;
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
        Navigator.of(context).pop();
      }
    }
  }

  Future<bool> _confirmDiscard() async {
    if (_isSaving) return false;
    if (!_dirty) return true;
    return showSaveChangesDialog(onSave: _handleSave);
  }

  @override
  Widget build(BuildContext context) {
    final keys = _options.keys.toList();
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AbsorbPointer(
        absorbing: _isSaving,
        child: AdaptiveSheetScaffold(
          type: widget.type,
          title: appLocalizations.scriptOtherOptions,
          actions: [
            IconButton(
              onPressed: (_dirty && !_isSaving) ? _handleSave : null,
              icon: const AppIcon(Icons.save),
              tooltip: appLocalizations.save,
            ),
          ],
          body: Column(
            children: [
              if (_isSaving)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: context.colorScheme.primary,
                ),
              Expanded(
                child: keys.isEmpty
                    ? NullStatus(label: appLocalizations.noStatusAvailable)
                    : RepaintBoundary(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          itemCount: keys.length,
                          itemBuilder: (_, index) {
                            final key = keys[index];
                            return RepaintBoundary(
                              child: _ScriptOptionTile(
                                label: key,
                                value: _options[key] ?? true,
                                iconUrl: widget.icons[key],
                                onChanged: (v) {
                                  setState(() {
                                    _options[key] = v;
                                    _dirty = true;
                                  });
                                },
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScriptOptionTile extends StatelessWidget {
  final String label;
  final bool value;
  final String? iconUrl;
  final ValueChanged<bool> onChanged;

  const _ScriptOptionTile({
    required this.label,
    required this.value,
    required this.onChanged,
    this.iconUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: CommonCard(
        type: CommonCardType.filled,
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 16, right: 16),
          leading: _isValidIconUrl(iconUrl)
              ? CommonTargetIcon(src: iconUrl!, size: 24)
              : Icon(
                  context.resolveIcon(_optionIcons[label] ?? Icons.alt_route),
                ),
          title: EmojiText(label),
          trailing: Switch(value: value, onChanged: onChanged),
        ),
      ),
    );
  }
}

class _ScriptNavTile extends StatelessWidget {
  final String label;
  final String assetIcon;
  final VoidCallback onTap;

  const _ScriptNavTile({
    required this.label,
    required this.assetIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: CommonCard(
        type: CommonCardType.filled,
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 16, right: 16),
          leading: SvgPicture.asset(
            assetIcon,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(
              context.colorScheme.onSurfaceVariant,
              BlendMode.srcIn,
            ),
          ),
          title: Text(label),
          trailing: const AppIcon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}

Future<bool> showSaveChangesDialog({
  required Future<void> Function() onSave,
}) async {
  final res = await globalState.showCommonDialog<bool>(
    child: CommonDialog(
      title: appLocalizations.saveChanges,
      actions: [
        TextButton(
          onPressed: () => globalState.navigatorKey.currentState?.pop(false),
          child: Text(appLocalizations.cancel),
        ),
        FilledButton(
          onPressed: () => globalState.navigatorKey.currentState?.pop(true),
          child: Text(appLocalizations.save),
        ),
      ],
    ),
  );
  if (res == true) {
    await onSave();
    return false;
  }
  return res == false;
}

Future<void> showGroupSwitchOptions(
  BuildContext context, {
  required String profileId,
}) async {
  await showSheet(
    context: context,
    props: const SheetProps(initialFraction: 0.86, minFraction: 0.86),
    builder: (_, type) {
      return _GroupSwitchOptionsSheet(type: type, profileId: profileId);
    },
  );
}

class _GroupSwitchOptionsSheet extends ConsumerStatefulWidget
    with WallpaperProfilesTarget {
  final SheetType type;
  final String profileId;

  const _GroupSwitchOptionsSheet({required this.type, required this.profileId});

  @override
  ConsumerState<_GroupSwitchOptionsSheet> createState() =>
      _GroupSwitchOptionsSheetState();
}

class _GroupSwitchOptionsSheetState
    extends ConsumerState<_GroupSwitchOptionsSheet> {
  late final Mode _mode;
  List<String> _groupNames = [];
  String? _matchTarget;
  Map<String, bool> _options = {};
  Map<String, bool> _originalOptions = {};
  Set<String> _lockedGroups = {};
  bool _isLoading = true;
  bool _dirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _mode = ref.read(patchClashConfigProvider).mode;
    final snippet = globalState.appController.safeRun(
      silence: false,
      () => globalState.getProfileSnippet(widget.profileId),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() => _load(snippet));
    });
  }

  Future<void> _load(Future<Map<String, dynamic>?> snippet) async {
    final rawConfig = await snippet;
    if (!mounted) return;
    if (rawConfig == null) {
      Navigator.of(context).pop();
      return;
    }
    final rules = rawConfig['rules'] as List? ?? [];
    final proxyGroups = rawConfig['proxy-groups'] as List? ?? [];
    String? matchTarget;
    for (final rule in rules) {
      if (rule is! String) continue;
      final parsed = ParsedRule.parseString(rule);
      final target = parsed.ruleTarget;
      if (parsed.ruleAction == RuleAction.MATCH &&
          target != null &&
          target.isNotEmpty) {
        matchTarget = target;
        break;
      }
    }
    final groupSwitches = ref.read(currentProfileProvider)?.groupSwitches ?? {};
    final isGlobalMode = _mode == Mode.global;
    setState(() {
      _groupNames = [
        for (final g in proxyGroups)
          if (g is Map && g['name'] is String) g['name'] as String,
      ];
      _matchTarget = matchTarget;
      _options = {
        for (final name in _groupNames)
          if (isGlobalMode || name != 'GLOBAL')
            name: groupSwitches[name] ?? true,
      };
      _originalOptions = Map<String, bool>.from(_options);
      _lockedGroups = _computeLockedGroups();
      _isLoading = false;
    });
  }

  Set<String> _computeLockedGroups() {
    final locked = <String>{};
    final firstNonGlobal = _options.keys.firstWhere(
      (k) => k != 'GLOBAL',
      orElse: () => '',
    );
    if (firstNonGlobal.isNotEmpty) {
      locked.add(firstNonGlobal);
    }
    if (_mode == Mode.global && _options.containsKey('GLOBAL')) {
      locked.add('GLOBAL');
    }
    final matchTarget = _matchTarget;
    if (matchTarget != null && matchTarget.isNotEmpty) {
      locked.add(matchTarget);
    }
    return locked;
  }

  bool get _hasUnsavedChanges => _dirty;

  void _onOptionChanged(String key, bool value) {
    setState(() {
      _options[key] = value;
      _dirty = true;
    });
  }

  Future<bool> _confirmDiscard() async {
    if (_isSaving) return false;
    if (!_hasUnsavedChanges) return true;
    return showSaveChangesDialog(onSave: _handleSave);
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (widget.profileId != ref.read(currentProfileIdProvider)) {
      _dirty = false;
      if (mounted) setState(() {});
      return;
    }

    if (mounted) setState(() => _isSaving = true);

    try {
      final validOptions = {
        for (final name in _groupNames) name: _options[name] ?? true,
      };

      ref
          .read(profilesProvider.notifier)
          .updateProfile(
            widget.profileId,
            (state) => state.copyWith(groupSwitches: validOptions),
          );

      final patchConfig = ref.read(patchClashConfigProvider);
      final message = await globalState.validatePatchedConfig(
        patchConfig: patchConfig,
      );

      if (message.isNotEmpty) {
        ref
            .read(profilesProvider.notifier)
            .updateProfile(
              widget.profileId,
              (state) => state.copyWith(groupSwitches: _originalOptions),
            );
        if (mounted) {
          await globalState.showMessage(
            message: TextSpan(
              text: '${appLocalizations.profileParseErrorDesc}: $message',
            ),
            cancelable: false,
          );
        }
        return;
      }

      final applyFuture = globalState.appController.applyProfile(silence: true);
      await Future.wait([applyFuture, Future.delayed(_kMinLoadingDuration)]);

      _dirty = false;
      _originalOptions = Map<String, bool>.from(validOptions);
    } finally {
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) {
        setState(() => _isSaving = false);
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final keys = _options.keys.toList();
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AbsorbPointer(
        absorbing: _isSaving,
        child: AdaptiveSheetScaffold(
          type: widget.type,
          title: appLocalizations.customScriptOptions,
          actions: [
            IconButton(
              onPressed: (_dirty && !_isSaving) ? _handleSave : null,
              icon: const AppIcon(Icons.save),
              tooltip: appLocalizations.save,
            ),
          ],
          body: Column(
            children: [
              if (_isSaving)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: context.colorScheme.primary,
                ),
              Expanded(
                child: FadeBox(
                  alignment: Alignment.center,
                  child: _isLoading
                      ? const Center(
                          child: SyncedLoading(
                            size: 40,
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : keys.isEmpty
                      ? NullStatus(label: appLocalizations.noStatusAvailable)
                      : RepaintBoundary(
                          child: ListView.builder(
                            padding: EdgeInsets.fromLTRB(
                              12,
                              16,
                              12,
                              16 + MediaQuery.paddingOf(context).bottom,
                            ),
                            itemCount: keys.length,
                            itemBuilder: (_, index) {
                              final key = keys[index];
                              final val = _options[key] ?? true;
                              final locked = _lockedGroups.contains(key);
                              return RepaintBoundary(
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: CommonCard(
                                    type: CommonCardType.filled,
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.only(
                                        left: 16,
                                        right: 16,
                                      ),
                                      leading: const AppIcon(Icons.alt_route),
                                      title: EmojiText(key),
                                      trailing: Switch(
                                        value: val,
                                        onChanged: locked
                                            ? null
                                            : (v) {
                                                _onOptionChanged(key, v);
                                              },
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
