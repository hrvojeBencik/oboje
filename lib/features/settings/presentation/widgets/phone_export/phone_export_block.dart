import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/injection.dart';
import '../../../../../core/haptics/app_haptics.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../calendar/presentation/bloc/phone_export_cubit.dart';
import 'phone_export_details.dart';
import 'phone_export_flow.dart';
import 'phone_export_switch_row.dart';

/// "Add Oboje events to my calendar" inside Settings > Phone calendars:
/// the switch, then (while on) where the events go and how the sync is
/// doing. Nothing is asked of the phone until the switch is used.
class PhoneExportBlock extends StatefulWidget {
  const PhoneExportBlock({super.key});

  @override
  State<PhoneExportBlock> createState() => _PhoneExportBlockState();
}

class _PhoneExportBlockState extends State<PhoneExportBlock> {
  final PhoneExportCubit _cubit = getIt<PhoneExportCubit>();
  bool _busy = false;

  Future<void> _run(Future<void> Function() job) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await job();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toggle(bool on) {
    AppHaptics.selection();
    unawaited(
      _run(
        () => on
            ? turnOnPhoneExport(context, _cubit)
            : turnOffPhoneExport(context, _cubit),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PhoneExportCubit, PhoneExportViewState>(
      bloc: _cubit,
      builder: (BuildContext context, PhoneExportViewState state) {
        final bool on = state.status.enabled;
        return Column(
          children: [
            PhoneExportSwitchRow(on: on, onChanged: _busy ? null : _toggle),
            AnimatedSize(
              duration: AppMotion.resolve(context, AppMotion.durationBase),
              curve: AppMotion.easeStandard,
              alignment: Alignment.topCenter,
              child: on
                  ? PhoneExportDetails(state: state, cubit: _cubit, run: _run)
                  : const SizedBox(width: double.infinity),
            ),
          ],
        );
      },
    );
  }
}
