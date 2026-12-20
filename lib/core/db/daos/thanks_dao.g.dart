// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'thanks_dao.dart';

// ignore_for_file: type=lint
mixin _$ThanksDaoMixin on DatabaseAccessor<AppDatabase> {
  $ThanksTable get thanks => attachedDatabase.thanks;
  ThanksDaoManager get managers => ThanksDaoManager(this);
}

class ThanksDaoManager {
  final _$ThanksDaoMixin _db;
  ThanksDaoManager(this._db);
  $$ThanksTableTableManager get thanks =>
      $$ThanksTableTableManager(_db.attachedDatabase, _db.thanks);
}
