part of '../general.dart';

Future<void> openDashboardPanel(WidgetRef ref) async {
  final (port, secret) = ref.read(
    patchClashConfigProvider.select(
      (state) => (state.externalControllerPort, state.secret ?? ''),
    ),
  );
  final (panel, https) = ref.read(
    appSettingProvider.select(
      (state) => (state.dashboardPanel, state.dashboardPanelHttps),
    ),
  );
  final query = <String, String>{
    'hostname': '127.0.0.1',
    'port': '$port',
    if (secret.isNotEmpty) 'secret': secret,
  };
  final scheme = https ? 'https' : 'http';
  final uri = switch (panel) {
    DashboardPanel.zashboard =>
      secret.isEmpty
          ? Uri.parse('http://127.0.0.1:$port/ui/')
          : Uri.parse(
              'http://127.0.0.1:$port/ui/#/setup?${Uri(queryParameters: query).query}',
            ),
    DashboardPanel.metacubexd => Uri.parse(
      '$scheme://d.metacubex.one/#/setup?${Uri(queryParameters: {...query, 'http': '1'}).query}',
    ),
    DashboardPanel.yacd => Uri(
      scheme: scheme,
      host: 'yacd.metacubex.one',
      path: '/',
      queryParameters: {...query, 'hostname': 'http://127.0.0.1'},
    ),
  };
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

String _dashboardPanelName(DashboardPanel panel) =>
    panel == DashboardPanel.zashboard
    ? '${panel.label} (${appLocalizations.builtIn})'
    : panel.label;

void _showDashboardPanelSheet(BuildContext context) {
  showSheet(
    context: context,
    props: const SheetProps(expandable: false),
    builder: (_, type) => AdaptiveSheetScaffold(
      type: type,
      title: appLocalizations.dashboardPanel,
      body: const _DashboardPanelSheet(),
    ),
  );
}

class _DashboardPanelSheet extends ConsumerWidget {
  const _DashboardPanelSheet();

  @override
  Widget build(BuildContext context, ref) {
    final (panel, https) = ref.watch(
      appSettingProvider.select(
        (state) => (state.dashboardPanel, state.dashboardPanelHttps),
      ),
    );

    return generateListView(shrinkWrap: true, [
      ...generateSection(
        items: [
          for (final item in DashboardPanel.values)
            ListItem.radio(
              title: Text(_dashboardPanelName(item)),
              delegate: RadioDelegate<DashboardPanel>(
                value: item,
                groupValue: panel,
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  ref
                      .read(appSettingProvider.notifier)
                      .updateState(
                        (state) => state.copyWith(dashboardPanel: value),
                      );
                },
              ),
            ),
        ],
      ),
      if (panel != DashboardPanel.zashboard)
        ...generateSection(
          items: [
            ListItem.switchItem(
              leading: const AppIcon(Icons.lock_outline),
              title: Text(appLocalizations.dashboardPanelHttps),
              subtitle: Text(appLocalizations.dashboardPanelHttpsDesc),
              delegate: SwitchDelegate(
                value: https,
                onChanged: (value) {
                  ref
                      .read(appSettingProvider.notifier)
                      .updateState(
                        (state) => state.copyWith(dashboardPanelHttps: value),
                      );
                },
              ),
            ),
          ],
        ),
    ]);
  }
}
