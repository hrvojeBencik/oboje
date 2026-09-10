import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import 'app_avatar.dart';

const double _overlap = 12;

/// Two overlapping [AppAvatar]s (partners), the second ringed by a 2px
/// surface border, matching the paired-avatar treatment in the canvas.
class AppAvatarPair extends StatelessWidget {
  const AppAvatarPair({super.key, required this.first, required this.second});

  final String first;
  final String second;

  @override
  Widget build(BuildContext context) {
    const double size = AppSizes.avatarMd;
    return SizedBox(
      height: size,
      width: size * 2 - _overlap,
      child: Stack(
        children: [
          AppAvatar(initials: first, size: size),
          Positioned(
            left: size - _overlap,
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.surface, width: 2),
                ),
              ),
              child: AppAvatar(
                initials: second,
                tone: AppAvatarTone.finance,
                size: size,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
