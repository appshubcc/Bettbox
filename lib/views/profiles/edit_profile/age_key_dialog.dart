part of '../edit_profile.dart';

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
