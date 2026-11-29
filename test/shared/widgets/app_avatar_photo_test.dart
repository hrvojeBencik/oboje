import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/shared/widgets/app_avatar.dart';
import 'package:oboje_app/shared/widgets/avatar_scope.dart';

import 'theme_harness.dart';

final Uint8List _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8A'
  'AQUBAScY42YAAAAASUVORK5CYII=',
);

class _FakeImages extends ChangeNotifier implements AvatarImages {
  _FakeImages({this.mine, this.partner});

  @override
  ImageProvider? mine;

  @override
  ImageProvider? partner;

  void setMine(ImageProvider? value) {
    mine = value;
    notifyListeners();
  }
}

/// An image that never loads (offline, deleted object).
class _BrokenImage extends ImageProvider<_BrokenImage> {
  const _BrokenImage();

  @override
  Future<_BrokenImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_BrokenImage>(this);

  @override
  ImageStreamCompleter loadImage(_BrokenImage key, ImageDecoderCallback d) =>
      OneFrameImageStreamCompleter(Future<ImageInfo>.error(StateError('x')));
}

Future<void> _pump(
  WidgetTester tester,
  Widget avatar, {
  AvatarImages? images,
}) async {
  await pumpThemed(
    tester,
    images == null ? avatar : AvatarScope(images: images, child: avatar),
    brightness: Brightness.light,
  );
  // Let MemoryImage decode on the real event loop, then show the frame.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  final Finder photo = find.byKey(const Key('appAvatarPhoto'));

  testWidgets('without a scope the avatar is just initials', (tester) async {
    await _pump(tester, const AppAvatar(initials: 'M'));

    expect(find.text('M'), findsOneWidget);
    expect(photo, findsNothing);
  });

  testWidgets('a me avatar shows my photo above the initials', (tester) async {
    await _pump(
      tester,
      const AppAvatar(initials: 'M'),
      images: _FakeImages(mine: MemoryImage(_tinyPng)),
    );

    expect(photo, findsOneWidget);
    expect(find.text('M'), findsOneWidget);
  });

  testWidgets('a partner avatar shows the partner photo, not mine', (
    tester,
  ) async {
    await _pump(
      tester,
      const AppAvatar(initials: 'L', tone: AppAvatarTone.partner),
      images: _FakeImages(mine: MemoryImage(_tinyPng)),
    );

    expect(photo, findsNothing);
  });

  testWidgets('a neutral avatar never shows a photo', (tester) async {
    await _pump(
      tester,
      const AppAvatar(initials: '?', tone: AppAvatarTone.neutral),
      images: _FakeImages(
        mine: MemoryImage(_tinyPng),
        partner: MemoryImage(_tinyPng),
      ),
    );

    expect(photo, findsNothing);
  });

  testWidgets('falls back to the initials when the photo cannot load', (
    tester,
  ) async {
    await _pump(
      tester,
      const AppAvatar(initials: 'M'),
      images: _FakeImages(mine: const _BrokenImage()),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('M'), findsOneWidget);
    expect(
      find.descendant(of: photo, matching: find.byType(RawImage)),
      findsNothing,
    );
  });

  testWidgets('follows a photo being added and removed', (tester) async {
    final _FakeImages images = _FakeImages();
    await _pump(tester, const AppAvatar(initials: 'M'), images: images);
    expect(photo, findsNothing);

    images.setMine(MemoryImage(_tinyPng));
    await tester.pump();
    expect(photo, findsOneWidget);

    images.setMine(null);
    await tester.pump();
    expect(photo, findsNothing);
  });
}
