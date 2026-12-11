import 'dart:async';

import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/root_navigator.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../data/phone_sync/phone_calendar_sync_service.dart';
import '../domain/phone_sync/phone_export_status.dart';

/// Shows "“Dinner” was deleted in your phone calendar · Undo" wherever the
/// user is, each time the phone calendar sync deletes an Oboje event
/// because its copy was deleted in the phone. Undo brings the event back
/// for both partners; the sync then adds its copy again.
@lazySingleton
class PhoneDeletionToasts {
  PhoneDeletionToasts(this._rootNavigator, this._sync);

  final RootNavigator _rootNavigator;
  final PhoneCalendarSyncService _sync;

  /// Long enough to read the title and reach Undo.
  static const Duration showFor = Duration(seconds: 8);

  StreamSubscription<PhoneCalendarDeletion>? _sub;

  void start() {
    _sub ??= _sync.deletions.listen(_show);
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }

  void _show(PhoneCalendarDeletion deletion) {
    final BuildContext? context = _rootNavigator.overlayContext;
    if (context == null) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: showFor,
        content: AppSnackBarContent(
          message: l10n.phoneExportDeletedInPhone(deletion.title),
        ),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => unawaited(_sync.undoDeletion(deletion.eventId)),
        ),
      ),
    );
  }
}
