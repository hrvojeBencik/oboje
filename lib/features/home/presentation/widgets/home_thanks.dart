import '../../../../core/di/injection.dart';
import '../../../thanks/domain/thanks_repository.dart';
import '../../domain/partner_activity.dart';
import '../../domain/usecases/watch_partner_activity_use_case.dart'
    show thanksTargetOf;

/// Sends the one-tap thank-you for [activity] (no-op for rows that can't be
/// thanked). The repository keeps it to one thank-you per target.
Future<void> thankForActivity(PartnerActivity activity) async {
  final target = thanksTargetOf(activity);
  if (target == null) return;
  await getIt<ThanksRepository>().thank(
    kind: target.kind,
    targetId: target.id,
    label: target.label,
  );
}
