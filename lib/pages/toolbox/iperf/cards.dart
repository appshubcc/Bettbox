part of '../iperf.dart';

class _AddressField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSubmitted;
  final VoidCallback? onScan;

  const _AddressField({
    required this.controller,
    required this.enabled,
    required this.onSubmitted,
    required this.onScan,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return ToolSurface(
      padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
      child: Row(
        children: [
          AppIcon(
            Icons.dns_rounded,
            size: 20,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TvTextField(
              builder: (tv) => TextField(
                focusNode: tv.focusNode,
                readOnly: tv.readOnly,
                showCursor: tv.showCursor,
                controller: controller,
                enabled: enabled,
                autocorrect: false,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => onSubmitted(),
                decoration: InputDecoration(
                  hintText: appLocalizations.iperfAddressHint,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                ),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (_, value, _) => value.text.isEmpty || !enabled
                ? const SizedBox.shrink()
                : IconButton(
                    onPressed: controller.clear,
                    icon: const AppIcon(Icons.close_rounded, size: 18),
                  ),
          ),
          if (onScan case final onScan?)
            IconButton.filledTonal(
              tooltip: appLocalizations.iperfScan,
              onPressed: onScan,
              icon: const AppIcon(Icons.qr_code_scanner_rounded),
            ),
        ],
      ),
    );
  }
}

class _ScannedChip extends StatelessWidget {
  final String label;

  const _ScannedChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(Icons.qr_code_2_rounded, size: 15, color: primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelMedium?.copyWith(color: primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionsCard extends StatelessWidget {
  final IperfOptions options;
  final bool enabled;
  final void Function(IperfOptions Function(IperfOptions options)) onChanged;

  const _OptionsCard({
    required this.options,
    required this.enabled,
    required this.onChanged,
  });

  TableRow _row(
    BuildContext context,
    String label,
    Widget child, {
    bool last = false,
  }) {
    return TableRow(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(end: 14, bottom: last ? 0 : 10),
          child: Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: last ? 0 : 10),
          child: child,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final udp = options.protocol == IperfProtocol.udp;
    return ToolSurface(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Table(
          columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth()},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            _row(
              context,
              appLocalizations.iperfProtocol,
              ToolSegmented<IperfProtocol>(
                values: IperfProtocol.values,
                value: options.protocol,
                enabled: enabled,
                labelOf: (value) => value.name.toUpperCase(),
                onChanged: (value) =>
                    onChanged((options) => options.copyWith(protocol: value)),
              ),
            ),
            _row(
              context,
              appLocalizations.iperfDirection,
              ToolSegmented<IperfDirection>(
                values: IperfDirection.values,
                value: options.direction,
                enabled: enabled,
                labelOf: iperfDirectionLabel,
                onChanged: (value) =>
                    onChanged((options) => options.copyWith(direction: value)),
              ),
            ),
            _row(
              context,
              appLocalizations.iperfParallel,
              ToolNumberSegmented(
                presets: const [1, 4, 8],
                value: options.parallel,
                enabled: enabled,
                title: appLocalizations.iperfParallel,
                min: 1,
                max: iperfMaxStreams,
                labelOf: (value) => '$value',
                onChanged: (value) =>
                    onChanged((options) => options.copyWith(parallel: value)),
              ),
            ),
            _row(
              context,
              appLocalizations.iperfDuration,
              ToolNumberSegmented(
                presets: const [5, 10, 30],
                value: options.duration,
                enabled: enabled,
                title: appLocalizations.iperfDuration,
                min: 1,
                max: iperfMaxDuration,
                unit: appLocalizations.iperfSeconds('').trim(),
                labelOf: (value) => appLocalizations.iperfSeconds(value),
                onChanged: (value) =>
                    onChanged((options) => options.copyWith(duration: value)),
              ),
              last: !udp,
            ),
            if (udp)
              _row(
                context,
                appLocalizations.iperfBandwidth,
                ToolNumberSegmented(
                  presets: const [10, 100, 500, 1000],
                  value: options.bandwidth,
                  enabled: enabled,
                  title: appLocalizations.iperfBandwidth,
                  min: 1,
                  max: iperfMaxBandwidth,
                  unit: 'Mbps',
                  labelOf: (value) => value >= 1000 && value % 1000 == 0
                      ? '${value ~/ 1000}G'
                      : '${value}M',
                  onChanged: (value) => onChanged(
                    (options) => options.copyWith(bandwidth: value),
                  ),
                ),
                last: true,
              ),
          ],
        ),
      ),
    );
  }
}

class _ServerCard extends StatelessWidget {
  final bool running;
  final bool busy;
  final int port;
  final IperfState? session;
  final String error;
  final VoidCallback? onEditPort;

  const _ServerCard({
    required this.running,
    required this.busy,
    required this.port,
    required this.session,
    required this.error,
    required this.onEditPort,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final session = this.session;
    final testing = session != null && !session.isDone;
    final color = running ? colorScheme.primary : colorScheme.outline;
    final subtitle = !running
        ? appLocalizations.iperfServerOffHint
        : testing
        ? '${session.peer} · ${appLocalizations.iperfRunning}'
        : appLocalizations.iperfWaiting;
    return ToolSurface(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.14),
                ),
                child: busy || testing
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: color,
                        ),
                      )
                    : AppIcon(
                        running
                            ? Icons.podcasts_rounded
                            : Icons.power_settings_new_rounded,
                        color: color,
                        size: 24,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      running
                          ? appLocalizations.iperfServerListening(port)
                          : appLocalizations.iperfServerOff,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (onEditPort case final onEditPort?)
                TextButton.icon(
                  onPressed: onEditPort,
                  icon: const AppIcon(Icons.tune_rounded, size: 16),
                  label: Text('${appLocalizations.iperfPort} $port'),
                ),
            ],
          ),
          if (error.isNotEmpty) ...[
            const SizedBox(height: 14),
            ToolNote(
              icon: Icons.error_outline_rounded,
              text: error,
              color: colorScheme.error,
            ),
          ],
        ],
      ),
    );
  }
}

class _ConnectCard extends StatelessWidget {
  final List<String> addresses;
  final int port;
  final String name;
  final ValueChanged<String> onCopy;

  const _ConnectCard({
    required this.addresses,
    required this.port,
    required this.name,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    if (addresses.isEmpty) {
      return ToolSurface(
        child: ToolNote(
          icon: Icons.wifi_off_rounded,
          text: appLocalizations.iperfNoAddress,
          color: colorScheme.tertiary,
        ),
      );
    }
    final primary = addresses.first;
    final host = primary.contains(':') ? '[$primary]' : primary;
    final portArg = port == iperfDefaultPort ? '' : ' -p $port';
    final commands = [
      'iperf3 -c $host$portArg',
      'iperf3 -c $host$portArg -R',
      'iperf3 -c $host$portArg --bidir',
      'iperf3 -c $host$portArg -u -b 100M',
    ];
    return ToolSurface(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrCodeWidget(
                data: buildIperfLink(hosts: addresses, port: port, name: name),
                size: 168,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (name.isNotEmpty)
            Text(
              name,
              textAlign: TextAlign.center,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 2),
          Text(
            appLocalizations.iperfScanHint,
            textAlign: TextAlign.center,
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
          _CopyGroup(
            title: appLocalizations.iperfAddresses,
            items: [
              for (final address in addresses)
                formatIperfAddress(address, port),
            ],
            onCopy: onCopy,
          ),
          _CopyGroup(
            title: appLocalizations.iperfCommands,
            items: commands,
            onCopy: onCopy,
          ),
        ],
      ),
    );
  }
}

class _CopyGroup extends StatelessWidget {
  final String title;
  final List<String> items;
  final ValueChanged<String> onCopy;

  const _CopyGroup({
    required this.title,
    required this.items,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
          child: Text(
            title,
            style: context.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final item in items)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            focusColor: toolFocusColor(context),
            onTap: () => onCopy(item),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  AppIcon(
                    Icons.copy_rounded,
                    size: 15,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
