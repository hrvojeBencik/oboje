import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../bloc/receipts_cubit.dart';
import '../widgets/receipts_body.dart';

/// Plus receipt archive and warranties screen. Reached from the Money header,
/// the Spending Overview header, or a warranty reminder notification tap.
@RoutePage()
class ReceiptsScreen extends StatelessWidget {
  const ReceiptsScreen({
    super.key,
    this.source = 'money',
    this.initialTransactionId,
  });

  /// Analytics source (`money` | `overview` | `notification`).
  final String source;

  /// Optional transaction id to focus on load (from a warranty reminder tap).
  final String? initialTransactionId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReceiptsCubit>(
      create: (_) => getIt<ReceiptsCubit>()..start(source: source),
      child: Scaffold(
        body: ReceiptsBody(
          source: source,
          initialTransactionId: initialTransactionId,
        ),
      ),
    );
  }
}
