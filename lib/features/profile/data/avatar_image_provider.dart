import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'avatar_image_loader.dart';

/// An [ImageProvider] for a photo in the private `avatars` bucket, keyed by
/// its object [path]. Flutter's image cache keeps the decoded photo under
/// that key, so rebuilds never refetch, and [AvatarImageLoader] keeps the
/// bytes on disk.
@immutable
class AvatarImageProvider extends ImageProvider<AvatarImageProvider> {
  const AvatarImageProvider(this.path, this._loader);

  final String path;
  final AvatarImageLoader _loader;

  @override
  Future<AvatarImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<AvatarImageProvider>(this);

  @override
  ImageStreamCompleter loadImage(
    AvatarImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _decode(decode),
      scale: 1,
      debugLabel: path,
    );
  }

  Future<ui.Codec> _decode(ImageDecoderCallback decode) async {
    final ui.ImmutableBuffer buffer = await ui.ImmutableBuffer.fromUint8List(
      await _loader.load(path),
    );
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) =>
      other is AvatarImageProvider && other.path == path;

  @override
  int get hashCode => path.hashCode;

  @override
  String toString() => 'AvatarImageProvider($path)';
}
