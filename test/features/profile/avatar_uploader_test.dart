import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/testing/fake_avatar_storage.dart';
import 'package:oboje_app/features/profile/data/avatar_uploader.dart';

void main() {
  late FakeAvatarStorage storage;
  late AvatarUploader uploader;
  final Uint8List jpeg = Uint8List.fromList(<int>[1, 2, 3]);

  setUp(() {
    storage = FakeAvatarStorage();
    uploader = AvatarUploader(storage);
  });

  group('replace', () {
    test('uploads into the user folder, commits the path, deletes the old '
        'object', () async {
      final String old = await storage.upload('u1', Uint8List(1));
      String? committed;

      await uploader.replace<void>(
        userId: 'u1',
        jpeg: jpeg,
        oldPath: old,
        commit: (String path) async => committed = path,
      );

      expect(committed, startsWith('u1/'));
      expect(storage.files.keys, <String>[committed!]);
      expect(storage.files[committed], jpeg);
    });

    test('without an old photo only uploads and commits', () async {
      await uploader.replace<void>(
        userId: 'u1',
        jpeg: jpeg,
        oldPath: null,
        commit: (_) async {},
      );
      expect(storage.files, hasLength(1));
    });

    test(
      'a failing commit removes the new object and keeps the old one',
      () async {
        final String old = await storage.upload('u1', Uint8List(1));

        await expectLater(
          uploader.replace<void>(
            userId: 'u1',
            jpeg: jpeg,
            oldPath: old,
            commit: (_) async => throw StateError('write failed'),
          ),
          throwsStateError,
        );

        expect(storage.files.keys, <String>[old]);
      },
    );

    test('a failing upload never reaches commit', () async {
      storage.failNext();
      bool committed = false;

      await expectLater(
        uploader.replace<void>(
          userId: 'u1',
          jpeg: jpeg,
          oldPath: null,
          commit: (_) async => committed = true,
        ),
        throwsStateError,
      );

      expect(committed, isFalse);
    });

    test('failing to delete the old object is not an error', () async {
      final String old = await storage.upload('u1', Uint8List(1));
      bool committed = false;

      await uploader.replace<void>(
        userId: 'u1',
        jpeg: jpeg,
        oldPath: old,
        commit: (_) async {
          committed = true;
          storage.failNext();
        },
      );

      expect(committed, isTrue);
    });
  });

  group('remove', () {
    test('commits, then deletes the object', () async {
      final String old = await storage.upload('u1', Uint8List(1));
      bool committed = false;

      await uploader.remove<void>(
        oldPath: old,
        commit: () async => committed = true,
      );

      expect(committed, isTrue);
      expect(storage.files, isEmpty);
    });

    test('a failing commit keeps the object', () async {
      final String old = await storage.upload('u1', Uint8List(1));

      await expectLater(
        uploader.remove<void>(
          oldPath: old,
          commit: () async => throw StateError('write failed'),
        ),
        throwsStateError,
      );

      expect(storage.files.keys, <String>[old]);
    });
  });
}
