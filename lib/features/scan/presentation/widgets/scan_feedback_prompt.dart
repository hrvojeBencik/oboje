import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/ids.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../data/scan_feedback_recorder.dart';
import '../../domain/scan_feedback.dart';

/// A one-line "Did the scan get it right?" with a thumb up and a thumb down,
/// shown under a scan result. A tap saves the rating right away; after it
/// the line thanks the user and offers an optional comment.
///
/// One prompt is one scan: give it a new [Key] for every scan so a new
/// result starts unrated with a new id.
class ScanFeedbackPrompt extends StatefulWidget {
  const ScanFeedbackPrompt({
    super.key,
    required this.kind,
    this.outcome,
    this.items,
  });

  final ScanKind kind;

  /// What the scan found (see [ScanFeedback.outcome]).
  final String? outcome;

  /// How many items a list scan found.
  final int? items;

  @override
  State<ScanFeedbackPrompt> createState() => _ScanFeedbackPromptState();
}

class _ScanFeedbackPromptState extends State<ScanFeedbackPrompt> {
  final String _id = newId();
  final ScanFeedbackRecorder _recorder = getIt<ScanFeedbackRecorder>();
  ScanFeedback? _feedback;

  void _rate(ScanRating rating) {
    if (_feedback?.rating == rating) return;
    AppHaptics.selection();
    final ScanFeedback feedback =
        _feedback?.copyWith(rating: rating) ??
        _recorder.create(
          id: _id,
          kind: widget.kind,
          rating: rating,
          outcome: widget.outcome,
          items: widget.items,
          locale: Localizations.localeOf(context).languageCode,
        );
    setState(() => _feedback = feedback);
    unawaited(_recorder.rate(feedback));
  }

  Future<void> _addComment() async {
    final ScanFeedback? feedback = _feedback;
    if (feedback == null) return;
    final String? comment = await showScanFeedbackCommentSheet(
      context,
      initial: feedback.comment,
    );
    if (comment == null || comment.trim().isEmpty || !mounted) return;
    final ScanFeedback current = _feedback ?? feedback;
    setState(() => _feedback = current.copyWith(comment: comment.trim()));
    final ScanFeedback saved = await _recorder.comment(current, comment);
    if (mounted) setState(() => _feedback = saved);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final ScanRating? rating = _feedback?.rating;
    final bool hasComment = (_feedback?.comment ?? '').isNotEmpty;
    final TextStyle caption = context.textStyles.caption.copyWith(
      color: c.textMuted,
    );
    return Semantics(
      container: true,
      child: Wrap(
        key: const Key('scanFeedbackPrompt'),
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.space1,
        children: [
          Text(
            rating == null
                ? l10n.scanFeedbackQuestion
                : l10n.scanFeedbackThanks,
            style: caption,
          ),
          _Thumb(
            key: const Key('scanFeedbackUp'),
            icon: Icons.thumb_up_alt_outlined,
            selectedIcon: Icons.thumb_up_alt,
            tooltip: l10n.scanFeedbackGood,
            selected: rating == ScanRating.up,
            selectedColor: c.positive,
            onTap: () => _rate(ScanRating.up),
          ),
          _Thumb(
            key: const Key('scanFeedbackDown'),
            icon: Icons.thumb_down_alt_outlined,
            selectedIcon: Icons.thumb_down_alt,
            tooltip: l10n.scanFeedbackBad,
            selected: rating == ScanRating.down,
            selectedColor: c.negative,
            onTap: () => _rate(ScanRating.down),
          ),
          if (rating != null)
            TextButton(
              key: const Key('scanFeedbackComment'),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, AppSizing.tapTarget),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space2,
                ),
                textStyle: context.textStyles.caption,
              ),
              onPressed: () => unawaited(_addComment()),
              child: Text(
                hasComment
                    ? l10n.scanFeedbackEditComment
                    : l10n.scanFeedbackAddComment,
              ),
            ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    super.key,
    required this.icon,
    required this.selectedIcon,
    required this.tooltip,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String tooltip;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: IconButton(
        tooltip: tooltip,
        constraints: const BoxConstraints.tightFor(
          width: AppSizing.tapTarget,
          height: AppSizing.tapTarget,
        ),
        iconSize: AppSizing.iconSmall,
        icon: Icon(
          selected ? selectedIcon : icon,
          color: selected ? selectedColor : context.colors.textMuted,
        ),
        onPressed: onTap,
      ),
    );
  }
}

/// Asks for an optional comment on a scan result. Resolves with the text,
/// or null when the sheet is closed without sending.
Future<String?> showScanFeedbackCommentSheet(
  BuildContext context, {
  String? initial,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<String>(
    context,
    title: l10n.scanFeedbackCommentTitle,
    child: _CommentForm(initial: initial),
  );
}

class _CommentForm extends StatefulWidget {
  const _CommentForm({this.initial});

  final String? initial;

  @override
  State<_CommentForm> createState() => _CommentFormState();
}

class _CommentFormState extends State<_CommentForm> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );
  bool _empty = true;

  @override
  void initState() {
    super.initState();
    _empty = _controller.text.trim().isEmpty;
    _controller.addListener(() {
      final bool empty = _controller.text.trim().isEmpty;
      if (empty != _empty) setState(() => _empty = empty);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.space4,
      children: [
        AppTextField(
          key: const Key('scanFeedbackCommentField'),
          controller: _controller,
          hint: l10n.scanFeedbackCommentHint,
          autofocus: true,
          maxLines: 4,
        ),
        AppButton(
          key: const Key('scanFeedbackSend'),
          label: l10n.scanFeedbackSend,
          haptic: false,
          onPressed: _empty
              ? null
              : () {
                  AppHaptics.success();
                  Navigator.of(context).pop(_controller.text.trim());
                },
        ),
      ],
    );
  }
}
