part of '../general.dart';

class _PortDialog extends ConsumerStatefulWidget {
  const _PortDialog();

  @override
  ConsumerState<_PortDialog> createState() => _PortDialogState();
}

class _PortDialogState extends ConsumerState<_PortDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _isMore = false;

  late TextEditingController _mixedPortController;
  late TextEditingController _portController;
  late TextEditingController _socksPortController;
  late TextEditingController _redirPortController;
  late TextEditingController _tProxyPortController;
  late TextEditingController _externalControllerPortController;

  @override
  void initState() {
    super.initState();
    final vm5 = ref.read(
      patchClashConfigProvider.select((state) {
        return (
          a: state.mixedPort,
          b: state.port,
          c: state.socksPort,
          d: state.redirPort,
          e: state.tproxyPort,
          f: state.externalControllerPort,
        );
      }),
    );
    _mixedPortController = TextEditingController(text: vm5.a.toString());
    _portController = TextEditingController(text: vm5.b.toString());
    _socksPortController = TextEditingController(text: vm5.c.toString());
    _redirPortController = TextEditingController(text: vm5.d.toString());
    _tProxyPortController = TextEditingController(text: vm5.e.toString());
    _externalControllerPortController = TextEditingController(
      text: vm5.f.toString(),
    );
  }

  @override
  void dispose() {
    _mixedPortController.dispose();
    _portController.dispose();
    _socksPortController.dispose();
    _redirPortController.dispose();
    _tProxyPortController.dispose();
    _externalControllerPortController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    final res = await globalState.showMessage(
      message: TextSpan(text: appLocalizations.resetTip),
    );
    if (res != true || !mounted) {
      return;
    }
    ref
        .read(patchClashConfigProvider.notifier)
        .updateState(
          (state) => state.copyWith(
            mixedPort: 7890,
            port: 0,
            socksPort: 0,
            redirPort: 0,
            tproxyPort: 0,
            externalControllerPort: defaultExternalControllerPort,
          ),
        );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _handleUpdate() {
    if (_formKey.currentState?.validate() == false) return;
    ref
        .read(patchClashConfigProvider.notifier)
        .updateState(
          (state) => state.copyWith(
            mixedPort: int.parse(_mixedPortController.text),
            port: int.parse(_portController.text),
            socksPort: int.parse(_socksPortController.text),
            redirPort: int.parse(_redirPortController.text),
            tproxyPort: int.parse(_tProxyPortController.text),
            externalControllerPort: int.parse(
              _externalControllerPortController.text,
            ),
          ),
        );
    Navigator.of(context).pop();
  }

  void _handleMore() {
    setState(() {
      _isMore = !_isMore;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.port,
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton.filledTonal(
              onPressed: _handleMore,
              icon: CommonExpandIcon(expand: _isMore),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: _handleReset,
                  child: Text(appLocalizations.reset),
                ),
                const SizedBox(width: 4),
                TextButton(
                  onPressed: _handleUpdate,
                  child: Text(appLocalizations.submit),
                ),
              ],
            ),
          ],
        ),
      ],
      child: Form(
        autovalidateMode: AutovalidateMode.onUserInteraction,
        key: _formKey,
        child: Padding(
          padding: EdgeInsets.only(top: 8),
          child: AnimatedSize(
            duration: midDuration,
            curve: Curves.easeOutQuad,
            alignment: Alignment.topCenter,
            child: Column(
              spacing: 24,
              children: [
                TvTextField(
                  builder: (tv) => TextFormField(
                    focusNode: tv.focusNode,
                    readOnly: tv.readOnly,
                    showCursor: tv.showCursor,
                    keyboardType: TextInputType.url,
                    maxLines: 1,
                    minLines: 1,
                    controller: _mixedPortController,
                    onFieldSubmitted: (_) {
                      _handleUpdate();
                    },
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: appLocalizations.mixedPort,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return appLocalizations.emptyTip(
                          appLocalizations.mixedPort,
                        );
                      }
                      final port = int.tryParse(value);
                      if (port == null) {
                        return appLocalizations.numberTip(
                          appLocalizations.mixedPort,
                        );
                      }
                      if (port == 0) {
                        return null;
                      }
                      if (port < 1024 || port > 49151) {
                        return appLocalizations.portTip(
                          appLocalizations.mixedPort,
                        );
                      }
                      final ports = [
                        _portController.text,
                        _socksPortController.text,
                        _tProxyPortController.text,
                        _redirPortController.text,
                        _externalControllerPortController.text,
                      ].map((item) => item.trim());
                      if (ports.contains(value.trim())) {
                        return appLocalizations.portConflictTip;
                      }
                      return null;
                    },
                  ),
                ),
                TvTextField(
                  builder: (tv) => TextFormField(
                    focusNode: tv.focusNode,
                    readOnly: tv.readOnly,
                    showCursor: tv.showCursor,
                    keyboardType: TextInputType.url,
                    maxLines: 1,
                    minLines: 1,
                    controller: _externalControllerPortController,
                    onFieldSubmitted: (_) {
                      _handleUpdate();
                    },
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: appLocalizations.externalControllerPort,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return appLocalizations.emptyTip(
                          appLocalizations.externalControllerPort,
                        );
                      }
                      final port = int.tryParse(value);
                      if (port == null) {
                        return appLocalizations.numberTip(
                          appLocalizations.externalControllerPort,
                        );
                      }
                      if (port < 1024 || port > 49151) {
                        return appLocalizations.portTip(
                          appLocalizations.externalControllerPort,
                        );
                      }
                      final ports = [
                        _mixedPortController.text,
                        _portController.text,
                        _socksPortController.text,
                        _tProxyPortController.text,
                        _redirPortController.text,
                      ].map((item) => item.trim());
                      if (ports.contains(value.trim())) {
                        return appLocalizations.portConflictTip;
                      }
                      return null;
                    },
                  ),
                ),
                if (_isMore) ...[
                  TvTextField(
                    builder: (tv) => TextFormField(
                      focusNode: tv.focusNode,
                      readOnly: tv.readOnly,
                      showCursor: tv.showCursor,
                      keyboardType: TextInputType.url,
                      maxLines: 1,
                      minLines: 1,
                      controller: _portController,
                      onFieldSubmitted: (_) {
                        _handleUpdate();
                      },
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: appLocalizations.port,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return appLocalizations.emptyTip(
                            appLocalizations.port,
                          );
                        }
                        final port = int.tryParse(value);
                        if (port == null) {
                          return appLocalizations.numberTip(
                            appLocalizations.port,
                          );
                        }
                        if (port == 0) {
                          return null;
                        }
                        if (port < 1024 || port > 49151) {
                          return appLocalizations.portTip(
                            appLocalizations.port,
                          );
                        }
                        final ports = [
                          _mixedPortController.text,
                          _socksPortController.text,
                          _tProxyPortController.text,
                          _redirPortController.text,
                          _externalControllerPortController.text,
                        ].map((item) => item.trim());
                        if (ports.contains(value.trim())) {
                          return appLocalizations.portConflictTip;
                        }
                        return null;
                      },
                    ),
                  ),
                  TvTextField(
                    builder: (tv) => TextFormField(
                      focusNode: tv.focusNode,
                      readOnly: tv.readOnly,
                      showCursor: tv.showCursor,
                      keyboardType: TextInputType.url,
                      maxLines: 1,
                      minLines: 1,
                      controller: _socksPortController,
                      onFieldSubmitted: (_) {
                        _handleUpdate();
                      },
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: appLocalizations.socksPort,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return appLocalizations.emptyTip(
                            appLocalizations.socksPort,
                          );
                        }
                        final port = int.tryParse(value);
                        if (port == null) {
                          return appLocalizations.numberTip(
                            appLocalizations.socksPort,
                          );
                        }
                        if (port == 0) {
                          return null;
                        }
                        if (port < 1024 || port > 49151) {
                          return appLocalizations.portTip(
                            appLocalizations.socksPort,
                          );
                        }
                        final ports = [
                          _portController.text,
                          _mixedPortController.text,
                          _tProxyPortController.text,
                          _redirPortController.text,
                          _externalControllerPortController.text,
                        ].map((item) => item.trim());
                        if (ports.contains(value.trim())) {
                          return appLocalizations.portConflictTip;
                        }
                        return null;
                      },
                    ),
                  ),
                  TvTextField(
                    builder: (tv) => TextFormField(
                      focusNode: tv.focusNode,
                      readOnly: tv.readOnly,
                      showCursor: tv.showCursor,
                      keyboardType: TextInputType.url,
                      maxLines: 1,
                      minLines: 1,
                      controller: _redirPortController,
                      onFieldSubmitted: (_) {
                        _handleUpdate();
                      },
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: appLocalizations.redirPort,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return appLocalizations.emptyTip(
                            appLocalizations.redirPort,
                          );
                        }
                        final port = int.tryParse(value);
                        if (port == null) {
                          return appLocalizations.numberTip(
                            appLocalizations.redirPort,
                          );
                        }
                        if (port == 0) {
                          return null;
                        }
                        if (port < 1024 || port > 49151) {
                          return appLocalizations.portTip(
                            appLocalizations.redirPort,
                          );
                        }
                        final ports = [
                          _portController.text,
                          _socksPortController.text,
                          _tProxyPortController.text,
                          _mixedPortController.text,
                          _externalControllerPortController.text,
                        ].map((item) => item.trim());
                        if (ports.contains(value.trim())) {
                          return appLocalizations.portConflictTip;
                        }
                        return null;
                      },
                    ),
                  ),
                  TvTextField(
                    builder: (tv) => TextFormField(
                      focusNode: tv.focusNode,
                      readOnly: tv.readOnly,
                      showCursor: tv.showCursor,
                      keyboardType: TextInputType.url,
                      maxLines: 1,
                      minLines: 1,
                      controller: _tProxyPortController,
                      onFieldSubmitted: (_) {
                        _handleUpdate();
                      },
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: appLocalizations.tproxyPort,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return appLocalizations.emptyTip(
                            appLocalizations.tproxyPort,
                          );
                        }
                        final port = int.tryParse(value);
                        if (port == null) {
                          return appLocalizations.numberTip(
                            appLocalizations.tproxyPort,
                          );
                        }
                        if (port == 0) {
                          return null;
                        }
                        if (port < 1024 || port > 49151) {
                          return appLocalizations.portTip(
                            appLocalizations.tproxyPort,
                          );
                        }
                        final ports = [
                          _portController.text,
                          _socksPortController.text,
                          _mixedPortController.text,
                          _redirPortController.text,
                          _externalControllerPortController.text,
                        ].map((item) => item.trim());
                        if (ports.contains(value.trim())) {
                          return appLocalizations.portConflictTip;
                        }

                        return null;
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
