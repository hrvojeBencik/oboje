import 'package:drift/drift.dart' show Value;

import '../../core/db/app_database.dart';
import '../../core/db/converters.dart';
import '../../core/db/date_only.dart';
import 'demo_strings/demo_strings.dart';
import 'store_demo.dart';
import 'store_demo_ids.dart';

/// Writes the believable demo couple's data (Ana and Luka) through the
/// normal DAOs, relative to [seed]'s `now` so screenshots always look
/// current.
///
/// Money: Ana is `user1`. This month Ana paid 405,20 and Luka 319,60 of
/// shared expenses (724,80 spent together). The settlement on last
/// month's 26th is 1.0 data; 1.1 hides it.
class StoreDemoSeeder {
  StoreDemoSeeder(this._db);

  final AppDatabase _db;

  late DateTime _now;
  late DateTime _today;
  late DemoStrings _s;

  /// Seeds everything in the language of [languageCode] (see
  /// `demoStringsFor`; English when it has no demo texts).
  Future<void> seed({
    required DateTime now,
    required String languageCode,
  }) async {
    _now = now;
    _today = DateTime(now.year, now.month, now.day);
    _s = demoStringsFor(languageCode);
    await _people();
    await _categories();
    await _groceries();
    await _renovation();
    await _rome();
    await _expenses();
    await _funds();
    await _recurring();
    await _events();
  }

  DateTime _day(int offset) =>
      DateTime(_today.year, _today.month, _today.day + offset);
  DateTime _ago(Duration d) => _now.subtract(d);

  Future<void> _people() async {
    await _db.partnershipDao.applyRemoteProfile(
      ProfileRow(
        userId: StoreDemoIds.ana,
        displayName: _s.anaName,
        updatedAt: _now,
        currentPartnershipId: StoreDemoIds.partnership,
      ),
    );
    await _db.partnershipDao.applyRemoteProfile(
      ProfileRow(
        userId: StoreDemoIds.luka,
        displayName: _s.lukaName,
        updatedAt: _ago(const Duration(minutes: 12)),
        currentPartnershipId: StoreDemoIds.partnership,
      ),
    );
    final DateTime connected = _ago(const Duration(days: 120));
    await _db.partnershipDao.applyRemote(
      PartnershipRow(
        id: StoreDemoIds.partnership,
        user1Id: StoreDemoIds.ana,
        user2Id: StoreDemoIds.luka,
        inviteCode: 'DEMO42',
        inviteExpiresAt: _now.add(const Duration(days: 1)),
        status: PartnershipStatus.active,
        currency: _s.currency,
        connectedAt: connected,
        createdAt: connected,
        updatedAt: connected,
        plusUntil: StoreDemo.plus ? _now.add(const Duration(days: 365)) : null,
      ),
    );
  }

  Future<void> _categories() async {
    final List<(String, String, String, String)> rows = [
      (StoreDemoIds.catGroceries, _s.catGroceries, 'cart', '#4A6B5D'),
      (StoreDemoIds.catEatingOut, _s.catEatingOut, 'cup', '#B5513F'),
      (StoreDemoIds.catHome, _s.catHome, 'home', '#D89A88'),
      (StoreDemoIds.catTransport, _s.catTransport, 'car', '#2C221E'),
      (StoreDemoIds.catGifts, _s.catGifts, 'gift', '#9C5A46'),
      (StoreDemoIds.catFun, _s.catFun, 'party', '#7A6F68'),
    ];
    final DateTime at = _ago(const Duration(days: 120));
    for (final (String id, String name, String icon, String color) in rows) {
      await _db.financeDao.upsertCategory(
        CategoriesCompanion.insert(
          id: id,
          partnershipId: StoreDemoIds.partnership,
          createdBy: StoreDemoIds.ana,
          createdAt: at,
          updatedAt: at,
          name: name,
          icon: icon,
          color: color,
          kind: CategoryKind.expense,
        ),
      );
    }
  }

  Future<void> _list({
    required String id,
    required String name,
    required String icon,
    required ListType type,
    required int position,
    int? budgetMinor,
  }) {
    final DateTime at = _ago(const Duration(days: 30));
    return _db.listsDao.upsertList(
      ListsCompanion.insert(
        id: id,
        partnershipId: StoreDemoIds.partnership,
        createdBy: StoreDemoIds.ana,
        createdAt: at,
        updatedAt: at,
        name: name,
        icon: Value(icon),
        type: type,
        position: position,
        budgetMinor: Value(budgetMinor),
      ),
    );
  }

  Future<void> _item({
    required String list,
    required int position,
    required String text,
    int? cost,
    int? dueInDays,
    String? assignedTo,
    String? note,
    String? checkedBy,
    Duration? checkedAgo,
  }) {
    final DateTime created = _ago(const Duration(days: 2));
    final bool checked = checkedBy != null;
    return _db.listsDao.upsertItem(
      ListItemsCompanion.insert(
        id: '$list-$position',
        partnershipId: StoreDemoIds.partnership,
        createdBy: StoreDemoIds.ana,
        createdAt: created,
        updatedAt: created,
        listId: list,
        itemText: text,
        position: position,
        isChecked: Value(checked),
        checkedBy: Value(checkedBy),
        checkedAt: Value(checked ? _ago(checkedAgo!) : null),
        estimatedCost: Value(cost),
        dueDate: Value(dueInDays == null ? null : _day(dueInDays)),
        assignedTo: Value(assignedTo),
        description: Value(note),
      ),
    );
  }

  Future<void> _groceries() async {
    const String l = StoreDemoIds.groceriesList;
    await _list(
      id: l,
      name: _s.groceriesList,
      icon: '🛒',
      type: ListType.simple,
      position: 0,
    );
    const String luka = StoreDemoIds.luka;
    // Luka ticked three of the nine within the last hours (Home activity).
    await _item(
      list: l,
      position: 0,
      text: _s.milk,
      cost: 129,
      checkedBy: luka,
      checkedAgo: const Duration(minutes: 20),
    );
    await _item(
      list: l,
      position: 1,
      text: _s.eggs,
      cost: 299,
      checkedBy: luka,
      checkedAgo: const Duration(minutes: 45),
    );
    await _item(
      list: l,
      position: 2,
      text: _s.bananas,
      checkedBy: luka,
      checkedAgo: const Duration(hours: 2),
    );
    final List<int?> openCosts = [350, null, 189, 690, 749, 899];
    for (int i = 0; i < openCosts.length; i++) {
      await _item(
        list: l,
        position: 3 + i,
        text: _s.openGroceries[i],
        cost: openCosts[i],
      );
    }
  }

  Future<void> _renovation() async {
    const String l = StoreDemoIds.renovationList;
    await _list(
      id: l,
      name: _s.renovationList,
      icon: '🔨',
      type: ListType.complex,
      position: 1,
      budgetMinor: 400000,
    );
    const String ana = StoreDemoIds.ana;
    const String luka = StoreDemoIds.luka;
    await _item(
      list: l,
      position: 0,
      text: _s.threeQuotes,
      checkedBy: ana,
      checkedAgo: const Duration(days: 3),
    );
    await _item(
      list: l,
      position: 1,
      text: _s.livingRoomPaint,
      cost: 18500,
      dueInDays: 10,
      assignedTo: ana,
    );
    await _item(
      list: l,
      position: 2,
      text: _s.kitchenTiles,
      cost: 62000,
      dueInDays: 21,
      assignedTo: luka,
    );
    await _item(
      list: l,
      position: 3,
      text: _s.newOven,
      cost: 54900,
      dueInDays: 35,
      assignedTo: luka,
      note: _s.newOvenNote,
    );
    await _item(
      list: l,
      position: 4,
      text: _s.bathroomFaucet,
      cost: 8990,
      dueInDays: 14,
      assignedTo: ana,
    );
    await _item(
      list: l,
      position: 5,
      text: _s.pendantLights,
      cost: 24000,
      dueInDays: 28,
      assignedTo: ana,
    );
    await _item(
      list: l,
      position: 6,
      text: _s.bookElectrician,
      dueInDays: 7,
      assignedTo: luka,
    );
  }

  Future<void> _rome() async {
    const String l = StoreDemoIds.romeList;
    await _list(
      id: l,
      name: _s.romeList,
      icon: '✈️',
      type: ListType.complex,
      position: 2,
    );
    await _item(
      list: l,
      position: 0,
      text: _s.bookFlights,
      cost: 21400,
      checkedBy: StoreDemoIds.ana,
      checkedAgo: const Duration(days: 5),
    );
    await _item(
      list: l,
      position: 1,
      text: _s.bookHotel,
      cost: 48000,
      dueInDays: 14,
      assignedTo: StoreDemoIds.luka,
    );
    await _item(
      list: l,
      position: 2,
      text: _s.colosseumTickets,
      cost: 3200,
      dueInDays: 30,
      assignedTo: StoreDemoIds.ana,
    );
    await _item(
      list: l,
      position: 3,
      text: _s.vaticanTour,
      cost: 5600,
      dueInDays: 30,
      assignedTo: StoreDemoIds.ana,
    );
    await _item(
      list: l,
      position: 4,
      text: _s.trastevereDinner,
      dueInDays: 38,
      assignedTo: StoreDemoIds.luka,
    );
    await _item(
      list: l,
      position: 5,
      text: _s.travelAdapters,
      cost: 1200,
      dueInDays: 35,
    );
  }

  Future<void> _tx({
    required String id,
    required TransactionType type,
    required int amount,
    required Payer paidBy,
    required DateTime on,
    String? category,
    String? fund,
    String? note,
    DateTime? createdAt,
  }) {
    final DateTime created = createdAt ?? on.add(const Duration(hours: 12));
    return _db.financeDao.upsertTransaction(
      TransactionsCompanion.insert(
        id: id,
        partnershipId: StoreDemoIds.partnership,
        createdBy: paidBy == Payer.user2 ? StoreDemoIds.luka : StoreDemoIds.ana,
        createdAt: created,
        updatedAt: created,
        amount: amount,
        type: type,
        paidBy: paidBy,
        occurredOn: on,
        categoryId: Value(category),
        fundId: Value(fund),
        note: Value(note),
      ),
    );
  }

  Future<void> _expenses() async {
    // Day of this month, never after today.
    DateTime thisMonth(int d) =>
        DateTime(_now.year, _now.month, d > _now.day ? _now.day : d);
    DateTime lastMonth(int d) => DateTime(_now.year, _now.month - 1, d);

    // (day, category, cents, payer). Ana 405,20, Luka 259,60 here plus
    // today's 60,00 below = 319,60; half the 85,60 gap is the 42,80 owed.
    final List<(int, String, int, Payer)> current = [
      (2, StoreDemoIds.catGroceries, 8640, Payer.user1),
      (3, StoreDemoIds.catGroceries, 5220, Payer.user2),
      (4, StoreDemoIds.catEatingOut, 6200, Payer.user1),
      (5, StoreDemoIds.catEatingOut, 4860, Payer.user2),
      (6, StoreDemoIds.catTransport, 4500, Payer.user1),
      (8, StoreDemoIds.catFun, 3600, Payer.user2),
      (9, StoreDemoIds.catGifts, 7800, Payer.user1),
      (10, StoreDemoIds.catHome, 9480, Payer.user2),
      (11, StoreDemoIds.catHome, 12000, Payer.user1),
      (12, StoreDemoIds.catTransport, 2800, Payer.user2),
      (13, StoreDemoIds.catFun, 1380, Payer.user1),
    ];
    for (int i = 0; i < current.length; i++) {
      final (int d, String cat, int cents, Payer p) = current[i];
      await _tx(
        id: 'demo-tx-m0-$i',
        type: TransactionType.expense,
        amount: cents,
        paidBy: p,
        on: thisMonth(d),
        category: cat,
      );
    }
    // Luka's expense from this morning, shown in Home's activity.
    await _tx(
      id: 'demo-tx-m0-luka-today',
      type: TransactionType.expense,
      amount: 6000,
      paidBy: Payer.user2,
      on: _today,
      category: StoreDemoIds.catEatingOut,
      note: _s.lunchNote,
      createdAt: _ago(const Duration(minutes: 90)),
    );

    // Last month: Ana 382,80, Luka 320,80; Luka settled the 31,00 gap.
    final List<(int, String, int, Payer)> previous = [
      (3, StoreDemoIds.catGroceries, 9860, Payer.user1),
      (4, StoreDemoIds.catGroceries, 7120, Payer.user2),
      (6, StoreDemoIds.catEatingOut, 7600, Payer.user1),
      (9, StoreDemoIds.catEatingOut, 8400, Payer.user2),
      (12, StoreDemoIds.catGifts, 6420, Payer.user1),
      (15, StoreDemoIds.catTransport, 4560, Payer.user2),
      (17, StoreDemoIds.catFun, 5800, Payer.user1),
      (21, StoreDemoIds.catHome, 8600, Payer.user1),
      (23, StoreDemoIds.catHome, 12000, Payer.user2),
    ];
    for (int i = 0; i < previous.length; i++) {
      final (int d, String cat, int cents, Payer p) = previous[i];
      await _tx(
        id: 'demo-tx-m1-$i',
        type: TransactionType.expense,
        amount: cents,
        paidBy: p,
        on: lastMonth(d),
        category: cat,
      );
    }
  }

  /// Rent plus three subscriptions, so the Recurring screen shows its
  /// summary, both groups and a countdown.
  Future<void> _recurring() async {
    final DateTime today = DateTime(_now.year, _now.month, _now.day);
    final DateTime at = _ago(const Duration(days: 90));
    final List<(String, String, String, int, Payer, Frequency, DateTime, bool)>
    rows = [
      (
        'demo-rule-rent',
        _s.ruleRent,
        StoreDemoIds.catHome,
        65000,
        Payer.shared,
        Frequency.monthly,
        DateTime(_now.year, _now.month + 1),
        false,
      ),
      (
        'demo-rule-streaming',
        _s.ruleStreaming,
        StoreDemoIds.catFun,
        1299,
        Payer.user1,
        Frequency.monthly,
        today.add(const Duration(days: 6)),
        true,
      ),
      (
        'demo-rule-music',
        _s.ruleMusic,
        StoreDemoIds.catFun,
        1099,
        Payer.user2,
        Frequency.monthly,
        today.add(const Duration(days: 2)),
        true,
      ),
      (
        'demo-rule-gym',
        _s.ruleGym,
        StoreDemoIds.catFun,
        39900,
        Payer.shared,
        Frequency.yearly,
        today.add(const Duration(days: 40)),
        true,
      ),
    ];
    for (final (id, note, category, amount, payer, frequency, next, sub)
        in rows) {
      await _db.recurringRulesDao.upsertRule(
        RecurringRulesCompanion.insert(
          id: id,
          partnershipId: StoreDemoIds.partnership,
          createdBy: StoreDemoIds.ana,
          createdAt: at,
          updatedAt: at,
          amount: amount,
          type: TransactionType.expense,
          categoryId: Value(category),
          paidBy: payer,
          note: Value(note),
          frequency: frequency,
          nextRunOn: next,
          isSubscription: Value(sub),
        ),
      );
    }
  }

  Future<void> _funds() async {
    final DateTime made = _ago(const Duration(days: 110));
    await _db.financeDao.upsertFund(
      FundsCompanion.insert(
        id: StoreDemoIds.romeFund,
        partnershipId: StoreDemoIds.partnership,
        createdBy: StoreDemoIds.ana,
        createdAt: made,
        updatedAt: made,
        name: _s.romeFund,
        icon: '✈️',
        targetAmount: const Value(150000),
        deadline: Value(DateTime(_today.year, _today.month + 4, _today.day)),
      ),
    );
    await _db.financeDao.upsertFund(
      FundsCompanion.insert(
        id: StoreDemoIds.sofaFund,
        partnershipId: StoreDemoIds.partnership,
        createdBy: StoreDemoIds.luka,
        createdAt: made,
        updatedAt: made,
        name: _s.sofaFund,
        icon: '🛋️',
      ),
    );
    // 62 % of 1.500,00 = 930,00.
    final List<(int, int)> rome = [
      (100, 30000),
      (75, 20000),
      (50, 15000),
      (30, 18000),
      (10, 10000),
    ];
    for (int i = 0; i < rome.length; i++) {
      await _tx(
        id: 'demo-dep-rome-$i',
        type: TransactionType.fundDeposit,
        amount: rome[i].$2,
        paidBy: i.isEven ? Payer.user1 : Payer.user2,
        on: _day(-rome[i].$1),
        fund: StoreDemoIds.romeFund,
      );
    }
    final List<(int, int)> sofa = [(60, 15000), (35, 10000), (8, 9500)];
    for (int i = 0; i < sofa.length; i++) {
      await _tx(
        id: 'demo-dep-sofa-$i',
        type: TransactionType.fundDeposit,
        amount: sofa[i].$2,
        paidBy: i.isEven ? Payer.user2 : Payer.user1,
        on: _day(-sofa[i].$1),
        fund: StoreDemoIds.sofaFund,
      );
    }
  }

  Future<void> _event({
    required String id,
    required String title,
    required DateTime starts,
    DateTime? ends,
    bool allDay = false,
    RepeatRule repeat = RepeatRule.never,
    bool pinned = false,
    String? location,
    String createdBy = StoreDemoIds.ana,
    DateTime? createdAt,
  }) {
    final DateTime created = createdAt ?? _ago(const Duration(days: 20));
    return _db.eventsDao.upsertEvent(
      EventsCompanion.insert(
        id: id,
        partnershipId: StoreDemoIds.partnership,
        createdBy: createdBy,
        createdAt: created,
        updatedAt: created,
        title: title,
        startsAt: allDay ? calendarDateToStorage(starts) : starts,
        endsAt: Value(
          ends == null ? null : (allDay ? calendarDateToStorage(ends) : ends),
        ),
        allDay: Value(allDay),
        repeatRule: Value(repeat),
        isPinned: Value(pinned),
        location: Value(location),
      ),
    );
  }

  Future<void> _events() async {
    // Luka added the dinner a few hours ago.
    await _event(
      id: 'demo-event-dinner',
      title: _s.dinnerEvent,
      starts: DateTime(_today.year, _today.month, _today.day + 2, 19),
      ends: DateTime(_today.year, _today.month, _today.day + 2, 21),
      location: _s.dinnerLocation,
      createdBy: StoreDemoIds.luka,
      createdAt: _ago(const Duration(hours: 3)),
    );
    // Three all-day days, ~6 weeks out; the end is the last day.
    await _event(
      id: 'demo-event-rome',
      title: _s.romeEvent,
      starts: _day(42),
      ends: _day(44),
      allDay: true,
      pinned: true,
    );
    // Same calendar day in 20 days, every year since 2022.
    final DateTime next = _day(20);
    await _event(
      id: 'demo-event-anniversary',
      title: _s.anniversaryEvent,
      starts: DateTime(2022, next.month, next.day),
      ends: DateTime(2022, next.month, next.day),
      allDay: true,
      repeat: RepeatRule.yearly,
    );
    // Weekly on tomorrow's weekday; the series starts four weeks back.
    final DateTime gym = _day(-27);
    await _event(
      id: 'demo-event-gym',
      title: _s.gymEvent,
      starts: DateTime(gym.year, gym.month, gym.day, 18, 30),
      ends: DateTime(gym.year, gym.month, gym.day, 19, 30),
      repeat: RepeatRule.weekly,
    );
  }
}
