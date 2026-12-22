import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/app.dart';
import 'package:bett_box/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'dialog.dart';

class AppUpdateDialog extends ConsumerWidget {
  const AppUpdateDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateStateProvider);
    if (update == null) return const SizedBox.shrink();
    final status = update.status;
    final progress = status == AppUpdateStatus.ready ? 1.0 : update.progress;
    return CommonDialog(
      title: appLocalizations.discoverNewVersion,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            status == AppUpdateStatus.downloading
                ? appLocalizations.backgroundDownload
                : appLocalizations.close,
          ),
        ),
        if (status == AppUpdateStatus.ready)
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(appLocalizations.install),
          ),
        if (status == AppUpdateStatus.available)
          TextButton(
            onPressed: globalState.appController.downloadAppUpdate,
            child: Text(appLocalizations.retry),
          ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            update.tagName,
            style: context.textTheme.headlineSmall?.copyWith(
              color: context.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: status == AppUpdateStatus.downloading && progress == 0
                ? null
                : progress,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            backgroundColor: context.colorScheme.primary.opacity12,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(switch (status) {
                  AppUpdateStatus.available =>
                    appLocalizations.updateDownloadFailed,
                  AppUpdateStatus.downloading =>
                    appLocalizations.updateDownloading,
                  AppUpdateStatus.ready => appLocalizations.updateDownloaded,
                }),
              ),
              if (status != AppUpdateStatus.available)
                Text('${(progress * 100).floor()}%'),
            ],
          ),
        ],
      ),
    );
  }
}
