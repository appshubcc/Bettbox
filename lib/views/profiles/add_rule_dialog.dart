import 'dart:async';
import 'dart:io';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/toolbox/common.dart' show ToolNote;
import 'package:bett_box/state.dart';
import 'package:bett_box/views/access.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

final _globalTargets = [
  for (final target in RuleTarget.values) target.name,
  RuleAction.MATCH.value,
];

class AddRuleDialog extends StatefulWidget {
  final ClashConfigSnippet snippet;
  final List<Rule> rules;
  final bool managed;
  final RuleScope scope;
  final Metadata? metadata;
  final List<String> nodes;

  const AddRuleDialog({
    super.key,
    required this.snippet,
    this.rules = const [],
    required this.managed,
    this.scope = RuleScope.profile,
    this.metadata,
    this.nodes = const [],
  });

  @override
  State<AddRuleDialog> createState() => _AddRuleDialogState();
}

class _AddRuleDialogState extends State<AddRuleDialog>
    with TickerProviderStateMixin {
  late RuleAction _ruleAction;
  List<RuleAction> _actions = [];
  TabController? _tabController;
  String _seed = '';
  final _edits = <String, String>{};
  double _extraHeight = 0;
  final _ruleTargetController = TextEditingController();
  final _contentController = TextEditingController();
  final _ruleProviderController = TextEditingController();
  final _subRuleController = TextEditingController();
  bool _noResolve = false;
  bool _src = false;
  List<String> _packages = [];
  late RuleScope _scope = widget.scope;
  String _globalTarget = _globalTargets.first;
  List<String> _targetItems = [];
  List<String> _ruleProviderItems = [];
  List<String> _subRuleItems = [];
  RuleText? _ruleText;
  late final _matchTarget = _findMatchTarget();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _initState();
    _contentController.addListener(_onContentChanged);
  }

  void _initState() {
    _targetItems = [
      ...widget.snippet.proxyGroups
          .map((item) => item.name)
          .where((name) => name != 'GLOBAL'),
      ...widget.nodes,
      ...RuleTarget.values.map((item) => item.name),
    ];
    _ruleProviderItems = [
      ...widget.snippet.ruleProvider.map((item) => item.name),
    ];
    _subRuleItems = [...widget.snippet.subRules.map((item) => item.name)];
    final currentRule = widget.rules.firstOrNull;
    if (currentRule != null) {
      final parsedRule = ParsedRule.parseString(currentRule.value);
      _ruleAction = parsedRule.ruleAction == RuleAction.IP_CIDR6
          ? RuleAction.IP_CIDR
          : parsedRule.ruleAction;
      _contentController.text = [
        for (final rule in widget.rules)
          ?ParsedRule.parseString(rule.value).content,
      ].join('\n');
      final target = parsedRule.ruleTarget ?? '';
      if (_global) {
        _globalTarget = target;
        _ruleTargetController.text = _targetItems.first;
      } else {
        _ruleTargetController.text = target;
      }
      _ruleProviderController.text = parsedRule.ruleProvider ?? '';
      _subRuleController.text = parsedRule.subRule ?? '';
      _noResolve = parsedRule.noResolve;
      _src = parsedRule.src;
      _syncTabs();
      return;
    }
    final metadata = widget.metadata;
    _ruleAction = switch (metadata) {
      null when system.isAndroid => RuleAction.PROCESS_NAME,
      Metadata(host: '', sniffHost: '') => RuleAction.IP_CIDR,
      _ => RuleAction.DOMAIN_SUFFIX,
    };
    _applySeed();
    _syncTabs();
    if (_targetItems.isNotEmpty) {
      _ruleTargetController.text = _targetItems.first;
    }
    if (_ruleProviderItems.isNotEmpty) {
      _ruleProviderController.text = _ruleProviderItems.first;
    }
    if (_subRuleItems.isNotEmpty) {
      _subRuleController.text = _subRuleItems.first;
    }
  }

  @override
  void didUpdateWidget(AddRuleDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rules != widget.rules) {
      _initState();
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _ruleTargetController.dispose();
    _contentController.dispose();
    _ruleProviderController.dispose();
    _subRuleController.dispose();
    super.dispose();
  }

  void _onContentChanged() {
    final ruleText = parseRuleText(_contentController.text);
    if (ruleText == null && _ruleText == null) return;
    setState(() {
      _ruleText = ruleText;
      if (ruleText != null) _extraHeight = 0;
    });
  }

  bool get _global => _scope == RuleScope.global;

  String get _target => _global ? _globalTarget : _ruleTargetController.text;

  void _onScopeChanged(RuleScope scope) {
    final target = _target;
    setState(() {
      _scope = scope;
      if (!_global) {
        if (target != RuleAction.MATCH.value) {
          _ruleTargetController.text = target;
        }
      } else if (_globalTargets.contains(target)) {
        _globalTarget = target;
      }
      _syncTabs();
    });
  }

  bool _isAvailable(ParsedRule rule) => _global
      ? rule.ruleAction.isPortable &&
            rule.ruleAction.isSupported &&
            rule.ruleSets.isEmpty
      : rule.ruleSets.every(_ruleProviderItems.contains) &&
            (rule.ruleAction == RuleAction.SUB_RULE
                ? _subRuleItems.contains(rule.subRule)
                : rule.ruleAction.isSupported);

  String _findMatchTarget() {
    for (final rule in widget.snippet.rule.reversed) {
      if (ParsedRule.parseString(rule.value)
          case ParsedRule(
            ruleAction: RuleAction.MATCH,
            ruleTarget: final target?,
          )
          when target.isNotEmpty) {
        return target;
      }
    }
    return RuleTarget.DIRECT.name;
  }

  ({Set<String> values, int ignored, bool needTarget, bool hasMatch}) _resolve(
    RuleText ruleText,
  ) {
    final targets = _global
        ? {...usedRuleTargets(const ClashConfigSnippet()), ..._globalTargets}
        : {...usedRuleTargets(widget.snippet), ..._targetItems};
    final fallback = _global ? RuleAction.MATCH.value : _matchTarget;
    final rules = ruleText.rules.where(_isAvailable).toList();
    return (
      values: {
        for (final rule in rules)
          rule
              .copyWith(
                content: switch (rule.content) {
                  final content? => _normalize(rule.ruleAction, content),
                  null => null,
                },
                ruleTarget: switch (rule.ruleTarget) {
                  '' => _target,
                  final target? when !targets.contains(target) => fallback,
                  final target => target,
                },
              )
              .value,
      },
      ignored: ruleText.ignored + ruleText.rules.length - rules.length,
      needTarget: rules.any((rule) => rule.ruleTarget == ''),
      hasMatch: rules.any((rule) => rule.ruleAction == RuleAction.MATCH),
    );
  }

  void _syncTabs() {
    _actions = [
      for (final action in _ruleAction.category.actions)
        if ((action.isSupported && (action.isPortable || !_global)) ||
            action == _ruleAction)
          action,
    ];
    _tabController?.dispose();
    _tabController = TabController(
      length: _actions.length,
      initialIndex: _actions.indexOf(_ruleAction),
      vsync: this,
    )..addListener(_onTabChanged);
  }

  void _onTabChanged() {
    final index = _tabController?.index;
    if (index == null || _actions[index] == _ruleAction) return;
    setState(() {
      _ruleAction = _actions[index];
      _applySeed();
    });
  }

  void _onCategoryChanged(RuleCategory category) {
    if (category == _ruleAction.category) return;
    setState(() {
      _ruleAction = category.actions.firstWhere((item) => item.isSupported);
      _applySeed();
      _syncTabs();
    });
  }

  void _applySeed() {
    final text = _contentController.text;
    if (text == _seed) {
      _edits.remove(_seed);
    } else {
      _edits[_seed] = text;
    }
    final seed = _seedOf(_ruleAction);
    _contentController.text = _edits[seed] ?? seed;
    _seed = seed;
  }

  String _cidrOf(String ip) =>
      ip.isEmpty ? '' : '$ip/${ip.contains(':') ? 128 : 32}';

  String _seedOf(RuleAction action) {
    final metadata = widget.metadata;
    if (metadata == null) return '';
    return switch (action) {
      RuleAction.DOMAIN ||
      RuleAction.DOMAIN_SUFFIX ||
      RuleAction.DOMAIN_KEYWORD ||
      RuleAction.DOMAIN_WILDCARD ||
      RuleAction.DOMAIN_REGEX =>
        metadata.host.isNotEmpty ? metadata.host : metadata.sniffHost,
      RuleAction.IP_CIDR ||
      RuleAction.IP_SUFFIX => _cidrOf(metadata.destinationIP),
      RuleAction.SRC_IP_CIDR ||
      RuleAction.SRC_IP_SUFFIX => _cidrOf(metadata.sourceIP),
      RuleAction.IP_ASN => metadata.destinationIPASN.split(' ').first,
      RuleAction.SRC_IP_ASN => metadata.sourceIPASN.split(' ').first,
      RuleAction.GEOIP =>
        metadata.destinationGeoIP.firstOrNull?.toUpperCase() ?? '',
      RuleAction.SRC_GEOIP =>
        metadata.sourceGeoIP.firstOrNull?.toUpperCase() ?? '',
      RuleAction.PROCESS_NAME ||
      RuleAction.PROCESS_NAME_WILDCARD ||
      RuleAction.PROCESS_NAME_REGEX => metadata.process,
      RuleAction.PROCESS_PATH ||
      RuleAction.PROCESS_PATH_WILDCARD ||
      RuleAction.PROCESS_PATH_REGEX => metadata.processPath,
      RuleAction.UID => metadata.uid == 0 ? '' : '${metadata.uid}',
      RuleAction.DST_PORT => metadata.destinationPort,
      RuleAction.SRC_PORT => metadata.sourcePort,
      RuleAction.NETWORK => metadata.network,
      RuleAction.IN_PORT => metadata.inboundPort,
      RuleAction.IN_TYPE => metadata.type,
      RuleAction.IN_NAME => metadata.inboundName,
      RuleAction.IN_USER => metadata.inboundUser,
      _ => '',
    };
  }

  Future<void> _handleSubmit() async {
    final res = _formKey.currentState?.validate();
    if (res == false) {
      return;
    }
    final ruleText = _ruleText;
    String valueOf(String content) => ParsedRule(
      ruleAction: _ruleAction,
      content: content,
      ruleProvider: _ruleProviderController.text,
      ruleTarget: _target,
      subRule: _subRuleController.text,
      noResolve: _noResolve,
      src: _src,
    ).value;
    final values = switch (_ruleAction) {
      _ when ruleText != null => _resolve(ruleText).values,
      RuleAction.RULE_SET || RuleAction.MATCH => {valueOf('')},
      _ => _contents.map(valueOf),
    };
    final rules = [
      for (final (index, value) in values.indexed)
        widget.rules.elementAtOrNull(index)?.copyWith(value: value) ??
            Rule.value(value),
    ];
    await context.dismissKeyboard();
    if (!mounted) return;
    Navigator.of(context).pop((rules: rules, scope: _scope));
  }

  bool get _multiPackage =>
      system.isAndroid &&
      _ruleAction == RuleAction.PROCESS_NAME &&
      _ruleText == null;

  String _normalize(RuleAction action, String content) => switch (action) {
    RuleAction.IP_CIDR ||
    RuleAction.IP_SUFFIX ||
    RuleAction.SRC_IP_CIDR ||
    RuleAction.SRC_IP_SUFFIX when InternetAddress.tryParse(content) != null =>
      _cidrOf(content),
    _ => content,
  };

  Set<String> get _contents => {
    if (_multiPackage) ..._packages,
    for (final line in _contentController.text.split('\n'))
      if (line.trim() case final content when content.isNotEmpty)
        _normalize(_ruleAction, content),
  };

  Future<void> _pick({
    required String title,
    required List<String> options,
    required TextEditingController controller,
  }) async {
    await context.dismissKeyboard();
    if (!mounted) return;
    final selected = await globalState.showAdaptiveSheet<String>(
      child: OptionsDialog<String>(
        title: title,
        options: options,
        textBuilder: (item) => item,
        value: controller.text,
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      controller.text = selected;
    });
  }

  Future<void> _pickPackage() async {
    final selected = await showPackagePicker(context);
    if (selected == null || !mounted) return;
    setState(() {
      final contents = _contents;
      if (contents.isEmpty) {
        _contentController.text = selected;
        return;
      }
      _packages = {...contents, selected}.toList();
      _contentController.clear();
    });
  }

  Widget _buildPackages(double maxWidth) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 12, right: 4),
        child: Row(
          spacing: 6,
          children: [
            for (final package in _packages)
              Tooltip(
                message: package,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() {
                    _packages = [
                      for (final item in _packages)
                        if (item != package) item,
                    ];
                  }),
                  child: PackageIcon(packageName: package, size: 32),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPicker({
    required String label,
    required List<String> options,
    required TextEditingController controller,
  }) {
    return FormField<String>(
      validator: (_) {
        if (controller.text.isEmpty) {
          return appLocalizations.emptyTip(label);
        }
        return null;
      },
      builder: (field) => _PickerField(
        label: label,
        value: controller.text,
        errorText: field.errorText,
        onTap: () =>
            _pick(title: label, options: options, controller: controller),
      ),
    );
  }

  Widget _buildSegments<T>({
    required String label,
    required List<SegmentOption<T>> options,
    required T selected,
    required ValueChanged<T> onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        SegmentButtonGroup<T>(
          options: options,
          selected: selected,
          onSelected: onSelected,
        ),
      ],
    );
  }

  Widget _buildScope() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        _buildSegments(
          label: appLocalizations.ruleScope,
          options: [
            for (final scope in RuleScope.values)
              if (scope != RuleScope.managed || widget.managed)
                SegmentOption(
                  value: scope,
                  label: scope.label,
                  enabled:
                      scope != RuleScope.global ||
                      _ruleText != null ||
                      _ruleAction.isPortable,
                ),
          ],
          selected: _scope,
          onSelected: _onScopeChanged,
        ),
        ToolNote(icon: Icons.info_outline_rounded, text: _scope.desc),
      ],
    );
  }

  Widget _buildTarget() {
    if (!_global) {
      return _buildPicker(
        label: appLocalizations.ruleTarget,
        options: _targetItems,
        controller: _ruleTargetController,
      );
    }
    return _buildSegments(
      label: appLocalizations.ruleTarget,
      options: [
        for (final target in {..._globalTargets, _globalTarget})
          SegmentOption(value: target, label: target),
      ],
      selected: _globalTarget,
      onSelected: (target) => setState(() => _globalTarget = target),
    );
  }

  Widget _buildFlag(String label, bool value, ValueChanged<bool> onChanged) {
    return CommonCard(
      radius: 12,
      elevated: false,
      isSelected: value,
      onPressed: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(label, style: context.textTheme.bodyMedium),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabController = _tabController;
    final resolved = switch (_ruleText) {
      final ruleText? => _resolve(ruleText),
      null => null,
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await context.dismissKeyboard();
        if (!context.mounted) return;
        Navigator.of(context).pop();
      },
      child: CommonDialog(
        title: widget.rules.isNotEmpty
            ? appLocalizations.edit
            : appLocalizations.addRule,
        actions: [
          TextButton(
            onPressed: _handleSubmit,
            child: Text(appLocalizations.confirm),
          ),
        ],
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(
            bottom: isInBottomSheet(context) ? _extraHeight : 0,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                if (resolved == null)
                  SegmentButtonGroup<RuleCategory>(
                    options: [
                      for (final category in RuleCategory.values)
                        SegmentOption(value: category, label: category.label),
                    ],
                    selected: _ruleAction.category,
                    onSelected: _onCategoryChanged,
                  ),
                if (resolved == null && tabController != null)
                  GroupTabBar(
                    controller: tabController,
                    labels: [for (final action in _actions) action.label],
                    expandable: true,
                    onExtraHeight: (value) =>
                        setState(() => _extraHeight = value),
                  ),
                ToolNote(
                  icon: Icons.info_outline_rounded,
                  text: resolved == null
                      ? '${_ruleAction.value} · ${_ruleAction.desc}'
                      : appLocalizations.fullRulesTip,
                ),
                if (resolved != null && resolved.hasMatch)
                  ToolNote(
                    icon: Icons.warning_amber_rounded,
                    text: appLocalizations.matchRuleTip,
                    color: context.colorScheme.error,
                  ),
                if (_ruleAction == RuleAction.RULE_SET && resolved == null)
                  _buildPicker(
                    label: appLocalizations.ruleProviders,
                    options: _ruleProviderItems,
                    controller: _ruleProviderController,
                  )
                else if (_ruleAction != RuleAction.MATCH || resolved != null)
                  LayoutBuilder(
                    key: const ValueKey('content'),
                    builder: (_, constraints) => TvTextField(
                      builder: (tv) => TextFormField(
                        focusNode: tv.focusNode,
                        readOnly: tv.readOnly,
                        showCursor: tv.showCursor,
                        controller: _contentController,
                        minLines: 1,
                        maxLines: 5,
                        decoration: InputDecoration(
                          labelText: appLocalizations.content,
                          helper: ValueListenableBuilder(
                            valueListenable: _contentController,
                            builder: (_, _, _) {
                              final count =
                                  resolved?.values.length ?? _contents.length;
                              return Text(
                                [
                                  count > 1 || resolved != null
                                      ? appLocalizations.ruleCount(count)
                                      : appLocalizations.onePerLineTip,
                                  if (resolved != null && resolved.ignored > 0)
                                    appLocalizations.ruleLinesIgnored(
                                      resolved.ignored,
                                    ),
                                ].join('\n'),
                              );
                            },
                          ),
                          floatingLabelBehavior:
                              _multiPackage && _packages.isNotEmpty
                              ? FloatingLabelBehavior.always
                              : null,
                          prefixIcon: _multiPackage && _packages.isNotEmpty
                              ? _buildPackages(constraints.maxWidth - 120)
                              : null,
                          suffixIcon: _multiPackage
                              ? IconButton(
                                  icon: const AppIcon(Icons.add),
                                  onPressed: _pickPackage,
                                )
                              : null,
                        ),
                        validator: (_) {
                          if (resolved != null) {
                            return resolved.values.isEmpty
                                ? appLocalizations.ruleLinesIgnored(
                                    resolved.ignored,
                                  )
                                : null;
                          }
                          if (_contents.isEmpty) {
                            return appLocalizations.emptyTip(
                              appLocalizations.content,
                            );
                          }
                          final unsupported = _contents.where(
                            (content) => ParsedRule(
                              ruleAction: _ruleAction,
                              content: content,
                            ).ruleSets.isNotEmpty,
                          );
                          return _global && unsupported.isNotEmpty
                              ? appLocalizations.ruleLinesIgnored(
                                  unsupported.length,
                                )
                              : null;
                        },
                      ),
                    ),
                  ),
                _buildScope(),
                if (resolved != null) ...[
                  if (resolved.needTarget) _buildTarget(),
                ] else if (_ruleAction == RuleAction.SUB_RULE)
                  _buildPicker(
                    label: appLocalizations.subRule,
                    options: _subRuleItems,
                    controller: _subRuleController,
                  )
                else
                  _buildTarget(),
                if (_ruleAction.hasParams && resolved == null)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildFlag(
                        appLocalizations.sourceIp,
                        _src,
                        (value) => setState(() => _src = value),
                      ),
                      _buildFlag(
                        appLocalizations.noResolve,
                        _noResolve,
                        (value) => setState(() => _noResolve = value),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  final String label;
  final String value;
  final String? errorText;
  final VoidCallback onTap;

  const _PickerField({
    required this.label,
    required this.value,
    required this.onTap,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: InputDecorator(
        isEmpty: value.isEmpty,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          suffixIcon: const AppIcon(Icons.arrow_drop_down),
        ),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.bodyLarge,
        ),
      ),
    );
  }
}
