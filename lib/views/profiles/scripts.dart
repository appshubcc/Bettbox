import 'dart:async';
import 'dart:convert';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/editor.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/profiles/managed_options.dart';
import 'package:bett_box/views/profiles/script_options.dart';
import 'package:bett_box/widgets/card.dart';
import 'package:bett_box/widgets/dialog.dart';
import 'package:bett_box/widgets/input.dart';
import 'package:bett_box/widgets/list.dart';
import 'package:bett_box/widgets/null_status.dart';
import 'package:bett_box/widgets/popup.dart';
import 'package:bett_box/widgets/scaffold.dart';
import 'package:bett_box/widgets/scroll.dart';
import 'package:bett_box/widgets/sheet.dart';
import 'package:bett_box/widgets/text.dart';
import 'package:bett_box/widgets/wallpaper.dart';
import 'package:code_forge/code_forge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScriptsView extends ConsumerStatefulWidget with WallpaperProfilesTarget {
  const ScriptsView({super.key});

  @override
  ConsumerState<ScriptsView> createState() => _ScriptsViewState();
}

class _ScriptsViewState extends ConsumerState<ScriptsView> {
  Future<void> _handleDelScript(String label) async {
    final res = await globalState.showMessage(
      message: TextSpan(
        text: appLocalizations.deleteTip(appLocalizations.script),
      ),
      confirmText: appLocalizations.delete,
    );
    if (res != true) {
      return;
    }
    await globalState.appController.safeRun(
      () => globalState.appController.deleteScript(label),
      needLoading: true,
      silence: false,
    );
  }

  Future<void> _handleSyncScript(String id) async {
    await globalState.appController.safeRun(silence: false, () async {
      await ref.read(scriptStateProvider.notifier).syncScript(id);
      globalState.showNotifier(appLocalizations.success);
    });
  }

  Future<void> _handleCustomOptions(Script script) async {
    await showScriptCustomOptions(context, script: script);
  }

  Future<void> _handleExportFile(Script script) async {
    final res = await globalState.appController.safeRun<bool>(
      () async {
        final rawName = script.label.trim();
        final fileName = rawName.endsWith('.js') ? rawName : '$rawName.js';
        final value = await picker.saveFile(
          fileName,
          utf8.encode(await script.readContent()),
          allowedExtensions: ['js'],
        );
        if (value == null) return false;
        return true;
      },
      needLoading: true,
      title: appLocalizations.tip,
    );
    if (res == true && mounted) {
      unawaited(context.showNotifier(appLocalizations.exportSuccess));
    }
  }

  void _handleShowScriptSettings() {
    showSheet(
      context: context,
      builder: (_, type) {
        return _ScriptSettingsSheet(type: type);
      },
    );
  }

  Widget _buildScriptTag({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: context.colorScheme.primary.opacity12,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, size: 12, color: context.colorScheme.primary),
          const SizedBox(width: 3),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: context.colorScheme.primary,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _handleManagedEditorSave(
    BuildContext editorContext,
    String content,
  ) async {
    final props = ref.read(managedSettingProvider);
    final res = await globalState.appController
        .safeRun<({String? syncedVersion})>(
          () async {
            final candidate = await ManagedScript.script(props, raw: content);
            await globalState.validateScript(candidate, managed: true);
            return (syncedVersion: await ManagedScript.save(content));
          },
          needLoading: true,
          silence: false,
        );
    if (res == null || !mounted) return false;
    globalState.appController.updateManagedSetting(
      (state) => state.copyWith(syncedVersion: res.syncedVersion),
    );
    if (editorContext.mounted) {
      Navigator.of(editorContext).pop();
    }
    return true;
  }

  Future<void> _handleEditManaged() async {
    final props = ref.read(managedSettingProvider);
    final data = await globalState.appController
        .safeRun<({String raw, String bundled})>(
          () async {
            final (raw, bundled) = await (
              ManagedScript.read(props),
              ManagedScript.readBundled(),
            ).wait;
            return (raw: raw, bundled: bundled);
          },
          needLoading: true,
          title: appLocalizations.tip,
        );
    if (data == null || !mounted) return;
    var savedContent = CodeForgeController.normalizeLineBreaks(data.raw);
    final bundledContent = CodeForgeController.normalizeLineBreaks(
      data.bundled,
    );
    unawaited(
      BaseNavigator.push(
        context,
        EditorPage(
          title: appLocalizations.managedMode,
          content: savedContent,
          defaultContent: bundledContent,
          languages: const [Language.javaScript],
          onReset: (_) async {
            final res = await globalState.showMessage(
              title: appLocalizations.restoreBundled,
              message: TextSpan(text: appLocalizations.resetTip),
            );
            if (res != true || !mounted) return false;
            final restored = await globalState.appController.safeRun<bool>(
              () async {
                await ManagedScript.restore();
                return true;
              },
              silence: false,
            );
            if (restored != true || !mounted) return false;
            savedContent = bundledContent;
            if (ref.read(managedSettingProvider).syncedVersion != null) {
              globalState.appController.updateManagedSetting(
                (state) => state.copyWith(syncedVersion: null),
              );
            }
            globalState.showNotifier(appLocalizations.success);
            return true;
          },
          onSave: (editorContext, _, content) {
            _handleManagedEditorSave(editorContext, content);
          },
          onPop: (editorContext, _, content) async {
            if (content == savedContent) {
              return true;
            }
            final res = await globalState.showMessage(
              message: TextSpan(text: appLocalizations.saveChanges),
            );
            if (res == true && editorContext.mounted) {
              await _handleManagedEditorSave(editorContext, content);
            } else {
              return true;
            }
            return false;
          },
        ),
        maintainState: false,
      ),
    );
  }

  Widget _buildManagedCard({required bool inUse}) {
    return CommonCard(
      key: const ValueKey(managedScriptId),
      elevated: false,
      radius: 16,
      type: CommonCardType.filled,
      onPressed: () => showManagedOptions(context),
      onLongPress: _handleEditManaged,
      child: Container(
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              height: 40,
              child: AppIcon(
                Icons.auto_awesome_outlined,
                size: 28,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appLocalizations.managedMode,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (inUse)
                          _buildScriptTag(
                            icon: Icons.check_circle_outline,
                            label: appLocalizations.inUse,
                          ),
                        _buildScriptTag(
                          icon: Icons.inventory_2_outlined,
                          label: appLocalizations.builtIn,
                        ),
                        _buildScriptTag(
                          icon: Icons.tune,
                          label: appLocalizations.custom,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: AppIcon(
                Icons.chevron_right,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Consumer(
      builder: (_, ref, _) {
        final scripts = ref.watch(
          scriptStateProvider.select((state) => state.scripts),
        );
        final managedInUse = ref.watch(
          currentProfileProvider.select(
            (profile) => profile?.isManaged ?? false,
          ),
        );
        final inUseId = ref.watch(
          currentProfileScriptProvider.select((script) => script?.id),
        );
        return ScrollEdgeRise(
          builder: (_, rise) => CommonScrollBar(
            controller: null,
            child: ListView.separated(
              padding: const EdgeInsets.all(16)
                  .copyWith(top: 16 + rise, bottom: 16 + 64),
              itemCount: scripts.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildManagedCard(inUse: managedInUse);
                }
                final script = scripts[index - 1];
                final inUse = script.id == inUseId;
                final hasRemote = script.url?.isNotEmpty ?? false;
                final hasCustom = script.compatible;
                final hasTags = inUse || hasRemote || hasCustom;
                return CommonCard(
                  key: ValueKey(script.id),
                  elevated: false,
                  radius: 16,
                  type: CommonCardType.filled,
                  child: Container(
                    constraints: BoxConstraints(minHeight: hasTags ? 68 : 60),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 36,
                          height: 40,
                          child: AppIcon(
                            Icons.terminal_outlined,
                            size: 28,
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EmojiText(
                                script.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleMedium,
                              ),
                              if (hasTags)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      if (inUse)
                                        _buildScriptTag(
                                          icon: Icons.check_circle_outline,
                                          label: appLocalizations.inUse,
                                        ),
                                      if (hasRemote)
                                        _buildScriptTag(
                                          icon: Icons.sync,
                                          label: appLocalizations.remote,
                                        ),
                                      if (hasCustom)
                                        _buildScriptTag(
                                          icon: Icons.tune,
                                          label: appLocalizations.custom,
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        CommonPopupBox(
                          targetBuilder: (open) {
                            return IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              onPressed: () {
                                open();
                              },
                              tooltip: appLocalizations.more,
                              color: context.colorScheme.onSurfaceVariant,
                              icon: const AppIcon(Icons.more_vert, size: 20),
                            );
                          },
                          popup: CommonPopupMenu(
                            items: [
                              PopupMenuItemData(
                                icon: Icons.edit,
                                label: appLocalizations.edit,
                                onPressed: () {
                                  _handleToEditor(script: script);
                                },
                              ),
                              if (script.compatible)
                                PopupMenuItemData(
                                  icon: Icons.tune,
                                  label: appLocalizations.custom,
                                  onPressed: () {
                                    _handleCustomOptions(script);
                                  },
                                ),
                              if (script.url?.isNotEmpty ?? false)
                                PopupMenuItemData(
                                  icon: Icons.sync,
                                  label: appLocalizations.sync,
                                  onPressed: () {
                                    _handleSyncScript(script.id);
                                  },
                                ),
                              PopupMenuItemData(
                                icon: Icons.file_copy_outlined,
                                label: appLocalizations.exportFile,
                                onPressed: () {
                                  _handleExportFile(script);
                                },
                              ),
                              PopupMenuItemData(
                                icon: Icons.delete,
                                label: appLocalizations.delete,
                                onPressed: () {
                                  _handleDelScript(script.label);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleEditorSave(
    BuildContext _,
    String title,
    String content, {
    Script? script,
    String? url,
  }) async {
    var finalLabel = title.trim();
    if (finalLabel.isEmpty) {
      finalLabel = ref
          .read(scriptStateProvider.notifier)
          .getAvailableLabel(appLocalizations.unnamed);
    }
    final draft =
        script?.copyWith(label: finalLabel, url: url) ??
        Script.create(label: finalLabel, url: url);
    if (draft.label != script?.label) {
      final isExits = ref
          .read(scriptStateProvider.notifier)
          .isExits(draft.label);
      if (isExits) {
        unawaited(
          globalState.showMessage(
            message: TextSpan(
              text: appLocalizations.existsTip(appLocalizations.name),
            ),
            cancelable: false,
          ),
        );
        return;
      }
    }
    final newScript = await globalState.appController.safeRun(
      needLoading: true,
      silence: false,
      () async {
        await globalState.validateScript(
          draft.copyWith(
            content: content,
            digest: content.toMd5(),
            volatile: volatileScriptPattern.hasMatch(content),
          ),
          managed: false,
        );
        return draft.writeContent(content);
      },
    );
    if (newScript == null || !mounted) return;
    ref.read(scriptStateProvider.notifier).setScript(newScript);
    Navigator.of(context).pop();
  }

  Future<bool> _handleEditorPop(
    BuildContext _,
    String title,
    String content,
    String raw, {
    Script? script,
  }) async {
    if (content == raw) {
      return true;
    }
    final res = await globalState.showMessage(
      message: TextSpan(text: appLocalizations.saveChanges),
    );
    if (res == true && mounted) {
      unawaited(
        _handleEditorSave(
          context,
          title,
          content,
          script: script,
          url: script?.url,
        ),
      );
    } else {
      return true;
    }
    return false;
  }

  Future<void> _handleToEditor({
    Script? script,
    String? initialContent,
    String? url,
    bool delayedFocus = false,
  }) async {
    final title = script?.label ?? '';
    final raw = initialContent ?? await script?.readContent() ?? scriptTemplate;
    if (!mounted) return;
    String? importedUrl = url ?? script?.url;
    unawaited(
      BaseNavigator.push(
        context,
        EditorPage(
          titleEditable: true,
          title: title,
          supportRemoteDownload: true,
          delayedFocus: delayedFocus,
          onUrlImport: (downloadedUrl) {
            importedUrl = downloadedUrl;
          },
          onSave: (context, title, content) {
            final scriptToSave = script != null
                ? script.copyWith(url: importedUrl)
                : null;
            _handleEditorSave(
              context,
              title,
              content,
              script: scriptToSave,
              url: importedUrl,
            );
          },
          onPop: (context, title, content) {
            return _handleEditorPop(
              context,
              title,
              content,
              raw,
              script: script,
            );
          },
          languages: const [Language.javaScript],
          content: raw,
        ),
      ),
    );
  }

  Future<void> _handleImport() async {
    final option = await globalState.showAdaptiveSheet<ImportOption>(
      child: const _ScriptImportOptionsDialog(),
    );
    if (option == null) {
      return;
    }

    switch (option) {
      case ImportOption.code:
        unawaited(_handleToEditor(delayedFocus: true));
      case ImportOption.url:
        await _handleUrlImport();
      case ImportOption.file:
        await _handleFileImport();
    }
  }

  Future<void> _handleUrlImport() async {
    final url = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.importUrl,
        value: '',
        labelText: appLocalizations.url,
        delayedFocus: true,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.value);
          }
          if (!value.isUrl) {
            return appLocalizations.urlTip(appLocalizations.value);
          }
          return null;
        },
      ),
    );
    if (url == null || url.isEmpty) {
      return;
    }

    try {
      final res = await request.getTextResponseForUrl(url);
      if (mounted) {
        unawaited(
          _handleToEditor(initialContent: res.data as String?, url: url),
        );
      }
    } catch (e) {
      unawaited(
        globalState.showMessage(
          message: TextSpan(text: '${appLocalizations.importFailed}: $e'),
          cancelable: false,
        ),
      );
    }
  }

  Future<void> _handleFileImport() async {
    final file = await picker.pickerFile();
    if (file == null) {
      return;
    }
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      return;
    }
    final content = utf8.decode(bytes);
    if (mounted) {
      unawaited(_handleToEditor(initialContent: content));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      floatingActionButton: WallpaperFab(
        child: FloatingActionButton(
          onPressed: () {
            _handleImport();
          },
          child: AppIcon(Icons.add),
        ),
      ),
      actions: [
        IconButton(
          onPressed: _handleShowScriptSettings,
          tooltip: appLocalizations.settings,
          icon: AppIcon(Icons.settings),
        ),
      ],
      body: _buildContent(),
      title: appLocalizations.script,
    );
  }
}

const _noScript = '.none';

class _ScriptSettingsSheet extends ConsumerWidget {
  final SheetType type;

  const _ScriptSettingsSheet({required this.type});

  String _valueOf(Profile profile, ScriptProps props) {
    if (profile.isManaged) return managedScriptId;
    return props.findScript(profile.scriptId)?.id ?? _noScript;
  }

  String _labelOf(String value, ScriptProps props) => switch (value) {
    _noScript => appLocalizations.none,
    managedScriptId => appLocalizations.managedMode,
    _ => props.findScript(value)?.label ?? value,
  };

  void _handleChanged(WidgetRef ref, Profile profile, String? value) {
    if (value == null) return;
    if (profile.bundle != null) {
      final appController = globalState.appController;
      unawaited(
        appController.safeRun(
          () => appController.updateBundleScript(
            profile.id,
            value == managedScriptId ? null : value,
          ),
          silence: false,
        ),
      );
      return;
    }
    ref
        .read(profilesProvider.notifier)
        .updateProfile(
          profile.id,
          (p) => p.copyWith(
            managed: value == managedScriptId,
            scriptId: value == managedScriptId || value == _noScript
                ? null
                : value,
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
    final props = ref.watch(scriptStateProvider);
    final bundleOptions = [
      managedScriptId,
      for (final script in props.scripts) script.id,
    ];
    final options = [...bundleOptions, _noScript];
    return AdaptiveSheetScaffold(
      type: type,
      body: profiles.isEmpty
          ? NullStatus(label: appLocalizations.nullProfileDesc)
          : ScrollEdgeRise(
              builder: (_, rise) => ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  12,
                  16 + rise,
                  12,
                  16 + MediaQuery.paddingOf(context).bottom,
                ),
                itemCount: profiles.length,
                itemBuilder: (_, index) {
                  final profile = profiles[index];
                  final label = profile.label ?? profile.id;
                  final value = _valueOf(profile, props);
                  final subtitle = Text(
                    _labelOf(value, props),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: CommonCard(
                      elevated: false,
                      type: CommonCardType.filled,
                      child: ListItem<String>.options(
                        title: EmojiText(label),
                        subtitle: subtitle,
                        trailing: const AppIcon(Icons.expand_more),
                        delegate: OptionsDelegate(
                          title: label,
                          options: profile.bundle != null
                              ? bundleOptions
                              : profile.isLocalNodes
                              ? options.sublist(1)
                              : options,
                          value: value,
                          textBuilder: (value) => _labelOf(value, props),
                          onChanged: (value) =>
                              _handleChanged(ref, profile, value),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
      title: appLocalizations.useGlobalScriptOverride,
    );
  }
}

class _ScriptImportOptionsDialog extends StatelessWidget {
  const _ScriptImportOptionsDialog();

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.import,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Wrap(
        children: [
          ListItem(
            onTap: () {
              Navigator.of(context).pop(ImportOption.code);
            },
            leading: const AppIcon(Icons.code),
            title: Text(appLocalizations.importFromCode),
          ),
          ListItem(
            onTap: () {
              Navigator.of(context).pop(ImportOption.url);
            },
            leading: const AppIcon(Icons.link),
            title: Text(appLocalizations.importUrl),
          ),
          ListItem(
            onTap: () {
              Navigator.of(context).pop(ImportOption.file);
            },
            leading: const AppIcon(Icons.file_open),
            title: Text(appLocalizations.importFile),
          ),
        ],
      ),
    );
  }
}
