import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import '../../features/profile/data/remote_photo_fetcher.dart';

/// [RemotePhotoFetcher] for [Environment.test]: serves the bytes tests put
/// in [photos] by URL and fails for any other. `prod` uses
/// `HttpRemotePhotoFetcher` instead.
@LazySingleton(as: RemotePhotoFetcher, env: [Environment.test])
class FakeRemotePhotoFetcher implements RemotePhotoFetcher {
  final Map<String, Uint8List> photos = <String, Uint8List>{};

  @override
  Future<Uint8List> fetch(String url) async {
    final Uint8List? bytes = photos[url];
    if (bytes == null) throw StateError('no photo at $url');
    return bytes;
  }
}
