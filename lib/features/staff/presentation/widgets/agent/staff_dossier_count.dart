import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_dossier.dart';

/// « 2/3 » au bout de « Diplômes & pièces » : vert quand tout y est.
class StaffDossierCount extends StatelessWidget {
  final StaffDossier dossier;

  const StaffDossierCount({super.key, required this.dossier});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: dossier.isComplete ? AppColors.success : AppColors.staffPartialInk,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      '${dossier.done}/${dossier.total}',
      style: AppTypography.labelSmall.copyWith(
        color: AppColors.textOnDark,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
