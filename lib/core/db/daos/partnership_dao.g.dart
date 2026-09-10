// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partnership_dao.dart';

// ignore_for_file: type=lint
mixin _$PartnershipDaoMixin on DatabaseAccessor<AppDatabase> {
  $PartnershipsTable get partnerships => attachedDatabase.partnerships;
  $ProfilesTable get profiles => attachedDatabase.profiles;
  PartnershipDaoManager get managers => PartnershipDaoManager(this);
}

class PartnershipDaoManager {
  final _$PartnershipDaoMixin _db;
  PartnershipDaoManager(this._db);
  $$PartnershipsTableTableManager get partnerships =>
      $$PartnershipsTableTableManager(_db.attachedDatabase, _db.partnerships);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db.attachedDatabase, _db.profiles);
}
