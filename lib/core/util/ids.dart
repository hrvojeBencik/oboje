import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A new random (v4) id, used for every locally-created row before it is
/// synced.
String newId() => _uuid.v4();

/// A stable (v5, name-based) id derived from [namespaceSeed] and [name].
///
/// Same inputs always produce the same id, on any device. Used where two
/// partners' devices can independently derive a row for the same logical
/// occurrence (e.g. materializing a recurring rule's due date) and must
/// converge on one id rather than racing to create two — see
/// `DriftFinanceRepository.materializeDueRules`, which passes the
/// recurring rule's id as [namespaceSeed] and the occurrence date as
/// [name].
String deterministicId(String namespaceSeed, String name) =>
    _uuid.v5(Namespace.url.value, '$namespaceSeed:$name');
