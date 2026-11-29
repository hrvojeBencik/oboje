import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_avatar_storage.dart';
import 'package:oboje_app/features/profile/data/avatar_directory.dart';
import 'package:oboje_app/features/profile/data/avatar_image_loader.dart';
import 'package:oboje_app/features/profile/data/avatar_image_provider.dart';

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late FakeAvatarStorage storage;
  late Directory cache;
  late AvatarDirectory directory;

  ProfileRow row(String id, String? avatar) => ProfileRow(
    userId: id,
    displayName: id,
    avatarUrl: avatar,
    updatedAt: DateTime.utc(2026, 11, 29),
  );

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  setUp(() async {
    db = AppDatabase.forTesting();
    current = CurrentPartnership();
    storage = FakeAvatarStorage();
    cache = await Directory.systemTemp.createTemp('avatar_dir_');
    directory = AvatarDirectory(
      db,
      current,
      AvatarImageLoader(storage, cacheDirectory: () async => cache),
    );
  });

  tearDown(() async {
    directory.dispose();
    await db.close();
    await cache.delete(recursive: true);
  });

  void pair() => current.set(
    partnershipId: 'p1',
    userId: 'me',
    partnerId: 'she',
    currency: 'EUR',
  );

  test('has no photos without a partnership', () {
    expect(directory.mine, isNull);
    expect(directory.partner, isNull);
  });

  test('follows both profile rows and notifies on change', () async {
    await db.partnershipDao.applyRemoteProfile(row('me', 'me/a.jpg'));
    await db.partnershipDao.applyRemoteProfile(row('she', null));
    int notified = 0;
    directory.addListener(() => notified++);

    pair();
    await settle();

    expect((directory.mine! as AvatarImageProvider).path, 'me/a.jpg');
    expect(directory.partner, isNull);
    final int afterPairing = notified;

    await db.partnershipDao.applyRemoteProfile(row('she', 'she/b.jpg'));
    await settle();

    expect((directory.partner! as AvatarImageProvider).path, 'she/b.jpg');
    expect(notified, greaterThan(afterPairing));
  });

  test('forgets both photos when the partnership ends', () async {
    await db.partnershipDao.applyRemoteProfile(row('me', 'me/a.jpg'));
    await db.partnershipDao.applyRemoteProfile(row('she', 'she/b.jpg'));
    pair();
    await settle();
    expect(directory.partner, isNotNull);

    current.clear();
    await settle();

    expect(directory.mine, isNull);
    expect(directory.partner, isNull);
  });

  test('removes cached files of photos nobody shows any more', () async {
    storage.files['she/b.jpg'] = Uint8List.fromList(<int>[1]);
    final AvatarImageLoader loader = AvatarImageLoader(
      storage,
      cacheDirectory: () async => cache,
    );
    await loader.load('she/b.jpg');
    await db.partnershipDao.applyRemoteProfile(row('me', null));
    await db.partnershipDao.applyRemoteProfile(row('she', 'she/b.jpg'));
    pair();
    await settle();

    current.clear();
    await settle();

    final List<FileSystemEntity> left = Directory('${cache.path}/avatars')
        .listSync();
    expect(left, isEmpty);
  });
}
