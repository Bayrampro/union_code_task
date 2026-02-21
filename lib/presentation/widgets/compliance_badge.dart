import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class ComplianceBadge extends StatelessWidget {
  const ComplianceBadge({super.key, required this.isCompliant});

  final bool isCompliant;

  @override
  Widget build(BuildContext context) {
    final color = isCompliant
        ? AppColors.complianceGood
        : AppColors.complianceBad;
    final icon = isCompliant ? Icons.check : Icons.close;

    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, size: 12, color: Colors.white),
    );
  }
}
