import 'dart:ui' as ui;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/profile.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showProfileShareDialog(Profile profile) {
  return globalState.showCommonDialog<void>(
    child: _ProfileShareDialog(profile: profile),
  );
}

class _ProfileShareDialog extends StatefulWidget {
  final Profile profile;

  const _ProfileShareDialog({required this.profile});

  @override
  State<_ProfileShareDialog> createState() => _ProfileShareDialogState();
}

class _ProfileShareDialogState extends State<_ProfileShareDialog> {
  final _qrBoundaryKey = GlobalKey();
  bool _saving = false;

  String get _url => widget.profile.url;

  String get _fileName {
    final raw = (widget.profile.label ?? widget.profile.id).trim();
    final sanitized = raw.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    return '${sanitized.isEmpty ? 'profile' : sanitized}-qr.png';
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: _url));
    globalState.showNotifier(appLocalizations.copySuccess);
  }

  Future<void> _saveImage() async {
    if (_saving) return;
    final boundary =
        _qrBoundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return;
    setState(() => _saving = true);
    try {
      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      image.dispose();
      if (byteData == null) return;
      final path = await picker.saveFile(
        _fileName,
        byteData.buffer.asUint8List(),
        allowedExtensions: ['png'],
      );
      if (path != null) {
        globalState.showNotifier(appLocalizations.exportSuccess);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return CommonDialog(
      title: widget.profile.label ?? widget.profile.id,
      actions: [
        TextButton(
          onPressed: _saving ? null : _saveImage,
          child: Text(appLocalizations.saveImage),
        ),
        TextButton(
          onPressed: _copyLink,
          child: Text(appLocalizations.copyLink),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.close),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            key: _qrBoundaryKey,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrCodeWidget(data: _url, size: 220),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'URL',
            style: context.textTheme.labelMedium?.copyWith(
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            _url,
            maxLines: 3,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
