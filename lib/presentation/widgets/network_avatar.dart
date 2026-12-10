import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// Imagine din rețea cu colțuri rotunjite și inițiale ca rezervă
/// (dacă nu există internet sau URL-ul e invalid).
class NetworkAvatar extends StatelessWidget {
  const NetworkAvatar({
    super.key,
    required this.url,
    required this.name,
    this.size = 56,
    this.radius,
  });

  final String url;
  final String name;
  final double size;

  /// Implicit e cerc complet.
  final double? radius;

  String get _initials {
    final parts = name
        .replaceFirst(RegExp(r'^Dr\.\s*'), '')
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2);
    return parts.map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: AppColors.primary.withValues(alpha: 0.15),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.32,
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? size / 2),
      child: SizedBox.square(
        dimension: size,
        child: url.isEmpty
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : fallback,
              ),
      ),
    );
  }
}
