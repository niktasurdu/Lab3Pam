import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// Buton rotund mic (mesaj, apel, video, înapoi, notificări).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.showBadge = false,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool showBadge;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: filled
              ? AppColors.primary.withValues(alpha: 0.12)
              : AppColors.surface,
          shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
          child: IconButton(
            tooltip: tooltip,
            icon: Icon(icon,
                color: filled ? AppColors.primary : AppColors.textPrimary),
            onPressed: onPressed,
          ),
        ),
        if (showBadge)
          Positioned(
            right: 10,
            top: 10,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: AppColors.favorite,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}
