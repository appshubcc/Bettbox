import 'dart:async';

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/editor.dart';
import 'package:bett_box/pages/toolbox/common.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final _dnsKeyPattern = RegExp(r'^dns:', multiLine: true);

void showDnsConfig(BuildContext context) {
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
      title: 'DNS',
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
