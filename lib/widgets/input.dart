import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/common/network_matcher.dart';
import 'package:bett_box/models/common.dart';
import 'package:bett_box/models/widget.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/dialog.dart';
import 'package:bett_box/widgets/null_status.dart';
import 'package:bett_box/widgets/text.dart';
import 'package:material_ui/material_ui.dart';

import 'card.dart';
import 'effect.dart';
import 'float_layout.dart';
import 'list.dart';
import 'popup.dart';
import 'scaffold.dart';
import 'sheet.dart';
import 'tv_focus.dart';
import 'tv_text_field.dart';

class OptionsDialog<T> extends StatelessWidget {
  final String title;
  final List<T> options;
  final T value;
  final String Function(T value) textBuilder;
  final String? Function(T value)? subtitleBuilder;

  const OptionsDialog({
    super.key,
    required this.title,
    required this.options,
    required this.textBuilder,
    this.subtitleBuilder,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: title,
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            OptionItem(
              text: textBuilder(option),
              subtitle: subtitleBuilder?.call(option),
              selected: value == option,
              onTap: () {
                Navigator.of(context).pop(option);
              },
            ),
        ],
      ),
    );
  }
}

class OptionItem extends StatelessWidget {
  final String text;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  const OptionItem({
    super.key,
    required this.text,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected ? colorScheme.secondaryContainer : Colors.transparent,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          focusColor: colorScheme.primary.withValues(alpha: 0.18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Semantics(
                  checked: selected,
                  inMutuallyExclusiveGroup: true,
                  child: Icon(
                    context.resolveIcon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                    ),
                    size: 21,
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (selected)
                        Semantics(
                          label: text,
                          child: ExcludeSemantics(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: EmojiText(
                                text,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        EmojiText(
                          text,
                          style: context.textTheme.bodyMedium,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      if (subtitle case final subtitle?
                          when subtitle.trim().isNotEmpty)
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CommonCheckBox extends StatelessWidget {
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool isCircle;

  const CommonCheckBox({
    required this.value,
    required this.onChanged,
    this.isCircle = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Checkbox(
      shape: isCircle ? const CircleBorder() : null,
      value: value,
      onChanged: onChanged,
    );
  }
}

class InputDialog extends StatefulWidget {
  final String title;
  final Widget? description;
  final String value;
  final String? suffixText;
  final String? labelText;
  final String? resetValue;
  final String? hintText;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final bool? obscureText;
  final bool autofocus;
  final bool delayedFocus;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  const InputDialog({
    super.key,
    required this.title,
    this.description,
    required this.value,
    this.suffixText,
    this.resetValue,
    this.hintText,
    this.validator,
    this.obscureText,
    this.labelText,
    this.autofocus = false,
    this.delayedFocus = false,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
  });

  @override
  State<InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<InputDialog> with IdleAutofocusMixin {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController textController;
  late bool _obscure = widget.obscureText ?? false;
  String get value => widget.value;

  String get title => widget.title;

  String? get suffixText => widget.suffixText;

  @override
  void initState() {
    super.initState();
    textController = TextEditingController(text: value);
  }

  @override
  bool get autofocusWhenIdle => widget.autofocus || widget.delayedFocus;

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdate() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }
    final text = textController.value.text;
    await context.dismissKeyboard();
    if (!mounted) return;
    Navigator.of(context).pop<String>(text);
  }

  Future<void> _handleReset() async {
    final resetVal = widget.resetValue;
    if (resetVal == null) {
      return;
    }
    await context.dismissKeyboard();
    if (!mounted) return;
    Navigator.of(context).pop<String>(resetVal);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await context.dismissKeyboard();
        if (!context.mounted) return;
        Navigator.of(context).pop();
      },
      child: CommonDialog(
        title: title,
        actions: [
          if (widget.resetValue != null &&
              textController.value.text != widget.resetValue) ...[
            TextButton(
              onPressed: _handleReset,
              child: Text(appLocalizations.reset),
            ),
            const SizedBox(width: 4),
          ],
          TextButton(
            onPressed: _handleUpdate,
            child: Text(appLocalizations.submit),
          ),
        ],
        child: Form(
          autovalidateMode: widget.autovalidateMode,
          key: _formKey,
          child: Wrap(
            runSpacing: 16,
            children: [
              TvTextField(
                focusNode: autofocusNode,
                builder: (tv) => TextFormField(
                  focusNode: tv.focusNode,
                  readOnly: tv.readOnly,
                  showCursor: tv.showCursor,
                  obscureText: _obscure,
                  keyboardType:
                      widget.keyboardType ??
                      (widget.obscureText == true
                          ? TextInputType.visiblePassword
                          : TextInputType.text),
                  textInputAction:
                      widget.textInputAction ?? TextInputAction.done,
                  maxLines: widget.obscureText == true ? 1 : widget.maxLines,
                  minLines: 1,
                  controller: textController,
                  onFieldSubmitted: (_) {
                    _handleUpdate();
                  },
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    suffixText: suffixText,
                    hintText: widget.hintText,
                    labelText: widget.labelText,
                    suffixIcon: widget.obscureText == true
                        ? IconButton(
                            icon: Icon(
                              context.resolveIcon(
                                _obscure
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _obscure = !_obscure;
                              });
                            },
                          )
                        : null,
                  ),
                  validator: widget.validator,
                ),
              ),
              ?widget.description,
            ],
          ),
        ),
      ),
    );
  }
}

class ListInputPage extends StatefulWidget {
  final String title;
  final List<String> items;
  final Widget Function(String item) titleBuilder;
  final Widget Function(String item)? subtitleBuilder;
  final Widget Function(String item)? leadingBuilder;
  final String? valueLabel;
  final Widget? header;
  final SheetType type;
  final bool splitByComma;
  final bool isCidr;
  final VoidCallback? onReset;
  final Function(List<String> items) onChange;

  const ListInputPage({
    super.key,
    required this.title,
    required this.items,
    required this.titleBuilder,
    required this.onChange,
    this.leadingBuilder,
    this.valueLabel,
    this.subtitleBuilder,
    this.header,
    this.type = SheetType.page,
    this.splitByComma = false,
    this.isCidr = false,
    this.onReset,
  });

  @override
  State<ListInputPage> createState() => _ListInputPageState();
}

class _ListInputPageState extends State<ListInputPage> {
  static final _separatorRegExp = RegExp(r'[\s,;，；、]+');

  Set<String>? _selected;

  List<String> get items => widget.items;

  Set<String> _parse(String text) => {
    for (final part in text.split(
      widget.splitByComma ? _separatorRegExp : '\n',
    ))
      if (part.trim() case final value when value.isNotEmpty)
        widget.isCidr ? NetworkMatcher.normalizeCIDR(value) ?? value : value,
  };

  String? _validate(String? text, Set<String> others) {
    final values = _parse(text ?? '');
    if (values.isEmpty) {
      return appLocalizations.emptyTip(appLocalizations.value);
    }
    if (widget.isCidr) {
      for (final value in values) {
        if (NetworkMatcher.normalizeCIDR(value) == null) {
          return appLocalizations.invalidCidrTip(value);
        }
      }
    }
    if (others.containsAll(values)) {
      return appLocalizations.existsTip(appLocalizations.value);
    }
    return null;
  }

  String _helperOf(String text) {
    final values = _parse(text);
    if (values.length < 2) {
      return widget.splitByComma
          ? appLocalizations.itemPerLineCommaTip
          : appLocalizations.itemPerLineTip;
    }
    final count = values.difference(items.toSet()).length;
    final skipped = values.length - count;
    return skipped == 0
        ? appLocalizations.addItemsTip(count)
        : appLocalizations.addItemsSkippedTip(count, skipped);
  }

  Future<void> _handleAddOrEdit([String? item]) async {
    final others = items.toSet()..remove(item);
    final text = await globalState.showCommonDialog<String>(
      child: AddDialog(
        valueField: Field(
          label: widget.valueLabel ?? appLocalizations.value,
          value: item ?? '',
          validator: (text) => _validate(text, others),
        ),
        title: widget.title,
        helperBuilder: item == null ? _helperOf : null,
      ),
    );
    if (text == null || !mounted) return;
    final values = _parse(text).difference(others);
    final nextItems = List<String>.from(items);
    final index = item == null ? -1 : nextItems.indexOf(item);
    if (index == -1) {
      nextItems.addAll(values);
    } else {
      nextItems.replaceRange(index, index + 1, values);
    }
    widget.onChange(nextItems);
  }

  void _handleDelete(String item) {
    widget.onChange(List<String>.from(items)..remove(item));
  }

  void _handleMove(int from, int to) {
    final nextItems = List<String>.from(items);
    nextItems.insert(to, nextItems.removeAt(from));
    widget.onChange(nextItems);
  }

  void _handleSelect(String item) {
    setState(() {
      _selected = switch (_selected) {
        final selected? when selected.contains(item) => selected.difference({
          item,
        }),
        final selected => {...?selected, item},
      };
    });
  }

  Future<void> _handleDeleteSelected(Set<String> selected) async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.deleteItemsTip(selected.length)),
      confirmText: appLocalizations.delete,
    );
    if (res != true || !mounted) return;
    setState(() => _selected = null);
    widget.onChange([
      for (final item in items)
        if (!selected.contains(item)) item,
    ]);
  }

  Future<void> _handleReset(VoidCallback onReset) async {
    final res = await globalState.showMessage(
      title: appLocalizations.reset,
      message: TextSpan(text: appLocalizations.resetTip),
    );
    if (res != true || !mounted) return;
    onReset();
  }

  List<Widget> _buildActions() {
    if (_selected case final selected?) {
      final isSelectAll = selected.containsAll(items);
      return [
        IconButton(
          onPressed: () {
            setState(() => _selected = isSelectAll ? {} : items.toSet());
          },
          tooltip: appLocalizations.selectAll,
          icon: AppIcon(isSelectAll ? Icons.deselect : Icons.select_all),
        ),
        IconButton(
          onPressed: selected.isEmpty
              ? null
              : () => _handleDeleteSelected(selected),
          tooltip: appLocalizations.delete,
          icon: const AppIcon(Icons.delete_outline),
        ),
      ];
    }
    final menuItems = [
      if (items.isNotEmpty)
        PopupMenuItemData(
          icon: Icons.delete_sweep_outlined,
          label: appLocalizations.batchDelete,
          onPressed: () => setState(() => _selected = {}),
        ),
      if (widget.onReset case final onReset?)
        PopupMenuItemData(
          icon: Icons.replay,
          label: appLocalizations.reset,
          onPressed: () => _handleReset(onReset),
        ),
    ];
    return [
      if (menuItems.isNotEmpty)
        CommonPopupBox(
          targetBuilder: (open) => IconButton(
            onPressed: () => open(offset: const Offset(0, 20)),
            tooltip: appLocalizations.more,
            icon: const AppIcon(Icons.more_vert),
          ),
          popup: CommonPopupMenu(items: menuItems),
        ),
    ];
  }

  Widget _buildItem(int index) {
    final item = items[index];
    final selected = _selected;
    final isSelected = selected?.contains(item);
    final card = CommonCard(
      elevated: false,
      isSelected: isSelected,
      child: ListItem(
        leading: widget.leadingBuilder?.call(item),
        title: widget.titleBuilder(item),
        subtitle: widget.subtitleBuilder?.call(item),
        trailing: isSelected != null
            ? ExcludeSemantics(
                child: CommonCheckBox(
                  isCircle: true,
                  value: isSelected,
                  onChanged: (_) => _handleSelect(item),
                ),
              )
            : _buildItemActions(
                index: index,
                count: items.length,
                onMove: _handleMove,
                delete: IconButton(
                  icon: Icon(context.resolveIcon(Icons.delete_outline)),
                  onPressed: () => _handleDelete(item),
                ),
              ),
      ),
      onPressed: () {
        if (isSelected != null) {
          _handleSelect(item);
        } else {
          _handleAddOrEdit(item);
        }
      },
    );
    return _InputItem(
      key: ValueKey(item),
      isSelected != null
          ? card
          : ReorderableDelayedDragStartListener(index: index, child: card),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return AdaptiveSheetScaffold(
      type: widget.type,
      title: widget.title,
      actions: _buildActions(),
      editState: selected == null
          ? null
          : AppBarEditState(
              editCount: selected.length,
              onExit: () => setState(() => _selected = null),
            ),
      body: FloatLayout(
        floatingWidget: selected != null
            ? const SizedBox.shrink()
            : FloatWrapper(
                child: FloatingActionButton(
                  onPressed: () async {
                    await context.dismissKeyboard();
                    if (!context.mounted) return;
                    unawaited(_handleAddOrEdit());
                  },
                  child: Icon(context.resolveIcon(Icons.add)),
                ),
              ),
        child: items.isEmpty
            ? NullStatus(label: appLocalizations.noData)
            : ScrollEdgeRise(
                builder: (_, rise) => ReorderableListView.builder(
                  header: widget.header,
                  padding: EdgeInsets.only(
                    top: rise,
                    bottom: 16 + 64 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  buildDefaultDragHandles: false,
                  itemCount: items.length,
                  itemBuilder: (_, index) => _buildItem(index),
                  // ignore: deprecated_member_use
                  onReorder: (oldIndex, newIndex) {
                    if (oldIndex < newIndex) {
                      newIndex -= 1;
                    }
                    _handleMove(oldIndex, newIndex);
                  },
                ),
              ),
      ),
    );
  }
}

class MapInputPage extends StatelessWidget {
  final String title;
  final Map<String, String> map;
  final Widget Function(MapEntry<String, String> item) titleBuilder;
  final Widget Function(MapEntry<String, String> item)? subtitleBuilder;
  final Widget Function(MapEntry<String, String> item)? leadingBuilder;
  final String? keyLabel;
  final String? valueLabel;
  final Function(Map<String, String> items) onChange;
  final bool Function(MapEntry<String, String> item)? canDelete;
  final Future<MapEntry<String, String>?> Function(
    MapEntry<String, String>? item,
  )?
  editor;

  const MapInputPage({
    super.key,
    required this.title,
    required this.map,
    required this.titleBuilder,
    required this.onChange,
    this.leadingBuilder,
    this.keyLabel,
    this.valueLabel,
    this.subtitleBuilder,
    this.canDelete,
    this.editor,
  });

  List<MapEntry<String, String>> get items =>
      List<MapEntry<String, String>>.from(map.entries);

  Future<void> _handleAddOrEdit([MapEntry<String, String>? item]) async {
    final editor = this.editor;
    final value = editor != null ? await editor(item) : await _showDialog(item);
    if (value == null) return;
    final index = items.indexWhere((entry) {
      return entry.key == item?.key;
    });

    final nextItems = List<MapEntry<String, String>>.from(items);
    if (item != null) {
      nextItems[index] = value;
    } else {
      nextItems.add(value);
    }
    onChange(Map.fromEntries(nextItems));
  }

  Future<MapEntry<String, String>?> _showDialog(
    MapEntry<String, String>? item,
  ) {
    uniqueValidator(String? value) {
      final index = items.indexWhere((entry) {
        return entry.key == value;
      });
      final current = item?.key == value;
      if (index != -1 && !current) {
        return appLocalizations.existsTip(appLocalizations.key);
      }
      return null;
    }

    final keyField = Field(
      label: keyLabel ?? appLocalizations.key,
      value: item == null ? '' : item.key,
      validator: uniqueValidator,
    );

    final valueField = Field(
      label: valueLabel ?? appLocalizations.value,
      value: item == null ? '' : item.value,
    );

    return globalState.showCommonDialog<MapEntry<String, String>>(
      child: AddDialog(
        keyField: keyField,
        valueField: valueField,
        title: title,
      ),
    );
  }

  void _handleDelete(MapEntry<String, String> item) {
    final entries = List<MapEntry<String, String>>.from(items);
    final index = entries.indexWhere((entry) {
      return entry.key == item.key && item.value == entry.value;
    });
    if (index != -1) {
      entries.removeAt(index);
    }
    onChange(Map.fromEntries(entries));
  }

  void _handleMove(int from, int to) {
    final nextItems = List<MapEntry<String, String>>.from(items);
    nextItems.insert(to, nextItems.removeAt(from));
    onChange(Map.fromEntries(nextItems));
  }

  @override
  Widget build(BuildContext context) {
    return FloatLayout(
      floatingWidget: FloatWrapper(
        child: FloatingActionButton(
          onPressed: () async {
            await context.dismissKeyboard();
            if (!context.mounted) return;
            unawaited(_handleAddOrEdit());
          },
          child: Icon(context.resolveIcon(Icons.add)),
        ),
      ),
      child: items.isEmpty
          ? NullStatus(label: appLocalizations.noData)
          : ScrollEdgeRise(
              builder: (_, rise) => ReorderableListView.builder(
                padding: EdgeInsets.only(
                  top: rise,
                  bottom: 16 + 64 + MediaQuery.viewPaddingOf(context).bottom,
                ),
                proxyDecorator: proxyDecorator,
                buildDefaultDragHandles: false,
                itemCount: items.length,
                itemBuilder: (_, index) {
                  final e = items[index];
                  return _InputItem(
                    key: ValueKey(e.key),
                    ReorderableDelayedDragStartListener(
                      index: index,
                      child: CommonCard(
                        elevated: false,
                        child: ListItem(
                          leading: leadingBuilder != null
                              ? leadingBuilder!(e)
                              : null,
                          title: titleBuilder(e),
                          subtitle: subtitleBuilder != null
                              ? subtitleBuilder!(e)
                              : null,
                          trailing: _buildItemActions(
                            index: index,
                            count: items.length,
                            onMove: _handleMove,
                            delete: (canDelete == null || canDelete!(e))
                                ? IconButton(
                                    icon: Icon(
                                      context.resolveIcon(Icons.delete_outline),
                                    ),
                                    onPressed: () {
                                      _handleDelete(e);
                                    },
                                  )
                                : null,
                          ),
                        ),
                        onPressed: () {
                          _handleAddOrEdit(e);
                        },
                      ),
                    ),
                  );
                },
                // ignore: deprecated_member_use
                onReorder: (oldIndex, newIndex) {
                  if (oldIndex < newIndex) {
                    newIndex -= 1;
                  }
                  _handleMove(oldIndex, newIndex);
                },
              ),
            ),
    );
  }
}

Widget? _buildItemActions({
  required int index,
  required int count,
  required void Function(int from, int to) onMove,
  required Widget? delete,
}) {
  if (!globalState.isAndroidTV) return delete;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      TvReorderButtons(index: index, count: count, onMove: onMove),
      ?delete,
    ],
  );
}

class AddDialog extends StatefulWidget {
  final String title;
  final Field? keyField;
  final Field valueField;
  final String Function(String text)? helperBuilder;

  const AddDialog({
    super.key,
    required this.title,
    this.keyField,
    required this.valueField,
    this.helperBuilder,
  });

  @override
  State<AddDialog> createState() => _AddDialogState();
}

class _AddDialogState extends State<AddDialog> with IdleAutofocusMixin {
  TextEditingController? keyController;
  late TextEditingController valueController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Field? get keyField => widget.keyField;

  Field get valueField => widget.valueField;

  @override
  bool get autofocusWhenIdle => true;

  @override
  void initState() {
    super.initState();
    if (keyField != null) {
      keyController = TextEditingController(text: keyField!.value);
    }
    valueController = TextEditingController(text: valueField.value);
  }

  @override
  void dispose() {
    keyController?.dispose();
    valueController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await context.dismissKeyboard();
    if (!mounted) return;
    if (keyField != null) {
      Navigator.of(context).pop<MapEntry<String, String>>(
        MapEntry(keyController!.text, valueController.text),
      );
    } else {
      Navigator.of(context).pop<String>(valueController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final helperBuilder = widget.helperBuilder;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await context.dismissKeyboard();
        if (!context.mounted) return;
        Navigator.of(context).pop();
      },
      child: CommonDialog(
        title: widget.title,
        actions: [
          TextButton(onPressed: _submit, child: Text(appLocalizations.confirm)),
        ],
        child: Form(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          key: _formKey,
          child: Wrap(
            runSpacing: 16,
            children: [
              if (keyField != null)
                TvTextField(
                  focusNode: autofocusNode,
                  builder: (tv) => TextFormField(
                    focusNode: tv.focusNode,
                    readOnly: tv.readOnly,
                    showCursor: tv.showCursor,
                    maxLines: 2,
                    minLines: 1,
                    controller: keyController,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: keyField!.label,
                    ),
                    validator: (String? value) {
                      String? res;
                      if (keyField!.validator != null) {
                        res = keyField!.validator!(value);
                      }
                      if (res != null) {
                        return res;
                      }
                      if (value == null || value.isEmpty) {
                        return appLocalizations.emptyTip(appLocalizations.key);
                      }
                      return null;
                    },
                  ),
                ),
              TvTextField(
                focusNode: keyField == null ? autofocusNode : null,
                builder: (tv) => TextFormField(
                  focusNode: tv.focusNode,
                  readOnly: tv.readOnly,
                  showCursor: tv.showCursor,
                  maxLines: helperBuilder == null ? 3 : 6,
                  minLines: 1,
                  controller: valueController,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: valueField.label,
                    errorMaxLines: 2,
                    helper: helperBuilder == null
                        ? null
                        : ValueListenableBuilder(
                            valueListenable: valueController,
                            builder: (_, value, _) =>
                                Text(helperBuilder(value.text)),
                          ),
                  ),
                  validator: (String? value) {
                    String? res;
                    if (valueField.validator != null) {
                      res = valueField.validator!(value);
                    }
                    if (res != null) {
                      return res;
                    }
                    if (value == null || value.isEmpty) {
                      return appLocalizations.emptyTip(appLocalizations.value);
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputItem extends StatelessWidget {
  final Widget child;

  const _InputItem(this.child, {super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 0,
      key: key,
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16),
        margin: EdgeInsets.symmetric(vertical: 8),
        child: child,
      ),
    );
  }
}
