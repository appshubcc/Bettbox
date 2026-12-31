import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/views/toolbox.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'tile.dart';

class ToolboxShortcut extends ConsumerWidget {
  final DashboardTileSize? size;

  const ToolboxShortcut({super.key, this.size});

  void _openToolbox(BuildContext context) {
    showExtend(
      context,
      props: const ExtendProps(forceFull: true),
      builder: (_, _) => const ToolboxView(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = this.size ?? DashboardTileSize.small;
    final saved = ref.watch(
      appSettingProvider.select((state) => state.toolboxTiles),
    );
    final items = orderedToolboxEntries(saved);
    final child = switch (size) {
      DashboardTileSize.tall => Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          spacing: 6,
          children: [
            for (final item in items.take(3))
              Expanded(child: ToolboxEntryTile(item: item, showLabel: true)),
          ],
        ),
      ),
      _ => Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Row(
            spacing: 6,
            children: [
              for (final item in items.take(size.cross * 3))
                Expanded(child: ToolboxEntryTile(item: item)),
            ],
          ),
        ),
      ),
    };
    return DashboardTileCard(
      size: size,
      info: Info(
        iconData: Icons.handyman_outlined,
        label: appLocalizations.toolbox,
      ),
      mark: size == DashboardTileSize.small
          ? null
          : DashboardDecor.icon(context, Icons.handyman_rounded, 80),
      markAngle: -0.32,
      onPressed: () => _openToolbox(context),
      child: child,
    );
  }
}
