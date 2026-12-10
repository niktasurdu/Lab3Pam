import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../logic/home/home_state.dart';

class SortMenuButton extends StatelessWidget {
  const SortMenuButton({
    super.key,
    required this.current,
    required this.onSelected,
  });

  final DoctorSort current;
  final ValueChanged<DoctorSort> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<DoctorSort>(
      tooltip: 'Sort',
      initialValue: current,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final option in DoctorSort.values)
          CheckedPopupMenuItem(
            value: option,
            checked: option == current,
            child: Text(option.label),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sort, size: 18, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(
              current.label,
              style: const TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
