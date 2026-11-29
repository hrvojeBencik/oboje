import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/testing/fake_profile_repository.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/settings/presentation/widgets/settings_profile_section.dart';
import 'package:oboje_app/shared/widgets/avatar_scope.dart';

class _Images extends ChangeNotifier implements AvatarImages {
  _Images({this.mine});

  @override
  ImageProvider? mine;

  @override
  ImageProvider? get partner => null;
}

void main() {
  const Profile profile = Profile(userId: 'test-user', displayName: 'Mia');
  late FakeProfileRepository repository;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    repository = getIt<ProfileRepository>() as FakeProfileRepository
      ..setProfile(profile);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpSection(WidgetTester tester, {bool hasPhoto = false}) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _Images images = _Images(
      mine: hasPhoto ? MemoryImage(Uint8List(0)) : null,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AvatarScope(
            images: images,
            child: const SettingsProfileSection(profile: profile),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mia'));
    await tester.pumpAndSettle();
  }

  testWidgets('without a photo the sheet offers add, not remove', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(find.text('Add photo'), findsOneWidget);
    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from library'), findsOneWidget);
    expect(find.text('Remove photo'), findsNothing);
  });

  testWidgets('with a photo the sheet offers change and remove, and remove '
      'clears it', (tester) async {
    await repository.setAvatar(Uint8List.fromList(<int>[1]));
    await pumpSection(tester, hasPhoto: true);

    expect(find.text('Change photo'), findsOneWidget);

    await tester.tap(find.text('Remove photo'));
    await tester.pumpAndSettle();

    expect(repository.avatar, isNull);
    expect(find.text('Take photo'), findsNothing);
  });
}
