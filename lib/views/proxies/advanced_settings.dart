import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/icon_sets.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProxiesAdvancedSettings extends ConsumerWidget
    with WallpaperProxiesTarget {
  const ProxiesAdvancedSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ScrollEdgeRise(
      builder: (_, rise) => ListView(
        padding: EdgeInsets.only(
          top: 8 + rise,
          bottom: 20 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          ...generateSection(
            items: const [_NodeExclusionWithInverseItem(), _IconConfigItem()],
          ),
          ...generateSection(
            title: appLocalizations.startTest,
            items: const [
              _ConcurrencyLimitItem(),
              _HealthCheckTimeoutItem(),
              _TestIntervalItem(),
              _TestToleranceItem(),
              _DelayAnimationItem(),
            ],
          ),
        ],
      ),
    );
  }
}

class _NodeExclusionWithInverseItem extends ConsumerWidget {
  const _NodeExclusionWithInverseItem();

  String? _validateRegex(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    try {
      RegExp(value.trim());
      return null;
    } catch (e) {
      final detail = e is FormatException && e.message.isNotEmpty
          ? e.message
          : null;
      return detail != null
          ? '${appLocalizations.formatError}: $detail'
          : appLocalizations.formatError;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 通过响应式 provider 监听，对话框确认后立即重建
    final nodeExcludeFilter = ref.watch(nodeExcludeFilterProvider);

    return ListItem(
      leading: const AppIcon(Icons.filter_alt_outlined),
      title: Text(appLocalizations.nodeExclusion),
      subtitle: Text(appLocalizations.nodeExclusionDesc),
      onTap: () async {
        await context.dismissKeyboard();
        if (!context.mounted) return;
        await globalState.showCommonDialog(
          child: _NodeExclusionDialog(
            currentValue: nodeExcludeFilter,
            validator: _validateRegex,
          ),
        );
      },
    );
  }
}

class _NodeExclusionDialog extends ConsumerStatefulWidget {
  final String currentValue;
  final String? Function(String?)? validator;

  const _NodeExclusionDialog({required this.currentValue, this.validator});

  @override
  ConsumerState<_NodeExclusionDialog> createState() =>
      _NodeExclusionDialogState();
}

class _NodeExclusionDialogState extends ConsumerState<_NodeExclusionDialog>
    with IdleAutofocusMixin {
  late TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();

  @override
  bool get autofocusWhenIdle => true;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentValue);
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState?.validate() == false) return;

    final filter = _controller.text.trim();
    ref.read(nodeExcludeFilterProvider.notifier).value = filter;
    globalState.appController.applyProfileDebounce();
    await context.dismissKeyboard();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
  }

  @override
  Widget build(BuildContext context) {
    final keywords = appLocalizations.nodeExclusionPlaceholder.split('|');
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await context.dismissKeyboard();
        if (!context.mounted) return;
        Navigator.of(context, rootNavigator: true).pop();
      },
      child: CommonDialog(
        title: appLocalizations.nodeExclusion,
        actions: [
          TextButton(
            onPressed: _handleSubmit,
            child: Text(appLocalizations.submit),
          ),
        ],
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TvTextField(
                focusNode: autofocusNode,
                builder: (tv) => TextFormField(
                  focusNode: tv.focusNode,
                  readOnly: tv.readOnly,
                  showCursor: tv.showCursor,
                  controller: _controller,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: appLocalizations.keywords,
                    hintText: appLocalizations.nodeExclusionPlaceholder,
                  ),
                  validator: widget.validator,
                  onFieldSubmitted: (_) => _handleSubmit(),
                ),
              ),
              const SizedBox(height: 16),
              InputGuide(
                intro: appLocalizations.nodeExclusionTip,
                formats: [
                  (appLocalizations.keywordSingle, keywords.first),
                  (
                    appLocalizations.keywordMultiple,
                    keywords.take(2).join('|'),
                  ),
                ],
                example: appLocalizations.nodeExclusionExample,
                exampleDesc: appLocalizations.nodeExclusionExampleDesc,
                rule: appLocalizations.nodeExclusionRule,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConcurrencyLimitItem extends ConsumerWidget {
  const _ConcurrencyLimitItem();

  static const _options = [4, 8, 16, 32, 64, maxDelayTestConcurrency];

  String _getDisplayText(int value, BuildContext context) {
    if (value == maxDelayTestConcurrency) {
      return 'MAX';
    }
    return '$value';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final concurrencyLimit = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.concurrencyLimit),
    );

    return ListItem<int>.options(
      leading: const AppIcon(Icons.speed),
      title: Text(appLocalizations.concurrencyLimit),
      subtitle: Text(appLocalizations.concurrencyLimitDesc),
      delegate: OptionsDelegate(
        title: appLocalizations.concurrencyLimit,
        options: _options,
        value: concurrencyLimit,
        textBuilder: (value) => _getDisplayText(value, context),
        onChanged: (value) {
          if (value != null) {
            ref
                .read(proxiesStyleSettingProvider.notifier)
                .updateState(
                  (state) => state.copyWith(concurrencyLimit: value),
                );
          }
        },
      ),
    );
  }
}

class _HealthCheckTimeoutItem extends ConsumerWidget {
  const _HealthCheckTimeoutItem();

  static const _options = [1000, 2000, 3000, 5000, 8000];

  String _getDisplayText(int value) {
    return '${value ~/ 1000}s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeout = ref.watch(healthCheckTimeoutProvider);

    return ListItem<int>.options(
      leading: const AppIcon(Icons.timer_outlined),
      title: Text(appLocalizations.healthCheckTimeout),
      subtitle: Text(appLocalizations.healthCheckTimeoutDesc),
      delegate: OptionsDelegate(
        title: appLocalizations.healthCheckTimeout,
        options: _options,
        value: timeout,
        textBuilder: _getDisplayText,
        onChanged: (value) {
          if (value != null) {
            ref
                .read(healthCheckTimeoutProvider.notifier)
                .updateState((_) => value);
            globalState.appController.applyProfileDebounce();
          }
        },
      ),
    );
  }
}

class _TestIntervalItem extends ConsumerWidget {
  const _TestIntervalItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _GroupTestItem(
      icon: Icons.update,
      title: appLocalizations.testInterval,
      subtitle: appLocalizations.testIntervalDesc,
      value: ref.watch(testIntervalProvider),
      presets: const [180, 300, 600],
      min: 1,
      max: 60,
      unit: 60,
      suffixText: appLocalizations.minutes(60),
      textBuilder: (value) =>
          '${value ~/ 60} ${appLocalizations.minutes(value ~/ 60)}',
      onChanged: (value) =>
          ref.read(testIntervalProvider.notifier).value = value,
    );
  }
}

class _TestToleranceItem extends ConsumerWidget {
  const _TestToleranceItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _GroupTestItem(
      icon: Icons.compare_arrows,
      title: appLocalizations.testTolerance,
      subtitle: appLocalizations.testToleranceDesc,
      value: ref.watch(testToleranceProvider),
      presets: const [30, 50, 100],
      min: 0,
      max: 1000,
      suffixText: 'ms',
      textBuilder: (value) => '${value}ms',
      onChanged: (value) =>
          ref.read(testToleranceProvider.notifier).value = value,
    );
  }
}

class _GroupTestItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int? value;
  final List<int> presets;
  final int min;
  final int max;
  final int unit;
  final String suffixText;
  final String Function(int value) textBuilder;
  final void Function(int? value) onChanged;

  const _GroupTestItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.presets,
    required this.min,
    required this.max,
    this.unit = 1,
    required this.suffixText,
    required this.textBuilder,
    required this.onChanged,
  });

  static const _defaultOption = -1;
  static const _customOption = -2;

  void _apply(int? next) {
    if (next == value) return;
    onChanged(next);
    globalState.appController.applyProfileDebounce();
  }

  Future<void> _inputCustom(BuildContext context) async {
    final input = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: title,
        value: switch (value) {
          final value? => '${value ~/ unit}',
          null => '',
        },
        suffixText: suffixText,
        hintText: '$min-$max',
        keyboardType: TextInputType.number,
        validator: (text) {
          final number = int.tryParse(text?.trim() ?? '');
          if (number == null || number < min || number > max) {
            return appLocalizations.numberRangeInvalid(min, max);
          }
          return null;
        },
      ),
    );
    final number = int.tryParse(input?.trim() ?? '');
    if (number == null || !context.mounted) return;
    _apply(number * unit);
  }

  @override
  Widget build(BuildContext context) {
    final current = value;
    final selected = current == null
        ? _defaultOption
        : presets.contains(current)
        ? current
        : _customOption;
    return ListItem<int>.options(
      leading: AppIcon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      delegate: OptionsDelegate(
        title: title,
        options: [_defaultOption, ...presets, _customOption],
        value: selected,
        textBuilder: (option) => switch (option) {
          _defaultOption => appLocalizations.defaultText,
          _customOption when current != null && selected == _customOption =>
            '${appLocalizations.custom} (${textBuilder(current)})',
          _customOption => '${appLocalizations.custom}...',
          _ => textBuilder(option),
        },
        onChanged: (option) async {
          switch (option) {
            case null:
              return;
            case _defaultOption:
              _apply(null);
            case _customOption:
              await _inputCustom(context);
            default:
              _apply(option);
          }
        },
      ),
    );
  }
}

class _DelayAnimationItem extends ConsumerWidget {
  const _DelayAnimationItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (delayAnimation, syncDelayAnimation) = ref.watch(
      proxiesStyleSettingProvider.select(
        (state) => (state.delayAnimation, state.syncDelayAnimation),
      ),
    );

    return ListItem(
      leading: const AppIcon(Icons.animation),
      title: Text(appLocalizations.delayAnimation),
      subtitle: Text(appLocalizations.delayAnimationDesc),
      onTap: () async {
        final value = await globalState
            .showCommonDialog<(DelayAnimationType, bool)>(
              child: DelayAnimationPickerDialog(
                title: appLocalizations.delayAnimation,
                initialValue: delayAnimation,
                initialSync: syncDelayAnimation,
              ),
            );
        if (value == null) return;
        ref
            .read(proxiesStyleSettingProvider.notifier)
            .updateState(
              (state) => state.copyWith(
                delayAnimation: value.$1,
                syncDelayAnimation: value.$2,
              ),
            );
      },
    );
  }
}

class _IconConfigItem extends StatelessWidget {
  const _IconConfigItem();

  Future<void> _handleResetIconCache() async {
    final res = await globalState.showMessage(
      title: appLocalizations.resetIconCache,
      message: TextSpan(text: appLocalizations.resetIconCacheDesc),
    );
    if (res != true) return;
    await globalState.appController.safeRun(() async {
      await CommonTargetIcon.clearCache();
      globalState.showNotifier(appLocalizations.success);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: const AppIcon(Icons.style_outlined),
      title: Text(appLocalizations.iconConfiguration),
      disableSplash: true,
      subtitle: Text(appLocalizations.iconConfigurationDesc),
      onTap: () {
        showExtend(
          context,
          builder: (_, type) {
            return AdaptiveSheetScaffold(
              type: type,
              body: const _IconConfigView(),
              title: appLocalizations.iconConfiguration,
              actions: [
                IconButton(
                  onPressed: () => showIconSets(context),
                  tooltip: appLocalizations.iconSets,
                  icon: const AppIcon(Icons.collections_outlined),
                ),
                IconButton(
                  onPressed: _handleResetIconCache,
                  tooltip: appLocalizations.resetIconCache,
                  icon: const AppIcon(Icons.cleaning_services_outlined),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _IconConfigView extends ConsumerWidget with WallpaperProxiesTarget {
  const _IconConfigView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconMap = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.iconMap),
    );
    return MapInputPage(
      title: appLocalizations.iconConfiguration,
      map: iconMap,
      keyLabel: appLocalizations.regExp,
      valueLabel: appLocalizations.icon,
      titleBuilder: (item) => EmojiText(item.key),
      leadingBuilder: (item) => Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: CommonTargetIcon(src: item.value, size: 42),
      ),
      subtitleBuilder: (item) => Text(
        iconFileStem(item.value),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      editor: (item) => showSheet<MapEntry<String, String>>(
        context: context,
        props: const SheetProps(
          expandable: false,
          initialFraction: 0.86,
          minFraction: 0.86,
        ),
        builder: (_, type) =>
            _IconRuleSheet(type: type, item: item, keys: iconMap.keys.toSet()),
      ),
      onChange: (value) {
        ref
            .read(proxiesStyleSettingProvider.notifier)
            .updateState((state) => state.copyWith(iconMap: value));
      },
    );
  }
}

class _IconRuleSheet extends StatefulWidget {
  final SheetType type;
  final MapEntry<String, String>? item;
  final Set<String> keys;

  const _IconRuleSheet({
    required this.type,
    required this.item,
    required this.keys,
  });

  @override
  State<_IconRuleSheet> createState() => _IconRuleSheetState();
}

class _IconRuleSheetState extends State<_IconRuleSheet>
    with IdleAutofocusMixin {
  late final _controller = TextEditingController(text: widget.item?.key);
  late String _icon = widget.item?.value ?? '';

  @override
  bool get autofocusWhenIdle => widget.item == null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? get _error {
    final text = _controller.text;
    if (text.isEmpty) return null;
    if (text != widget.item?.key && widget.keys.contains(text)) {
      return appLocalizations.existsTip(appLocalizations.regExp);
    }
    try {
      RegExp(text);
    } catch (_) {
      return appLocalizations.formatError;
    }
    return null;
  }

  Future<void> _handleConfirm() async {
    await context.dismissKeyboard();
    if (!mounted) return;
    Navigator.of(context).pop(MapEntry(_controller.text, _icon));
  }

  Future<void> _handleCancel() async {
    await context.dismissKeyboard();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final valid =
        _controller.text.isNotEmpty && error == null && _icon.isNotEmpty;
    final colorScheme = context.colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleCancel();
      },
      child: AdaptiveSheetScaffold(
        type: widget.type,
        title: appLocalizations.iconConfiguration,
        actions: [
          const IconSetsButton(),
          IconButton(
            tooltip: appLocalizations.confirm,
            onPressed: valid ? _handleConfirm : null,
            icon: const AppIcon(Icons.check),
          ),
        ],
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _icon.isEmpty
                        ? AppIcon(
                            Icons.image_outlined,
                            color: colorScheme.onSurfaceVariant,
                          )
                        : CommonTargetIcon(
                            key: ValueKey(_icon),
                            src: _icon,
                            size: 36,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TvTextField(
                      focusNode: autofocusNode,
                      builder: (tv) => TextField(
                        focusNode: tv.focusNode,
                        readOnly: tv.readOnly,
                        showCursor: tv.showCursor,
                        controller: _controller,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: appLocalizations.regExp,
                          hintText: 'YouTube|Netflix',
                          errorText: error,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: IconPickerBody(
                selected: _icon.isEmpty ? null : _icon,
                suggest: _controller.text,
                onSelect: (value) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() => _icon = value ?? '');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
