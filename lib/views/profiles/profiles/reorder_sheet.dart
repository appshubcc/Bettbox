part of '../profiles.dart';

class _ReorderableSheet<T> extends StatefulWidget {
  final List<T> items;
  final SheetType type;
  final String title;
  final String Function(T) keyOf;
  final String Function(T) labelOf;
  final ValueChanged<List<T>> onSave;

  const _ReorderableSheet({
    super.key,
    required this.items,
    required this.type,
    required this.title,
    required this.keyOf,
    required this.labelOf,
    required this.onSave,
  });

  @override
  State<_ReorderableSheet<T>> createState() => _ReorderableSheetState<T>();
}

class _ReorderableSheetState<T> extends State<_ReorderableSheet<T>> {
  late List<T> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.items);
  }

  void _handleMove(int from, int to) {
    setState(() => _items.insert(to, _items.removeAt(from)));
  }

  Widget _proxyDecorator(Widget child, int index, Animation<double> animation) {
    final item = _items[index];
    return AnimatedBuilder(
      animation: animation,
      builder: (_, Widget? child) {
        final animValue = Curves.easeInOut.transform(animation.value);
        final scale = lerpDouble(1, 1.02, animValue) ?? 1;
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        key: Key(widget.keyOf(item)),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: CommonCard(
          type: CommonCardType.filled,
          child: ListTile(
            contentPadding: const EdgeInsets.only(right: 44, left: 16),
            title: EmojiText(widget.labelOf(item)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveSheetScaffold(
      type: widget.type,
      actions: [
        IconButton(
          onPressed: () {
            Navigator.of(context).pop();
            widget.onSave(_items);
          },
          icon: const AppIcon(Icons.save),
        ),
      ],
      body: ReorderableListView.builder(
        buildDefaultDragHandles: false,
        padding: EdgeInsets.fromLTRB(
          12,
          16,
          12,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        proxyDecorator: _proxyDecorator,
        onReorderItem: _handleMove,
        itemBuilder: (_, index) {
          final item = _items[index];
          return Container(
            key: Key(widget.keyOf(item)),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: CommonCard(
              type: CommonCardType.filled,
              child: ListTile(
                contentPadding: const EdgeInsets.only(right: 16, left: 16),
                title: EmojiText(widget.labelOf(item)),
                trailing: globalState.isAndroidTV
                    ? TvReorderButtons(
                        index: index,
                        count: _items.length,
                        onMove: _handleMove,
                      )
                    : ReorderableDragStartListener(
                        index: index,
                        child: Icon(context.resolveIcon(Icons.drag_handle)),
                      ),
              ),
            ),
          );
        },
        itemCount: _items.length,
      ),
      title: widget.title,
    );
  }
}
