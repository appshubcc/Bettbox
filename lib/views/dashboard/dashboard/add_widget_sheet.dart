part of '../dashboard.dart';

List<GridItem> packGridItems(List<GridItem> items, int totalColumns) {
  if (items.isEmpty) return const [];
  final pool = List<GridItem>.from(items);
  final packed = <GridItem>[];
  var remainingColumns = totalColumns;

  while (pool.isNotEmpty) {
    final index = pool.indexWhere(
      (item) =>
          math.min(item.crossAxisCellCount, totalColumns) <= remainingColumns,
    );
    if (index != -1) {
      final item = pool.removeAt(index);
      packed.add(item);
      remainingColumns -= math.min(item.crossAxisCellCount, totalColumns);
      if (remainingColumns <= 0) {
        remainingColumns = totalColumns;
      }
    } else {
      remainingColumns = totalColumns;
    }
  }

  return packed;
}

@visibleForTesting
Widget buildAddDashboardWidgetModal({
  required List<GridItem> items,
  required void Function(GridItem item) onAdd,
}) {
  return _AddDashboardWidgetModal(items: items, onAdd: onAdd);
}

class _AddDashboardWidgetModal extends StatelessWidget {
  final List<GridItem> items;
  final void Function(GridItem item) onAdd;

  const _AddDashboardWidgetModal({required this.items, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final spacing = 12.mAp;
    const columns = 8;
    final packedItems = packGridItems(items, columns);
    return DashboardWidgetMetrics(
      unitHeight: 84.0.ap,
      spacing: spacing,
      columns: columns,
      child: DeferredPointerHandler(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Grid(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            children: [
              for (final item in packedItems)
                item.wrap(
                  builder: (child) {
                    return _AddedContainer(
                      onAdd: () => onAdd(item),
                      child: child,
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddedContainer extends StatelessWidget {
  final Widget child;
  final VoidCallback onAdd;

  const _AddedContainer({required this.child, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final isTv = globalState.isAndroidTV;
    final colorScheme = context.colorScheme;
    final preview = ExcludeFocus(child: ActivateBox(child: child));
    final addButton = SizedBox(
      width: 24,
      height: 24,
      child: IconButton.filled(
        iconSize: 20,
        padding: const EdgeInsets.all(2),
        onPressed: onAdd,
        icon: const AppIcon(Icons.add),
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        isTv
            ? FocusStateBuilder(
                builder: (context, focused) => DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: focused
                        ? Border.all(color: colorScheme.primary, width: 2.5)
                        : null,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: onAdd,
                    child: preview,
                  ),
                ),
              )
            : preview,
        Positioned(
          top: -8,
          right: -8,
          child: DeferPointer(
            child: isTv ? ExcludeFocus(child: addButton) : addButton,
          ),
        ),
      ],
    );
  }
}
