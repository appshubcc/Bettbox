import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/config.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/config/general.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnlinePanel extends ConsumerWidget {
  const OnlinePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final panel = ref.watch(
      appSettingProvider.select((state) => state.dashboardPanel),
    );
    return SizedBox(
      height: getWidgetHeight(context, 1),
      child: CommonCard(
        info: Info(label: appLocalizations.onlinePanel, iconData: Icons.launch),
        onPressed: () async {
          final externalController = ref.read(
            patchClashConfigProvider.select(
              (state) => state.externalController,
            ),
          );
          if (externalController != ExternalControllerStatus.open) {
            unawaited(
              showSheet(
                context: context,
                props: const SheetProps(expandable: false),
                builder: (_, type) => AdaptiveSheetScaffold(
                  title: appLocalizations.externalController,
                  type: type,
                  body: generateListView(
                    shrinkWrap: true,
                    generateSection(items: const [ExternalControllerItem()]),
                  ),
                ),
              ),
            );
            return;
          }

          await openDashboardPanel(ref);
        },
        child: Container(
          padding: baseInfoEdgeInsets.copyWith(top: 0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: globalState.measure.bodyMediumHeight + 2,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        appLocalizations.openDashboard(panel.label),
                        style: context.textTheme.bodyMedium?.toLight.adjustSize(
                          0,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
