import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';

/// Downloads the photo a sign-in provider (Google) holds for the account.
/// `HttpRemotePhotoFetcher` for [Environment.prod]; `FakeRemotePhotoFetcher`
/// (`core/testing/fake_remote_photo_fetcher.dart`) for [Environment.test].
abstract class RemotePhotoFetcher {
  /// The bytes at [url]. Throws when it cannot be fetched.
  Future<Uint8List> fetch(String url);
}

@LazySingleton(as: RemotePhotoFetcher, env: [Environment.prod])
class HttpRemotePhotoFetcher implements RemotePhotoFetcher {
  static const Duration _timeout = Duration(seconds: 15);
  static const int _maxBytes = 5 * 1024 * 1024;

  @override
  Future<Uint8List> fetch(String url) async {
    final Uri uri = Uri.parse(url);
    if (uri.scheme != 'https') {
      throw ArgumentError.value(url, 'url', 'must be https');
    }
    final HttpClient client = HttpClient()..connectionTimeout = _timeout;
    try {
      final HttpClientRequest request = await client.getUrl(uri);
      final HttpClientResponse response = await request.close().timeout(
        _timeout,
      );
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('status ${response.statusCode}', uri: uri);
      }
      final BytesBuilder bytes = BytesBuilder(copy: false);
      await for (final List<int> chunk in response.timeout(_timeout)) {
        bytes.add(chunk);
        if (bytes.length > _maxBytes) {
          throw HttpException('photo too large', uri: uri);
        }
      }
      return bytes.takeBytes();
    } finally {
      client.close(force: true);
    }
  }
}
