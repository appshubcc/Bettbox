part of 'other_setting.dart';

String? _validateNetworks(String? value) => NetworkMatcher.getValidationError(
  value ?? '',
  invalidFormatMsg: appLocalizations.invalidIpFormat,
  duplicateMsg: appLocalizations.existsTip(appLocalizations.networkMatch),
  tooManyRulesMsg: appLocalizations.tooManyRules,
);

String _actionLabel(bool connect) => connect
    ? appLocalizations.smartNetworkConnect
    : appLocalizations.smartNetworkDisconnect;

String _networkLabel(bool cellular) =>
    cellular ? appLocalizations.smartNetworkCellular : 'Wi-Fi / LAN';

class SmartNetworkRules extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const SmartNetworkRules({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final rules = NetworkMatcher.parseRules(value);
    void save() => onChanged(rules.map((rule) => rule.encode()).join(','));

    Future<void> edit([int? index]) async {
      final rule = await globalState.showCommonDialog<NetworkRule>(
        child: _NetworkRuleDialog(
          initial: index == null ? null : rules[index],
          otherTargets: {
            for (final (i, entry) in rules.indexed)
              if (i != index) ?entry.targetKey,
          },
        ),
      );
      if (rule == null || !context.mounted) return;
      if (index == null) {
        rules.add(rule);
      } else {
        rules[index] = rule;
      }
      save();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListHeader(
          title: appLocalizations.networkMatch,
          padding: const EdgeInsets.only(left: 16, right: 8),
          actions: [
            IconButton(
              tooltip: appLocalizations.edit,
              icon: const AppIcon(Icons.edit_outlined),
              onPressed: () async {
                final result = await globalState.showCommonDialog<String>(
                  child: InputDialog(
                    title: appLocalizations.networkMatch,
                    value: value,
                    hintText: 'Gateway:192.168.50.1,Cellular',
                    maxLines: 3,
                    validator: _validateNetworks,
                  ),
                );
                if (result != null && context.mounted) onChanged(result);
              },
            ),
            IconButton(
              tooltip: appLocalizations.addRule,
              icon: const AppIcon(Icons.add),
              onPressed: rules.length < NetworkMatcher.maxRules
                  ? () => edit()
                  : null,
            ),
          ],
        ),
        for (final (index, rule) in rules.indexed)
          ListItem(
            title: Text(_actionLabel(rule.connect)),
            subtitle: Text(
              rule.isCellular
                  ? _networkLabel(true)
                  : '${_networkLabel(false)} · ${rule.target}',
            ),
            onTap: () => edit(index),
            trailing: IconButton(
              tooltip: appLocalizations.delete,
              icon: const AppIcon(Icons.delete_outline),
              onPressed: () {
                rules.removeAt(index);
                save();
              },
            ),
          ),
      ],
    );
  }
}

class _NetworkRuleDialog extends StatefulWidget {
  final NetworkRule? initial;
  final Set<String> otherTargets;

  const _NetworkRuleDialog({required this.initial, required this.otherTargets});

  @override
  State<_NetworkRuleDialog> createState() => _NetworkRuleDialogState();
}

class _NetworkRuleDialogState extends State<_NetworkRuleDialog> {
  late bool connect = widget.initial?.connect ?? false;
  late bool cellular = widget.initial?.isCellular ?? false;
  late final controller = TextEditingController(
    text: widget.initial?.isCellular == true ? '' : widget.initial?.target,
  );
  String? error;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _save() {
    final target = cellular ? NetworkRule.cellular : controller.text.trim();
    final rule = NetworkRule(target, connect: connect);
    final key = rule.targetKey;
    if (key == null || (!cellular && rule.isCellular)) {
      setState(() => error = appLocalizations.invalidIpFormat);
      return;
    }
    if (widget.otherTargets.contains(key)) {
      setState(
        () => error = appLocalizations.existsTip(appLocalizations.networkMatch),
      );
      return;
    }
    Navigator.of(context).pop(rule);
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: widget.initial == null
          ? appLocalizations.addRule
          : appLocalizations.networkMatch,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.cancel),
        ),
        TextButton(onPressed: _save, child: Text(appLocalizations.save)),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListItem<bool>.options(
            title: Text(appLocalizations.action),
            trailing: ListItemValue(_actionLabel(connect)),
            delegate: OptionsDelegate<bool>(
              title: appLocalizations.action,
              value: connect,
              options: const [true, false],
              textBuilder: _actionLabel,
              onChanged: (value) {
                if (value != null) setState(() => connect = value);
              },
            ),
          ),
          ListItem<bool>.options(
            title: Text(appLocalizations.network),
            trailing: ListItemValue(_networkLabel(cellular)),
            delegate: OptionsDelegate<bool>(
              title: appLocalizations.network,
              value: cellular,
              options: const [false, true],
              textBuilder: _networkLabel,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    cellular = value;
                    error = null;
                  });
                }
              },
            ),
          ),
          if (!cellular) ...[
            const SizedBox(height: 12),
            TvTextField(
              builder: (tv) => TextField(
                focusNode: tv.focusNode,
                readOnly: tv.readOnly,
                showCursor: tv.showCursor,
                controller: controller,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: appLocalizations.networkMatch,
                  hintText: appLocalizations.networkMatchHint,
                ),
                onChanged: (_) {
                  if (error != null) setState(() => error = null);
                },
                onSubmitted: (_) => _save(),
              ),
            ),
          ],
          if (error != null)
            Text(error!, style: TextStyle(color: context.colorScheme.error)),
        ],
      ),
    );
  }
}
