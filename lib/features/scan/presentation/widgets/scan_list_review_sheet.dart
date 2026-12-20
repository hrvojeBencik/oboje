import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../attachments/presentation/widgets/add_photo_tile.dart';
import '../../../attachments/data/photo_picker.dart';
import '../bloc/scan_list_cubit.dart';
import '../bloc/scan_list_state.dart';
import '../../domain/scan_feedback.dart';
import 'scan_feedback_prompt.dart';
import 'scan_list_item_row.dart';

final Expando<bool> _scanListPickingByNavigator = Expando<bool>(
  'scanListPicking',
);

/// Runs the Plus-gated "Scan a list" flow: opens the Camera / Library chooser,
/// picks a photo, runs on-device text recognition and presents
/// [ScanListReviewSheet] so the user can edit or untick items before adding
/// them to [listId]. The temporary photo is deleted immediately after
/// recognition and never uploaded or stored.
Future<int?> showScanListFlow(
  BuildContext context, {
  required String listId,
  String? listName,
}) async {
  final NavigatorState navigator = Navigator.of(context);
  if (_scanListPickingByNavigator[navigator] == true) return null;
  _scanListPickingByNavigator[navigator] = true;
  XFile? picked;
  bool pickedFromCamera = false;
  final AppLocalizations l10n = AppLocalizations.of(context);
  try {
    await choosePhotoSource(
      context,
      (bool fromCamera) async {
        pickedFromCamera = fromCamera;
        picked = await getIt<PhotoPicker>().pick(
          fromCamera ? ImageSource.camera : ImageSource.gallery,
          forScan: true,
        );
      },
      feature: PlusFeature.scan,
      title: l10n.scanListAction,
    );
  } finally {
    _scanListPickingByNavigator[navigator] = false;
  }
  final XFile? file = picked;
  if (file == null) return null;
  if (!context.mounted) {
    await deleteTempScanPhoto(file.path);
    return null;
  }
  return showScanListReviewSheet(
    context,
    listId: listId,
    listName: listName,
    picked: file,
    fromCamera: pickedFromCamera,
  );
}

/// Opens [ScanListReviewSheet] for an already-picked [picked] image. Resolves
/// with the number of items added, or `null` if cancelled.
Future<int?> showScanListReviewSheet(
  BuildContext context, {
  required String listId,
  String? listName,
  required XFile picked,
  bool fromCamera = false,
}) {
  final ScanListCubit cubit = getIt<ScanListCubit>(
    param1: listId,
    param2: listName,
  );
  unawaited(cubit.scanFile(picked, fromCamera: fromCamera));
  return showAppModalSheet<int>(
    context,
    useSafeArea: true,
    builder: (BuildContext _) => BlocProvider<ScanListCubit>.value(
      value: cubit,
      child: const ScanListReviewSheet(),
    ),
  ).whenComplete(() => unawaited(cubit.close()));
}

/// Modal review sheet showing the items recognised on a photo of a paper list:
/// editable rows with checkboxes (all ticked initially) and a full-width
/// "Add N items" button.
class ScanListReviewSheet extends StatefulWidget {
  const ScanListReviewSheet({super.key});

  @override
  State<ScanListReviewSheet> createState() => _ScanListReviewSheetState();
}

class _ScanListReviewSheetState extends State<ScanListReviewSheet> {
  bool _retrying = false;

  Future<void> _retryScan(BuildContext context) async {
    if (_retrying) return;
    _retrying = true;
    final ScanListCubit cubit = context.read<ScanListCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      await choosePhotoSource(
        context,
        (bool fromCamera) async {
          final XFile? picked = await getIt<PhotoPicker>().pick(
            fromCamera ? ImageSource.camera : ImageSource.gallery,
            forScan: true,
          );
          if (picked == null) return;
          if (cubit.isClosed) {
            await deleteTempScanPhoto(picked.path);
            return;
          }
          await cubit.scanFile(picked, fromCamera: fromCamera);
        },
        feature: PlusFeature.scan,
        title: l10n.scanListAction,
      );
    } finally {
      _retrying = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: BlocConsumer<ScanListCubit, ScanListState>(
          listener: (BuildContext context, ScanListState state) {
            if (state is ScanListAdded) {
              AppHaptics.success();
              Navigator.of(context).pop(state.count);
            } else if (state is ScanListReview && state.addFailed) {
              AppHaptics.error();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context).genericError),
                ),
              );
              context.read<ScanListCubit>().clearError();
            }
          },
          builder: (BuildContext context, ScanListState state) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.space3),
                  child: AppSheetGrabber(),
                ),
                _SheetHeader(showHint: state is ScanListReview),
                switch (state) {
                  ScanListReading() => const _ReadingBody(),
                  ScanListEmpty() => _EmptyBody(
                    scanSerial: context.read<ScanListCubit>().scanSerial,
                    onRetry: () => unawaited(_retryScan(context)),
                  ),
                  ScanListReview() => _ReviewBody(state: state),
                  ScanListAdded() => const _ReadingBody(),
                },
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.showHint});

  final bool showHint;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space6,
        AppSpacing.space3,
        AppSpacing.space3,
        AppSpacing.space3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.space1,
              children: [
                Text(l10n.scanListReviewTitle, style: context.textStyles.title),
                if (showHint)
                  Text(
                    l10n.scanListReviewHint,
                    style: context.textStyles.caption.copyWith(
                      color: c.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            key: const Key('scanListCloseButton'),
            tooltip: l10n.closeLabel,
            constraints: const BoxConstraints.tightFor(
              width: AppSizing.tapTarget,
              height: AppSizing.tapTarget,
            ),
            icon: Icon(Icons.close, color: c.text),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _ReadingBody extends StatelessWidget {
  const _ReadingBody();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      key: const Key('scanListReading'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space6,
        vertical: AppSpacing.space8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.space4,
        children: [
          const SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          Text(
            l10n.scanReading,
            style: context.textStyles.body.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({required this.scanSerial, required this.onRetry});

  final int scanSerial;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space6,
        AppSpacing.space4,
        AppSpacing.space6,
        AppSpacing.space6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space4,
        children: [
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.document_scanner_outlined,
                color: c.textMuted,
                size: AppSizing.icon,
              ),
            ),
          ),
          Text(
            l10n.scanListNoItems,
            key: const Key('scanListEmptyMessage'),
            textAlign: TextAlign.center,
            style: context.textStyles.body.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: AppSpacing.space1),
          AppButton(
            key: const Key('scanListRetryButton'),
            label: l10n.scanListAction,
            variant: AppButtonVariant.secondary,
            icon: const Icon(Icons.document_scanner_outlined),
            onPressed: onRetry,
          ),
          ScanFeedbackPrompt(
            key: ValueKey<String>('scanListFeedback$scanSerial'),
            kind: ScanKind.list,
            outcome: 'none',
            items: 0,
          ),
        ],
      ),
    );
  }
}

class _ReviewBody extends StatelessWidget {
  const _ReviewBody({required this.state});

  final ScanListReview state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScanListCubit cubit = context.read<ScanListCubit>();
    final AppColorTokens c = context.colors;
    final int count = state.selectedCount;
    return Flexible(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space6,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space2,
                    vertical: AppSpacing.space1,
                  ),
                  itemCount: state.items.length,
                  separatorBuilder: (BuildContext _, int _) => Divider(
                    height: AppSizing.hairline,
                    thickness: AppSizing.hairline,
                    color: c.line,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final ScannedListItem item = state.items[index];
                    return ScanListItemRow(
                      key: ValueKey<int>(item.id),
                      item: item,
                      enabled: !state.adding,
                      onToggle: () => cubit.toggleItem(item.id),
                      onChanged: (String text) => cubit.editItem(item.id, text),
                    );
                  },
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space6,
              AppSpacing.space2,
              AppSpacing.space6,
              0,
            ),
            child: ScanFeedbackPrompt(
              key: ValueKey<String>('scanListFeedback${cubit.scanSerial}'),
              kind: ScanKind.list,
              outcome: 'found',
              items: cubit.scannedCount,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space6,
              AppSpacing.space2,
              AppSpacing.space6,
              AppSpacing.space6,
            ),
            child: AppButton(
              key: const Key('scanListAddButton'),
              label: l10n.scanListAddItems(count),
              loading: state.adding,
              haptic: false,
              onPressed: count > 0 && !state.adding ? cubit.addSelected : null,
            ),
          ),
        ],
      ),
    );
  }
}
