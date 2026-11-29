import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/editor.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/profiles/managed_options.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EditProfileView extends ConsumerStatefulWidget {
  final Profile profile;
  final BuildContext context;
  final bool isNew;

  const EditProfileView({
    super.key,
    required this.context,
    required this.profile,
    this.isNew = false,
  });

  @override
  ConsumerState<EditProfileView> createState() => EditProfileViewState();
}

class EditProfileMenu extends StatelessWidget {
  final GlobalKey<EditProfileViewState> editKey;

  const EditProfileMenu({super.key, required this.editKey});

  @override
  Widget build(BuildContext context) {
    return CommonPopupBox(
      targetBuilder: (open) => IconButton(
        onPressed: () => open(offset: const Offset(0, 20)),
        tooltip: appLocalizations.more,
        icon: const AppIcon(Icons.more_vert),
      ),
      popup: Builder(
        builder: (_) => CommonPopupMenu(
          items: editKey.currentState?._menuItems ?? const [],
        ),
      ),
    );
  }
}

class EditProfileViewState extends ConsumerState<EditProfileView> {
  late TextEditingController labelController;
  late TextEditingController urlController;
  late TextEditingController autoUpdateDurationController;
  late bool autoUpdate;
  late bool sendDeviceHeaders;
  late bool managed = widget.profile.managed;
  late bool skipCertVerify = widget.profile.skipCertVerify;
  late String? userAgent = widget.profile.userAgent;
  late TextEditingController ageSecretKeyController;
  FocusNode? urlFocusNode;
  bool _obscureAgeSecretKey = true;
  bool _isSaving = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final fileInfoNotifier = ValueNotifier<FileInfo?>(null);
  Uint8List? fileData;

  Profile get profile => widget.profile;

  @override
  void initState() {
    super.initState();
    labelController = TextEditingController(text: widget.profile.label);
    urlController = TextEditingController(text: widget.profile.url);
    autoUpdate = widget.isNew ? false : widget.profile.autoUpdate;
    sendDeviceHeaders = widget.profile.sendDeviceHeaders;
    autoUpdateDurationController = TextEditingController(
      text: widget.profile.autoUpdateDuration.inMinutes.toString(),
    );
    ageSecretKeyController = TextEditingController(
      text: widget.profile.ageSecretKey,
    );
    if (widget.isNew) {
      final focusNode = urlFocusNode = FocusNode();
      unawaited(focusNode.requestFocusWhenIdle());
    }
    appPath.getProfilePath(widget.profile.id).then((path) async {
      final fileInfo = await _getFileInfo(path);
      if (!mounted) return;
      fileInfoNotifier.value = fileInfo;
    });
  }

  @override
  void dispose() {
    labelController.dispose();
    urlController.dispose();
    autoUpdateDurationController.dispose();
    ageSecretKeyController.dispose();
    urlFocusNode?.dispose();
    fileInfoNotifier.dispose();
    super.dispose();
  }

  bool _isRussian(BuildContext context) {
    final localeSetting = ref.read(appSettingProvider).locale;
    return isRussianAppLocale(
      localeSetting,
      fallbackLocale: Localizations.maybeLocaleOf(context),
    );
  }

  Future<void> _handleConfirm() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
    });
    try {
      final appController = globalState.appController;
      final isRussian = _isRussian(context);
      final baseProfile = widget.isNew
          ? this.profile
          : ref.read(profilesProvider).getProfile(this.profile.id) ??
                this.profile;
      Profile profile = baseProfile.copyWith(
        url: urlController.text,
        label: labelController.text.trim().isEmpty
            ? null
            : labelController.text.trim(),
        ageSecretKey: ageSecretKeyController.text.trim().isEmpty
            ? null
            : ageSecretKeyController.text.trim(),
        autoUpdate: autoUpdate,
        sendDeviceHeaders: sendDeviceHeaders,
        managed: managed,
        skipCertVerify: skipCertVerify,
        userAgent: userAgent,
        autoUpdateDuration: Duration(
          minutes: int.parse(autoUpdateDurationController.text),
        ),
      );
      if (widget.isNew) {
        final ref = appController.ref;
        ref.read(loadingProvider.notifier).value = true;
        try {
          final updatedProfile = await profile.update(isRussian: isRussian);
          await appController.addProfile(updatedProfile);
        } on Object catch (e) {
          if (mounted) {
            await globalState.showMessage(
              title: appLocalizations.tip,
              message: TextSpan(text: e.formatError),
              cancelable: false,
            );
          }
          return;
        } finally {
          ref.read(loadingProvider.notifier).value = false;
        }
      } else {
        final hasUpdate =
            baseProfile.url != profile.url ||
            baseProfile.sendDeviceHeaders != profile.sendDeviceHeaders;
        if (fileData != null) {
          if (profile.type == ProfileType.url && autoUpdate) {
            final res = await globalState.showMessage(
              title: appLocalizations.tip,
              message: TextSpan(text: appLocalizations.profileHasUpdate),
            );
            if (res == true) {
              profile = profile.copyWith(autoUpdate: false);
            }
          }
          try {
            final updatedProfile = await profile.saveFile(fileData!);
            appController.setProfileAndAutoApply(updatedProfile);
          } catch (e) {
            if (mounted) {
              await globalState.showMessage(
                title: appLocalizations.tip,
                message: TextSpan(text: e.toString()),
                cancelable: false,
              );
            }
            return;
          }
        } else if (!hasUpdate) {
          appController.setProfileAndAutoApply(profile);
        } else {
          try {
            await Future.delayed(commonDuration);
            await appController.updateProfile(profile);
          } on Object catch (e) {
            await globalState.showMessage(
              title: appLocalizations.tip,
              message: TextSpan(
                text: '${profile.label ?? profile.id}: ${e.formatError}',
              ),
              cancelable: false,
            );
          }
        }
      }
      if (mounted) {
        Navigator.of(context).pop();
        if (widget.isNew && widget.context.mounted) {
          Navigator.of(widget.context).pop();
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _setAutoUpdate(bool value) {
    if (autoUpdate == value) return;
    setState(() {
      autoUpdate = value;
    });
  }

  void _setSendDeviceHeaders(bool value) {
    if (sendDeviceHeaders == value) return;
    setState(() {
      sendDeviceHeaders = value;
    });
  }

  Future<FileInfo?> _getFileInfo(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      return null;
    }
    final lastModified = await file.lastModified();
    final size = await file.length();
    return FileInfo(size: size, lastModified: lastModified);
  }

  Future<void> _handleSaveEdit(BuildContext context, String data) async {
    final message = await globalState.appController.safeRun<String>(() async {
      final originalMessage = await clashCore.validateConfig(
        data,
        ageSecretKey: ageSecretKeyController.text.trim(),
      );
      if (originalMessage.isEmpty) return '';
      final patched = utils.patchValidateConfig(data);
      if (patched == data) return originalMessage;
      final patchedMessage = await clashCore.validateConfig(
        patched,
        ageSecretKey: ageSecretKeyController.text.trim(),
      );
      return patchedMessage.isEmpty ? '' : originalMessage;
    }, silence: false);
    if (message?.isNotEmpty == true) {
      unawaited(
        globalState.showMessage(
          title: appLocalizations.tip,
          message: TextSpan(text: message),
          cancelable: false,
        ),
      );
      return;
    }
    if (context.mounted) {
      Navigator.of(context).pop(utils.patchValidateConfig(data));
    }
  }

  Future<void> _editProfileFile() async {
    final currentBytes = fileData;
    final String? memoryContent;
    final String? diskPath;
    if (currentBytes != null) {
      final decoded = await globalState.appController.safeRun(
        () => utf8.decode(currentBytes),
      );
      if (decoded == null) return;
      memoryContent = decoded;
      diskPath = null;
    } else {
      final profilePath = await appPath.getProfilePath(widget.profile.id);
      if (!await File(profilePath).exists()) return;
      memoryContent = null;
      diskPath = profilePath;
    }
    if (!mounted) return;
    final title = widget.profile.label ?? widget.profile.id;
    final editorPage = EditorPage(
      title: title,
      content: memoryContent ?? '',
      contentPath: diskPath,
      onSave: (context, _, content) {
        _handleSaveEdit(context, content);
      },
      onPop: (context, _, content) async {
        final res = await globalState.showMessage(
          title: title,
          message: TextSpan(text: appLocalizations.hasCacheChange),
        );
        if (res == true && context.mounted) {
          unawaited(_handleSaveEdit(context, content));
        } else {
          return true;
        }
        return false;
      },
    );
    final data = await BaseNavigator.push<String>(context, editorPage);
    if (data == null) {
      return;
    }
    fileData = Uint8List.fromList(utf8.encode(data));
    if (!mounted) return;
    fileInfoNotifier.value = fileInfoNotifier.value?.copyWith(
      size: fileData?.length ?? 0,
      lastModified: DateTime.now(),
    );
  }

  Future<void> _uploadProfileFile() async {
    final platformFile = await globalState.appController.safeRun(
      picker.pickerFile,
    );
    if (platformFile == null) return;
    final bytes = await platformFile.readAsBytes();
    if (bytes.isEmpty) return;
    fileData = bytes;
    if (!mounted) return;
    fileInfoNotifier.value = fileInfoNotifier.value?.copyWith(
      size: fileData?.length ?? 0,
      lastModified: DateTime.now(),
    );
  }

  Future<void> _exportProfileFile() async {
    final res = await globalState.appController.safeRun<bool>(
      () async {
        final bytes = fileData ?? await (await profile.getFile()).readAsBytes();
        final rawName = (profile.label ?? profile.id).trim();
        final fileName = (rawName.endsWith('.yaml') || rawName.endsWith('.yml'))
            ? rawName
            : '$rawName.yaml';
        final value = await picker.saveFile(
          fileName,
          bytes,
          allowedExtensions: ['yaml', 'yml'],
        );
        return value != null;
      },
      needLoading: true,
      title: appLocalizations.tip,
    );
    if (res != true || !mounted) return;
    unawaited(context.showNotifier(appLocalizations.exportSuccess));
  }

  Future<void> _handleBack() async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.fileIsUpdate),
    );
    if (res == true) {
      unawaited(_handleConfirm());
    } else {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  void showAgeKeyGenerator() {
    globalState.showCommonDialog(child: const _AgeKeyGeneratorDialog());
  }

  Future<void> _pickUserAgent() async {
    final result = await pickUserAgent(current: userAgent);
    if (result == null) return;
    userAgent = result.value;
  }

  List<PopupMenuItemData> get _menuItems {
    final isUrl = widget.isNew || profile.type == ProfileType.url;
    return [
      if (isUrl)
        PopupMenuItemData(
          icon: skipCertVerify
              ? Icons.check_circle_rounded
              : Icons.circle_outlined,
          label: appLocalizations.skipCertVerify,
          onPressed: () => skipCertVerify = !skipCertVerify,
        ),
      PopupMenuItemData(
        icon: Icons.security,
        label: appLocalizations.ageKeyGenerateTitle,
        onPressed: showAgeKeyGenerator,
      ),
      if (isUrl)
        PopupMenuItemData(
          icon: Icons.computer_outlined,
          label: appLocalizations.useCustomUa,
          onPressed: _pickUserAgent,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final localeSetting = ref.watch(
      appSettingProvider.select((state) => state.locale),
    );
    final isRussian = isRussianAppLocale(
      localeSetting,
      fallbackLocale: Localizations.maybeLocaleOf(context),
    );
    final items = [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TvTextField(
          builder: (tv) => TextFormField(
            focusNode: tv.focusNode,
            readOnly: tv.readOnly,
            showCursor: tv.showCursor,
            textInputAction: TextInputAction.next,
            controller: labelController,
            decoration: InputDecoration(labelText: appLocalizations.name),
            validator: (String? value) {
              if (!widget.isNew && (value == null || value.isEmpty)) {
                return appLocalizations.profileNameNullValidationDesc;
              }
              return null;
            },
          ),
        ),
      ),
      if (widget.profile.type == ProfileType.url || widget.isNew) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TvTextField(
            focusNode: urlFocusNode,
            builder: (tv) => TextFormField(
              focusNode: tv.focusNode,
              readOnly: tv.readOnly,
              showCursor: tv.showCursor,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.url,
              controller: urlController,
              maxLines: 5,
              minLines: 1,
              decoration: InputDecoration(labelText: appLocalizations.url),
              onEditingComplete: widget.isNew
                  ? () => FocusManager.instance.primaryFocus?.unfocus()
                  : null,
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return appLocalizations.profileUrlNullValidationDesc;
                }
                if (!value.isUrl) {
                  return appLocalizations.profileUrlInvalidValidationDesc;
                }
                return null;
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TvTextField(
            builder: (tv) => TextFormField(
              focusNode: tv.focusNode,
              readOnly: tv.readOnly,
              showCursor: tv.showCursor,
              textInputAction: TextInputAction.next,
              controller: ageSecretKeyController,
              obscureText: _obscureAgeSecretKey,
              maxLines: 1,
              minLines: 1,
              decoration: InputDecoration(
                labelText: appLocalizations.ageSecretKeyOptional,
                hintText: 'AGE-SECRET-KEY-...',
                suffixIcon: IconButton(
                  icon: AppIcon(
                    _obscureAgeSecretKey
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureAgeSecretKey = !_obscureAgeSecretKey;
                    });
                  },
                ),
              ),
              validator: (String? value) {
                if (value != null && value.isNotEmpty) {
                  if (!value.startsWith('AGE-SECRET-KEY-')) {
                    return appLocalizations.ageSecretKeyInvalidValidationDesc;
                  }
                }
                return null;
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: CommonCard(
            type: CommonCardType.filled,
            radius: 16,
            child: ListItem.switchItem(
              title: Text(appLocalizations.autoUpdate),
              delegate: SwitchDelegate<bool>(
                value: autoUpdate,
                onChanged: _setAutoUpdate,
              ),
            ),
          ),
        ),
        if (autoUpdate)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TvTextField(
              builder: (tv) => TextFormField(
                focusNode: tv.focusNode,
                readOnly: tv.readOnly,
                showCursor: tv.showCursor,
                textInputAction: TextInputAction.next,
                controller: autoUpdateDurationController,
                decoration: InputDecoration(
                  labelText: appLocalizations.autoUpdateInterval,
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return appLocalizations
                        .profileAutoUpdateIntervalNullValidationDesc;
                  }
                  try {
                    int.parse(value);
                  } catch (_) {
                    return appLocalizations
                        .profileAutoUpdateIntervalInvalidValidationDesc;
                  }
                  return null;
                },
              ),
            ),
          ),
        if (isRussian)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CommonCard(
              type: CommonCardType.filled,
              radius: 16,
              child: ListItem.switchItem(
                title: Text(appLocalizations.sendDeviceHeaders),
                delegate: SwitchDelegate<bool>(
                  value: sendDeviceHeaders,
                  onChanged: _setSendDeviceHeaders,
                ),
              ),
            ),
          ),
      ],
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: CommonCard(
          type: CommonCardType.filled,
          radius: 16,
          child: ListItem.switchItem(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(appLocalizations.managedMode)),
                const SizedBox(width: 2),
                IconButton(
                  onPressed: () => showManagedOptions(context),
                  tooltip: appLocalizations.managedOptions,
                  iconSize: 18,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 30,
                    height: 30,
                  ),
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const AppIcon(Icons.settings_outlined),
                ),
              ],
            ),
            subtitle: Text(appLocalizations.managedModeDesc),
            delegate: SwitchDelegate<bool>(
              value: managed,
              onChanged: (value) => setState(() => managed = value),
            ),
          ),
        ),
      ),
      if (!widget.isNew)
        ValueListenableBuilder<FileInfo?>(
          valueListenable: fileInfoNotifier,
          builder: (_, fileInfo, _) {
            return FadeThroughBox(
              child: fileInfo == null
                  ? Container()
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: CommonCard(
                        type: CommonCardType.filled,
                        radius: 16,
                        child: ListItem(
                          title: Text(appLocalizations.profile),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(fileInfo.desc),
                              const SizedBox(height: 8),
                              Wrap(
                                runSpacing: 6,
                                spacing: 12,
                                children: [
                                  CommonChip(
                                    avatar: const AppIcon(Icons.edit),
                                    label: appLocalizations.edit,
                                    onPressed: _editProfileFile,
                                  ),
                                  CommonChip(
                                    avatar: const AppIcon(Icons.upload),
                                    label: appLocalizations.upload,
                                    onPressed: _uploadProfileFile,
                                  ),
                                  CommonChip(
                                    avatar: const AppIcon(Icons.download),
                                    label: appLocalizations.exportFile,
                                    onPressed: _exportProfileFile,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            );
          },
        ),
    ];
    return CommonPopScope(
      onPop: () {
        if (dismissTvInputFocus()) {
          return false;
        }
        if (fileData == null) {
          return true;
        }
        _handleBack();
        return false;
      },
      child: FloatLayout(
        floatingWidget: FloatWrapper(
          child: FloatingActionButton.extended(
            heroTag: null,
            onPressed: _handleConfirm,
            label: Text(appLocalizations.save),
            icon: const AppIcon(Icons.save),
          ),
        ),
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: ListView.separated(
              padding: kMaterialListPadding.copyWith(
                bottom: 72 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              itemBuilder: (_, index) {
                return items[index];
              },
              separatorBuilder: (_, _) {
                return const SizedBox(height: 14);
              },
              itemCount: items.length,
            ),
          ),
        ),
      ),
    );
  }
}

class _AgeKeyGeneratorDialog extends StatefulWidget {
  const _AgeKeyGeneratorDialog();

  @override
  State<_AgeKeyGeneratorDialog> createState() => _AgeKeyGeneratorDialogState();
}

class _AgeKeyGeneratorDialogState extends State<_AgeKeyGeneratorDialog> {
  late TextEditingController _privateKeyController;
  late TextEditingController _publicKeyController;
  bool _generateFromPrivateKey = false;
  String? _helperText;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _privateKeyController = TextEditingController();
    _publicKeyController = TextEditingController();
  }

  @override
  void dispose() {
    _privateKeyController.dispose();
    _publicKeyController.dispose();
    super.dispose();
  }

  Future<void> _handleGenerate() async {
    setState(() {
      _helperText = null;
    });

    final privateKey = _privateKeyController.text.trim();

    if (_generateFromPrivateKey) {
      if (privateKey.isEmpty || !privateKey.startsWith('AGE-SECRET-KEY-')) {
        setState(() {
          _helperText = appLocalizations.agePrivateKeyRequired;
        });
        return;
      }

      setState(() {
        _isGenerating = true;
      });

      try {
        final result = await clashCore.convertAgeSecretKeyToPublicKey(
          privateKey,
        );
        if (!mounted) return;
        if (result.isSuccess &&
            result.data != null &&
            result.data!.isNotEmpty) {
          setState(() {
            _publicKeyController.text = result.data!;
            _helperText = null;
          });
        } else {
          setState(() {
            _helperText = appLocalizations.agePrivateKeyRequired;
          });
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _helperText = appLocalizations.agePrivateKeyRequired;
        });
      } finally {
        if (mounted) {
          setState(() {
            _isGenerating = false;
          });
        }
      }
    } else {
      setState(() {
        _isGenerating = true;
      });

      try {
        final keyPair = await clashCore.generateAgeKeyPair();
        if (!mounted) return;
        final secKey = keyPair['secret-key'] ?? '';
        final pubKey = keyPair['public-key'] ?? '';

        if (secKey.isNotEmpty && pubKey.isNotEmpty) {
          setState(() {
            _privateKeyController.text = secKey;
            _publicKeyController.text = pubKey;
            _helperText = appLocalizations.ageKeyPairGeneratedSuccess;
          });
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _helperText = e.toString();
        });
      } finally {
        if (mounted) {
          setState(() {
            _isGenerating = false;
          });
        }
      }
    }
  }

  Future<void> _copyToClipboard(String text) async {
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      unawaited(context.showNotifier(appLocalizations.copySuccess));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.ageKeyGenerateTitle,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.cancel),
        ),
        TextButton(
          onPressed: _isGenerating ? null : _handleGenerate,
          child: Text(appLocalizations.generateSecret),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          TvTextField(
            builder: (tv) => TextField(
              focusNode: tv.focusNode,
              readOnly: tv.readOnly,
              showCursor: tv.showCursor,
              controller: _privateKeyController,
              decoration: InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: appLocalizations.agePrivateKeyLabel,
                suffixIcon: IconButton(
                  icon: const AppIcon(Icons.copy),
                  onPressed: () => _copyToClipboard(_privateKeyController.text),
                ),
              ),
              onChanged: (_) {
                if (_helperText != null) {
                  setState(() {
                    _helperText = null;
                  });
                }
              },
            ),
          ),
          const SizedBox(height: 24),
          TvTextField(
            readOnly: true,
            builder: (tv) => TextField(
              focusNode: tv.focusNode,
              readOnly: tv.readOnly,
              showCursor: tv.showCursor,
              controller: _publicKeyController,
              decoration: InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: appLocalizations.agePublicKeyLabel,
                helperText: _helperText,
                helperMaxLines: 2,
                helperStyle:
                    _helperText == appLocalizations.agePrivateKeyRequired
                    ? TextStyle(color: context.colorScheme.error)
                    : (_helperText ==
                              appLocalizations.ageKeyPairGeneratedSuccess
                          ? TextStyle(color: context.colorScheme.primary)
                          : null),
                suffixIcon: IconButton(
                  icon: const AppIcon(Icons.copy),
                  onPressed: () => _copyToClipboard(_publicKeyController.text),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(appLocalizations.generateFromPrivateKey),
              Switch(
                value: _generateFromPrivateKey,
                onChanged: (value) {
                  setState(() {
                    _generateFromPrivateKey = value;
                    _helperText = null;
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
