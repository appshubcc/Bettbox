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

part 'dns/dns_trace.dart';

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
      trailing: ListItemValue(listen),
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
      trailing: ListItemValue(label(enhancedMode)),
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
      trailing: ListItemValue(fakeIpRange),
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
    final displayValue = fakeIpRangeV6.isNotEmpty
        ? fakeIpRangeV6
        : dns.effectiveFakeIpRangeV6(ipv6Enabled: ipv6);

    return ListItem.input(
      title: Text(appLocalizations.fakeipRangeV6),
      trailing: ListItemValue(
        displayValue.isEmpty ? appLocalizations.disabled : displayValue,
      ),
      delegate: InputDelegate(
        title: appLocalizations.fakeipRangeV6,
        value: displayValue,
        validator: (value) {
          return null;
        },
        onChanged: (String? value) {
          if (value == null) {
            return;
          }
          if (value == displayValue && fakeIpRangeV6.isEmpty) {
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
      trailing: ListItemValue(label(fakeIpFilterMode)),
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
        wrap: false,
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
      trailing: ListItemValue(fakeIpTtl.toString()),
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
        wrap: false,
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
        wrap: false,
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
      trailing: ListItemValue(cacheAlgorithm.name),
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
        wrap: false,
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
        wrap: false,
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
        wrap: false,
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
      trailing: ListItemValue(geoipCode),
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
        wrap: false,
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
        title: appLocalizations.general,
        items: const [
          StatusItem(),
          DnsModeItem(),
          ListenItem(),
          CacheAlgorithmItem(),
          IPv6Item(),
          RespectRulesItem(),
          PreferH3Item(),
          UseHostsItem(),
          UseSystemHostsItem(),
        ],
      ),
      ...generateSection(
        title: 'FakeIP',
        items: const [
          FakeIpRangeItem(),
          FakeIpRangeV6Item(),
          FakeIpTtlItem(),
          FakeIpFilterModeItem(),
          FakeIpFilterItem(),
        ],
      ),
      ...generateSection(
        title: appLocalizations.dnsQueryServer,
        items: [
          const NameserverItem(),
          const DefaultNameserverItem(),
          const ProxyServerNameserverItem(),
          const DirectNameserverItem(),
          if (hasDirectNameserver) const DirectNameserverFollowPolicyItem(),
          const NameserverPolicyItem(),
        ],
      ),
      ...generateSection(
        title: appLocalizations.fallback,
        items: const [
          FallbackItem(),
          FallbackConcurrentItem(),
          GeoipItem(),
          GeoipCodeItem(),
          IpcidrItem(),
        ],
      ),
    ]);
  }
}
