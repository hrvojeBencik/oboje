import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../../features/attachments/data/photo_picker.dart';

/// [PhotoPicker] for [Environment.test]: every [pick] call writes a tiny
/// valid PNG to a system temp file and returns it (via `dart:io`'s
/// `Directory.systemTemp`, so no `path_provider` platform channel is
/// involved), giving `DriftAttachmentsRepository.addFromPicker` a real
/// file to copy and `decodeImageFromList` a real image to read dimensions
/// from. [cancelNext] makes the next call return `null` instead, as if
/// the user backed out of the picker. `prod` uses `ImagePickerPhotoPicker`
/// instead (see `features/attachments/data/photo_picker.dart`).
@LazySingleton(as: PhotoPicker, env: [Environment.test])
class FakePhotoPicker implements PhotoPicker {
  bool _cancelNext = false;
  int _counter = 0;

  /// The [ImageSource] the most recent [pick] call was made with.
  ImageSource? lastSource;

  /// Whether the most recent [pick] call asked for a scan-quality photo.
  bool lastForScan = false;

  /// Makes the next [pick] call return `null`. Consumed once.
  void cancelNext() => _cancelNext = true;

  @override
  Future<XFile?> pick(ImageSource source, {bool forScan = false}) async {
    lastSource = source;
    lastForScan = forScan;
    if (_cancelNext) {
      _cancelNext = false;
      return null;
    }
    final Directory dir = await Directory.systemTemp.createTemp(
      'fake_photo_picker_',
    );
    final File file = File('${dir.path}/photo_${_counter++}.png');
    await file.writeAsBytes(_tinyPng);
    return XFile(file.path);
  }
}

/// A minimal valid 1x1 transparent PNG, small enough to embed inline.
final List<int> _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8A'
  'AQUBAScY42YAAAAASUVORK5CYII=',
);
