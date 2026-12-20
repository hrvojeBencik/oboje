import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_check_row.dart';
import '../bloc/scan_list_state.dart';

/// One editable item row inside `ScanListReviewSheet`: a checkbox on the left
/// (44px touch target, matching `AppCheckRow`) and an inline borderless text
/// field on the right.
class ScanListItemRow extends StatefulWidget {
  const ScanListItemRow({
    super.key,
    required this.item,
    required this.enabled,
    required this.onToggle,
    required this.onChanged,
  });

  final ScannedListItem item;
  final bool enabled;
  final VoidCallback onToggle;
  final ValueChanged<String> onChanged;

  @override
  State<ScanListItemRow> createState() => _ScanListItemRowState();
}

class _ScanListItemRowState extends State<ScanListItemRow> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.item.text,
  );

  @override
  void didUpdateWidget(ScanListItemRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.text != widget.item.text &&
        _controller.text != widget.item.text) {
      _controller.value = TextEditingValue(
        text: widget.item.text,
        selection: TextSelection.collapsed(offset: widget.item.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleToggle() {
    if (!widget.enabled) return;
    if (widget.item.selected) {
      AppHaptics.selection();
    } else {
      AppHaptics.toggleOn();
    }
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final bool selected = widget.item.selected;
    return Semantics(
      checked: selected,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            GestureDetector(
              key: Key('scanListItemCheck_${widget.item.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: _handleToggle,
              child: SizedBox(
                width: AppSizing.tapTarget,
                height: AppSizing.tapTarget,
                child: Center(child: AppCheckBox(checked: selected)),
              ),
            ),
            const SizedBox(width: AppSpacing.space1),
            Expanded(
              child: TextField(
                key: Key('scanListItemField_${widget.item.id}'),
                controller: _controller,
                enabled: widget.enabled,
                onChanged: widget.onChanged,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                style: context.textStyles.bodyLg.copyWith(
                  color: selected ? c.text : c.textMuted,
                ),
                cursorColor: c.accent,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: AppSpacing.space3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
