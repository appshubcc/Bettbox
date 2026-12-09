import 'package:material_ui/material_ui.dart';

import '../common/common.dart';
import 'wallpaper.dart';

class const NullStatus({
  super.key,
  required final String label,
  final IconData? icon,
  final String? description,
  final Widget? action,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final description = this.description;
    final action = this.action;
    final colorScheme = context.colorScheme;
    final title = Text(
      label,
      textAlign: TextAlign.center,
      style: context.textTheme.titleMedium?.toBold,
    );
    if (icon == null && description == null && action == null) {
      return Center(child: WallpaperLabel(child: title));
    }
    final opacity = WallpaperScope.opacityOf(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              context.resolveIcon(icon),
              size: 34,
              color: colorScheme.primary.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 18),
        ],
        title,
        if (description != null) ...[
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (action != null) ...[const SizedBox(height: 22), action],
      ],
    );
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        child: opacity == null
            ? content
            : Container(
                padding: const EdgeInsets.all(24),
                decoration: ShapeDecoration(
                  color: colorScheme.cardColor.withValues(alpha: opacity),
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: WallpaperScope.borderSideOf(colorScheme),
                  ),
                ),
                child: content,
              ),
      ),
    );
  }
}
