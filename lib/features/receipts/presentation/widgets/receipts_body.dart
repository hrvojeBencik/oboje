import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../shared/widgets/app_large_title_scroll_view.dart';
import '../../../finance/domain/entities/transaction.dart';
import '../../../finance/presentation/bloc/add_transaction_prefill.dart';
import '../../../finance/presentation/widgets/add_transaction_sheet.dart';
import '../../domain/entities/receipt_entry.dart';
import '../bloc/receipts_cubit.dart';
import '../bloc/receipts_state.dart';
import 'all_warranties_sheet.dart';
import 'receipt_viewer_launcher.dart';
import 'receipts_skeleton.dart';
import 'receipts_slivers.dart';

/// Scrollable body of `ReceiptsScreen` with warranties strip, search/filters,
/// sticky month photo grid and one-shot deep-link focus handling.
class ReceiptsBody extends StatefulWidget {
  const ReceiptsBody({
    super.key,
    required this.source,
    this.initialTransactionId,
  });

  final String source;
  final String? initialTransactionId;

  @override
  State<ReceiptsBody> createState() => _ReceiptsBodyState();
}

class _ReceiptsBodyState extends State<ReceiptsBody> {
  final TextEditingController _search = TextEditingController();
  bool _handledInitial = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _maybeFocus(ReceiptsLoaded state) {
    final String? id = widget.initialTransactionId;
    if (_handledInitial || id == null) return;
    _handledInitial = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_focusTransaction(id, state));
    });
  }

  Future<void> _focusTransaction(String id, ReceiptsLoaded state) async {
    final ReceiptsCubit cubit = context.read<ReceiptsCubit>();
    final String currency = context.partnershipCurrency;
    for (final ReceiptEntry e in state.allPhotos) {
      if (e.transaction.id == id) {
        final bool opened = await openReceiptViewer(
          context,
          entry: e,
          fileFor: cubit.fileFor,
          currency: currency,
        );
        // The photo could not be loaded (offline): still open the expense so
        // the notification tap leads somewhere.
        if (!opened && mounted) await _openExpense(e.transaction);
        return;
      }
    }
    Transaction? tx = state.allWarranties
        .where((WarrantyEntry w) => w.transaction.id == id)
        .map((WarrantyEntry w) => w.transaction)
        .firstOrNull;
    tx ??= await cubit.getTransaction(id);
    if (mounted && tx != null) await _openExpense(tx);
  }

  Future<void> _openExpense(Transaction tx) async {
    Analytics.track(AnalyticsEvent.receiptsExpenseOpened);
    await showAddTransactionSheet(
      context,
      prefill: AddTransactionPrefill.existing(tx),
    );
  }

  Future<void> _openAllWarranties(ReceiptsLoaded state, String currency) async {
    final WarrantyEntry? picked = await showAllWarrantiesSheet(
      context,
      active: state.activeWarranties,
      expired: state.expiredWarranties,
      today: state.today,
      currency: currency,
    );
    if (picked != null && mounted) await _openExpense(picked.transaction);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String backLabel = widget.source == 'overview'
        ? l10n.overviewTitle
        : l10n.tabFinance;
    return BlocConsumer<ReceiptsCubit, ReceiptsState>(
      listener: (_, ReceiptsState state) {
        if (state is ReceiptsLoaded) {
          if (state.query.isEmpty && _search.text.isNotEmpty) _search.clear();
          _maybeFocus(state);
        }
      },
      builder: (BuildContext context, ReceiptsState state) {
        if (state is ReceiptsLoaded) _maybeFocus(state);
        final String currency = context.partnershipCurrency;
        return AppLargeTitleScrollView(
          title: l10n.receiptsTitle,
          showBack: true,
          backLabel: backLabel,
          slivers: state is ReceiptsLoaded
              ? buildReceiptsLoadedSlivers(
                  context,
                  state: state,
                  cubit: context.read<ReceiptsCubit>(),
                  searchController: _search,
                  currency: currency,
                  onTapWarranty: (WarrantyEntry e) =>
                      unawaited(_openExpense(e.transaction)),
                  onOpenAllWarranties: () =>
                      unawaited(_openAllWarranties(state, currency)),
                )
              : const <Widget>[ReceiptsSkeletonSliver()],
        );
      },
    );
  }
}
