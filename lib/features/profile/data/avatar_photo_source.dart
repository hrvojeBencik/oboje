import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../../attachments/data/photo_picker.dart';
import 'avatar_image_processor.dart';
import 'remote_photo_fetcher.dart';

/// Where a new profile photo comes from, already cropped to a square and
/// downsized to the JPEG that gets uploaded (see [AvatarImageProcessor]).
@lazySingleton
class AvatarPhotoSource {
  AvatarPhotoSource(this._picker, this._fetcher);

  final PhotoPicker _picker;
  final RemotePhotoFetcher _fetcher;

  /// Lets the user take or choose a photo; `null` when they cancel.
  Future<Uint8List?> pick(ImageSource source) async {
    final XFile? file = await _picker.pick(source);
    if (file == null) return null;
    return AvatarImageProcessor.process(await file.readAsBytes());
  }

  /// The photo at [url] (the sign-in provider's).
  Future<Uint8List> fetch(String url) async =>
      AvatarImageProcessor.process(await _fetcher.fetch(url));
}
