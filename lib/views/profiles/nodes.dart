import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/editor.dart';
import 'package:bett_box/pages/scan.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'edit_node.dart';

final _plainScalar = RegExp(r'^[A-Za-z_./@][A-Za-z0-9_./@ -]*$');
const _reservedScalars = {'true', 'false', 'null', 'yes', 'no', 'on', 'off'};

String _yamlScalar(Object? value) {
  if (value is! String) return jsonEncode(value);
  final plain =
      _plainScalar.hasMatch(value) &&
      !value.endsWith(' ') &&
      !_reservedScalars.contains(value.toLowerCase());
  return plain ? value : jsonEncode(value);
}

void _writeYaml(StringBuffer buffer, Map<dynamic, dynamic> map, String indent) {
  for (final MapEntry(:key, :value) in map.entries) {
    final name = _yamlScalar(key.toString());
    if (value is Map && value.isNotEmpty) {
      buffer.writeln('$indent$name:');
      _writeYaml(buffer, value, '$indent  ');
      continue;
    }
    if (value is List && value.isNotEmpty) {
      buffer.writeln('$indent$name:');
      for (final item in value) {
        buffer.writeln(
          '$indent  - ${item is Map || item is List ? jsonEncode(item) : _yamlScalar(item)}',
        );
      }
      continue;
    }
    buffer.writeln(
      '$indent$name: ${value is Map || value is List ? jsonEncode(value) : _yamlScalar(value)}',
    );
  }
}

String nodeToYaml(Map<String, dynamic> proxy) {
  final buffer = StringBuffer();
  _writeYaml(buffer, proxy, '');
  return buffer.toString();
}

void showOverlayHelp(String kind) => unawaited(
  globalState.showAdaptiveSheet(child: OverlayHelpDialog(kind: kind)),
);

class OverlayHelpDialog extends StatelessWidget {
  final String kind;

  const OverlayHelpDialog({super.key, required this.kind});

  (String, List<String>) _content() => switch (kind) {
    'tailscale' => (
      'Tailscale',
      [
        appLocalizations.overlayHelpTailscale1,
        appLocalizations.overlayHelpTailscale2,
        appLocalizations.overlayHelpTailscale3,
      ],
    ),
    'zerotier' => (
      'ZeroTier',
      [
        appLocalizations.overlayHelpZerotier1,
        appLocalizations.overlayHelpZerotier2,
        appLocalizations.overlayHelpZerotier3,
      ],
    ),
    _ => (
      'EasyTier',
      [
        appLocalizations.overlayHelpEasytier1,
        appLocalizations.overlayHelpEasytier2,
        appLocalizations.overlayHelpEasytier3,
      ],
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (label, steps) = _content();
    final scheme = context.colorScheme;
    final text = context.textTheme;
    return CommonDialog(
      title: appLocalizations.overlayHelpTitle(label),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.confirm),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, step) in steps.indexed)
            Padding(
              padding: EdgeInsets.only(
                bottom: index == steps.length - 1 ? 0 : 12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      '${index + 1}',
                      style: text.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(step, style: text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

void showEditNode(BuildContext context, [ProxyNode? node]) {
  final editKey = GlobalKey<EditNodeViewState>();
  final ready = ValueNotifier(node != null);
  showExtend(
    context,
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        actions: [
          if (node != null)
            IconButton(
              icon: const AppIcon(Icons.delete_outline),
              tooltip: appLocalizations.delete,
              onPressed: () => editKey.currentState?.handleDelete(),
            ),
          ValueListenableBuilder(
            valueListenable: ready,
            builder: (_, value, _) => IconButton(
              icon: const AppIcon(Icons.check),
              tooltip: appLocalizations.save,
              onPressed: value
                  ? () => editKey.currentState?.handleSave()
                  : null,
            ),
          ),
        ],
        body: EditNodeView(key: editKey, node: node, ready: ready),
        title: node == null ? appLocalizations.addNode : appLocalizations.node,
      );
    },
  );
}

Future<List<ProxyNode>?> showAddNodeSheet(BuildContext context) {
  return showSheet<List<ProxyNode>>(
    context: context,
    builder: (_, type) => AdaptiveSheetScaffold(
      type: type,
      title: appLocalizations.addNode,
      body: const AddNodeView(),
    ),
  );
}

class AddNodeView extends StatelessWidget {
  const AddNodeView({super.key});

  Future<List<ProxyNode>?> _parse(String text) async {
    final res = await globalState.appController.safeRun(
      () => globalState.appController.parseNodes(text),
      needLoading: true,
      silence: false,
      title: appLocalizations.addNode,
    );
    if (res == null) return null;
    if (res.invalid > 0) {
      globalState.showNotifier(appLocalizations.nodeImportSkipped(res.invalid));
    }
    return res.nodes;
  }

  Future<void> _import(BuildContext context, String text) async {
    final nodes = await _parse(text);
    if (nodes == null || !context.mounted) return;
    Navigator.of(context).pop(nodes);
  }

  Future<void> _handleClipboard(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (!context.mounted) return;
    if (text == null || text.isEmpty) {
      context.showSnackBar(
        appLocalizations.emptyTip(appLocalizations.clipboard),
      );
      return;
    }
    await _import(context, text);
  }

  Future<void> _handleScan(BuildContext context) async {
    final text = await BaseNavigator.push<String>(
      context,
      ScanPage(accept: (_) => true),
    );
    if (text == null || !context.mounted) return;
    await _import(context, text);
  }

  Future<void> _handleFile(BuildContext context) async {
    final file = await globalState.appController.safeRun(picker.pickerFile);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!context.mounted) return;
    await _import(context, utf8.decode(bytes, allowMalformed: true));
  }

  void _handleManual(
    BuildContext context, {
    String? title,
    String content = '',
    List<Language> languages = const [],
    bool allowSaveUnmodified = false,
    VoidCallback? onHelp,
  }) {
    BaseNavigator.push(
      context,
      EditorPage(
        title: title ?? appLocalizations.addNode,
        content: content,
        languages: languages,
        allowSaveUnmodified: allowSaveUnmodified,
        onHelp: onHelp,
        onSave: (editorContext, _, content) async {
          final nodes = await _parse(content);
          if (nodes == null) return;
          if (editorContext.mounted) Navigator.of(editorContext).pop();
          if (context.mounted) Navigator.of(context).pop(nodes);
        },
      ),
      maintainState: false,
    );
  }

  Future<void> _handleWarp(BuildContext context) async {
    final title = appLocalizations.registerWarp;
    final terms = appLocalizations.cloudflareTerms;
    final [before, after] = appLocalizations
        .registerWarpTip(terms)
        .split(terms);
    final tap = TapGestureRecognizer()
      ..onTap = () =>
          globalState.openUrl('https://www.cloudflare.com/application/terms/');
    final res = await globalState.showMessage(
      title: title,
      message: TextSpan(
        children: [
          TextSpan(text: before),
          TextSpan(
            text: terms,
            style: TextStyle(
              color: context.colorScheme.primary,
              decoration: TextDecoration.underline,
            ),
            recognizer: tap,
          ),
          TextSpan(text: after),
        ],
      ),
    );
    tap.dispose();
    if (res != true) return;
    final node = await globalState.appController.safeRun(
      globalState.appController.registerWarp,
      needLoading: true,
      silence: false,
      title: title,
    );
    if (node == null || !context.mounted) return;
    Navigator.of(context).pop([node]);
  }

  List<(IconData, String, String, String, String)> get _overlayTemplates {
    final hostname = 'bettbox-${Platform.operatingSystem}';
    return [
      (
        Icons.hub_outlined,
        'tailscale',
        'Tailscale',
        appLocalizations.tailscaleDesc,
        'name: Tailscale\n'
            'type: tailscale\n'
            '# ${appLocalizations.overlayCommentHostname}\n'
            'hostname: $hostname\n'
            '# ${appLocalizations.overlayCommentTailscaleAuthKey}\n'
            'auth-key: ""\n'
            '# ${appLocalizations.overlayCommentTailscaleAcceptRoutes}\n'
            'accept-routes: true\n'
            'udp: true\n',
      ),
      (
        Icons.lan_outlined,
        'zerotier',
        'ZeroTier',
        appLocalizations.zerotierDesc,
        'name: ZeroTier\n'
            'type: zerotier\n'
            '# ${appLocalizations.overlayCommentZerotierNetwork}\n'
            'network: ""\n'
            'udp: true\n',
      ),
      (
        Icons.device_hub,
        'easytier',
        'EasyTier',
        appLocalizations.easytierDesc,
        'name: EasyTier\n'
            'type: easytier\n'
            '# ${appLocalizations.overlayCommentHostname}\n'
            'hostname: $hostname\n'
            '# ${appLocalizations.overlayCommentEasytierNetwork}\n'
            'network-name: ""\n'
            'network-secret: ""\n'
            '# ${appLocalizations.overlayCommentEasytierDhcp}\n'
            'dhcp: true\n'
            '# ${appLocalizations.overlayCommentEasytierPeers}\n'
            'peers:\n'
            '  - tcp://public.easytier.top:11010\n'
            'udp: true\n',
      ),
    ];
  }

  Widget _buildDivider(BuildContext context) {
    final scheme = context.colorScheme;
    return Divider(
      height: 1,
      thickness: 1,
      color: scheme.outlineVariant.withValues(
        alpha: scheme.brightness == Brightness.light ? 0.6 : 0.45,
      ),
      indent: 16,
      endIndent: 16,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scannable = system.isAndroid && !globalState.isAndroidTV;
    final divider = _buildDivider(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        CommonCard(
          type: CommonCardType.filled,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListItem(
                leading: const AppIcon(Icons.content_paste),
                title: Text(appLocalizations.clipboard),
                subtitle: Text(appLocalizations.nodeClipboardDesc),
                onTap: () => _handleClipboard(context),
              ),
              if (scannable) ...[
                divider,
                ListItem(
                  leading: const AppIcon(Icons.qr_code_sharp),
                  title: Text(appLocalizations.qrcode),
                  subtitle: Text(appLocalizations.nodeQrcodeDesc),
                  onTap: () => _handleScan(context),
                ),
              ],
              divider,
              ListItem(
                leading: const AppIcon(Icons.upload_file_sharp),
                title: Text(appLocalizations.file),
                subtitle: Text(appLocalizations.nodeFileDesc),
                onTap: () => _handleFile(context),
              ),
              divider,
              ListItem(
                leading: const AppIcon(Icons.edit_outlined),
                title: Text(appLocalizations.manualInput),
                subtitle: Text(appLocalizations.nodeManualDesc),
                onTap: () => _handleManual(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CommonCard(
          type: CommonCardType.filled,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListItem(
                leading: const AppIcon(Icons.cloud_outlined),
                title: Text(appLocalizations.registerWarp),
                subtitle: Text(appLocalizations.registerWarpDesc),
                onTap: () => _handleWarp(context),
              ),
              if (AppIdentity.isStandard)
                for (final (icon, kind, title, desc, content)
                    in _overlayTemplates) ...[
                  divider,
                  ListItem(
                    leading: AppIcon(icon),
                    title: Text(title),
                    subtitle: Text(desc),
                    onTap: () => _handleManual(
                      context,
                      title: title,
                      content: content,
                      languages: const [Language.yaml],
                      allowSaveUnmodified: true,
                      onHelp: () => showOverlayHelp(kind),
                    ),
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class _NodeTag extends StatelessWidget {
  final String label;
  final bool tonal;

  const _NodeTag({required this.label, this.tonal = false});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tonal
            ? scheme.primary.withValues(alpha: 0.12)
            : scheme.onSurfaceVariant.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: context.textTheme.labelSmall?.copyWith(
          color: tonal ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

List<ProxyNode> filterNodes(List<ProxyNode> nodes, String query) {
  final keyword = query.toLowerCase();
  if (keyword.isEmpty) return nodes;
  return [
    for (final node in nodes)
      if (node.name.toLowerCase().contains(keyword)) node,
  ];
}

class NodeItem extends ConsumerWidget {
  final ProxyNode node;
  final bool? selected;
  final VoidCallback? onSelect;
  final VoidCallback? onLongPress;

  const NodeItem({
    super.key,
    required this.node,
    this.selected,
    this.onSelect,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (profileId, managed, bundle) = ref.watch(
      currentProfileProvider.select(
        (profile) =>
            (profile?.id, profile?.isManaged ?? true, profile?.bundle != null),
      ),
    );
    final scripted = !bundle && ref.watch(currentProfileScriptProvider) != null;
    final binding = node.bindingOf(
      profileId ?? '',
      managed: managed,
      scripted: scripted,
    );
    final front = node.isLanding ? binding?.front : null;
    final missing =
        front != null &&
        ref.watch(
          groupsProvider.select(
            (groups) =>
                groups.isNotEmpty &&
                !groups.any(
                  (item) =>
                      item.name == front ||
                      item.all.any((proxy) => proxy.name == front),
                ),
          ),
        );
    final scheme = context.colorScheme;
    final muted = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final detail = switch (front) {
      _ when !node.isSupported => appLocalizations.overlayUnsupported,
      final front? when missing => appLocalizations.frontMissing(front),
      final front? => '${appLocalizations.frontProxy}: $front',
      _ => null,
    };
    final selected = this.selected;
    return CommonCard(
      isSelected: selected,
      onPressed: selected == null
          ? () => showEditNode(context, node)
          : onSelect,
      onLongPress: selected == null ? onLongPress : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: EmojiText(
                          node.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleMedium,
                        ),
                      ),
                      if (front != null && !missing) ...[
                        const SizedBox(width: 8),
                        _NodeTag(
                          label: appLocalizations.landingNode,
                          tonal: true,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _NodeTag(label: node.typeLabel),
                      if (detail != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: EmojiText(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: missing || !node.isSupported
                                ? muted?.copyWith(color: scheme.error)
                                : muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (selected != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ExcludeSemantics(
                  child: Checkbox(
                    value: selected,
                    onChanged: (_) => onSelect?.call(),
                  ),
                ),
              )
            else
              Switch(
                value: node.enable && node.isSupported,
                onChanged: node.isSupported
                    ? (value) {
                        ref
                            .read(nodesProvider.notifier)
                            .setNode(node.copyWith(enable: value));
                      }
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

class NodesBody extends ConsumerStatefulWidget {
  final String query;
  final Set<String>? selected;
  final ValueChanged<String>? onSelect;
  final ValueChanged<String>? onLongPress;

  const NodesBody({
    super.key,
    this.query = '',
    this.selected,
    this.onSelect,
    this.onLongPress,
  });

  @override
  ConsumerState<NodesBody> createState() => _NodesBodyState();
}

class _NodesBodyState extends ConsumerState<NodesBody> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nodes = ref.watch(nodesProvider);
    final isMobileView = ref.watch(isMobileViewProvider);
    if (nodes.isEmpty) {
      return NullStatus(
        label: appLocalizations.nullNodeDesc,
        icon: Icons.device_hub,
      );
    }
    final visible = filterNodes(nodes, widget.query);
    final selected = widget.selected;
    if (visible.isEmpty) {
      return NullStatus(label: appLocalizations.noData, icon: Icons.search);
    }
    return ScrollEdgeRise(
      builder: (context, rise) => CommonScrollBar(
        controller: _controller,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: ListView.separated(
                controller: _controller,
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16 + rise,
                  bottom:
                      88 +
                      (isMobileView
                          ? getFloatingBottomBarReserveHeight(context)
                          : 0),
                ),
                itemCount: visible.length,
                itemBuilder: (_, index) {
                  final node = visible[index];
                  return NodeItem(
                    key: ValueKey(node.id),
                    node: node,
                    selected: selected?.contains(node.id),
                    onSelect: () => widget.onSelect?.call(node.id),
                    onLongPress: () => widget.onLongPress?.call(node.id),
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(height: 14),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
