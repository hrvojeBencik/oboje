import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/testing/fake_avatar_storage.dart';
import 'package:oboje_app/features/profile/data/avatar_image_loader.dart';

void main() {
  late Directory root;
  late FakeAvatarStorage storage;
  late AvatarImageLoader loader;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('avatar_loader_');
    storage = FakeAvatarStorage();
    loader = AvatarImageLoader(storage, cacheDirectory: () async => root);
  });

  tearDown(() => root.delete(recursive: true));

  test('downloads once, then serves the file from disk', () async {
    storage.files['u1/a.jpg'] = Uint8List.fromList(<int>[9, 8, 7]);

    expect(await loader.load('u1/a.jpg'), <int>[9, 8, 7]);
    expect(await loader.load('u1/a.jpg'), <int>[9, 8, 7]);

    expect(storage.downloads, <String>['u1/a.jpg']);
  });

  test('a cached photo is still there offline', () async {
    storage.files['u1/a.jpg'] = Uint8List.fromList(<int>[1]);
    await loader.load('u1/a.jpg');
    storage.files.clear();

    expect(await loader.load('u1/a.jpg'), <int>[1]);
  });

  test('a failed download propagates', () {
    expect(loader.load('u1/missing.jpg'), throwsStateError);
  });

  test('works without a usable cache directory', () async {
    final AvatarImageLoader broken = AvatarImageLoader(
      storage,
      cacheDirectory: () async => throw const FileSystemException('no disk'),
    );
    storage.files['u1/a.jpg'] = Uint8List.fromList(<int>[5]);

    expect(await broken.load('u1/a.jpg'), <int>[5]);
  });

  test('retainOnly drops every other cached photo', () async {
    storage.files['u1/a.jpg'] = Uint8List.fromList(<int>[1]);
    storage.files['u2/b.jpg'] = Uint8List.fromList(<int>[2]);
    await loader.load('u1/a.jpg');
    await loader.load('u2/b.jpg');

    await loader.retainOnly(<String>{'u2/b.jpg'});
    storage.downloads.clear();
    await loader.load('u1/a.jpg');
    await loader.load('u2/b.jpg');

    expect(storage.downloads, <String>['u1/a.jpg']);
  });
}
