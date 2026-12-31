part of '../item.dart';

class TrackerInfoDetailView extends ConsumerWidget
    with WallpaperConnectionsTarget {
  final TrackerInfo trackerInfo;
  final String detailTitle;

  const TrackerInfoDetailView({
    super.key,
    required this.trackerInfo,
    required this.detailTitle,
  });

  String _getRuleText(TrackerInfo info) {
    final rule = info.rule;
    final rulePayload = info.rulePayload;
    if (rulePayload.isNotEmpty) {
      return '$rule($rulePayload)';
    }
    return rule;
  }

  String _getProgressText(TrackerInfo info) {
    final process = info.metadata.process;
    final uid = info.metadata.uid;
    if (uid != 0) {
      return '$process($uid)';
    }
    return process;
  }

  String? _getInboundText(Metadata metadata) {
    switch (metadata.type) {
      case '':
        return null;
      case 'Tun':
        return 'TUN';
      case 'Inner':
        return appLocalizations.internalTraffic;
    }
    final type = metadata.type == 'HTTPS' ? 'HTTP' : metadata.type;
    final inboundName = metadata.inboundName;
    final name = inboundName.startsWith('DEFAULT-') && inboundName.length > 8
        ? inboundName[8] + inboundName.substring(9).toLowerCase()
        : inboundName;
    final port = metadata.inboundPort;
    final text = [
      if (name.isNotEmpty && !type.toLowerCase().startsWith(name.toLowerCase()))
        name,
      type,
      if (port.isNotEmpty && port != '0') port,
    ].join(' · ');
    final user = metadata.inboundUser;
    if (user.isEmpty) return text;
    return appLocalizations.inboundWithUser(text, user);
  }

  String _getDnsModeText(DnsMode mode) => switch (mode) {
    DnsMode.normal => 'normal',
    DnsMode.fakeIp => 'fake-ip',
    DnsMode.redirHost => 'redir-host',
    DnsMode.hosts => 'hosts',
  };

  bool _isIpAddress(String str) {
    return InternetAddress.tryParse(str) != null;
  }

  (String, String?)? _parseIpAndPort(String text) {
    var raw = text.trim();
    if (raw.isEmpty) return null;
    if (raw.startsWith('[') && raw.contains(']')) {
      final end = raw.indexOf(']');
      final ip = raw.substring(1, end);
      final rest = raw.substring(end + 1);
      final port = rest.startsWith(':') ? rest.substring(1) : null;
      if (_isIpAddress(ip)) return (ip, port);
    }
    if (raw.contains(':')) {
      final parts = raw.split(':');
      if (parts.length == 2 && int.tryParse(parts[1]) != null) {
        if (_isIpAddress(parts[0])) return (parts[0], parts[1]);
      }
    }
    if (_isIpAddress(raw)) return (raw, null);
    return null;
  }

  Widget _buildChains(TrackerInfo info) {
    return ListItem(
      title: _LeadingWrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(appLocalizations.proxyChains),
          ),
          for (final chain in info.chains)
            CommonChip(label: chain, onPressed: () {}),
        ],
      ),
    );
  }

  Widget? _buildToolbox(BuildContext context, TrackerInfo info) {
    final metadata = info.metadata;
    final host = metadata.host.trim();
    final target = host.isNotEmpty ? host : metadata.destinationIP.trim();
    if (target.isEmpty) return null;
    final isDomain = !_isIpAddress(target);
    void open(Widget page) => BaseNavigator.push(context, page);
    Widget chip(IconData icon, String label, Widget Function() page) =>
        CommonChip(
          avatar: AppIcon(icon, size: 16, color: context.colorScheme.primary),
          label: label,
          onPressed: () => open(page()),
        );
    return ListItem(
      title: _LeadingWrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(appLocalizations.toolbox),
          ),
          CommonChip(
            avatar: AppIcon(
              Icons.rule_rounded,
              size: 16,
              color: context.colorScheme.primary,
            ),
            label: appLocalizations.addRule,
            onPressed: () =>
                globalState.appController.handleQuickAddRule(metadata),
          ),
          chip(
            Icons.route_rounded,
            appLocalizations.routeTrace,
            () => RouteTracePage(
              initialTarget: target,
              initialNetwork: metadata.network,
              initialPort: int.tryParse(metadata.destinationPort),
            ),
          ),
          if (isDomain)
            chip(
              Icons.dns_rounded,
              appLocalizations.dnsQuery,
              () => DnsQueryPage(initialDomain: target),
            ),
          chip(
            Icons.manage_search_rounded,
            appLocalizations.mrsLookup,
            () => MrsLookupPage(initialQuery: target),
          ),
          if (!isDomain)
            chip(
              Icons.travel_explore_rounded,
              appLocalizations.ipLookup,
              () => IpLookupPage(initialQuery: target),
            ),
        ],
      ),
    );
  }

  Widget _buildIpItem(
    BuildContext context, {
    required String title,
    required String ip,
    String? port,
  }) {
    final category = utils.classifyIp(ip);
    final IconData icon = switch (category) {
      IpCategory.tun => Icons.stacked_line_chart,
      IpCategory.lan => Icons.shuffle,
      IpCategory.public => Icons.search_rounded,
    };

    return ListItem(
      title: Row(
        spacing: 16,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(title),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Material(
                    color: context.colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        showIpDetailDialog(
                          context,
                          ip,
                          followRiskSetting: false,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon(
                              icon,
                              size: 14,
                              color: context.colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                ip,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: context.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (port != null && port.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Text(':$port', style: context.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required String title,
    required String desc,
    bool quickCopy = false,
  }) {
    return ListItem(
      title: Row(
        spacing: 16,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 4,
            children: [
              Text(title),
              if (quickCopy)
                Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    icon: AppIcon(Icons.content_copy, size: 18),
                    onPressed: () {},
                  ),
                ),
            ],
          ),
          Flexible(child: EmojiText(desc, textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = trackerInfo;

    final remoteDestParsed = _parseIpAndPort(info.metadata.remoteDestination);
    final inboundText = _getInboundText(info.metadata);
    final dnsMode = info.metadata.dnsMode;

    final isLight = context.colorScheme.brightness == Brightness.light;
    final divider = Divider(
      height: 1,
      thickness: 1,
      color: context.colorScheme.outlineVariant.withValues(
        alpha: isLight ? 0.45 : 0.25,
      ),
      indent: 16,
      endIndent: 16,
    );

    final items = [
      _buildItem(
        title: appLocalizations.creationTime,
        desc: info.start.showFull,
      ),
      if (_getProgressText(info).isNotEmpty)
        _buildItem(
          title: appLocalizations.progress,
          desc: _getProgressText(info),
        ),
      if (system.isDesktop && info.metadata.processPath.isNotEmpty)
        _buildItem(
          title: appLocalizations.processPath,
          desc: info.metadata.processPath,
        ),
      _buildItem(
        title: appLocalizations.networkType,
        desc: info.metadata.network,
      ),
      if (inboundText != null)
        _buildItem(title: appLocalizations.inbound, desc: inboundText),
      _buildItem(title: appLocalizations.rule, desc: _getRuleText(info)),
      if (info.metadata.host.isNotEmpty)
        _isIpAddress(info.metadata.host)
            ? _buildIpItem(
                context,
                title: appLocalizations.host,
                ip: info.metadata.host,
              )
            : _buildItem(
                title: appLocalizations.host,
                desc: info.metadata.host,
              ),
      if (info.metadata.sniffHost.isNotEmpty)
        _buildItem(
          title: appLocalizations.sniffHost,
          desc: info.metadata.sniffHost,
        ),
      if (info.metadata.sourceIP.isNotEmpty)
        _buildIpItem(
          context,
          title: appLocalizations.source,
          ip: info.metadata.sourceIP,
          port: info.metadata.sourcePort.isNotEmpty
              ? info.metadata.sourcePort
              : null,
        ),
      if (info.metadata.destinationIP.isNotEmpty)
        _buildIpItem(
          context,
          title: appLocalizations.destination,
          ip: info.metadata.destinationIP,
          port: info.metadata.destinationPort.isNotEmpty
              ? info.metadata.destinationPort
              : null,
        ),
      Consumer(
        builder: (context, ref, _) {
          final liveInfo = ref.watch(
            connectionsProvider.select(
              (list) => list.firstWhereOrNull((e) => e.id == trackerInfo.id),
            ),
          );
          final upload = liveInfo?.upload ?? trackerInfo.upload;
          final download = liveInfo?.download ?? trackerInfo.download;
          final isAlive = liveInfo != null;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildItem(
                title: appLocalizations.upload,
                desc: TrafficValue(value: upload).show,
              ),
              divider,
              _buildItem(
                title: appLocalizations.download,
                desc: TrafficValue(value: download).show,
              ),
              if (isAlive) ...[
                divider,
                _buildItem(
                  title: appLocalizations.realTimeSpeed,
                  desc: Traffic(
                    up: liveInfo.uploadSpeed,
                    down: liveInfo.downloadSpeed,
                  ).toString(),
                ),
              ],
            ],
          );
        },
      ),
      if (info.metadata.destinationGeoIP.isNotEmpty)
        _buildItem(
          title: appLocalizations.destinationGeoIP,
          desc: info.metadata.destinationGeoIP.join(' '),
        ),
      if (info.metadata.destinationIPASN.isNotEmpty)
        _buildItem(
          title: appLocalizations.destinationIPASN,
          desc: info.metadata.destinationIPASN,
        ),
      if (dnsMode != null)
        _buildItem(
          title: appLocalizations.dnsMode,
          desc: _getDnsModeText(dnsMode),
        ),
      if (info.metadata.specialProxy.isNotEmpty)
        _buildItem(
          title: appLocalizations.specialProxy,
          desc: info.metadata.specialProxy,
        ),
      if (info.metadata.specialRules.isNotEmpty)
        _buildItem(
          title: appLocalizations.specialRules,
          desc: info.metadata.specialRules,
        ),
      if (info.metadata.remoteDestination.isNotEmpty)
        remoteDestParsed != null
            ? _buildIpItem(
                context,
                title: appLocalizations.remoteDestination,
                ip: remoteDestParsed.$1,
                port: remoteDestParsed.$2,
              )
            : _buildItem(
                title: appLocalizations.remoteDestination,
                desc: info.metadata.remoteDestination,
              ),
      if (info.chains.isNotEmpty) _buildChains(info),
      ?_buildToolbox(context, info),
    ];
    return SelectionArea(
      child: ScrollEdgeRise(
        builder: (_, rise) => ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            12 + rise,
            16,
            12 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            CommonCard(
              type: CommonCardType.filled,
              child: Theme(
                data: Theme.of(context)
                    .copyWith(canvasColor: Colors.transparent),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      items[i],
                      if (i != items.length - 1) divider,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeadingWrap extends MultiChildRenderObjectWidget {
  final double spacing;
  final double runSpacing;

  const _LeadingWrap({
    required this.spacing,
    required this.runSpacing,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLeadingWrap(spacing: spacing, runSpacing: runSpacing);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderLeadingWrap renderObject,
  ) {
    renderObject
      ..spacing = spacing
      ..runSpacing = runSpacing;
  }
}

class _LeadingWrapParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderLeadingWrap extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _LeadingWrapParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _LeadingWrapParentData> {
  _RenderLeadingWrap({required this._spacing, required this._runSpacing});

  double _spacing;
  double _runSpacing;

  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  set runSpacing(double value) {
    if (value == _runSpacing) return;
    _runSpacing = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _LeadingWrapParentData) {
      child.parentData = _LeadingWrapParentData();
    }
  }

  Size _layout(BoxConstraints constraints, ChildLayouter layoutChild) {
    final leading = firstChild;
    if (leading == null) return constraints.smallest;
    final maxWidth = constraints.maxWidth;
    final childConstraints = BoxConstraints(maxWidth: maxWidth);
    final leadingSize = layoutChild(leading, childConstraints);
    final runs = <List<(RenderBox, Size)>>[[]];
    var runWidth = leadingSize.width;
    var child = childAfter(leading);
    while (child != null) {
      final childSize = layoutChild(child, childConstraints);
      final run = runs.last;
      final isFirstRun = runs.length == 1;
      final hasContent = run.isNotEmpty || isFirstRun;
      final nextWidth = hasContent
          ? runWidth + _spacing + childSize.width
          : childSize.width;
      if (hasContent && nextWidth > maxWidth) {
        runs.add([(child, childSize)]);
        runWidth = childSize.width;
      } else {
        run.add((child, childSize));
        runWidth = nextWidth;
      }
      child = childAfter(child);
    }
    var y = 0.0;
    for (var i = 0; i < runs.length; i++) {
      final run = runs[i];
      var runHeight = i == 0 ? leadingSize.height : 0.0;
      var itemsWidth = 0.0;
      for (final (_, size) in run) {
        runHeight = runHeight > size.height ? runHeight : size.height;
        itemsWidth += size.width;
      }
      if (run.isNotEmpty) itemsWidth += _spacing * (run.length - 1);
      if (layoutChild == ChildLayoutHelper.layoutChild) {
        if (i == 0) {
          (leading.parentData as _LeadingWrapParentData).offset = Offset(
            0,
            (runHeight - leadingSize.height) / 2,
          );
        }
        var x = maxWidth - itemsWidth;
        for (final (box, size) in run) {
          (box.parentData as _LeadingWrapParentData).offset = Offset(
            x,
            y + (runHeight - size.height) / 2,
          );
          x += size.width + _spacing;
        }
      }
      y += runHeight + (i == runs.length - 1 ? 0 : _runSpacing);
    }
    return constraints.constrain(Size(maxWidth, y));
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() {
    size = _layout(constraints, ChildLayoutHelper.layoutChild);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
