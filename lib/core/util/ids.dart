import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A new random (v4) id, used for every locally-created row before it is
/// synced.
String newId() => _uuid.v4();
