import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';

/// Full-screen photo viewer with pinch-to-zoom, an optional delete action
/// ([onRemove]) and an optional [bottomBar] (e.g. expense metadata and "Open
/// expense" in the receipt archive).
class AttachmentViewer extends StatelessWidget {
  const AttachmentViewer({
    super.key,
    required this.file,
    this.onRemove,
    this.bottomBar,
  });

  final File file;
  final VoidCallback? onRemove;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    const AppColorTokens dark = AppColorTokens.dark;
    return Scaffold(
      backgroundColor: dark.bg,
      appBar: AppBar(
        backgroundColor: dark.bg,
        iconTheme: IconThemeData(color: dark.text),
        actions: [
          if (onRemove != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: dark.text,
              tooltip: l10n.removePhoto,
              onPressed: () {
                onRemove!();
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
      body: Center(child: InteractiveViewer(child: Image.file(file))),
      bottomNavigationBar: bottomBar == null
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: dark.surface,
                border: Border(
                  top: BorderSide(color: dark.line, width: AppSizing.hairline),
                ),
              ),
              child: SafeArea(top: false, child: bottomBar!),
            ),
    );
  }
}
