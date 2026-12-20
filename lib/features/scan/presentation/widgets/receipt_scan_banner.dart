import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/scan_feedback.dart';
import '../../domain/scan_fill.dart';
import 'scan_feedback_prompt.dart';

/// One line under the amount telling what the last receipt scan filled in:
/// check it before saving, or that no total was found. Hidden before the
/// first scan. Under it, a thumbs up / down asks whether the scan got it
/// right (see [ScanFeedbackPrompt]); a new scan asks again.
class ReceiptScanBanner extends StatelessWidget {
  const ReceiptScanBanner({super.key, required this.fill});

  final ScanFill? fill;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final ScanFill? f = fill;
    final String? message = f == null
        ? null
        : !f.amount
        ? l10n.scanReceiptNoTotal
        : f.date
        ? l10n.scanReceiptFilledBoth
        : l10n.scanReceiptFilledAmount;
    return AnimatedSize(
      duration: context.motion(AppMotion.durationFast),
      curve: AppMotion.easeStandard,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space1),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.space1,
                      children: [
                        Icon(
                          f!.amount
                              ? Icons.check_circle_outline
                              : Icons.info_outline,
                          size: AppSizing.iconSmall,
                          color: f.amount ? c.positive : c.textMuted,
                        ),
                        Flexible(
                          child: Text(
                            message,
                            key: const Key('receiptScanBanner'),
                            textAlign: TextAlign.center,
                            style: context.textStyles.caption.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ScanFeedbackPrompt(
                    key: ValueKey<int>(f.serial),
                    kind: ScanKind.receipt,
                    outcome: _outcome(f),
                  ),
                ],
              ),
            ),
    );
  }

  static String _outcome(ScanFill f) => (f.amount && f.date)
      ? 'found'
      : (f.amount || f.date)
      ? 'partial'
      : 'none';
}
