import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../bloc/event_detail_cubit.dart';
import '../bloc/event_detail_state.dart';
import '../widgets/event_detail_content.dart';

/// Event detail screen matching `EventDetail.dc.html`. If the event
/// disappears out from under the screen (deleted by either partner) the
/// cubit emits `EventDetailMissing`; this pops back automatically
/// instead of leaving a blank `Scaffold` on screen, mirroring
/// `FundDetailScreen`
/// (../../../finance/presentation/screens/fund_detail_screen.dart).
@RoutePage()
class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EventDetailCubit>(
      create: (_) => getIt<EventDetailCubit>(param1: eventId)..start(),
      child: const _EventDetailBody(),
    );
  }
}

class _EventDetailBody extends StatelessWidget {
  const _EventDetailBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EventDetailCubit, EventDetailState>(
      listenWhen: (EventDetailState previous, EventDetailState current) =>
          current is EventDetailMissing,
      listener: (BuildContext context, EventDetailState state) {
        unawaited(context.router.maybePop());
      },
      builder: (BuildContext context, EventDetailState state) {
        return switch (state) {
          EventDetailLoading() ||
          EventDetailMissing() => const Scaffold(body: SizedBox.shrink()),
          EventDetailLoaded() => EventDetailContent(state: state),
        };
      },
    );
  }
}
