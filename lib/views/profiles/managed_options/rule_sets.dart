part of '../managed_options.dart';

class _MrsUrlDialog extends StatefulWidget {
  final Set<String> existing;

  const _MrsUrlDialog({required this.existing});

  @override
  State<_MrsUrlDialog> createState() => _MrsUrlDialogState();
}

class _MrsUrlDialogState extends State<_MrsUrlDialog> with IdleAutofocusMixin {
  final _controller = TextEditingController();
  String? _behavior;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _selected =>
      _behavior ?? CustomRuleSet.guessBehavior(_controller.text);

  void _handleSubmit() {
    final url = _controller.text.trim();
    if (!CustomRuleSet.isValidUrl(url)) {
      setState(() => _error = appLocalizations.checkUrlTip);
      return;
    }
    final key = CustomRuleSet(behavior: _selected, url: url).key;
    if (widget.existing.contains(key)) {
      setState(() => _error = appLocalizations.existsTip(appLocalizations.url));
      return;
    }
    Navigator.of(context).pop(key);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return CommonDialog(
      title: appLocalizations.customRuleSetUrl,
      actions: [
        TextButton(
          onPressed: _handleSubmit,
          child: Text(appLocalizations.confirm),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TvTextField(
            focusNode: autofocusNode,
            builder: (tv) => TextField(
              focusNode: tv.focusNode,
              readOnly: tv.readOnly,
              showCursor: tv.showCursor,
              controller: _controller,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _handleSubmit(),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: appLocalizations.url,
                errorText: _error,
                errorMaxLines: 2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final behavior in CustomRuleSet.behaviors)
                ChoiceChip(
                  label: Text(
                    behavior == CustomRuleSet.ipcidr
                        ? appLocalizations.ipcidr
                        : appLocalizations.domain,
                  ),
                  selected: behavior == selected,
                  onSelected: (_) => setState(() => _behavior = behavior),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RuleSetPickerSheet extends StatefulWidget with WallpaperProfilesTarget {
  final SheetType type;
  final RouteCatalogIndex catalog;
  final List<String> selected;
  final ValueChanged<List<String>> onSave;

  const _RuleSetPickerSheet({
    required this.type,
    required this.catalog,
    required this.selected,
    required this.onSave,
  });

  @override
  State<_RuleSetPickerSheet> createState() => _RuleSetPickerSheetState();
}

class _RuleSetPickerSheetState extends State<_RuleSetPickerSheet> {
  late final List<String> _selected = List.of(widget.selected);
  late final _index = _SearchIndex<RouteRuleSet>(
    widget.catalog.catalog.sets,
    (set) => [?set.name, set.tag],
  );
  String _query = '';
  bool _dirty = false;

  void _toggle(String key) {
    setState(() {
      if (!_selected.remove(key)) _selected.add(key);
      _dirty = true;
    });
  }

  Future<void> _handleSave() async {
    widget.onSave(List.of(_selected));
    _dirty = false;
    Navigator.of(context).pop();
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    return showSaveChangesDialog(onSave: _handleSave);
  }

  @override
  Widget build(BuildContext context) {
    final searched = _index.search(_query);
    final sets = _query.trim().isEmpty
        ? [
            for (final set in searched)
              if (_selected.contains(set.key) ||
                  !sensitiveRoutePattern.hasMatch(set.tag))
                set,
          ]
        : searched;
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AdaptiveSheetScaffold(
        type: widget.type,
        title: appLocalizations.addRuleSet,
        actions: [
          IconButton(
            onPressed: _handleSave,
            icon: const AppIcon(Icons.check),
            tooltip: appLocalizations.confirm,
          ),
        ],
        body: Column(
          children: [
            _SearchField(
              hintText: appLocalizations.searchRuleSets,
              onChanged: (value) => setState(() => _query = value),
            ),
            Expanded(
              child: sets.isEmpty
                  ? NullStatus(label: appLocalizations.noData)
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: sets.length,
                      itemBuilder: (_, index) {
                        final set = sets[index];
                        final key = set.key;
                        final count = set.count;
                        return ListTile(
                          key: ValueKey(key),
                          contentPadding: const EdgeInsets.only(
                            left: 20,
                            right: 12,
                          ),
                          leading: _RouteIcon(url: routeIconUrl(set.icon)),
                          title: Text(
                            set.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            [
                              set.type,
                              if (set.label != set.tag) set.tag,
                              if (count != null)
                                appLocalizations.ruleCount(count),
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Checkbox(
                            value: _selected.contains(key),
                            onChanged: (_) => _toggle(key),
                          ),
                          onTap: () => _toggle(key),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
