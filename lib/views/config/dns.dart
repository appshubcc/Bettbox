import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/editor.dart';
import 'package:bett_box/state.dart';
import 'package:material_ui/material_ui.dart';

final _dnsKeyPattern = RegExp(r'^dns:', multiLine: true);

void showDnsConfig(BuildContext context) {
  final profile = globalState.config.currentProfile;
  if (profile == null) {
    globalState.showNotifier(appLocalizations.nullProfileDesc);
    return;
  }
  unawaited(
    BaseNavigator.push(
      context,
      EditorPage(
        title: 'DNS',
        readOnly: true,
        expandedKey: 'dns',
        contentLoader: () async {
          final content = await globalState.getRuntimeConfigContent(
            patchConfig: globalState.config.patchClashConfig,
            profile: profile,
          );
          if (!_dnsKeyPattern.hasMatch(content)) {
            globalState.showNotifier(appLocalizations.dnsNotEnabled);
          }
          return content;
        },
      ),
      maintainState: false,
    ),
  );
}
