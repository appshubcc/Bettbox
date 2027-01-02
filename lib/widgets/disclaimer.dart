import 'package:bett_box/common/common.dart';
import 'package:bett_box/state.dart';
import 'package:material_ui/material_ui.dart';

import 'help.dart';

class DisclaimerContent extends StatelessWidget {
  final bool showAgree;

  const DisclaimerContent({super.key, required this.showAgree});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final bodyStyle = textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
      height: 1.55,
    );
    final smallStyle = textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      height: 1.5,
    );
    final labelStyle = textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    final services = [
      (
        icon: Icons.network_check_rounded,
        label: appLocalizations.networkDetection,
        text: appLocalizations.privacyNetworkDesc,
      ),
      (
        icon: Icons.system_update_alt_rounded,
        label: appLocalizations.checkUpdate,
        text: appLocalizations.privacyUpdateDesc,
      ),
    ];
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(appLocalizations.disclaimerTitle, style: labelStyle),
        const SizedBox(height: 6),
        Text(appLocalizations.disclaimerDesc, style: bodyStyle),
        const SizedBox(height: 16),
        Text(appLocalizations.privacyTitle, style: labelStyle),
        const SizedBox(height: 6),
        Text(appLocalizations.privacyDesc, style: bodyStyle),
        const SizedBox(height: 12),
        HelpCard(
          children: [
            for (final service in services)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppIcon(service.icon, size: 20, color: colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(service.label, style: labelStyle),
                        const SizedBox(height: 3),
                        Text(service.text, style: smallStyle),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
        if (showAgree) ...[
          const SizedBox(height: 14),
          Text(appLocalizations.disclaimerAgree, style: smallStyle),
        ],
      ],
    );
    return globalState.isAndroidTV
        ? Focus(autofocus: true, child: content)
        : content;
  }
}
