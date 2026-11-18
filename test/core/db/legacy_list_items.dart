/// `partnerships` as it was at schema version 5 (before `plus_until`).
const String kPartnershipsV5Sql = '''
  CREATE TABLE partnerships (
    id TEXT NOT NULL PRIMARY KEY,
    user1_id TEXT NOT NULL,
    user2_id TEXT NULL,
    invite_code TEXT NOT NULL,
    invite_expires_at INTEGER NOT NULL,
    status TEXT NOT NULL,
    currency TEXT NOT NULL,
    connected_at INTEGER NULL,
    archived_at INTEGER NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
  )
''';

/// `list_items` as it was at schema version 4 (before `checked_by`), for
/// migration tests that start from an older version: the upgrade steps
/// run in sequence, so every table they touch must already exist.
const String kListItemsV4Sql = '''
  CREATE TABLE list_items (
    id TEXT NOT NULL PRIMARY KEY,
    partnership_id TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    deleted_at INTEGER NULL,
    list_id TEXT NOT NULL,
    text TEXT NOT NULL,
    is_checked INTEGER NOT NULL DEFAULT 0,
    checked_at INTEGER NULL,
    position INTEGER NOT NULL,
    description TEXT NULL,
    url TEXT NULL,
    due_date INTEGER NULL,
    estimated_cost INTEGER NULL,
    assigned_to TEXT NULL,
    is_purchased INTEGER NOT NULL DEFAULT 0,
    linked_transaction_id TEXT NULL
  )
''';
