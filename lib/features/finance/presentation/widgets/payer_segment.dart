import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show Payer;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/widgets/app_segmented_control.dart';

/// You / {partner} / Shared segmented control matching `AddExpense.dc.html`.
/// [mePayer] and [partnerPayer] are the concrete `Payer` values for the
/// signed-in user and their partner (`user1`/`user2`, whichever is
/// which); hidden entirely for the `fund` transaction type, which is
/// always `Payer.shared` — see `AddTransactionCubit.mePayer`/
/// `.partnerPayer` (../bloc/add_transaction_cubit.dart).
class PayerSegment extends StatelessWidget {
  const PayerSegment({
    super.key,
    required this.partnerName,
    required this.payer,
    required this.mePayer,
    required this.partnerPayer,
    required this.onChanged,
  });

  final String partnerName;
  final Payer payer;
  final Payer mePayer;
  final Payer partnerPayer;
  final ValueChanged<Payer> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Payer> options = [mePayer, partnerPayer, Payer.shared];
    final int selectedIndex = options.indexOf(payer);
    return AppSegmentedControl(
      segments: [l10n.payerMe, partnerName, l10n.payerShared],
      selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
      onChanged: (int i) => onChanged(options[i]),
    );
  }
}
