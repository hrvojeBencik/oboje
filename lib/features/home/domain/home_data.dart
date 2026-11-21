import 'package:freezed_annotation/freezed_annotation.dart';

import '../../calendar/domain/entities/event.dart';
import '../../finance/domain/entities/month_summary.dart';
import '../../lists/domain/entities/shopping_list.dart';
import 'partner_activity.dart';

part 'home_data.freezed.dart';

/// A single snapshot of everything `HomeScreen` shows, composed by
/// `HomeCubit` (../presentation/bloc/home_cubit.dart) from the lists,
/// finance and calendar repositories plus a one-shot profile lookup.
/// [partnerLastActive] is the partner profile row's `updated_at` (spec
/// §5.2), the best available "last active" signal. [countdown] is the
/// earliest upcoming pinned event, or `null` when none is pinned.
/// [activeLists] is the top 3 lists by open-item count (descending), then
/// most recently updated; [upcoming] is the next 3 events, soonest
/// first — [countdown]'s event, if any, is included in [upcoming] too.
/// [activity] is the partner's recent actions (at most 5, newest first);
/// empty hides the section. [monthSpend] is the current month's spend
/// summary, the Home hero.
@freezed
abstract class HomeData with _$HomeData {
  const factory HomeData({
    required String partnerName,
    required String partnerInitial,
    required String myName,
    required String myInitial,
    DateTime? partnerLastActive,
    Event? countdown,
    required List<ShoppingList> activeLists,
    required MonthSummary monthSpend,
    required List<Event> upcoming,
    required String currency,
    @Default(<PartnerActivity>[]) List<PartnerActivity> activity,
  }) = _HomeData;
}
