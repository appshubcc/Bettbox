part of '../media_unlock.dart';

const _batchConcurrency = 4;

class _MediaBatchItem {
  final String name;
  final MediaPlatform platform;
  final MediaUnlockResult? result;
  final bool testing;

  const _MediaBatchItem({
    required this.name,
    required this.platform,
    this.result,
    this.testing = false,
  });

  _MediaBatchItem reset() => _MediaBatchItem(name: name, platform: platform);
}

class _MediaBatchSheet extends ConsumerStatefulWidget {
  final SheetType type;
  final String title;
  final String subject;
  final List<(String, MediaPlatform)> targets;
  final Widget icon;
  final bool byPlatform;

  const _MediaBatchSheet({
    required this.type,
    required this.title,
    required this.subject,
    required this.targets,
    required this.icon,
    this.byPlatform = false,
  });

  @override
  ConsumerState<_MediaBatchSheet> createState() => _MediaBatchSheetState();
}

class _MediaBatchSheetState extends ConsumerState<_MediaBatchSheet> {
  List<_MediaBatchItem> _items = [];
  final Set<MediaUnlockChecker> _checkers = {};
  bool _running = false;
  bool _proxyHeld = false;
  int _serial = 0;

  @override
  void initState() {
    super.initState();
    _items = [
      for (final (name, platform) in widget.targets)
        _MediaBatchItem(name: name, platform: platform),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _stop();
    if (_proxyHeld) clashCore.stopToolProxy();
    super.dispose();
  }

  void _stop() {
    _serial++;
    for (final checker in _checkers) {
      checker.cancel();
    }
    _checkers.clear();
    if (mounted && _running) {
      setState(() {
        _running = false;
        _items = [
          for (final item in _items) item.testing ? item.reset() : item,
        ];
      });
    }
  }

  Future<void> _start() async {
    if (_running || _items.isEmpty) return;
    final serial = ++_serial;
    setState(() {
      _running = true;
      _items = [for (final item in _items) item.reset()];
    });
    final acquire = !_proxyHeld;
    _proxyHeld = true;
    final port = await clashCore.startToolProxy(acquire: acquire);
    if (!mounted || serial != _serial) return;
    if (port <= 0) {
      setState(() => _running = false);
      return;
    }
    final queue = List<int>.generate(_items.length, (index) => index);
    Future<void> worker() async {
      while (queue.isNotEmpty && serial == _serial && mounted) {
        final index = queue.removeAt(0);
        final item = _items[index];
        final name = item.name;
        _update(
          serial,
          index,
          _MediaBatchItem(name: name, platform: item.platform, testing: true),
        );
        final checker = MediaUnlockChecker(
          proxy: clashCore.toolProxyRoute(name, port),
        );
        _checkers.add(checker);
        MediaUnlockResult result;
        try {
          result = await checker.checkPlatform(item.platform);
        } catch (_) {
          result = MediaUnlockResult(
            platform: item.platform,
            status: MediaUnlockStatus.failed,
          );
        }
        _checkers.remove(checker);
        _update(
          serial,
          index,
          _MediaBatchItem(name: name, platform: item.platform, result: result),
        );
      }
    }

    await Future.wait(List.generate(_batchConcurrency, (_) => worker()));
    if (!mounted || serial != _serial) return;
    setState(() => _running = false);
  }

  void _update(int serial, int index, _MediaBatchItem item) {
    if (!mounted || serial != _serial) return;
    setState(() => _items = [..._items]..[index] = item);
  }

  int _rank(_MediaBatchItem item) => switch (item.result?.status) {
    MediaUnlockStatus.unlocked => 0,
    MediaUnlockStatus.limited || MediaUnlockStatus.flagged => 1,
    null when item.testing => 2,
    null => 3,
    MediaUnlockStatus.blocked => 4,
    _ => 5,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final done = _items.where((item) => item.result != null).length;
    final unlocked = _items
        .where((item) => item.result?.status == MediaUnlockStatus.unlocked)
        .length;
    final sorted = [..._items]
      ..sort((a, b) {
        final rank = _rank(a).compareTo(_rank(b));
        if (rank != 0) return rank;
        return (a.result?.latency ?? 1 << 30).compareTo(
          b.result?.latency ?? 1 << 30,
        );
      });
    return AdaptiveSheetScaffold(
      type: widget.type,
      title: widget.title,
      actions: [
        IconButton(
          tooltip: _running ? appLocalizations.stop : appLocalizations.retry,
          onPressed: _running ? _stop : _start,
          icon: AppIcon(_running ? Icons.stop_rounded : Icons.refresh_rounded),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(child: widget.icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EmojiText(
                        widget.subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        appLocalizations.mediaBatchSummary(
                          done,
                          _items.length,
                          unlocked,
                        ),
                        style: context.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_running)
            LinearProgressIndicator(
              minHeight: 2,
              value: _items.isEmpty ? null : done / _items.length,
            )
          else
            const SizedBox(height: 2),
          Expanded(
            child: _items.isEmpty
                ? Center(
                    child: Text(
                      appLocalizations.mediaBatchNoNodes,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: sorted.length,
                    itemBuilder: (context, index) {
                      final item = sorted[index];
                      final result = item.result;
                      final status = item.testing
                          ? MediaUnlockStatus.testing
                          : result?.status ?? MediaUnlockStatus.unknown;
                      final color = item.testing
                          ? colorScheme.primary
                          : status.statusColor(colorScheme);
                      final region = result?.region;
                      final normalized = region == null || region.isEmpty
                          ? ''
                          : utils.normalizeRegion(region);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            if (widget.byPlatform) ...[
                              mediaPlatformIcon(
                                context,
                                item.platform,
                                status: status,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: EmojiText(
                                widget.byPlatform
                                    ? item.platform.defaultName
                                    : item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.bodyMedium,
                              ),
                            ),
                            if (normalized.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Text(
                                normalized.length == 2
                                    ? '${utils.countryCodeToEmoji(normalized)} $normalized'
                                    : normalized,
                                style: context.textTheme.labelSmall,
                              ),
                            ],
                            if (result?.latency case final latency?) ...[
                              const SizedBox(width: 8),
                              Text(
                                '${latency}ms',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(width: 10),
                            Text(
                              mediaStatusText(status, item.platform),
                              style: context.textTheme.labelSmall?.copyWith(
                                color: color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
