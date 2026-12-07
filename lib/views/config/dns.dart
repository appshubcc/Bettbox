import 'dart:async';

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/editor.dart';
import 'package:bett_box/pages/toolbox/common.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class NodeDnsItem extends ConsumerWidget {
  const NodeDnsItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final nodeDns = ref.watch(nodeDnsProvider);
    return ListItem.switchItem(
      title: Text(appLocalizations.nodeDns),
      subtitle: Text(appLocalizations.nodeDnsDesc),
      delegate: SwitchDelegate(
        value: nodeDns,
        onChanged: (bool value) async {
          ref.read(nodeDnsProvider.notifier).value = value;
        },
      ),
    );
  }
}

class OverrideItem extends ConsumerWidget {
  const OverrideItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final override = ref.watch(overrideDnsProvider);
    final inactive = ref.watch(currentProfileScriptActiveProvider);
    return ListItem.switchItem(
      title: Text(appLocalizations.overrideDns),
      subtitle: inactive
          ? Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: AppIcon(
                        Icons.error_outline_rounded,
                        size: 15,
                        color: context.colorScheme.tertiary,
                      ),
                    ),
                  ),
                  TextSpan(text: appLocalizations.overrideDnsInactive),
                ],
              ),
            )
          : Text(appLocalizations.overrideDnsDesc),
      delegate: SwitchDelegate(
        value: override,
        onChanged: (bool value) async {
          ref.read(overrideDnsProvider.notifier).value = value;
        },
      ),
    );
  }
}

class StatusItem extends ConsumerWidget {
  const StatusItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final enable = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.enable),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.status),
      subtitle: Text(appLocalizations.statusDesc),
      delegate: SwitchDelegate(
        value: enable,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(enable: value));
        },
      ),
    );
  }
}

class ListenItem extends ConsumerWidget {
  const ListenItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final listen = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.listen),
    );
    return ListItem.input(
      title: Text(appLocalizations.listen),
      subtitle: Text(listen),
      delegate: InputDelegate(
        title: appLocalizations.listen,
        value: listen,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.listen);
          }
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(listen: value));
        },
      ),
    );
  }
}

class PreferH3Item extends ConsumerWidget {
  const PreferH3Item({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final preferH3 = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.preferH3),
    );
    return ListItem.switchItem(
      title: const Text('PreferH3'),
      subtitle: Text(appLocalizations.preferH3Desc),
      delegate: SwitchDelegate(
        value: preferH3,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(preferH3: value));
        },
      ),
    );
  }
}

class IPv6Item extends ConsumerWidget {
  const IPv6Item({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final ipv6 = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.ipv6),
    );
    return ListItem.switchItem(
      title: const Text('IPv6'),
      delegate: SwitchDelegate(
        value: ipv6,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(ipv6: value));
        },
      ),
    );
  }
}

class RespectRulesItem extends ConsumerWidget {
  const RespectRulesItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final respectRules = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.respectRules),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.respectRules),
      subtitle: Text(appLocalizations.respectRulesDesc),
      delegate: SwitchDelegate(
        value: respectRules,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(respectRules: value));
        },
      ),
    );
  }
}

class DnsModeItem extends ConsumerWidget {
  const DnsModeItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final enhancedMode = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.enhancedMode),
    );
    String label(DnsMode mode) => switch (mode) {
      DnsMode.fakeIp => 'fake-ip',
      DnsMode.redirHost => 'redir-host',
      _ => mode.name,
    };
    return ListItem<DnsMode>.options(
      title: Text(appLocalizations.dnsMode),
      subtitle: Text(label(enhancedMode)),
      delegate: OptionsDelegate(
        title: appLocalizations.dnsMode,
        options: const [DnsMode.normal, DnsMode.fakeIp, DnsMode.redirHost],
        onChanged: (value) {
          if (value == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(enhancedMode: value));
        },
        textBuilder: label,
        value: enhancedMode,
      ),
    );
  }
}

class FakeIpRangeItem extends ConsumerWidget {
  const FakeIpRangeItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final fakeIpRange = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.fakeIpRange),
    );
    return ListItem.input(
      title: Text(appLocalizations.fakeipRange),
      subtitle: Text(fakeIpRange),
      delegate: InputDelegate(
        title: appLocalizations.fakeipRange,
        value: fakeIpRange,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.fakeipRange);
          }
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(fakeIpRange: value));
        },
      ),
    );
  }
}

class FakeIpRangeV6Item extends ConsumerWidget {
  const FakeIpRangeV6Item({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final (dns, ipv6) = ref.watch(
      patchClashConfigProvider.select((state) => (state.dns, state.ipv6)),
    );
    final fakeIpRangeV6 = dns.fakeIpRangeV6;
    final displaySubtitle = fakeIpRangeV6.isNotEmpty
        ? fakeIpRangeV6
        : dns.effectiveFakeIpRangeV6(ipv6Enabled: ipv6);

    return ListItem.input(
      title: Text(appLocalizations.fakeipRangeV6),
      subtitle: Text(displaySubtitle),
      delegate: InputDelegate(
        title: appLocalizations.fakeipRangeV6,
        value: displaySubtitle,
        validator: (value) {
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          if (value == displaySubtitle && fakeIpRangeV6.isEmpty) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(fakeIpRangeV6: value));
        },
      ),
    );
  }
}

class FakeIpFilterModeItem extends ConsumerWidget {
  const FakeIpFilterModeItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final fakeIpFilterMode = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.fakeIpFilterMode),
    );
    String label(FilterMode filterMode) => switch (filterMode) {
      FilterMode.blacklist => appLocalizations.blacklist,
      FilterMode.whitelist => appLocalizations.whitelist,
      FilterMode.rule => appLocalizations.rule,
    };

    return ListItem<FilterMode>.options(
      title: Text(appLocalizations.fakeIpFilterMode),
      subtitle: Text(label(fakeIpFilterMode)),
      delegate: OptionsDelegate(
        title: appLocalizations.fakeIpFilterMode,
        options: const [FilterMode.blacklist, FilterMode.whitelist],
        onChanged: (value) {
          if (value == null) {
            return;
          }

          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns(fakeIpFilterMode: value),
              );
        },
        textBuilder: label,
        value: fakeIpFilterMode,
      ),
    );
  }
}

class FakeIpFilterItem extends StatelessWidget {
  const FakeIpFilterItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.fakeipFilter),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.fakeipFilter,
        widget: Consumer(
          builder: (_, ref, _) {
            final fakeIpFilter = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.fakeIpFilter,
              ),
            );

            return ListInputPage(
              title: appLocalizations.fakeipFilter,
              items: fakeIpFilter,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) =>
                          state.copyWith.dns(fakeIpFilter: List.from(items)),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class FakeIpTtlItem extends ConsumerWidget {
  const FakeIpTtlItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final fakeIpTtl = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.fakeIpTtl),
    );
    return ListItem.input(
      title: Text(appLocalizations.fakeipTtl),
      subtitle: Text(fakeIpTtl.toString()),
      delegate: InputDelegate(
        title: appLocalizations.fakeipTtl,
        value: fakeIpTtl.toString(),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.fakeipTtl);
          }
          final intValue = int.tryParse(value);
          if (intValue == null) {
            return appLocalizations.numberTip(appLocalizations.fakeipTtl);
          }
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          final intValue = int.tryParse(value);
          if (intValue == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(fakeIpTtl: intValue));
        },
      ),
    );
  }
}

class DefaultNameserverItem extends StatelessWidget {
  const DefaultNameserverItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.defaultNameserver),
      subtitle: Text(appLocalizations.defaultNameserverDesc),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.defaultNameserver,
        widget: Consumer(
          builder: (_, ref, _) {
            final defaultNameserver = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.defaultNameserver,
              ),
            );
            return ListInputPage(
              title: appLocalizations.defaultNameserver,
              items: defaultNameserver,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(
                        defaultNameserver: List.from(items),
                      ),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class NameserverItem extends StatelessWidget {
  const NameserverItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.nameserver),
      subtitle: Text(appLocalizations.nameserverDesc),
      delegate: NextDelegate(
        title: appLocalizations.nameserver,
        blur: false,
        widget: Consumer(
          builder: (_, ref, _) {
            final nameserver = ref.watch(
              patchClashConfigProvider.select((state) => state.dns.nameserver),
            );
            return ListInputPage(
              title: appLocalizations.nameserver,
              items: nameserver,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) =>
                          state.copyWith.dns(nameserver: List.from(items)),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class CacheAlgorithmItem extends ConsumerWidget {
  const CacheAlgorithmItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final cacheAlgorithm = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.cacheAlgorithm),
    );
    return ListItem<CacheAlgorithm>.options(
      title: Text(appLocalizations.cacheAlgorithm),
      subtitle: Text(cacheAlgorithm.name),
      delegate: OptionsDelegate(
        title: appLocalizations.cacheAlgorithm,
        options: CacheAlgorithm.values,
        onChanged: (value) {
          if (value == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns(cacheAlgorithm: value),
              );
        },
        textBuilder: (algorithm) => algorithm.name,
        value: cacheAlgorithm,
      ),
    );
  }
}

class UseHostsItem extends ConsumerWidget {
  const UseHostsItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final useHosts = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.useHosts),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.useHosts),
      delegate: SwitchDelegate(
        value: useHosts,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.dns(useHosts: value));
        },
      ),
    );
  }
}

class UseSystemHostsItem extends ConsumerWidget {
  const UseSystemHostsItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final useSystemHosts = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.useSystemHosts),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.useSystemHosts),
      delegate: SwitchDelegate(
        value: useSystemHosts,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns(useSystemHosts: value),
              );
        },
      ),
    );
  }
}

class NameserverPolicyItem extends StatelessWidget {
  const NameserverPolicyItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.nameserverPolicy),
      subtitle: Text(appLocalizations.nameserverPolicyDesc),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.nameserverPolicy,
        widget: Consumer(
          builder: (_, ref, _) {
            final nameserverPolicy = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.nameserverPolicy,
              ),
            );
            return MapInputPage(
              title: appLocalizations.nameserverPolicy,
              map: nameserverPolicy,
              titleBuilder: (item) => Text(item.key),
              subtitleBuilder: (item) => Text(item.value),
              onChange: (value) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(nameserverPolicy: value),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class ProxyServerNameserverItem extends StatelessWidget {
  const ProxyServerNameserverItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.proxyNameserver),
      subtitle: Text(appLocalizations.proxyNameserverDesc),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.proxyNameserver,
        widget: Consumer(
          builder: (_, ref, _) {
            final proxyServerNameserver = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.proxyServerNameserver,
              ),
            );
            return ListInputPage(
              title: appLocalizations.proxyNameserver,
              items: proxyServerNameserver,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(
                        proxyServerNameserver: List.from(items),
                      ),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class DirectNameserverItem extends StatelessWidget {
  const DirectNameserverItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.directNameserver),
      subtitle: Text(appLocalizations.directNameserverDesc),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.directNameserver,
        widget: Consumer(
          builder: (_, ref, _) {
            final directNameserver = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.directNameserver,
              ),
            );
            return ListInputPage(
              title: appLocalizations.directNameserver,
              items: directNameserver,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(
                        directNameserver: List.from(items),
                      ),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class DirectNameserverFollowPolicyItem extends ConsumerWidget {
  const DirectNameserverFollowPolicyItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final directNameserverFollowPolicy = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.dns.directNameserverFollowPolicy,
      ),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.directNameserverFollowPolicy),
      delegate: SwitchDelegate(
        value: directNameserverFollowPolicy,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) =>
                    state.copyWith.dns(directNameserverFollowPolicy: value),
              );
        },
      ),
    );
  }
}

class FallbackItem extends StatelessWidget {
  const FallbackItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.fallback),
      subtitle: Text(appLocalizations.fallbackDesc),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.fallback,
        widget: Consumer(
          builder: (_, ref, _) {
            final fallback = ref.watch(
              patchClashConfigProvider.select((state) => state.dns.fallback),
            );
            return ListInputPage(
              title: appLocalizations.fallback,
              items: fallback,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns(fallback: List.from(items)),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class GeoipItem extends ConsumerWidget {
  const GeoipItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final geoip = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.dns.fallbackFilter.geoip,
      ),
    );
    return ListItem.switchItem(
      title: const Text('Geoip'),
      delegate: SwitchDelegate(
        value: geoip,
        onChanged: (bool value) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns.fallbackFilter(geoip: value),
              );
        },
      ),
    );
  }
}

class GeoipCodeItem extends ConsumerWidget {
  const GeoipCodeItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final geoipCode = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.dns.fallbackFilter.geoipCode,
      ),
    );
    return ListItem.input(
      title: Text(appLocalizations.geoipCode),
      subtitle: Text(geoipCode),
      delegate: InputDelegate(
        title: appLocalizations.geoipCode,
        value: geoipCode,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.geoipCode);
          }
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns.fallbackFilter(geoipCode: value),
              );
        },
      ),
    );
  }
}

class FallbackConcurrentItem extends ConsumerWidget {
  const FallbackConcurrentItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallbackLazyQuery = ref.watch(
      patchClashConfigProvider.select((state) => state.dns.fallbackLazyQuery),
    );
    final value = !fallbackLazyQuery;
    return ListItem.switchItem(
      title: Text(appLocalizations.fallbackConcurrent),
      subtitle: Text(appLocalizations.fallbackConcurrentDesc),
      delegate: SwitchDelegate(
        value: value,
        onChanged: (bool newValue) async {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState(
                (state) => state.copyWith.dns(fallbackLazyQuery: !newValue),
              );
        },
      ),
    );
  }
}

class IpcidrItem extends StatelessWidget {
  const IpcidrItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem.next(
      title: Text(appLocalizations.ipcidr),
      delegate: NextDelegate(
        blur: false,
        title: appLocalizations.ipcidr,
        widget: Consumer(
          builder: (_, ref, _) {
            final ipcidr = ref.watch(
              patchClashConfigProvider.select(
                (state) => state.dns.fallbackFilter.ipcidr,
              ),
            );
            return ListInputPage(
              title: appLocalizations.ipcidr,
              items: ipcidr,
              titleBuilder: (item) => Text(item),
              onChange: (items) {
                ref
                    .read(patchClashConfigProvider.notifier)
                    .updateState(
                      (state) => state.copyWith.dns.fallbackFilter(
                        ipcidr: List.from(items),
                      ),
                    );
              },
            );
          },
        ),
      ),
    );
  }
}

class DnsListView extends ConsumerWidget {
  const DnsListView({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final override = ref.watch(overrideDnsProvider);
    final inactive = ref.watch(currentProfileScriptActiveProvider);
    final hasDirectNameserver = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.dns.directNameserver.isNotEmpty,
      ),
    );
    return generateListView([
      ...generateSection(
        items: [
          const OverrideItem(),
          if (override && !inactive) const NodeDnsItem(),
        ],
      ),
      ...generateSection(
        title: appLocalizations.options,
        items: [
          const StatusItem(),
          const ListenItem(),
          const CacheAlgorithmItem(),
          const UseHostsItem(),
          const UseSystemHostsItem(),
          const IPv6Item(),
          const RespectRulesItem(),
          const PreferH3Item(),
          const DnsModeItem(),
          const FakeIpRangeItem(),
          const FakeIpRangeV6Item(),
          const FakeIpFilterModeItem(),
          const FakeIpFilterItem(),
          const FakeIpTtlItem(),
          const DefaultNameserverItem(),
          const NameserverPolicyItem(),
          const NameserverItem(),
          const FallbackItem(),
          const ProxyServerNameserverItem(),
          const DirectNameserverItem(),
          if (hasDirectNameserver) const DirectNameserverFollowPolicyItem(),
        ],
      ),
      ...generateSection(
        title: appLocalizations.fallbackFilter,
        items: const [
          GeoipItem(),
          GeoipCodeItem(),
          FallbackConcurrentItem(),
          IpcidrItem(),
        ],
      ),
    ]);
  }
}

final _dnsKeyPattern = RegExp(r'^dns:', multiLine: true);

void showDnsTrace(BuildContext context) {
  unawaited(BaseNavigator.push(context, const DnsView()));
}

void _showRuntimeConfig(BuildContext context) {
  final profile = globalState.config.currentProfile;
  if (profile == null) {
    globalState.showNotifier(appLocalizations.nullProfileDesc);
    return;
  }
  unawaited(
    BaseNavigator.push(
      context,
      EditorPage(
        title: 'DNS',
        readOnly: true,
        expandedKey: 'dns',
        contentLoader: () async {
          final content = await globalState.getRuntimeConfigContent(
            patchConfig: globalState.config.patchClashConfig,
            profile: profile,
          );
          if (!_dnsKeyPattern.hasMatch(content)) {
            globalState.showNotifier(appLocalizations.dnsNotEnabled);
          }
          return content;
        },
      ),
      maintainState: false,
    ),
  );
}

String _server(String value) {
  final address = value.split('#').first;
  final uri = Uri.tryParse(address);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) return address;
  return uri.host;
}

String _servers(List<String> values) {
  final groups = {
    for (final value in values)
      if (value.split('#').skip(1).firstOrNull case final group?
          when group.isNotEmpty && group != 'DIRECT')
        group,
  };
  final hosts = values.map(_server).toSet().join(', ');
  return groups.isEmpty ? hosts : '$hosts · ${groups.join(' / ')}';
}

String _limit(List<String> lines, int max) => [
  ...lines.take(max),
  if (lines.length > max) appLocalizations.dnsMoreItems(lines.length - max),
].join('\n');

enum _StepState { idle, hit, miss, skip }

class _Step {
  final String title;
  final String detail;
  final _StepState state;
  final String? trailing;

  const _Step(this.title, this.detail, this.state, [this.trailing]);
}

class DnsView extends ConsumerStatefulWidget {
  const DnsView({super.key});

  @override
  ConsumerState<DnsView> createState() => _DnsViewState();
}

class _DnsViewState extends ConsumerState<DnsView> {
  final _controller = TextEditingController();
  DnsTraceResult? _result;
  bool _tracing = false;
  int _serial = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _trace(''));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _trace(String domain) async {
    final serial = ++_serial;
    if (domain.isNotEmpty) {
      FocusScope.of(context).unfocus();
      setState(() => _tracing = true);
    }
    final result = await clashCore.dnsTrace(domain);
    if (!mounted || serial != _serial) return;
    setState(() {
      _tracing = false;
      _result = result;
    });
  }

  Future<String> _flushCache() async {
    await globalState.appController.flushDns();
    return appLocalizations.dnsCacheCleared;
  }

  String _filterReason(DnsTraceResult result) {
    final fake = result.route == 'fake-ip';
    return switch ((result.filterMode, fake)) {
      ('whitelist', true) => appLocalizations.dnsQueryFilterWhiteHit,
      ('whitelist', false) => appLocalizations.dnsQueryFilterWhiteMiss,
      ('rule', true) => appLocalizations.dnsQueryFilterRuleFake,
      ('rule', false) => appLocalizations.dnsQueryFilterRuleReal,
      (_, true) => appLocalizations.dnsQueryFilterBlackMiss,
      (_, false) => appLocalizations.dnsQueryFilterBlackHit,
    };
  }

  String _filterSummary(DnsTraceResult result) {
    final count = result.filter.length;
    final label = switch (result.filterMode) {
      'whitelist' => appLocalizations.dnsFilterWhite(count),
      'rule' => appLocalizations.dnsFilterRule(count),
      _ => appLocalizations.dnsFilterBlack(count),
    };
    return [
      label,
      if (count > 0)
        '${result.filter.take(3).join(', ')}${count > 3 ? ' …' : ''}',
      appLocalizations.dnsFakeIpPool(result.fakeIpRange),
    ].join('\n');
  }

  String _fallbackSummary(DnsTraceResult result) {
    return [
      _servers(result.fallback),
      if (result.fallbackGeoip.isNotEmpty)
        appLocalizations.dnsFallbackGeoip(result.fallbackGeoip),
      if (result.fallbackIpcidr.isNotEmpty)
        appLocalizations.dnsFallbackIpcidr(result.fallbackIpcidr.join(', ')),
      if (result.fallbackDomain.isNotEmpty)
        appLocalizations.dnsFallbackDomain(result.fallbackDomain.join(', ')),
    ].join('\n');
  }

  String _policySummary(DnsTraceResult result) {
    if (result.policies.isEmpty) return appLocalizations.dnsNotConfigured;
    return _limit([
      for (final policy in result.policies)
        '${policy.match} → ${_servers(policy.servers)}',
    ], 4);
  }

  String _answer(DnsTraceResult result) {
    if (result.resolveError.isNotEmpty) return result.resolveError;
    return result.ips.take(4).join(', ');
  }

  List<_Step> _dnsSteps(DnsTraceResult result) {
    final steps = _dnsFlow(result);
    if (result.fallback.isNotEmpty) return steps;
    final fallbackTitle = appLocalizations.dnsStageFallback;
    return [
      for (final step in steps)
        if (step.title != fallbackTitle) step,
    ];
  }

  List<_Step> _dnsFlow(DnsTraceResult result) {
    final fakeIp = result.enhancedMode == 'fake-ip';
    final hostsIdle = result.useHosts
        ? result.useSystemHosts
              ? appLocalizations.dnsHostsBoth
              : appLocalizations.dnsHostsProfile
        : appLocalizations.disabled;
    final policyTitle = appLocalizations.dnsStagePolicy;
    final mainTitle = appLocalizations.dnsStageMain;
    final fallbackTitle = appLocalizations.dnsStageFallback;
    final fakeTitle = appLocalizations.dnsStageFakeIp;
    if (result.domain.isEmpty) {
      return [
        _Step('Hosts', hostsIdle, _StepState.idle),
        if (fakeIp) _Step(fakeTitle, _filterSummary(result), _StepState.idle),
        _Step(policyTitle, _policySummary(result), _StepState.idle),
        _Step(mainTitle, _servers(result.nameservers), _StepState.idle),
        _Step(fallbackTitle, _fallbackSummary(result), _StepState.idle),
      ];
    }
    final unused = appLocalizations.dnsUnused;
    if (result.route == 'hosts') {
      return [
        _Step('Hosts', result.hosts.join(', '), _StepState.hit),
        if (fakeIp)
          _Step(fakeTitle, appLocalizations.dnsHostsAnswered, _StepState.skip),
        _Step(policyTitle, unused, _StepState.skip),
        _Step(mainTitle, unused, _StepState.skip),
        _Step(fallbackTitle, unused, _StepState.skip),
      ];
    }
    final hosts = result.hostsMapped.isNotEmpty
        ? _Step(
            'Hosts',
            appLocalizations.dnsHostsMapped(result.hostsMapped),
            _StepState.hit,
          )
        : _Step(
            'Hosts',
            result.useHosts
                ? appLocalizations.dnsMiss
                : appLocalizations.disabled,
            _StepState.miss,
          );
    final fake = switch (result.route) {
      'fake-ip' => _Step(
        fakeTitle,
        '${_filterReason(result)} · ${appLocalizations.dnsFakeIpAssign}',
        _StepState.hit,
        result.fakeIp,
      ),
      'real-ip' => _Step(
        fakeTitle,
        '${_filterReason(result)} · ${appLocalizations.dnsFakeIpReal}',
        _StepState.hit,
      ),
      _ => null,
    };
    if (result.remote || result.dialHosts.isNotEmpty) {
      final rejected = switch (result.chains.lastOrNull?.type) {
        'Reject' || 'RejectDrop' => true,
        _ => false,
      };
      return [
        hosts,
        ?fake,
        _Step(
          policyTitle,
          rejected
              ? appLocalizations.dnsQueryViaReject
              : result.dialHosts.isNotEmpty
              ? appLocalizations.dnsHostsDial(result.dialHosts.join(', '))
              : appLocalizations.dnsRemoteResolve,
          _StepState.skip,
        ),
        _Step(mainTitle, unused, _StepState.skip),
        _Step(fallbackTitle, unused, _StepState.skip),
      ];
    }
    final elapsed = '${result.elapsed.round()} ms';
    final answer = _answer(result);
    String withAnswer(String head) => answer.isEmpty ? head : '$head\n$answer';
    final policyMiss = _Step(
      policyTitle,
      result.policies.isEmpty
          ? appLocalizations.dnsNotConfigured
          : appLocalizations.dnsMiss,
      _StepState.miss,
    );
    final fallbackUnused = _Step(fallbackTitle, unused, _StepState.skip);
    return [
      hosts,
      ?fake,
      ...switch (result.stage) {
        'policy' => [
          _Step(
            policyTitle,
            withAnswer(
              '${appLocalizations.dnsPolicyHit(result.policyMatch)} → ${_servers(result.policyServers)}',
            ),
            _StepState.hit,
            elapsed,
          ),
          _Step(mainTitle, unused, _StepState.skip),
          fallbackUnused,
        ],
        'fallback' => [
          policyMiss,
          _Step(mainTitle, _servers(result.nameservers), _StepState.miss),
          _Step(
            fallbackTitle,
            withAnswer(_servers(result.fallback)),
            _StepState.hit,
            elapsed,
          ),
        ],
        'main' => [
          policyMiss,
          _Step(
            mainTitle,
            withAnswer(_servers(result.nameservers)),
            _StepState.hit,
            elapsed,
          ),
          fallbackUnused,
        ],
        _ => [
          _Step(policyTitle, unused, _StepState.skip),
          _Step(mainTitle, unused, _StepState.skip),
          _Step(fallbackTitle, unused, _StepState.skip),
        ],
      },
    ];
  }

  List<_Step> _routeSteps(DnsTraceResult result) {
    final rule = switch (result.mode) {
      'global' => _Step(
        appLocalizations.dnsMatchedRule,
        appLocalizations.routeTraceModeGlobal,
        _StepState.hit,
      ),
      'direct' => _Step(
        appLocalizations.dnsMatchedRule,
        appLocalizations.routeTraceModeDirect,
        _StepState.hit,
      ),
      _ when result.ruleIndex >= 0 => _Step(
        appLocalizations.dnsMatchedRule,
        result.rule,
        _StepState.hit,
        appLocalizations.dnsRuleIndex(result.ruleIndex + 1),
      ),
      _ => _Step(
        appLocalizations.dnsMatchedRule,
        appLocalizations.routeTraceNoMatch,
        _StepState.miss,
      ),
    };
    return [
      rule,
      _Step(
        appLocalizations.dnsOutbound,
        result.chains.map((chain) => chain.name).join(' → '),
        _StepState.hit,
        result.chains.lastOrNull?.type,
      ),
    ];
  }

  List<Widget> _buildResult(DnsTraceResult result) {
    final colorScheme = context.colorScheme;
    if (result.error == 'stopped') {
      return [
        const SizedBox(height: 12),
        ToolNote(
          icon: Icons.info_outline_rounded,
          text: appLocalizations.routeTraceStopped,
          color: colorScheme.tertiary,
        ),
      ];
    }
    return [
      if (result.error.isNotEmpty) ...[
        const SizedBox(height: 12),
        ToolNote(
          icon: Icons.error_outline_rounded,
          text: result.error == 'invalid'
              ? appLocalizations.ipLookupInvalid
              : result.error,
          color: colorScheme.error,
        ),
      ],
      if (!result.enable) ...[
        const SizedBox(height: 12),
        ToolNote(
          icon: Icons.info_outline_rounded,
          text: appLocalizations.dnsNotEnabled,
          color: colorScheme.tertiary,
        ),
      ] else ...[
        const SizedBox(height: 12),
        ToolSectionHeader(appLocalizations.dnsResolveFlow),
        _Timeline(steps: _dnsSteps(result)),
      ],
      if (result.domain.isNotEmpty && result.chains.isNotEmpty) ...[
        const SizedBox(height: 12),
        ToolSectionHeader(appLocalizations.dnsRouting),
        _Timeline(steps: _routeSteps(result)),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(runTimeProvider.select((state) => state != null), (_, _) {
      _controller.clear();
      _trace('');
    });
    final isStart = ref.watch(runTimeProvider.select((state) => state != null));
    final colorScheme = context.colorScheme;
    final result = _result;
    return CommonScaffold(
      title: appLocalizations.dnsTrace,
      actions: [
        CleanButton(
          tooltip: appLocalizations.clearCacheTitle,
          onClean: isStart ? _flushCache : null,
        ),
      ],
      body: ToolPageBody(
        children: [
          ToolSurface(
            onTap: () => _showRuntimeConfig(context),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(
                  context.resolveIcon(Icons.data_object_rounded),
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    appLocalizations.dnsRuntimeConfig,
                    style: context.textTheme.bodyLarge,
                  ),
                ),
                Icon(
                  context.resolveIcon(Icons.chevron_right_rounded),
                  size: 20,
                  color: colorScheme.onSurfaceVariant.opacity60,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolSectionHeader(appLocalizations.dnsTestDomain),
          ToolSearchField(
            controller: _controller,
            hintText: appLocalizations.dnsQueryHint,
            busy: _tracing,
            onSubmitted: (value) {
              if (value.isNotEmpty) _trace(value);
            },
          ),
          ToolLoadingSwitcher(
            loading: result == null || _tracing,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: result == null ? const [] : _buildResult(result),
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final List<_Step> steps;

  const _Timeline({required this.steps});

  @override
  Widget build(BuildContext context) {
    return ToolSurface(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        children: [
          for (final (index, step) in steps.indexed)
            _TimelineStep(
              index: index + 1,
              step: step,
              last: index == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final int index;
  final _Step step;
  final bool last;

  const _TimelineStep({
    required this.index,
    required this.step,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final state = step.state;
    final active = state == _StepState.hit || state == _StepState.idle;
    final faded = state == _StepState.skip;
    final color = switch (state) {
      _StepState.hit || _StepState.idle => colorScheme.primary,
      _StepState.miss => colorScheme.outline,
      _StepState.skip => colorScheme.outlineVariant,
    };
    final marker = switch (state) {
      _StepState.idle => Text(
        '$index',
        style: textTheme.labelMedium?.copyWith(color: color),
      ),
      _StepState.hit => Icon(
        context.resolveIcon(Icons.check_rounded),
        size: 14,
        color: color,
      ),
      _StepState.miss => Icon(
        context.resolveIcon(Icons.remove_rounded),
        size: 14,
        color: color,
      ),
      _StepState.skip => Icon(
        context.resolveIcon(Icons.more_horiz_rounded),
        size: 14,
        color: color,
      ),
    };
    final trailing = step.trailing;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: active ? 0.14 : 0.09),
                  shape: BoxShape.circle,
                ),
                child: marker,
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: state == _StepState.hit
                        ? colorScheme.primary.withValues(alpha: 0.43)
                        : colorScheme.outlineVariant.withValues(alpha: 0.63),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.title,
                          style: textTheme.bodyLarge?.copyWith(
                            color: faded ? colorScheme.outline : null,
                          ),
                        ),
                      ),
                      if (trailing != null && trailing.isNotEmpty)
                        Text(
                          trailing,
                          style: textTheme.labelMedium?.copyWith(
                            color: state == _StepState.hit
                                ? colorScheme.primary
                                : colorScheme.outline,
                          ),
                        ),
                    ],
                  ),
                  if (step.detail.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      step.detail,
                      style: textTheme.bodySmall?.copyWith(
                        color: faded
                            ? colorScheme.outlineVariant
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
