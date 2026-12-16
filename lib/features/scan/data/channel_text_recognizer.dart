import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../domain/recognized_line.dart';
import '../domain/text_recognizer.dart';

/// [TextRecognizer] over the `dev.hrvojebencik.oboje/text_recognition`
/// method channel: Apple Vision on iOS (ios/Runner/TextRecognition.swift),
/// Google ML Kit on Android (TextRecognition.kt). Everything runs on the
/// device; the photo is never sent anywhere.
@LazySingleton(as: TextRecognizer, env: [Environment.prod])
class ChannelTextRecognizer implements TextRecognizer {
  static const MethodChannel _channel = MethodChannel(
    'dev.hrvojebencik.oboje/text_recognition',
  );

  @override
  Future<List<RecognizedLine>> recognize(String imagePath) =>
      _invoke(imagePath);

  @override
  Future<List<RecognizedLine>> recognizeList(String imagePath) =>
      _invoke(<String, Object?>{'path': imagePath, 'mode': 'list'});

  Future<List<RecognizedLine>> _invoke(Object arguments) async {
    final List<Object?>? raw = await _channel.invokeListMethod<Object?>(
      'recognize',
      arguments,
    );
    return <RecognizedLine>[
      for (final Object? line in raw ?? const <Object?>[])
        if (line is Map<Object?, Object?>) RecognizedLine.fromMap(line),
    ];
  }
}
