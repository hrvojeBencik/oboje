part of 'guest_space_service.dart';

/// One partnership-scoped synced table, read and written through the same
/// JSON shape the sync engine sends.
class _GuestTable {
  _GuestTable(this.name, this.rows, this.replace, this.delete);

  static _GuestTable of<T extends Table, D extends Insertable<D>>(
    AppDatabase db,
    TableInfo<T, D> table,
    Map<String, Object?> Function(D row) toJson,
    D Function(Map<String, Object?> json) fromJson,
  ) {
    Expression<bool> byId(T t, String id) =>
        (table.columnsByName['id']! as GeneratedColumn<String>).equals(id);
    return _GuestTable(
      table.actualTableName,
      (String partnershipId) async => <Map<String, Object?>>[
        for (final D row in await db.select(table).get())
          if (toJson(row)['partnership_id'] == partnershipId) toJson(row),
      ],
      (Map<String, Object?> json) async {
        D row = fromJson(json);
        // Device-only, so it is not part of the JSON.
        if (row case final AttachmentRow moved) {
          final AttachmentRow? old = await (db.select(
            db.attachments,
          )..where((t) => t.id.equals(moved.id))).getSingleOrNull();
          row = moved.copyWith(localPath: Value(old?.localPath)) as D;
        }
        await db.update(table).replace(row);
      },
      (String id) async {
        await (db.delete(table)..where((t) => byId(t, id))).go();
      },
    );
  }

  final String name;
  final Future<List<Map<String, Object?>>> Function(String partnershipId) rows;
  final Future<void> Function(Map<String, Object?> json) replace;
  final Future<void> Function(String id) delete;
}

/// Columns holding a user id.
const List<String> _userColumns = <String>[
  'created_by',
  'checked_by',
  'assigned_to',
  'to_user',
];

extension GuestAdoption on GuestSpaceService {
  /// Every table of `SyncEngine.syncedTables` except `partnerships`, in that
  /// order (a test fails when one is missing).
  List<_GuestTable> get _tables => <_GuestTable>[
    _GuestTable.of(
      _db,
      _db.lists,
      (ListRow r) => r.toRemoteJson(),
      RemoteJson.toListRow,
    ),
    _GuestTable.of(
      _db,
      _db.listItems,
      (ListItemRow r) => r.toRemoteJson(),
      RemoteJson.toListItemRow,
    ),
    _GuestTable.of(
      _db,
      _db.attachments,
      (AttachmentRow r) => r.toRemoteJson(),
      RemoteJson.toAttachmentRow,
    ),
    _GuestTable.of(
      _db,
      _db.categories,
      (CategoryRow r) => r.toRemoteJson(),
      RemoteJson.toCategoryRow,
    ),
    _GuestTable.of(
      _db,
      _db.funds,
      (FundRow r) => r.toRemoteJson(),
      RemoteJson.toFundRow,
    ),
    _GuestTable.of(
      _db,
      _db.transactions,
      (TransactionRow r) => r.toRemoteJson(),
      RemoteJson.toTransactionRow,
    ),
    _GuestTable.of(
      _db,
      _db.recurringRules,
      (RecurringRuleRow r) => r.toRemoteJson(),
      RemoteJson.toRecurringRuleRow,
    ),
    _GuestTable.of(
      _db,
      _db.events,
      (EventRow r) => r.toRemoteJson(),
      RemoteJson.toEventRow,
    ),
    _GuestTable.of(
      _db,
      _db.thanks,
      (ThanksRow r) => r.toRemoteJson(),
      RemoteJson.toThanksRow,
    ),
  ];

  /// The names of the tables [adopt] moves.
  @visibleForTesting
  List<String> get adoptedTables => [for (final t in _tables) t.name];

  /// Moves the guest space into [user]'s space [target]: rewrites the ids,
  /// matches categories by name and kind (as `join_partnership` does) and
  /// replaces the outbox with one upsert per row, for the sync engine to
  /// send. When the currencies differ and there is money, transactions and
  /// recurring rules stay behind.
  ///
  /// Reads [target]'s categories from the server first and throws, with
  /// nothing changed, when that fails. Returns false without changing
  /// anything when there is no guest space, or when [stillWanted] answers
  /// false by the time the database is free.
  Future<bool> adopt(
    AuthUser user,
    Partnership target, {
    bool Function()? stillWanted,
  }) async {
    final List<CategoryRow> targetCategories = [
      for (final change in await _remote.pullSince(
        'categories',
        target.id,
        null,
      ))
        RemoteJson.toCategoryRow(change.row),
    ];
    bool hadData = false;
    final bool adopted = await _db.transaction(() async {
      if (stillWanted != null && !stillWanted()) return false;
      final PartnershipRow? guest = await _partnershipRow();
      if (guest == null) return false;
      hadData = await hasData();
      await _moveRows(
        guest,
        user,
        target,
        targetCategories,
        moneyStays: guest.currency != target.currency && await hasMoney(),
      );
      await (_db.update(_db.phoneCalendarLinks)
            ..where((t) => t.partnershipId.equals(guest.id)))
          .write(PhoneCalendarLinksCompanion(partnershipId: Value(target.id)));
      await _deleteGuestRows(guest);
      // Pull timestamps and the guest marker go with the rest.
      await _db.delete(_db.syncState).go();
      await _db.syncStateDao.setOwnerUserId(user.id);
      await _db.syncStateDao.setSyncedPartnershipId(target.id);
      return true;
    });
    if (adopted && hadData) await _hints.claim(FirstRunGate.keyFor(user.id));
    return adopted;
  }

  Future<void> _moveRows(
    PartnershipRow guest,
    AuthUser user,
    Partnership target,
    List<CategoryRow> targetCategories, {
    required bool moneyStays,
  }) async {
    final Map<String, String> categoryIds = await _matchCategories(
      guest.id,
      targetCategories,
    );
    // Read everything before the first write: what stays behind decides what
    // happens to the rows pointing at it.
    final Map<_GuestTable, List<Map<String, Object?>>> rows = {
      for (final _GuestTable table in _tables)
        table: await table.rows(guest.id),
    };
    final Set<String> leftTransactions = <String>{
      if (moneyStays)
        for (final entry in rows.entries)
          if (entry.key.name == 'transactions')
            for (final row in entry.value) row['id']! as String,
    };
    await _db.delete(_db.outbox).go();
    // The server keeps the time a new row comes with, and other devices only
    // ask for rows changed since their last pull: with the original time a
    // partner would never get them.
    final String now = _clock.now().toUtc().toIso8601String();
    for (final MapEntry(key: table, value: tableRows) in rows.entries) {
      for (final Map<String, Object?> row in tableRows) {
        final String id = row['id']! as String;
        final bool staysBehind =
            row['deleted_at'] != null ||
            (table.name == 'categories' && categoryIds.containsKey(id)) ||
            (moneyStays &&
                (table.name == 'transactions' ||
                    table.name == 'recurring_rules')) ||
            (table.name == 'attachments' &&
                row['parent_type'] ==
                    enumNameToSnakeCase(AttachmentParent.transaction.name) &&
                leftTransactions.contains(row['parent_id']));
        if (staysBehind) {
          await table.delete(id);
          continue;
        }
        final Map<String, Object?> moved = <String, Object?>{
          ...row,
          'partnership_id': target.id,
          'updated_at': now,
          for (final String column in _userColumns)
            if (row[column] == guest.user1Id) column: user.id,
          if (categoryIds[row['category_id']] case final String categoryId)
            'category_id': categoryId,
          if (leftTransactions.contains(row['linked_transaction_id']))
            'linked_transaction_id': null,
          if (user.id == target.user2Id) ..._mirrored(row),
        };
        await table.replace(moved);
        await _db.outboxDao.enqueue(
          tableName: table.name,
          rowId: id,
          op: OutboxOp.upsert,
          payload: moved,
        );
      }
    }
    for (final CategoryRow category in targetCategories) {
      await _db.into(_db.categories).insertOnConflictUpdate(category);
    }
  }

  /// Guest category id to the id of the target's category of the same name
  /// (ignoring case) and kind, the oldest when there are several.
  Future<Map<String, String>> _matchCategories(
    String guestPartnershipId,
    List<CategoryRow> targetCategories,
  ) async {
    final List<CategoryRow> hosts =
        targetCategories.where((c) => c.deletedAt == null).toList()
          ..sort((a, b) {
            final int byAge = a.createdAt.compareTo(b.createdAt);
            return byAge != 0 ? byAge : a.id.compareTo(b.id);
          });
    final List<CategoryRow> mine = await (_db.select(
      _db.categories,
    )..where((t) => t.partnershipId.equals(guestPartnershipId))).get();
    final Map<String, String> matches = <String, String>{};
    for (final CategoryRow category in mine) {
      for (final CategoryRow host in hosts) {
        if (host.kind == category.kind &&
            host.name.toLowerCase() == category.name.toLowerCase()) {
          matches[category.id] = host.id;
          break;
        }
      }
    }
    return matches;
  }

  /// `paid_by` and `user1_share_bps` are relative to the partnership's
  /// user1; the guest was user1 and is user2 of the target.
  Map<String, Object?> _mirrored(Map<String, Object?> row) => <String, Object?>{
    if (row.containsKey('paid_by'))
      'paid_by': switch (row['paid_by']) {
        'user1' => 'user2',
        'user2' => 'shared',
        final Object? other => other,
      },
    if (row['user1_share_bps'] case final int bps)
      'user1_share_bps': 10000 - bps,
  };
}
