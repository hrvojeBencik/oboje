import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/theme/theme.dart';

/// Pairing code entry (CodeCells README, "Enter"): six 48x56 `surface`
/// cells with `radius-sm` and `title` characters over a hidden
/// [TextField]. The next empty cell has a 2px `accent-text` outline.
///
/// Each cell pops when it is filled. When [hasError] turns true (a wrong
/// code) the row shakes once with an error haptic. With Reduce Motion
/// neither moves.
class EnterCodeCells extends StatefulWidget {
  const EnterCodeCells({
    super.key,
    required this.code,
    required this.onChanged,
    this.hasError = false,
  });

  final String code;
  final ValueChanged<String> onChanged;
  final bool hasError;

  @override
  State<EnterCodeCells> createState() => _EnterCodeCellsState();
}

class _EnterCodeCellsState extends State<EnterCodeCells>
    with SingleTickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode();
  late final TextEditingController _controller = TextEditingController(
    text: widget.code,
  );
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: AppMotion.durationSlow,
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
    if (widget.hasError && !oldWidget.hasError) {
      AppHaptics.error();
      if (!AppMotion.reduceMotion(context)) _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    _shake.dispose();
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
          AnimatedBuilder(
            animation: _shake,
            builder: (BuildContext context, Widget? child) {
              // Three decaying swings, 8px at most.
              final double t = _shake.value;
              final double dx = math.sin(t * math.pi * 6) * 8 * (1 - t);
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: Row(
              key: const Key('enterCodeCellsRow'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int i = 0; i < 6; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: AppSpacing.space2),
                  _Cell(
                    char: i < widget.code.length ? widget.code[i] : '',
                    active: i == nextEmpty,
                  ),
                ],
              ],
            ),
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
  const _Cell({required this.char, required this.active});

  final String char;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return AnimatedContainer(
      duration: context.motion(AppMotion.durationFast),
      width: 48,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        // The 2px outline of the active cell, outside the cell like the
        // CSS `outline` in the preview.
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: active ? c.accentText : c.accentText.withValues(alpha: 0),
            spreadRadius: 2,
          ),
        ],
      ),
      child: char.isEmpty
          ? null
          : TweenAnimationBuilder<double>(
              key: ValueKey<String>(char),
              tween: Tween<double>(begin: 0.6, end: 1),
              duration: context.motion(AppMotion.durationBase),
              curve: AppMotion.easeSpring,
              builder: (BuildContext context, double scale, Widget? child) =>
                  Transform.scale(scale: scale, child: child),
              child: Text(char, style: context.textStyles.title),
            ),
    );
  }
}
