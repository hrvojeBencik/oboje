import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';

/// `PairingState.connected`: the code creator's partner has joined. A check
/// mark scales in and the sentence names the partner. Fires the success
/// haptic once, on mount. With reduced motion the check appears at full
/// size straight away (same text and haptic).
class PairingConnectedView extends StatefulWidget {
  const PairingConnectedView({super.key, required this.partnerName});

  /// The partner's first name, empty when it is not known yet.
  final String partnerName;

  @override
  State<PairingConnectedView> createState() => _PairingConnectedViewState();
}

class _PairingConnectedViewState extends State<PairingConnectedView> {
  @override
  void initState() {
    super.initState();
    AppHaptics.success();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String message = widget.partnerName.isEmpty
        ? l10n.pairingConnectedGeneric
        : l10n.pairingConnectedWith(widget.partnerName);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: context.motion(AppMotion.durationSlow),
            curve: AppMotion.easeSpring,
            builder: (BuildContext context, double scale, Widget? child) {
              return Transform.scale(scale: scale, child: child);
            },
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: context.colors.positiveSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                size: 48,
                color: context.colors.positive,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.textStyles.heading.copyWith(
              color: context.colors.text,
            ),
          ),
        ],
      ),
    );
  }
}
