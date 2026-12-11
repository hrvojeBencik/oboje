import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/testing/test_services.dart';
import 'package:oboje_app/features/calendar/presentation/phone_deletion_toasts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => configureDependencies(env: Environment.test));
  tearDown(() => getIt.reset());

  test('stopBackgroundServices also stops the phone deletion toasts', () async {
    final PhoneDeletionToasts toasts = getIt<PhoneDeletionToasts>()..start();
    expect(toasts.isRunning, isTrue);

    await stopBackgroundServices();

    expect(toasts.isRunning, isFalse);
  });
}
