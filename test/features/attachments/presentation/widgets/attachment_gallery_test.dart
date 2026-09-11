import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/attachments/domain/entities/attachment.dart';
import 'package:twogether_app/features/attachments/presentation/widgets/add_photo_tile.dart';
import 'package:twogether_app/features/attachments/presentation/widgets/attachment_gallery.dart';
import 'package:twogether_app/features/attachments/presentation/widgets/attachment_thumb.dart';

void main() {
  Attachment attachment(String id, int position) => Attachment(
    id: id,
    parentType: AttachmentParent.listItem,
    parentId: 'item1',
    width: 100,
    height: 100,
    position: position,
  );

  // See `lists_screen_test.dart` for why the tree is disposed explicitly
  // at the end of each test instead of relying on automatic teardown.
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('renders one AttachmentThumb per attachment plus one '
      'AddPhotoTile', (tester) async {
    final attachments = [
      attachment('a', 0),
      attachment('b', 1),
      attachment('c', 2),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AttachmentGallery(
            attachments: attachments,
            fileFor: (_) async => null,
            onAddPhoto: (_) async {},
            onRemove: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(AttachmentThumb), findsNWidgets(3));
    expect(find.byType(AddPhotoTile), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('with no attachments, only the AddPhotoTile renders', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AttachmentGallery(
            attachments: const [],
            fileFor: (_) async => null,
            onAddPhoto: (_) async {},
            onRemove: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(AttachmentThumb), findsNothing);
    expect(find.byType(AddPhotoTile), findsOneWidget);

    await disposeTree(tester);
  });
}
