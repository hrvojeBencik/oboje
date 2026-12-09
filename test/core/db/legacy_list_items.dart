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

/// `recurring_rules` as it was at schema version 6 (before
/// `is_subscription`).
const String kRecurringRulesV6Sql = '''
  CREATE TABLE recurring_rules (
    id TEXT NOT NULL PRIMARY KEY,
    partnership_id TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    deleted_at INTEGER NULL,
    amount INTEGER NOT NULL,
    type TEXT NOT NULL,
    category_id TEXT NULL,
    fund_id TEXT NULL,
    paid_by TEXT NOT NULL,
    note TEXT NULL,
    frequency TEXT NOT NULL,
    next_run_on INTEGER NOT NULL,
    is_active INTEGER NOT NULL DEFAULT 1
  )
''';

/// `events` as it was at schema version 7 (before `is_personal`).
const String kEventsV7Sql = '''
  CREATE TABLE events (
    id TEXT NOT NULL PRIMARY KEY,
    partnership_id TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    deleted_at INTEGER NULL,
    title TEXT NOT NULL,
    starts_at INTEGER NOT NULL,
    ends_at INTEGER NULL,
    all_day INTEGER NOT NULL DEFAULT 0,
    location TEXT NULL,
    category TEXT NULL,
    reminder_minutes INTEGER NULL,
    repeat_rule TEXT NOT NULL DEFAULT 'never',
    repeat_until INTEGER NULL,
    is_pinned INTEGER NOT NULL DEFAULT 0
  )
''';

/// `partnerships` as it was at schema version 8 (before `monthly_budget_cents`).
const String kPartnershipsV8Sql = '''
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
    plus_until INTEGER NULL,
    plus_source TEXT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
  )
''';
