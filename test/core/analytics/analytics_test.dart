import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart' show Payer, TransactionType;
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/auth/domain/usecases/send_password_reset_use_case.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_in_with_apple_use_case.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_in_with_email_use_case.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_in_with_google_use_case.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_up_with_email_use_case.dart';
import 'package:oboje_app/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/domain/usecases/add_transaction_use_case.dart';
import 'package:oboje_app/features/lists/domain/entities/list_item.dart';
import 'package:oboje_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:oboje_app/features/lists/domain/usecases/add_item_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/set_checked_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/update_item_use_case.dart';
import 'package:oboje_app/features/shortcuts/domain/app_action.dart';
import 'package:oboje_app/features/shortcuts/domain/app_action_analytics.dart';

class _MockListsRepository extends Mock implements ListsRepository {}

class _MockFinanceRepository extends Mock implements FinanceRepository {}

class _MockSignInWithApple extends Mock implements SignInWithAppleUseCase {}

class _MockSignInWithGoogle extends Mock implements SignInWithGoogleUseCase {}

class _MockSignInWithEmail extends Mock implements SignInWithEmailUseCase {}

class _MockSignUpWithEmail extends Mock implements SignUpWithEmailUseCase {}

class _MockSendPasswordReset extends Mock implements SendPasswordResetUseCase {}

class _MockSignOut extends Mock implements SignOutUseCase {}

void main() {
  late List<AnalyticsRecord> recorded;

  setUp(() {
    recorded = <AnalyticsRecord>[];
    Analytics.debugRecorder = recorded.add;
  });

  tearDown(() => Analytics.debugRecorder = null);

  test('is off without a PULSE_APP_KEY, and tracking is a safe no-op', () {
    expect(Analytics.isEnabled, isFalse);
    expect(Analytics.optedOut, isFalse);
    expect(Analytics.navigatorObservers(), isEmpty);
    Analytics.track(AnalyticsEvent.itemAdded);
    expect(recorded.single.type, 'item.added');
  });

  group('use cases', () {
    late _MockListsRepository repository;

    setUp(() => repository = _MockListsRepository());

    test('AddItemUseCase records item.added after the item is saved', () async {
      when(() => repository.addItem('l1', 'Milk')).thenAnswer(
        (_) async => ListItem(
          id: 'i1',
          listId: 'l1',
          text: 'Milk',
          isChecked: false,
          position: 0,
          createdBy: 'u1',
          updatedAt: DateTime(2026),
        ),
      );

      await AddItemUseCase(repository)('l1', 'Milk');

      expect(recorded.single.type, AnalyticsEvent.itemAdded);
      // Never the text the user typed.
      expect(recorded.single.props, isNull);
    });

    test('a failed save records nothing', () async {
      when(() => repository.setChecked('i1', true))
          .thenThrow(Exception('offline'));

      await expectLater(
        SetCheckedUseCase(repository)('i1', true),
        throwsException,
      );
      expect(recorded, isEmpty);
    });

    test('UpdateItemUseCase names the field, never its value', () async {
      when(
        () => repository.updateItem(
          'i1',
          description: 'secret note',
          text: any(named: 'text'),
          url: any(named: 'url'),
          dueDate: any(named: 'dueDate'),
          clearDueDate: any(named: 'clearDueDate'),
          estimatedCost: any(named: 'estimatedCost'),
          clearEstimatedCost: any(named: 'clearEstimatedCost'),
          assignedTo: any(named: 'assignedTo'),
          clearAssignee: any(named: 'clearAssignee'),
        ),
      ).thenAnswer((_) async {});

      await UpdateItemUseCase(repository)('i1', description: 'secret note');

      expect(recorded.single.type, AnalyticsEvent.itemUpdated);
      expect(recorded.single.props, <String, Object?>{'field': 'description'});
    });

    test('AddTransactionUseCase records transaction.added without stale split prop', () async {
      final _MockFinanceRepository finance = _MockFinanceRepository();
      final DateTime date = DateTime(2026, 12, 10);
      when(
        () => finance.addTransaction(
          amount: 1250,
          type: TransactionType.expense,
          categoryId: 'c1',
          fundId: null,
          paidBy: Payer.user1,
          occurredOn: date,
          user1ShareBps: 5000,
          note: 'Coffee',
          sourceItemId: null,
        ),
      ).thenAnswer(
        (_) async => Transaction(
          id: 't1',
          amount: 1250,
          type: TransactionType.expense,
          categoryId: 'c1',
          paidBy: Payer.user1,
          occurredOn: date,
          note: 'Coffee',
          createdBy: 'u1',
          updatedAt: date,
        ),
      );

      await AddTransactionUseCase(finance)(
        amount: 1250,
        type: TransactionType.expense,
        categoryId: 'c1',
        paidBy: Payer.user1,
        occurredOn: date,
        note: 'Coffee',
      );

      expect(recorded.single.type, AnalyticsEvent.transactionAdded);
      expect(recorded.single.props, <String, Object?>{
        'type': 'expense',
        'paidBy': 'user1',
        'category': true,
        'fund': false,
        'note': true,
        'fromList': false,
      });
      expect(recorded.single.props!.containsKey('split'), isFalse);
    });
  });

  group('AuthCubit', () {
    AuthCubit build(_MockSignInWithApple apple) => AuthCubit(
      apple,
      _MockSignInWithGoogle(),
      _MockSignInWithEmail(),
      _MockSignUpWithEmail(),
      _MockSendPasswordReset(),
      _MockSignOut(),
    );

    test('records started then succeeded with the method', () async {
      final _MockSignInWithApple apple = _MockSignInWithApple();
      when(apple.call).thenAnswer((_) async {});

      await build(apple).signInWithApple();

      expect(recorded.map((AnalyticsRecord r) => r.type), <String>[
        AnalyticsEvent.authStarted,
        AnalyticsEvent.authSucceeded,
      ]);
      expect(recorded.last.props, <String, Object?>{
        'method': 'apple',
        'mode': 'sign_in',
      });
    });

    test('a cancelled sign-in is recorded as cancelled, not failed', () async {
      final _MockSignInWithApple apple = _MockSignInWithApple();
      when(apple.call).thenThrow(const AuthFailure(null, cancelled: true));

      await build(apple).signInWithApple();

      expect(recorded.last.type, AnalyticsEvent.authCancelled);
    });

    test('a failed sign-in is recorded with its reason only', () async {
      final _MockSignInWithApple apple = _MockSignInWithApple();
      const AuthFailure failure = AuthFailure('Text', reason: 'apple_unknown');
      when(apple.call).thenThrow(failure);

      await build(apple).signInWithApple();

      expect(recorded.last.type, AnalyticsEvent.authFailed);
      expect(recorded.last.props, <String, Object?>{
        'method': 'apple',
        'mode': 'sign_in',
        'reason': 'apple_unknown',
      });
    });
  });

  test('app actions are named without runtimeType', () {
    trackAppAction(const StartShoppingAction(), source: 'quick_action');
    expect(recorded.single.props, <String, Object?>{
      'source': 'quick_action',
      'action': 'start_shopping',
    });
  });
}
