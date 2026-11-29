import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../data/combine_latest.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/recurring_rule.dart';
import '../../domain/recurring_overview.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import '../../domain/usecases/watch_funds_use_case.dart';
import '../../domain/usecases/watch_rules_use_case.dart';

/// What the Money page's recurring entry shows: how many rules are
/// active and the one due next ([next] is `null` when none is active),
/// with the [category] or [fund] it is filed under, for its title.
typedef RecurringGlance = ({
  int activeCount,
  RecurringRule? next,
  Category? category,
  Fund? fund,
});

typedef _RulesAndCategories = ({
  List<RecurringRule> rules,
  List<Category> categories,
});

/// Drives `RecurringEntryCard`. The state is `null` until the first
/// read, so the card does not flash its empty invitation while loading.
@injectable
class RecurringGlanceCubit extends Cubit<RecurringGlance?> {
  RecurringGlanceCubit(
    this._watchRules,
    this._watchCategories,
    this._watchFunds,
  ) : super(null);

  final WatchRulesUseCase _watchRules;
  final WatchCategoriesUseCase _watchCategories;
  final WatchFundsUseCase _watchFunds;

  StreamSubscription<RecurringGlance>? _subscription;

  void start() {
    unawaited(_subscription?.cancel());
    _subscription = combineLatest(
      combineLatest(
        _watchRules(),
        _watchCategories(),
        (List<RecurringRule> r, List<Category> c) => (rules: r, categories: c),
      ),
      _watchFunds(),
      (_RulesAndCategories rc, List<Fund> funds) {
        final RecurringRule? next = nextUpcomingRule(rc.rules);
        return (
          activeCount: rc.rules.where((RecurringRule r) => r.isActive).length,
          next: next,
          category: rc.categories
              .where((Category c) => c.id == next?.categoryId)
              .firstOrNull,
          fund: funds.where((Fund f) => f.id == next?.fundId).firstOrNull,
        );
      },
    ).listen(emit);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
