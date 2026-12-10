part of '../dashboard.dart';

class _DashboardStartSwitch extends ConsumerStatefulWidget {
  const _DashboardStartSwitch({super.key});

  @override
  ConsumerState<_DashboardStartSwitch> createState() =>
      _DashboardStartSwitchState();
}

class _DashboardStartSwitchState extends ConsumerState<_DashboardStartSwitch>
    with StartToggleMixin {
  FocusNode? _focusNode;

  @override
  void initState() {
    super.initState();
    if (globalState.isAndroidTV) {
      _focusNode = FocusNode();
    }
  }

  @override
  void dispose() {
    _focusNode?.dispose();
    super.dispose();
  }

  void requestFocus() {
    _focusNode?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final (isInit, hasProfile) = ref.watch(
      startButtonSelectorStateProvider.select(
        (state) => (state.isInit, state.hasProfile),
      ),
    );
    final isRestarting = ref.watch(isRestartingCoreProvider);
    final isSmartStopped = ref.watch(isSmartStoppedProvider);
    final isStart = ref.watch(runTimeProvider.select((state) => state != null));
    final displayStart = isSmartStopped ? false : (optimisticStart ?? isStart);

    final canPress = isInit && hasProfile && !isToggling && !isRestarting;

    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    final isBusy = isToggling || isRestarting;
    final isAvailable = isInit && hasProfile;
    final (style, onLabel, offLabel) = ref.watch(
      appSettingProvider.select(
        (state) => (
          state.startSwitchStyle,
          state.startSwitchOnLabel,
          state.startSwitchOffLabel,
        ),
      ),
    );
    final isOutlined = style == StartSwitchStyle.outlined;
    final opacity = WallpaperScope.translucencyOf(context);
    final tint = displayStart
        ? colorScheme.primary.withValues(alpha: isLight ? 0.12 : 0.2)
        : colorScheme.onSurface.withValues(alpha: 0.06);
    final groupShape = ActionGroup.shapeOf(context);
    final isGrouped = groupShape != null;
    final trackColor = isGrouped
        ? Colors.transparent
        : switch (opacity) {
            null => isOutlined ? colorScheme.cardColor : tint,
            _ =>
              (isOutlined
                      ? colorScheme.cardColor
                      : Color.alphaBlend(tint, colorScheme.cardColor))
                  .withValues(alpha: opacity),
          };
    final borderSide = isOutlined && !isGrouped
        ? BorderSide(
            color: displayStart
                ? colorScheme.primary.withValues(alpha: 0.45)
                : colorScheme.outlineVariant.withValues(
                    alpha: isLight ? 0.45 : 0.25,
                  ),
          )
        : BorderSide.none;
    final iconColor = displayStart
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;
    final labelMediumStyle = context.textTheme.labelMedium;
    final labels = [
      (
        offLabel ?? appLocalizations.disabled,
        !displayStart,
        colorScheme.onSurfaceVariant,
      ),
      (onLabel ?? appLocalizations.enabled, displayStart, colorScheme.primary),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isGrouped ? 0 : 8),
      child: AnimatedOpacity(
        opacity: isAvailable ? 1 : 0.38,
        duration: midDuration,
        child: TextButton(
          focusNode: _focusNode,
          onPressed: canPress ? toggleStart : null,
          style: ButtonStyle(
            visualDensity: VisualDensity.standard,
            padding: WidgetStatePropertyAll(
              EdgeInsetsDirectional.fromSTEB(
                8,
                isGrouped ? 8 : 4,
                isGrouped ? 12 : 8,
                isGrouped ? 8 : 4,
              ),
            ),
            minimumSize: WidgetStatePropertyAll(
              isGrouped
                  ? const Size(actionGroupHeight, actionGroupHeight)
                  : Size.zero,
            ),
            backgroundColor: WidgetStatePropertyAll(trackColor),
            shape: WidgetStateProperty.resolveWith(
              (states) => (groupShape ?? const StadiumBorder()).copyWith(
                side: states.contains(WidgetState.focused)
                    ? BorderSide(color: colorScheme.primary, width: 2)
                    : borderSide,
              ),
            ),
          ),
          child: Stack(
            children: [
              AnimatedPadding(
                duration: midDuration,
                curve: Curves.easeOutCubic,
                padding: EdgeInsetsDirectional.only(
                  start: displayStart ? 4 : 26,
                  end: displayStart ? 26 : 4,
                ),
                child: SizedBox(
                  height: 24,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final (label, isActive, color) in labels)
                        AnimatedOpacity(
                          opacity: isActive ? 1 : 0,
                          duration: midDuration,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: labelMediumStyle?.copyWith(color: color),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: AnimatedAlign(
                  duration: midDuration,
                  curve: Curves.easeOutCubic,
                  alignment: displayStart
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: SizedBox.square(
                    dimension: 20,
                    child: Center(
                      child: isBusy
                          ? RepaintBoundary(
                              child: SizedBox.square(
                                dimension: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: iconColor,
                                ),
                              ),
                            )
                          : AppIcon(
                              Icons.power_settings_new,
                              size: 18,
                              color: iconColor,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
