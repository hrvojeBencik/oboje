/// Sync engine status surfaced to the UI via [AppSyncStatusBar].
///
/// Defined here in Task 5 for the shared widget library; driven by the
/// real `SyncEngine` (`core/sync/sync_engine.dart`) since Task 6:
/// `idle` when the outbox is empty and no rejection is outstanding,
/// `pending` while rows wait in the outbox, `error` after a rejected
/// outbox row until the next fully successful drain.
enum SyncStatus { idle, pending, error }
