import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/state.dart';
import 'package:material_ui/material_ui.dart';

import 'dialog.dart';

typedef HelpItem = ({String label, String text});

class HelpButton extends StatelessWidget {
  final String title;
  final String intro;
  final List<HelpItem> items;

  const HelpButton({
    super.key,
    required this.title,
    required this.intro,
    this.items = const [],
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: title,
      onPressed: () => unawaited(
        globalState.showAdaptiveSheet<void>(
          child: HelpDialog(title: title, intro: intro, items: items),
        ),
      ),
      icon: const AppIcon(Icons.help_outline_rounded),
    );
  }
}

class HelpDialog extends StatelessWidget {
  final String title;
  final String intro;
  final List<HelpItem> items;

  const HelpDialog({
    super.key,
    required this.title,
    required this.intro,
    this.items = const [],
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          intro,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.55,
          ),
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: 16),
          HelpCard(
            children: [
              for (final item in items)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.text,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
    return CommonDialog(
      title: title,
      child: globalState.isAndroidTV
          ? Focus(autofocus: true, child: content)
          : content,
    );
  }
}

class HelpCard extends StatelessWidget {
  final List<Widget> children;

  const HelpCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              Divider(
                height: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: child,
            ),
          ],
        ],
      ),
    );
  }
}
