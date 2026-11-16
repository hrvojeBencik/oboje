import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/share/invite_sharer.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/pairing/domain/entities/partnership.dart';
import 'package:twogether_app/features/pairing/presentation/bloc/pairing_cubit.dart';
import 'package:twogether_app/features/pairing/presentation/bloc/pairing_state.dart';
import 'package:twogether_app/features/pairing/presentation/widgets/pairing_waiting_view.dart';

class _MockPairingCubit extends MockCubit<PairingState>
    implements PairingCubit {}

class _FakeSharer implements InviteSharer {
  final List<String> messages = [];
  final List<Rect?> origins = [];

  @override
  Future<void> share(String text, {Rect? origin}) async {
    messages.add(text);
    origins.add(origin);
  }
}

void main() {
  final Partnership pending = Partnership(
    id: 'p1',
    user1Id: 'u1',
    inviteCode: 'K7M4PQ',
    inviteExpiresAt: DateTime(2030),
    status: PartnershipStatus.pending,
    currency: 'EUR',
  );

  late _FakeSharer sharer;

  setUp(() => sharer = _FakeSharer());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider<PairingCubit>.value(
            value: _MockPairingCubit(),
            child: PairingWaitingView(pending: pending, sharer: sharer),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'Share invite opens the share sheet with a message holding the code '
    'and an anchor rect',
    (tester) async {
      await pump(tester);

      await tester.tap(find.text('Share invite'));
      await tester.pump();

      expect(sharer.messages, hasLength(1));
      expect(sharer.messages.single, contains('K7M4PQ'));
      expect(sharer.messages.single, contains('Oboje'));
      expect(sharer.origins.single, isNotNull);
      expect(sharer.origins.single!.isEmpty, isFalse);
    },
  );

  testWidgets('Copy code stays available and copies the code', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pump(tester);

    await tester.tap(find.text('Copy code'));
    await tester.pump();

    expect(copied, 'K7M4PQ');
    expect(sharer.messages, isEmpty);
  });
}
