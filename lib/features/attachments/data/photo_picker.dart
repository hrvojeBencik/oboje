import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// Abstraction over `ImagePicker` so `DriftAttachmentsRepository` can be
/// unit-tested without a platform channel. `FakePhotoPicker`
/// (`core/testing/fake_photo_picker.dart`) is the [Environment.test]
/// double.
abstract class PhotoPicker {
  /// Picks a single photo from [source]. Returns `null` if the user
  /// cancelled.
  Future<XFile?> pick(ImageSource source);
}

/// [PhotoPicker] backed by `image_picker`. Downsizes to 1600px on the long
/// edge and re-encodes at 80% quality so uploads stay small.
@LazySingleton(as: PhotoPicker, env: [Environment.prod])
class ImagePickerPhotoPicker implements PhotoPicker {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<XFile?> pick(ImageSource source) {
    return _picker.pickImage(source: source, imageQuality: 80, maxWidth: 1600);
  }
}
