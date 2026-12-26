import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/common.dart';
import 'package:bett_box/providers/config.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeveloperView extends ConsumerWidget {
  const DeveloperView({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final enable = ref.watch(
      appSettingProvider.select((state) => state.developerMode),
    );
    final items = [
      ...generateSection(
        items: [
          ListItem.switchItem(
            title: Text(appLocalizations.developerMode),
            delegate: SwitchDelegate(
              value: enable,
              onChanged: (value) {
                ref
                    .read(appSettingProvider.notifier)
                    .updateState(
                      (state) => state.copyWith(developerMode: value),
                    );
              },
            ),
          ),
        ],
      ),
      ...generateSection(
        title: appLocalizations.options,
        items: [
          ListItem(
            title: Text(appLocalizations.messageTest),
            onTap: () {
              context.showNotifier(appLocalizations.messageTestTip);
            },
          ),
          ListItem(
            title: Text(appLocalizations.logsTest),
            onTap: () {
              for (int i = 0; i < 100; i++) {
                globalState.appController.addLog(
                  Log.app('[$i]Kicking VillagerTom\'s Ass for Test'),
                );
              }
            },
          ),
          ListItem(
            title: Text(appLocalizations.clearData),
            onTap: () async {
              final res = await globalState.showMessage(
                title: appLocalizations.clearDataTipTitle,
                message: TextSpan(text: appLocalizations.clearDataTipDesc),
                confirmText: appLocalizations.clearData,
              );
              if (res != true) return;
              await globalState.appController.handleClear();
            },
          ),
        ],
      ),
    ];
    return generateListView(items);
  }
}
