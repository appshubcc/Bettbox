part of '../editor.dart';

class _EditorFindController extends FindController {
  _EditorFindController(super.codeController);

  final ValueNotifier<bool> isOpenNotifier = ValueNotifier<bool>(false);

  @override
  set isActive(bool value) {
    if (value == isActive) return;
    super.isActive = value;
    isOpenNotifier.value = value;
  }

  @override
  void dispose() {
    isOpenNotifier.dispose();
    super.dispose();
  }
}

class FindPanel extends StatelessWidget implements PreferredSizeWidget {
  final FindController controller;
  final bool readOnly;
  final bool isMobileView;

  const FindPanel({
    super.key,
    required this.controller,
    required this.readOnly,
    required this.isMobileView,
  });

  @override
  Size get preferredSize {
    if (!controller.isActive) return Size.zero;
    final baseRows = isMobileView ? 2 : 1;
    final totalRows =
        baseRows + (!readOnly && controller.isReplaceMode ? 1 : 0);
    final calculatedHeight = totalRows * 36.0 + (totalRows - 1) * 6.0 + 26.0;
    return Size(double.infinity, calculatedHeight);
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.isActive) {
      return const SizedBox(width: 0, height: 0);
    }
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 6),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withAlpha(220),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colorScheme.outlineVariant.withAlpha(120),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: _buildFindInputView(context),
      ),
    );
  }

  Widget _buildFindInputView(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final showReplace = !readOnly && controller.isReplaceMode;
    final resultText = controller.matchCount == 0
        ? appLocalizations.none
        : '${controller.currentMatchIndex + 1}/${controller.matchCount}';

    final topBar = SizedBox(
      height: 36,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (!isMobileView) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: _buildFindInput(context),
            ),
            const SizedBox(width: 10),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: colorScheme.outlineVariant.withAlpha(80),
              ),
            ),
            child: Text(
              resultText,
              style: context.textTheme.labelMedium?.copyWith(
                color: controller.matchCount == 0
                    ? colorScheme.onSurfaceVariant.withAlpha(150)
                    : colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  _buildIconButton(
                    onPressed: controller.matchCount == 0
                        ? null
                        : controller.previous,
                    icon: Icons.keyboard_arrow_up,
                  ),
                  _buildIconButton(
                    onPressed: controller.matchCount == 0
                        ? null
                        : controller.next,
                    icon: Icons.keyboard_arrow_down,
                  ),
                  if (isMobileView && showReplace) ...[
                    _buildIconButton(
                      onPressed: controller.matchCount == 0
                          ? null
                          : controller.replace,
                      icon: Icons.find_replace,
                      tooltip: appLocalizations.replace,
                    ),
                    _buildIconButton(
                      onPressed: controller.matchCount == 0
                          ? null
                          : controller.replaceAll,
                      icon: Icons.published_with_changes,
                      tooltip: appLocalizations.replaceAll,
                    ),
                  ],
                  if (!readOnly)
                    _buildIconButton(
                      onPressed: () => controller.toggleReplaceMode(),
                      icon: controller.isReplaceMode
                          ? Icons.unfold_less
                          : Icons.unfold_more,
                      tooltip: appLocalizations.replace,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            visualDensity: VisualDensity.compact,
            onPressed: () => controller.isActive = false,
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(
                colorScheme.errorContainer.withAlpha(160),
              ),
              foregroundColor: WidgetStatePropertyAll(
                colorScheme.onErrorContainer,
              ),
              padding: const WidgetStatePropertyAll(EdgeInsets.all(0)),
            ),
            icon: const AppIcon(Icons.close, size: 16),
          ),
        ],
      ),
    );

    if (isMobileView) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          topBar,
          const SizedBox(height: 6),
          _buildFindInput(context),
          if (showReplace) ...[
            const SizedBox(height: 6),
            _buildReplaceInput(context),
          ],
        ],
      );
    }

    if (showReplace) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          topBar,
          const SizedBox(height: 6),
          _buildReplaceRow(context),
        ],
      );
    }

    return topBar;
  }

  Widget _buildReplaceRow(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: _buildReplaceInput(context),
          ),
          const SizedBox(width: 10),
          _buildIconButton(
            onPressed: controller.matchCount == 0 ? null : controller.replace,
            icon: Icons.find_replace,
            tooltip: appLocalizations.replace,
          ),
          _buildIconButton(
            onPressed: controller.matchCount == 0
                ? null
                : controller.replaceAll,
            icon: Icons.published_with_changes,
            tooltip: appLocalizations.replaceAll,
          ),
        ],
      ),
    );
  }

  Stack _buildFindInput(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        _buildTextField(
          context: context,
          hintText: appLocalizations.search,
          prefixIcon: Icons.search,
          onSubmitted: () {
            controller.flushPendingSearch();
            if (controller.matchCount == 0) {
              return;
            }
            controller.next();
            controller.findInputFocusNode.requestFocus();
          },
          controller: controller.findInputController,
          focusNode: controller.findInputFocusNode,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 6,
          children: [
            _buildCheckText(
              context: context,
              text: 'Aa',
              isSelected: controller.caseSensitive,
              onPressed: controller.toggleCaseSensitive,
            ),
            _buildCheckText(
              context: context,
              text: '.*',
              isSelected: controller.isRegex,
              onPressed: controller.toggleRegex,
            ),
            const SizedBox(width: 4),
          ],
        ),
      ],
    );
  }

  Widget _buildReplaceInput(BuildContext context) {
    return _buildTextField(
      context: context,
      hintText: appLocalizations.replace,
      prefixIcon: Icons.find_replace,
      onSubmitted: () {
        if (controller.matchCount == 0) return;
        controller.replace();
        controller.replaceInputFocusNode.requestFocus();
      },
      controller: controller.replaceInputController,
      focusNode: controller.replaceInputFocusNode,
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required FocusNode focusNode,
    required VoidCallback onSubmitted,
    String? hintText,
    IconData? prefixIcon,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SizedBox(
      height: 36,
      child: TvTextField(
        focusNode: focusNode,
        builder: (tv) => TextField(
          focusNode: tv.focusNode,
          readOnly: tv.readOnly,
          showCursor: tv.showCursor,
          maxLines: 1,
          style: context.textTheme.bodyMedium,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: colorScheme.surface,
            prefixIcon: prefixIcon != null
                ? AppIcon(
                    prefixIcon,
                    size: 16,
                    color: colorScheme.onSurfaceVariant.withAlpha(160),
                  )
                : null,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 36,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: colorScheme.outlineVariant.withAlpha(100),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: colorScheme.outlineVariant.withAlpha(100),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            hintText: hintText,
            hintStyle: context.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant.withAlpha(120),
            ),
          ),
          onSubmitted: (_) {
            onSubmitted();
          },
          controller: controller,
        ),
      ),
    );
  }

  Widget _buildCheckText({
    required BuildContext context,
    required String text,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      width: 28,
      height: 24,
      decoration: BoxDecoration(
        color: isSelected
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isSelected
              ? colorScheme.primary.withAlpha(120)
              : colorScheme.outlineVariant.withAlpha(60),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onPressed,
        child: Center(
          child: Text(
            text,
            style: context.textTheme.labelSmall?.copyWith(
              color: isSelected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    VoidCallback? onPressed,
    String? tooltip,
  }) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
      tooltip: tooltip,
      style: const ButtonStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.all(6)),
        minimumSize: WidgetStatePropertyAll(Size(28, 28)),
      ),
      icon: AppIcon(icon, size: 18),
    );
  }
}

class _CodeForgeControllerListenable extends Listenable {
  _CodeForgeControllerListenable(this._controller);

  final CodeForgeController _controller;

  @override
  void addListener(VoidCallback listener) => _controller.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _controller.removeListener(listener);
}
