import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Six 48x56 boxes showing [code] over a hidden [TextField], matching the
/// code-entry row in `PairingEnter.dc.html`. The next empty cell gets an
/// accent-colored focus border.
class EnterCodeCells extends StatefulWidget {
  const EnterCodeCells({
    super.key,
    required this.code,
    required this.onChanged,
  });

  final String code;
  final ValueChanged<String> onChanged;

  @override
  State<EnterCodeCells> createState() => _EnterCodeCellsState();
}

class _EnterCodeCellsState extends State<EnterCodeCells> {
  final FocusNode _focusNode = FocusNode();
  late final TextEditingController _controller = TextEditingController(
    text: widget.code,
  );

  @override
  void didUpdateWidget(covariant EnterCodeCells oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.code != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.code,
        selection: TextSelection.collapsed(offset: widget.code.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int nextEmpty = widget.code.length;
    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (int i = 0; i < 6; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: AppSizes.s8),
                _Cell(
                  char: i < widget.code.length ? widget.code[i] : '',
                  focused: i == nextEmpty,
                ),
              ],
            ],
          ),
          Opacity(
            opacity: 0,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              maxLength: 6,
              onChanged: widget.onChanged,
              decoration: const InputDecoration(counterText: ''),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.char, required this.focused});

  final String char;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(
          color: focused ? AppColors.accent : AppColors.border,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Text(char, style: AppTextStyles.title),
    );
  }
}
