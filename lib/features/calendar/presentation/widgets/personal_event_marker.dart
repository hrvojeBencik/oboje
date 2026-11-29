import 'package:flutter/material.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/first_name.dart';
import '../../domain/entities/event.dart';

/// The subtle "whose is this" marker of a personal ("just me") [event]: a
/// small dot in its owner's colour and a caption, "Just you" or "Just
/// Mia" (the partner's first name). Shared events carry no marker, so
/// callers show this only when `event.isPersonal`.
class PersonalEventMarker extends StatelessWidget {
  const PersonalEventMarker({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final CurrentPartnership current = getIt<CurrentPartnership>();
    if (current.authorKind(event.createdBy) == AuthorKind.me) {
      return _MarkerLabel(
        color: context.colors.me,
        label: AppLocalizations.of(context).eventPersonalYou,
      );
    }
    return _PartnerMarker(partnerId: event.createdBy);
  }
}

/// Resolves the partner's name from the local profile mirror (offline-safe,
/// as on Home) and shows it in [_MarkerLabel].
class _PartnerMarker extends StatefulWidget {
  const _PartnerMarker({required this.partnerId});

  final String partnerId;

  @override
  State<_PartnerMarker> createState() => _PartnerMarkerState();
}

class _PartnerMarkerState extends State<_PartnerMarker> {
  late final Stream<ProfileRow?> _profile = getIt<AppDatabase>().partnershipDao
      .watchProfile(widget.partnerId);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool former =
        getIt<CurrentPartnership>().authorKind(widget.partnerId) ==
        AuthorKind.former;
    return StreamBuilder<ProfileRow?>(
      stream: _profile,
      builder: (BuildContext context, AsyncSnapshot<ProfileRow?> snapshot) {
        // No flash of "former partner" before the first local read.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }
        final String name = firstName(snapshot.data?.displayName);
        return _MarkerLabel(
          color: former ? context.colors.textMuted : context.colors.partner,
          label: l10n.eventPersonalPartner(
            name.isEmpty ? l10n.formerPartner : name,
          ),
        );
      },
    );
  }
}

class _MarkerLabel extends StatelessWidget {
  const _MarkerLabel({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const Key('personalEventMarker'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSpacing.space2,
          height: AppSpacing.space2,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.space1),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.caption,
          ),
        ),
      ],
    );
  }
}
