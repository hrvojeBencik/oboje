import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../domain/thanks_target.dart';
import '../bloc/thanks_cubit.dart';
import 'thanks_button.dart';

/// A [ThanksButton] for one target that follows its own state: for screens
/// that show a single thing the partner did (an expense), as opposed to
/// Home's list of activity rows.
class ThanksTargetButton extends StatelessWidget {
  const ThanksTargetButton({
    super.key,
    required this.kind,
    required this.targetId,
    this.label,
  });

  final ThanksKind kind;
  final String targetId;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThanksCubit>(
      create: (_) => getIt<ThanksCubit>()..watch(kind, targetId),
      child: BlocBuilder<ThanksCubit, bool>(
        builder: (BuildContext context, bool thanked) => ThanksButton(
          thanked: thanked,
          onThanks: () =>
              context.read<ThanksCubit>().thank(kind, targetId, label: label),
        ),
      ),
    );
  }
}
