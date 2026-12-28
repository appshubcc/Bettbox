import 'dart:io';
import 'dart:typed_data';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/pages.dart';
import 'package:bett_box/plugins/app.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:collection/collection.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bett_box/providers/providers.dart';

part 'item/process_icon.dart';
part 'item/detail.dart';

class TrackerInfoItem extends ConsumerWidget {
  final TrackerInfo trackerInfo;
  final Function(String)? onClickKeyword;
  final Widget? trailing;
  final String detailTitle;
  final int index;
  final int count;
  final bool reversed;
  final bool showSpeed;
  final bool dimmed;

  const TrackerInfoItem({
    super.key,
    required this.trackerInfo,
    this.onClickKeyword,
    this.trailing,
    required this.detailTitle,
    required this.index,
    required this.count,
    this.reversed = false,
    this.showSpeed = false,
    this.dimmed = false,
  });

  static double get subTitleHeight {
    return globalState.measure.bodySmallHeight + 12;
  }

  static double get height {
    final measure = globalState.measure;
    return measure.bodyMediumHeight +
        4 +
        8 +
        measure.bodyLargeHeight +
        subTitleHeight +
        12 * 2;
  }

  static ThemeData? _cachedBaseTheme;
  static ThemeData? _cachedItemTheme;
  static ThemeData? _cachedDimmedItemTheme;

  static ThemeData _getItemTheme(ThemeData baseTheme, {bool dimmed = false}) {
    if (!identical(_cachedBaseTheme, baseTheme)) {
      _cachedBaseTheme = baseTheme;
      _cachedItemTheme = null;
      _cachedDimmedItemTheme = null;
    }
    if (dimmed) {
      return _cachedDimmedItemTheme ??= baseTheme.copyWith(
        visualDensity: VisualDensity.compact,
        canvasColor: baseTheme.colorScheme.onSurfaceVariant.withValues(
          alpha: 0.08 * 0.6,
        ),
        chipTheme: baseTheme.chipTheme.copyWith(
          side: BorderSide.none,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
      );
    }
    return _cachedItemTheme ??= baseTheme.copyWith(
      visualDensity: VisualDensity.compact,
      canvasColor: baseTheme.colorScheme.onSurfaceVariant.withValues(
        alpha: 0.08,
      ),
      chipTheme: baseTheme.chipTheme.copyWith(
        side: BorderSide.none,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
    );
  }

  String _getSourceText(TrackerInfo trackerInfo) {
    final progress = trackerInfo.progressText.isNotEmpty
        ? '${trackerInfo.progressText} · '
        : '';
    if (showSpeed) {
      final upSpeed = TrafficValue(value: trackerInfo.uploadSpeed).toString();
      final downSpeed = TrafficValue(value: trackerInfo.downloadSpeed)
          .toString();
      return '$progress$upSpeed/s↑ $downSpeed/s↓';
    }
    final up = TrafficValue(value: trackerInfo.upload).toString();
    final down = TrafficValue(value: trackerInfo.download).toString();
    return '$progress$up↑ $down↓';
  }

  @override
  Widget build(BuildContext context, ref) {
    final value = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.findProcessMode != FindProcessMode.off,
      ),
    );
    final alphaFactor = dimmed ? 0.6 : 1.0;
    final onSurface = context.colorScheme.onSurface;
    final onSurfaceVariant = context.colorScheme.onSurfaceVariant;
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 8,
          children: [
            Flexible(
              child: Text(
                trackerInfo.desc,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodyLarge?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: dimmed
                      ? onSurface.withValues(alpha: onSurface.a * 0.6)
                      : null,
                ),
              ),
            ),
            Text(
              trackerInfo.start.lastUpdateTimeDesc,
              style: context.textTheme.bodySmall?.copyWith(
                color: onSurface.withValues(alpha: 0.6 * alphaFactor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _getSourceText(trackerInfo),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.bodyMedium?.copyWith(
            fontSize: 12.5,
            color: onSurfaceVariant.withValues(alpha: 0.8 * alphaFactor),
          ),
        ),
      ],
    );
    final chains = trackerInfo.chains;
    final labelStyle = context.textTheme.bodySmall?.copyWith(
      color: dimmed
          ? onSurfaceVariant.withValues(alpha: onSurfaceVariant.a * 0.6)
          : onSurfaceVariant,
    );
    final subTitle = SizedBox(
      height: subTitleHeight,
      child: Row(
        spacing: 8,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Theme(
                data: _getItemTheme(Theme.of(context), dimmed: dimmed),
                child: Row(
                  spacing: 6,
                  children: [
                    for (final chain in chains)
                      CommonChip(
                        label: chain,
                        labelStyle: labelStyle,
                        onPressed: () {
                          if (onClickKeyword == null) return;
                          onClickKeyword!(chain);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
    final icon = value
        ? ConnectionProcessIcon(
            process: trackerInfo.metadata.process,
            path: trackerInfo.metadata.processPath,
            port: trackerInfo.metadata.destinationPort,
            onClick: onClickKeyword,
            dimmed: dimmed,
          )
        : null;
    final listItem = InkWell(
      focusColor: context.colorScheme.primary.withValues(alpha: 0.18),
      onTap: () {
        showSheet(
          context: context,
          props: const SheetProps(initialFraction: 0.86),
          builder: (_, type) {
            return AdaptiveSheetScaffold(
              type: type,
              body: TrackerInfoDetailView(
                trackerInfo: trackerInfo,
                detailTitle: detailTitle,
              ),
              title: detailTitle,
            );
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 12,
              children: [
                ?icon,
                Flexible(child: title),
              ],
            ),
            const SizedBox(height: 8),
            subTitle,
          ],
        ),
      ),
    );
    return ContinuousListItem(
      index: index,
      count: count,
      reversed: reversed,
      child: listItem,
    );
  }
}
