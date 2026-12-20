import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/scan/data/channel_text_recognizer.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel(
    'dev.hrvojebencik.oboje/text_recognition',
  );
  final ChannelTextRecognizer recognizer = ChannelTextRecognizer();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('invokes recognize with image path and parses returned maps', () async {
    String? receivedPath;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          expect(call.method, 'recognize');
          receivedPath = call.arguments as String?;
          return <Object?>[
            <Object?, Object?>{
              'text': 'TOTAL 12,50',
              'left': 0.1,
              'top': 0.8,
              'width': 0.5,
              'height': 0.04,
            },
            'not-a-map',
          ];
        });

    final List<RecognizedLine> lines = await recognizer.recognize('/tmp/a.jpg');

    expect(receivedPath, '/tmp/a.jpg');
    expect(lines, hasLength(1));
    expect(lines.single.text, 'TOTAL 12,50');
    expect(lines.single.left, 0.1);
    expect(lines.single.top, 0.8);
  });

  test(
    'recognizeList asks for the list mode and keeps passes and candidates',
    () async {
      Object? received;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            expect(call.method, 'recognize');
            received = call.arguments;
            return <Object?>[
              <Object?, Object?>{
                'text': 'mIeko',
                'left': 0.1,
                'top': 0.2,
                'width': 0.3,
                'height': 0.05,
                'confidence': 0.5,
                'pass': 1,
                'candidates': <Object?>['mIeko', 'mleko', ''],
              },
            ];
          });

      final List<RecognizedLine> lines = await recognizer.recognizeList(
        '/tmp/list.jpg',
      );

      expect(received, <String, Object?>{
        'path': '/tmp/list.jpg',
        'mode': 'list',
      });
      expect(lines.single.pass, 1);
      expect(lines.single.confidence, 0.5);
      expect(lines.single.candidates, <String>['mIeko', 'mleko']);
    },
  );

  test(
    'propagates PlatformException from native recognition failure',
    () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            throw PlatformException(
              code: 'recognition_failed',
              message: 'OutOfMemoryError',
            );
          });

      await expectLater(
        recognizer.recognize('/tmp/bad.jpg'),
        throwsA(
          isA<PlatformException>().having(
            (PlatformException e) => e.code,
            'code',
            'recognition_failed',
          ),
        ),
      );
    },
  );
}
