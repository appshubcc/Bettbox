import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/config/network.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void showOutboundModeSheet(BuildContext context) {
  showSheet(
    context: context,
    props: const SheetProps(expandable: false),
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        body: Consumer(
          builder: (context, ref, _) {
            final currentMode = ref.watch(
              patchClashConfigProvider.select((state) => state.mode),
            );
            return generateListView(
              shrinkWrap: true,
              generateSection(
                items: [
                  for (final item in Mode.values)
                    ListItem(
                      leading: AppIcon(switch (item) {
                        Mode.rule => Icons.alt_route_rounded,
                        Mode.global => Icons.language_rounded,
                        Mode.direct => Icons.east_rounded,
                      }),
                      title: Semantics(
                        checked: item == currentMode,
                        inMutuallyExclusiveGroup: true,
                        child: Text(Intl.message(item.name)),
                      ),
                      trailing: item == currentMode
                          ? AppIcon(
                              Icons.check_rounded,
                              color: context.colorScheme.primary,
                            )
                          : null,
                      onTap: () {
                        if (system.isAndroid &&
                            ref.read(
                              appSettingProvider.select(
                                (s) => s.enableNavBarHapticFeedback,
                              ),
                            )) {
                          HapticFeedback.selectionClick();
                        }
                        globalState.appController.changeMode(item);
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            );
          },
        ),
        title: appLocalizations.outboundMode,
      );
    },
  );
}

List<Widget> get _tunItems => [
  if (system.isDesktop) const TUNItem(),
  if (system.isDesktop) const DnsHijackItem(),
  if (system.isWindows || system.isLinux) const StrictRouteItem(),
  const IcmpForwardingItem(),
  if (system.isDesktop) const NetworkInterfaceItem(),
  if (AppIdentity.isStandard) const TunStackItem(),
];

List<Widget> get _vpnItems => [
  const VPNItem(),
  const AllowBypassItem(),
  if (system.isWindows || system.isLinux) const StrictRouteItem(),
  if (AppIdentity.isStandard) const TunStackItem(),
];

List<Widget> get _systemProxyItems => [
  system.isAndroid ? const VpnSystemProxyItem() : const SystemProxyItem(),
  const BypassDomainItem(),
];

void showNetworkSheet(BuildContext context) {
  showSheet(
    context: context,
    props: const SheetProps(expandable: false),
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        body: generateListView(shrinkWrap: true, [
          ...generateSection(items: system.isAndroid ? _vpnItems : _tunItems),
          ...generateSection(items: _systemProxyItems),
        ]),
        title: appLocalizations.network,
      );
    },
  );
}

void showTunSheet(BuildContext context) {
  showSheet(
    context: context,
    props: const SheetProps(expandable: false),
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        body: generateListView(
          shrinkWrap: true,
          generateSection(items: _tunItems),
        ),
        title: appLocalizations.tun,
      );
    },
  );
}

void showVpnSheet(BuildContext context) {
  showSheet(
    context: context,
    props: const SheetProps(expandable: false),
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        body: generateListView(
          shrinkWrap: true,
          generateSection(items: _vpnItems),
        ),
        title: 'VPN',
      );
    },
  );
}

void showSystemProxySheet(BuildContext context) {
  showSheet(
    context: context,
    props: const SheetProps(expandable: false),
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        body: generateListView(
          shrinkWrap: true,
          generateSection(items: _systemProxyItems),
        ),
        title: appLocalizations.systemProxy,
      );
    },
  );
}

class TUNButton extends StatelessWidget {
  const TUNButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: getWidgetHeight(context, 1),
      child: CommonCard(
        onPressed: () => showTunSheet(context),
        info: Info(
          label: appLocalizations.tun,
          iconData: Icons.stacked_line_chart,
        ),
        child: Container(
          alignment: Alignment.bottomCenter,
          padding: baseInfoEdgeInsets.copyWith(top: 4, bottom: 8, right: 8),
          child: Consumer(
            builder: (context, ref, _) {
              final enable = ref.watch(
                patchClashConfigProvider.select((state) => state.tun.enable),
              );
              return Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    flex: 1,
                    child: TooltipText(
                      text: Text(
                        enable
                            ? appLocalizations.enabled
                            : appLocalizations.disabled,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.adjustSize(-2)
                            .toLight,
                      ),
                    ),
                  ),
                  Switch(
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    value: enable,
                    onChanged: (_) => globalState.appController.updateTun(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class SystemProxyButton extends StatelessWidget {
  const SystemProxyButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: getWidgetHeight(context, 1),
      child: CommonCard(
        onPressed: () => showSystemProxySheet(context),
        info: Info(
          label: appLocalizations.systemProxy,
          iconData: Icons.shuffle,
        ),
        child: Container(
          alignment: Alignment.bottomCenter,
          padding: baseInfoEdgeInsets.copyWith(top: 4, bottom: 8, right: 8),
          child: Consumer(
            builder: (context, ref, _) {
              final systemProxy = ref.watch(
                networkSettingProvider.select((state) => state.systemProxy),
              );
              return Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    flex: 1,
                    child: TooltipText(
                      text: Text(
                        systemProxy
                            ? appLocalizations.enabled
                            : appLocalizations.disabled,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.adjustSize(-2)
                            .toLight,
                      ),
                    ),
                  ),
                  Switch(
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    value: systemProxy,
                    onChanged: (value) {
                      ref
                          .read(networkSettingProvider.notifier)
                          .updateState(
                            (state) => state.copyWith(systemProxy: value),
                          );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class VpnButton extends StatelessWidget {
  const VpnButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: getWidgetHeight(context, 1),
      child: CommonCard(
        onPressed: () => showVpnSheet(context),
        info: Info(label: 'VPN', iconData: Icons.stacked_line_chart),
        child: Container(
          alignment: Alignment.bottomCenter,
          padding: baseInfoEdgeInsets.copyWith(top: 4, bottom: 8, right: 8),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 1,
                child: TooltipText(
                  text: Text(
                    appLocalizations.options,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.adjustSize(-2)
                        .toLight,
                  ),
                ),
              ),
              Consumer(
                builder: (_, ref, _) {
                  final enable = ref.watch(
                    vpnSettingProvider.select((state) => state.enable),
                  );
                  return Switch(
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    value: enable,
                    onChanged: (value) {
                      ref
                          .read(vpnSettingProvider.notifier)
                          .updateState(
                            (state) => state.copyWith(enable: value),
                          );
                    },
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
