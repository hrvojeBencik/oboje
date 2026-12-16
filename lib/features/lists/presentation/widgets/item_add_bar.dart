import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';
import '../bloc/item_suggestions_cubit.dart';
import '../bloc/item_suggestions_state.dart';

/// The add-item field with suggestion chips above it, shared by the list
/// detail screen and shopping mode. Submitting (or tapping a chip) calls
/// [onAdd], clears the field and keeps it focused for rapid entry.
/// [existing] are the list's unchecked item texts, which are never
/// suggested.
///
/// Sits above the keyboard via the surrounding `Scaffold`'s default
/// `resizeToAvoidBottomInset`, like the list detail field always did.
class ItemAddBar extends StatefulWidget {
  const ItemAddBar({
    super.key,
    required this.onAdd,
    required this.existing,
    this.listId,
    this.listType,
    this.onScan,
  });

  final ValueChanged<String> onAdd;
  final List<String> existing;

  /// The list being added to and its type, which steer the suggestions.
  final String? listId;
  final ListType? listType;

  /// When set, shows a "Scan a list" icon button beside the add field while
  /// the field is empty or unfocused. As soon as the user types, the button
  /// turns into an "Add item" button that submits the field.
  final VoidCallback? onScan;

  @override
  State<ItemAddBar> createState() => _ItemAddBarState();
}

class _ItemAddBarState extends State<ItemAddBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late final ItemSuggestionsCubit _suggestions = getIt<ItemSuggestionsCubit>()
    ..load();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_refresh);
    _controller.addListener(_syncTyping);
    _focusNode.addListener(_syncTyping);
    _refresh();
  }

  /// True while the field is focused and holds text: the side button then
  /// adds the item instead of starting a scan.
  bool _typing = false;

  void _syncTyping() {
    final bool typing =
        _focusNode.hasFocus && _controller.text.trim().isNotEmpty;
    if (typing != _typing) setState(() => _typing = typing);
  }

  @override
  void didUpdateWidget(ItemAddBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.existing, widget.existing) ||
        oldWidget.listId != widget.listId ||
        oldWidget.listType != widget.listType) {
      _refresh();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _controller.removeListener(_syncTyping);
    _focusNode.removeListener(_syncTyping);
    _controller.dispose();
    _focusNode.dispose();
    _suggestions.close();
    super.dispose();
  }

  void _refresh() => _suggestions.update(
    query: _controller.text,
    existing: widget.existing,
    listId: widget.listId,
    listType: widget.listType,
  );

  void _add(String value) {
    final String trimmed = value.trim();
    if (trimmed.isNotEmpty) {
      widget.onAdd(trimmed);
      _controller.clear();
    }
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        0,
        AppSpacing.space4,
        AppSpacing.space6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BlocBuilder<ItemSuggestionsCubit, ItemSuggestionsState>(
            bloc: _suggestions,
            builder: (BuildContext context, ItemSuggestionsState state) {
              final Widget strip = state.suggestions.isEmpty
                  ? const SizedBox(width: double.infinity)
                  : _SuggestionStrip(
                      state: state,
                      caption: l10n.oftenAdded,
                      onPick: _add,
                    );
              final Duration duration = context.motion(AppMotion.durationFast);
              // AnimatedSize asserts on a zero duration (reduced motion).
              if (duration == Duration.zero) return strip;
              return AnimatedSize(
                duration: duration,
                curve: AppMotion.easeStandard,
                alignment: Alignment.bottomCenter,
                child: strip,
              );
            },
          ),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  hint: l10n.addItem,
                  leading: Icon(
                    Icons.add,
                    color: context.colors.accentText,
                    size: AppSizing.iconSmall,
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: _add,
                ),
              ),
              if (widget.onScan != null || _typing) ...[
                const SizedBox(width: AppSpacing.space2),
                _SideButtonSwitcher(
                  child: _typing
                      ? _SideIconButton(
                          key: const Key('addItemButton'),
                          tooltip: l10n.addItem,
                          icon: Icons.add_rounded,
                          filled: true,
                          onPressed: () {
                            AppHaptics.tap();
                            _add(_controller.text);
                          },
                        )
                      : _SideIconButton(
                          key: const Key('scanListButton'),
                          tooltip: l10n.scanListAction,
                          icon: Icons.document_scanner_outlined,
                          plusMark: true,
                          onPressed: () {
                            _focusNode.unfocus();
                            AppHaptics.tap();
                            widget.onScan!();
                          },
                        ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SuggestionStrip extends StatelessWidget {
  const _SuggestionStrip({
    required this.state,
    required this.caption,
    required this.onPick,
  });

  final ItemSuggestionsState state;
  final String caption;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.query.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space1),
            child: Text(caption, style: context.textStyles.caption),
          ),
        SizedBox(
          height: AppSizing.tapTarget,
          width: double.infinity,
          child: ListView.separated(
            key: const Key('itemSuggestions'),
            scrollDirection: Axis.horizontal,
            itemCount: state.suggestions.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppSpacing.space2),
            itemBuilder: (BuildContext context, int index) => AppChip(
              label: state.suggestions[index],
              onTap: () => onPick(state.suggestions[index]),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
      ],
    );
  }
}

/// Cross-fades between the scan and add buttons, or swaps them instantly
/// under reduced motion.
class _SideButtonSwitcher extends StatelessWidget {
  const _SideButtonSwitcher({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Duration duration = context.motion(AppMotion.durationFast);
    if (duration == Duration.zero) return child;
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: AppMotion.easeStandard,
      switchOutCurve: AppMotion.easeStandard,
      transitionBuilder: (Widget child, Animation<double> animation) =>
          FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
      child: child,
    );
  }
}

/// Square icon button matching `AppTextField`'s 48px height and chrome,
/// sitting beside the add-item input. It starts a paper-list scan while the
/// field is empty, and adds the typed item (filled in the accent) while the
/// user types.
class _SideIconButton extends StatelessWidget {
  const _SideIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.filled = false,
    this.plusMark = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool filled;
  final bool plusMark;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return SizedBox(
      width: AppSizing.field,
      height: AppSizing.field,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Material(
            color: filled ? c.accent : c.surface,
            shape: RoundedRectangleBorder(
              side: filled
                  ? BorderSide.none
                  : BorderSide(color: c.line, width: AppSizing.hairline),
              borderRadius: BorderRadius.circular(AppRadius.radiusSm),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              onTap: onPressed,
              child: Tooltip(
                message: tooltip,
                child: Semantics(
                  button: true,
                  label: tooltip,
                  child: Center(
                    child: Icon(
                      icon,
                      color: filled ? c.onAccent : c.accentText,
                      size: AppSizing.icon,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (plusMark)
            const Positioned(
              right: -2,
              top: -2,
              child: IgnorePointer(child: PlusBadge.mark()),
            ),
        ],
      ),
    );
  }
}
