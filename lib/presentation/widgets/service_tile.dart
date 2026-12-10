import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/models/health_service.dart';

/// O categorie de servicii medicale; apăsarea ei filtrează lista de medici.
class ServiceTile extends StatelessWidget {
  const ServiceTile({
    super.key,
    required this.service,
    required this.selected,
    required this.onTap,
  });

  final HealthService service;
  final bool selected;
  final VoidCallback onTap;

  static const _fallbackIcons = <String, IconData>{
    'tooth': Icons.medical_services_outlined,
    'eye': Icons.visibility_outlined,
    'lungs': Icons.air,
    'ear': Icons.hearing,
    'heart': Icons.favorite_border,
    'brain': Icons.psychology_outlined,
    'skin': Icons.back_hand_outlined,
    'bones': Icons.accessibility_new,
  };

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(
      _fallbackIcons[service.id] ?? Icons.local_hospital_outlined,
      color: selected ? Colors.white : AppColors.primary,
    );

    return Semantics(
      button: true,
      selected: selected,
      label: service.name,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 60,
                height: 60,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: service.iconUrl.isEmpty
                    ? fallback
                    : SvgPicture.network(
                        service.iconUrl,
                        colorFilter: selected
                            ? const ColorFilter.mode(
                                Colors.white, BlendMode.srcIn)
                            : null,
                        placeholderBuilder: (_) => fallback,
                        errorBuilder: (_, _, _) => fallback,
                      ),
              ),
              const SizedBox(height: 6),
              Text(
                service.name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
