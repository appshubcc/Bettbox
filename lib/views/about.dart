import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/providers/config.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class Contributor {
  final String avatar;
  final String name;
  final String? link;

  const Contributor({required this.avatar, required this.name, this.link});
}

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  Future<void> _checkUpdate(BuildContext context) async {
    final commonScaffoldState = context.commonScaffoldState;
    if (commonScaffoldState?.mounted != true) return;
    final res = await globalState.appController.safeRun(
      () async => (await request.checkForUpdate(),),
      title: appLocalizations.checkUpdate,
      needLoading: true,
      silence: false,
    );
    if (res == null) return;
    unawaited(
      globalState.appController.checkUpdateResultHandle(
        data: res.$1,
        handleError: true,
      ),
    );
  }

  List<Widget> _buildMoreSection(BuildContext context) {
    final links = [
      _LinkTile(
        title: 'Github Releases',
        icon: Icons.star,
        onTap: () =>
            globalState.openUrl('https://github.com/appshubcc/Bettbox'),
      ),
      _LinkTile(
        title: appLocalizations.checkUpdate,
        icon: Icons.refresh,
        external: false,
        onTap: () => _checkUpdate(context),
      ),
      _LinkTile(
        title: 'Telegram Group',
        icon: Icons.forum_outlined,
        onTap: () => globalState.openUrl('https://t.me/bettbox_chat'),
      ),
      _LinkTile(
        title: 'Channel',
        icon: Icons.campaign_outlined,
        onTap: () => globalState.openUrl('https://t.me/appshub_channel'),
      ),
      _LinkTile(
        prefix: 'Forked from',
        title: 'FlClash',
        icon: Icons.code,
        onTap: () =>
            globalState.openUrl('https://github.com/chen08209/FlClash'),
      ),
      _LinkTile(
        prefix: 'Powered by',
        title: 'Mihomo',
        icon: Icons.memory,
        onTap: () => globalState.openUrl('https://github.com/MetaCubeX/mihomo'),
      ),
    ];
    return generateSection(
      title: appLocalizations.more,
      items: [
        for (var i = 0; i < links.length; i += 2)
          _LinkGridRow(left: links[i], right: links[i + 1]),
      ],
    );
  }

  List<Widget> _buildContributorsSection() {
    final contributors = [
      const Contributor(
        avatar: 'assets/images/avatars/june2.jpg',
        name: 'June2',
      ),
      const Contributor(avatar: 'assets/images/avatars/arue.jpg', name: 'Arue'),
      const Contributor(
        avatar: 'assets/images/avatars/dabaozi.jpg',
        name: '大包子',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/xiaolou.png',
        name: '小楼',
      ),
      const Contributor(avatar: 'assets/images/avatars/www.jpg', name: 'Www'),
      const Contributor(
        avatar: 'assets/images/avatars/AIsouler.jpg',
        name: 'AIsouler',
        link: 'https://github.com/AIsouler',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/songchenwen.jpg',
        name: 'songchenwen',
        link: 'https://github.com/songchenwen',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/EriDeLee.jpg',
        name: 'EriDeLee',
        link: 'https://github.com/EriDeLee',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/AdySnowflake.png',
        name: 'AdySnowflake',
        link: 'https://github.com/AdySnowflake',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/CyberVacation.jpg',
        name: 'CyberVacation',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/VillagerTom.png',
        name: 'VillagerTom',
        link: 'https://github.com/VillagerTom',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/ZeonX.jpg',
        name: 'ZeonX',
        link: 'https://github.com/ZeonXr',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/feitianmoo.png',
        name: 'feitianmoo',
        link: 'https://github.com/feitianmoo',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/kouhe3.jpg',
        name: 'kouhe3',
        link: 'https://github.com/kouhe3',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/soffchen.png',
        name: 'soffchen',
        link: 'https://github.com/soffchen',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/utafrali.jpg',
        name: 'utafrali',
        link: 'https://github.com/utafrali',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/wfion.png',
        name: 'wfion',
        link: 'https://github.com/wfion',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/uclort.jpg',
        name: 'uclort',
        link: 'https://github.com/uclort',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/Catapult291.jpg',
        name: 'Catapult291',
        link: 'https://github.com/Catapult291',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/fig0ut.jpg',
        name: 'fig0ut',
        link: 'https://github.com/fig0ut',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/HarwoodKinnav.jpg',
        name: 'HarwoodKinnav',
        link: 'https://github.com/HarwoodKinnav',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/aaANDkk.jpg',
        name: 'aaANDkk',
        link: 'https://github.com/aaANDkk',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/YumeYuka.jpg',
        name: 'YumeYuka',
        link: 'https://github.com/YumeYuka',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/jasonsamtago.jpg',
        name: 'jasonsamtago',
        link: 'https://github.com/jasonsamtago',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/argsno.jpg',
        name: 'argsno',
        link: 'https://github.com/argsno',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/suplzzz.jpg',
        name: 'suplzzz',
        link: 'https://github.com/suplzzz',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/LancelotRar.jpg',
        name: 'LancelotRar',
        link: 'https://github.com/LancelotRar',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/iuuuuuuuu.jpg',
        name: 'iuuuuuuuu',
        link: 'https://github.com/iuuuuuuuu',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/appshubcc.jpg',
        name: 'LITES',
        link: 'https://github.com/appshubcc',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/1290000.jpg',
        name: '1290000',
        link: 'https://github.com/1290000',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/SainoNamkho.jpg',
        name: 'SainoNamkho',
        link: 'https://github.com/SainoNamkho',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/ICEY16360.jpg',
        name: 'ICEY16360',
        link: 'https://github.com/ICEY16360',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/IsoLeyN.jpg',
        name: 'IsoLeyN',
        link: 'https://github.com/IsoLeyN',
      ),
      const Contributor(
        avatar: 'assets/images/avatars/miloyes.jpg',
        name: 'miloyes',
        link: 'https://github.com/miloyes',
      ),
    ]..shuffle();
    return generateSection(
      separated: false,
      title: appLocalizations.contributors,
      items: [ListItem(title: _ContributorsWall(contributors: contributors))],
    );
  }

  @override
  Widget build(BuildContext context) {
    final iconCacheSize = (48 * MediaQuery.devicePixelRatioOf(context)).ceil();
    final items = [
      ListTile(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer(
              builder: (_, ref, _) {
                return _DeveloperModeDetector(
                  child: Wrap(
                    spacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(
                          'assets/images/icon.png',
                          width: 48,
                          height: 48,
                          cacheWidth: iconCacheSize,
                          cacheHeight: iconCacheSize,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appName,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${globalState.packageInfo.version}+${globalState.packageInfo.buildNumber}',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              if (!AppIdentity.isStandard)
                                const _BuildTagsHint(),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  onEnterDeveloperMode: () {
                    ref
                        .read(appSettingProvider.notifier)
                        .updateState(
                          (state) => state.copyWith(developerMode: true),
                        );
                    context.showNotifier(
                      appLocalizations.developerModeEnableTip,
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              appLocalizations.desc,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      ..._buildContributorsSection(),
      ..._buildMoreSection(context),
    ];
    return generateListView(items);
  }
}

class _BuildTagsHint extends StatelessWidget {
  const _BuildTagsHint();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.showNotifier(
        'Built with no_tailscale, no_easytier, no_zerotier, no_fake_tcp, no_naive, no_gvisor',
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: AppIcon(
          Icons.error_outline,
          size: 16,
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _DeveloperModeDetector extends StatefulWidget {
  final Widget child;
  final VoidCallback onEnterDeveloperMode;

  const _DeveloperModeDetector({
    required this.child,
    required this.onEnterDeveloperMode,
  });

  @override
  State<_DeveloperModeDetector> createState() => _DeveloperModeDetectorState();
}

class _DeveloperModeDetectorState extends State<_DeveloperModeDetector> {
  int _counter = 0;
  Timer? _timer;

  void _handleTap() {
    _counter++;
    if (_counter >= 5) {
      widget.onEnterDeveloperMode();
      _resetCounter();
    } else {
      _timer?.cancel();
      _timer = Timer(Duration(seconds: 1), _resetCounter);
    }
  }

  void _resetCounter() {
    _counter = 0;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: _handleTap, child: widget.child);
  }
}

class _ContributorsWall extends StatefulWidget {
  final List<Contributor> contributors;

  const _ContributorsWall({required this.contributors});

  @override
  State<_ContributorsWall> createState() => _ContributorsWallState();
}

class _ContributorsWallState extends State<_ContributorsWall> {
  static const _rows = 4;
  static const _spacing = 54.0;
  static const _base = 56.0;

  ScrollController? _controller;
  Contributor? _selected;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Widget _buildBubble(Contributor contributor, double opacity) {
    final colorScheme = context.colorScheme;
    final selected = identical(contributor, _selected);
    return Opacity(
      opacity: opacity,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => setState(() {
            _selected = selected ? null : contributor;
          }),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? colorScheme.primary
                    : colorScheme.outlineVariant.withValues(alpha: 0.6),
                width: selected ? 2 : 0.5,
              ),
            ),
            child: ClipOval(
              child: Image.asset(
                contributor.avatar,
                fit: BoxFit.cover,
                cacheWidth: (_base * MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final contributors = widget.contributors;
    final columns = (contributors.length / _rows).ceil();
    final rowHeight = _spacing * sqrt(3) / 2;
    final height = rowHeight * (_rows - 1) + _base + 8;
    final selected = _selected;
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.maxWidth;
        final padding = max(_base, viewport / 2 - _spacing);
        final width = (columns - 0.5) * _spacing + padding * 2;
        final reachX = viewport / 2;
        final reachY = height / 2;
        final controller = _controller ??= ScrollController(
          initialScrollOffset: max(0, (width - viewport) / 2),
        );
        return Column(
          children: [
            ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false,
                dragDevices: PointerDeviceKind.values.toSet(),
              ),
              child: SingleChildScrollView(
                controller: controller,
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: width,
                  height: height,
                  child: ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) {
                      final scroll = controller.hasClients
                          ? controller.offset
                          : controller.initialScrollOffset;
                      final focus = scroll + viewport / 2;
                      final bubbles = <(double, Widget)>[];
                      for (var i = 0; i < contributors.length; i++) {
                        final column = i ~/ _rows;
                        final row = i % _rows;
                        final x =
                            padding +
                            column * _spacing +
                            (row.isOdd ? _spacing / 2 : 0);
                        final y = _base / 2 + 4 + row * rowHeight;
                        final dx = (x - focus) / reachX;
                        final dy = (y - height / 2) / reachY;
                        final t = sqrt(dx * dx + dy * dy * 0.5).clamp(0.0, 1.4);
                        final scale = (1 - 0.7 * pow(t, 1.4)).clamp(0.22, 1.0);
                        final size = _base * scale;
                        bubbles.add((
                          scale,
                          Positioned(
                            left: x - size / 2,
                            top: y - size / 2,
                            width: size,
                            height: size,
                            child: _buildBubble(
                              contributors[i],
                              (1.25 - t * 0.9).clamp(0.0, 1.0),
                            ),
                          ),
                        ));
                      }
                      bubbles.sort((a, b) => a.$1.compareTo(b.$1));
                      return Stack(
                        children: [for (final bubble in bubbles) bubble.$2],
                      );
                    },
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 32,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: switch (selected) {
                  null => const SizedBox.shrink(),
                  final selected => MouseRegion(
                    key: ValueKey(selected),
                    cursor: selected.link == null
                        ? MouseCursor.defer
                        : SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: switch (selected.link) {
                        final link? => () => globalState.openUrl(link),
                        null => null,
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '❤️ ${selected.name}',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                            if (selected.link != null) ...[
                              const SizedBox(width: 4),
                              AppIcon(
                                Icons.arrow_outward,
                                size: 12,
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LinkGridRow extends StatelessWidget {
  final _LinkTile left;
  final _LinkTile right;

  const _LinkGridRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          VerticalDivider(
            width: 1,
            thickness: 1,
            indent: 10,
            endIndent: 10,
            color: colorScheme.outlineVariant.withValues(
              alpha: colorScheme.brightness == Brightness.light ? 0.6 : 0.45,
            ),
          ),
          Expanded(child: right),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  final String? prefix;
  final String title;
  final IconData icon;
  final bool external;
  final VoidCallback onTap;

  const _LinkTile({
    this.prefix,
    required this.title,
    required this.icon,
    this.external = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final prefix = this.prefix;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.opacity12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: AppIcon(icon, size: 19, color: colorScheme.primary),
                ),
                const Spacer(),
                AppIcon(
                  external ? Icons.arrow_outward : Icons.arrow_forward,
                  size: 16,
                  color: colorScheme.onSurfaceVariant.opacity50,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                children: [
                  if (prefix != null)
                    TextSpan(
                      text: '$prefix ',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant.opacity80,
                      ),
                    ),
                  TextSpan(text: title),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
