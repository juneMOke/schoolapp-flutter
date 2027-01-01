import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// « ✓ Inscrit · 1ère maternelle » : le statut d'un élève retrouvé (D6).
class AssistantDuplicateStatusPill extends StatelessWidget {
  final String label;
  final Color ink;
  final Color background;
  final IconData? icon;

  const AssistantDuplicateStatusPill({
    super.key,
    required this.label,
    required this.ink,
    required this.background,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.labelSmall.copyWith(
      color: ink,
      fontWeight: FontWeight.w600,
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.brPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: style.fontSize, color: ink),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(child: Text(label, style: style)),
        ],
      ),
    );
  }
}
